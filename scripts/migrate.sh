#!/usr/bin/env bash
# Moves the database and file servers to new Debian 13 servers. Run the steps in order:
#   migrate.sh build    create the two new servers (the patch window must be open)
#   migrate.sh setup    install the software with safe settings
#   migrate.sh move     copy the data through scanner-1 and compare it
#   migrate.sh retire   shut down the old servers, only if the data matched
set -uo pipefail
. "$HOME/lab.env"; Z=us-central1-a; TF=$HOME/cloud-vuln-lab/terraform; E=$HOME/evidence/phase-8; mkdir -p "$E"
sec() { gcloud secrets versions access latest --secret="$1" --project="$LAB" 2>/dev/null; }
ip()  { gcloud compute instances describe "$1" --project="$LAB" --zone=$Z --format='value(networkInterfaces[0].networkIP)' 2>/dev/null; }
on()  { gcloud compute ssh "$1" --project="$LAB" --zone=$Z --tunnel-through-iap --quiet --command="$2" 2>/dev/null; }

# Runs as root on each new server.
SETUP=$(cat <<'N'
umask 022; export DEBIAN_FRONTEND=noninteractive LC_ALL=C PATH=/usr/sbin:/usr/bin:/sbin:/bin
ok() { if eval "$2" >/dev/null 2>&1; then echo "PASS $1"; else echo "FAIL $1"; fi; }
no() { if eval "$2" >/dev/null 2>&1; then echo "FAIL $1"; else echo "PASS $1"; fi; }
IP=$(hostname -I | awk '{print $1}')
echo "START $ROLE"
{ for i in $(seq 60); do pgrep -x 'apt|apt-get|dpkg' >/dev/null || break; sleep 5; done
apt-get update; apt-get -y -o Dpkg::Options::=--force-confold dist-upgrade
# The scan account, with a password that works only from the scanner network.
id scansvc || useradd --create-home --shell /bin/bash scansvc
printf 'scansvc:%s\n' "$SCAN_PW" | chpasswd
echo 'scansvc ALL=(ALL) ALL' > /etc/sudoers.d/scansvc; chmod 440 /etc/sudoers.d/scansvc
if ! grep -q '^# BEGIN scansvc' /etc/ssh/sshd_config; then
  printf '\n# BEGIN scansvc\nMatch User scansvc Address 10.20.1.0/24\n    PasswordAuthentication yes\nMatch User scansvc Address *,!10.20.1.0/24\n    PasswordAuthentication no\n    PubkeyAuthentication no\nMatch all\n# END scansvc\n' >> /etc/ssh/sshd_config
fi
sshd -t && systemctl reload ssh
if [ "$ROLE" = database ]; then
  apt-get install -y --no-install-recommends redis-server mariadb-server openssl
  sed -i -E '/^requirepass /d; s/^bind .*/bind 0.0.0.0/; s/^protected-mode .*/protected-mode yes/' /etc/redis/redis.conf
  echo "requirepass $REDIS_PW" >> /etc/redis/redis.conf; systemctl restart redis-server
  install -d -m 755 /etc/mysql/lab
  [ -s /etc/mysql/lab/db.key ] || openssl req -x509 -newkey rsa:2048 -nodes -days 30 -subj /CN=database-new.lab.bigbadlonewolf.com -keyout /etc/mysql/lab/db.key -out /etc/mysql/lab/db.crt
  chown mysql:mysql /etc/mysql/lab/db.*; chmod 600 /etc/mysql/lab/db.key
  printf '[mariadbd]\nbind-address = 0.0.0.0\nssl_cert = /etc/mysql/lab/db.crt\nssl_key = /etc/mysql/lab/db.key\nrequire_secure_transport = ON\n' > /etc/mysql/mariadb.conf.d/99-lab.cnf
  systemctl restart mariadb; sleep 4
  mariadb -e "CREATE USER IF NOT EXISTS 'labadmin'@'10.20.%'; ALTER USER 'labadmin'@'10.20.%' IDENTIFIED BY '$MARIA_PW' REQUIRE SSL; GRANT ALL PRIVILEGES ON labshop.* TO 'labadmin'@'10.20.%'; FLUSH PRIVILEGES;"
else
  apt-get install -y --no-install-recommends samba smbclient
  id labstaff || useradd --no-create-home --shell /usr/sbin/nologin labstaff
  printf '%s\n%s\n' "$SMB_PW" "$SMB_PW" | smbpasswd -s -a labstaff
  mkdir -p /srv/public; chown labstaff /srv/public; chmod 700 /srv/public
  printf '[global]\n  workgroup = LAB\n  server string = Lab file server\n  map to guest = Never\n  restrict anonymous = 2\n  server signing = mandatory\n  server min protocol = SMB3\n[public]\n  path = /srv/public\n  guest ok = no\n  valid users = labstaff\n  read only = no\n' > /etc/samba/smb.conf
  systemctl restart smbd; sleep 3
fi; } > /var/log/lab-new.log 2>&1
. /etc/os-release; echo "INFO $PRETTY_NAME"
ok "scan account is ready" "id scansvc && sshd -t"
if [ "$ROLE" = database ]; then
  no "Redis refuses access without a password" "redis-cli -h $IP ping | grep -q PONG"
  ok "Redis works with the password" "REDISCLI_AUTH=$REDIS_PW redis-cli ping | grep -q PONG"
  no "MariaDB refuses unencrypted logins" "mariadb -h $IP -u labadmin -p$MARIA_PW --skip-ssl -e 'SELECT 1'"
  ok "MariaDB works, encrypted" "mariadb -h $IP -u labadmin -p$MARIA_PW --ssl --skip-ssl-verify-server-cert -e 'SELECT 1'"
else
  no "file share refuses guests" "smbclient -N //$IP/public -c ls"
  ok "file share works with a login" "smbclient -U 'labstaff%$SMB_PW' //$IP/public -c ls"
fi
echo "INFO updates still waiting: $(apt-get -s dist-upgrade 2>/dev/null | grep -c '^Inst')"
echo "END $ROLE"
N
)

# Runs on scanner-1, the only server allowed to reach both the old and the new ones.
MOVE=$(cat <<'M'
set -u; umask 077; D=$(mktemp -d); trap 'rm -rf $D' EXIT; export SSHPASS="$P"
O="-o StrictHostKeyChecking=accept-new -o PubkeyAuthentication=no -o ConnectTimeout=15"
command -v sshpass >/dev/null || sudo apt-get install -y sshpass >/dev/null 2>&1
as_root() { local h=$1 c; c=$(printf %q "$2"); { printf '%s\n' "$P"; cat; } | sshpass -e ssh $O scansvc@$h "sudo -k -S -p '' bash -c $c" 2>/dev/null; }
same() { if [ -n "$2" ] && [ "$2" = "$3" ]; then echo "PASS $1: $2"; else echo "FAIL $1: old '$2' new '$3'"; fi; }
SUM="mysql -N -e \"SELECT CONCAT(COUNT(*), ' rows, checksum ', MD5(GROUP_CONCAT(id, '|', name, '|', note ORDER BY id))) FROM labshop.customers\""
TREE="cd /srv/public && find . -type f | sort | xargs -r -d '\n' sha256sum | sha256sum | cut -c1-16; find /srv/public -type f | wc -l"
KEYS='R=$(sed -n "s/^requirepass //p" /etc/redis/redis.conf); REDISCLI_AUTH=$R redis-cli DBSIZE 2>/dev/null | grep -oE "[0-9]+"'
echo "START move"
as_root $DB_OLD "mysqldump --single-transaction --databases labshop" < /dev/null > $D/db.sql
grep -q "Dump completed" $D/db.sql && as_root $DB_NEW "mariadb" < $D/db.sql
same "customer data" "$(as_root $DB_OLD "$SUM" </dev/null)" "$(as_root $DB_NEW "${SUM/mysql/mariadb}" </dev/null)"
as_root $DB_OLD 'R=$(sed -n "s/^requirepass //p" /etc/redis/redis.conf); REDISCLI_AUTH=$R redis-cli SAVE >/dev/null 2>&1; cat /var/lib/redis/dump.rdb' </dev/null > $D/r.rdb
if [ "$(head -c 5 $D/r.rdb)" = REDIS ]; then as_root $DB_NEW "systemctl stop redis-server; cat > /var/lib/redis/dump.rdb; chown redis:redis /var/lib/redis/dump.rdb; systemctl start redis-server; sleep 3" < $D/r.rdb; fi
same "Redis keys" "$(as_root $DB_OLD "$KEYS" </dev/null)" "$(as_root $DB_NEW "$KEYS" </dev/null)"
as_root $FI_OLD "tar -C /srv/public -czf - ." </dev/null > $D/f.tgz
gzip -t $D/f.tgz && as_root $FI_NEW "tar -C /srv/public -xzf - && chown -R labstaff /srv/public && chmod 700 /srv/public" < $D/f.tgz
same "shared files (checksum, count)" "$(as_root $FI_OLD "$TREE" </dev/null | xargs)" "$(as_root $FI_NEW "$TREE" </dev/null | xargs)"
echo "END move"
M
)

case "${1:-}" in
build)
  cd "$TF" || exit 1
  grep -q '^replacements' lab.auto.tfvars || echo 'replacements = ["database-new", "file-new"]' >> lab.auto.tfvars
  L=$E/migrate-build.txt; WANT="Plan: 2 to add, 0 to change, 0 to destroy"
  for i in 1 2 3 4 5; do terraform plan -no-color -var patch_window=true -out=m.tfplan > "$L" 2>&1 && break; echo "Connection dropped, trying again ($i of 5)"; sleep 20; done
  grep -E "will be|must be|^Plan:|No changes|Error:" "$L"
  if grep -q "^$WANT" "$L"; then terraform apply -no-color m.tfplan 2>&1 | tee -a "$L" | grep -E "Apply complete|Error:"
  elif grep -q "No changes" "$L"; then echo "Already built."
  else echo "STOP. Nothing was changed. Expected: $WANT"; fi ;;
setup)
  SP=$(sec scansvc); RP=$(sec redis-app); MP=$(sec mariadb-labadmin); FP=$(sec samba-labstaff)
  for v in "$SP" "$RP" "$MP" "$FP"; do [ -n "$v" ] || { echo "STOP. A password is missing. Run settings.sh database and settings.sh file first."; exit 1; }; done
  for r in database file; do
    L=$E/migrate-setup-$r.txt; : > "$L"
    for i in 1 2 3 4 5; do
      { printf 'ROLE=%s SCAN_PW=%q REDIS_PW=%q MARIA_PW=%q SMB_PW=%q\n' $r "$SP" "$RP" "$MP" "$FP"; printf '%s\n' "$SETUP"; } | on $r-new 'umask 077; F=$(mktemp); cat > $F; sudo bash $F < /dev/null; rm -f $F' > "$L"
      grep -q "^END" "$L" && break; echo "$r-new is not ready, trying again ($i of 5)"; sleep 20
    done
    cat "$L"
  done ;;
move)
  L=$E/migrate-move.txt
  A="DB_OLD=$(ip database) DB_NEW=$(ip database-new) FI_OLD=$(ip file) FI_NEW=$(ip file-new)"
  { printf 'P=%q %s\n' "$(sec scansvc)" "$A"; printf '%s\n' "$MOVE"; } | on scanner-1 'umask 077; F=$(mktemp); cat > $F; bash $F < /dev/null; rm -f $F' | tee "$L" ;;
retire)
  L=$E/migrate-move.txt
  if [ "$(grep -c '^PASS' "$L" 2>/dev/null)" = 3 ] && ! grep -q '^FAIL' "$L" && grep -q '^END' "$L"; then
    gcloud compute instances stop database file mail web --project="$LAB" --zone=$Z --quiet 2>&1 | grep -iE "error" 
    gcloud compute instances list --project="$LAB" --format="table(name,status)" | tee "$E/migrate-retire.txt"
  else echo "STOP. The data check has not passed. Nothing was shut down."; fi ;;
*) echo "Use: migrate.sh build|setup|move|retire" ;;
esac
