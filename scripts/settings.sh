#!/usr/bin/env bash
# Closes the approved weak settings on one Linux target. Use: settings.sh mail|file|database|web
# Takes a snapshot first. Needs no internet on the target.
set -uo pipefail
. "$HOME/lab.env"; Z=us-central1-a; S="${1:-}"
case "$S" in
  file)     IP=10.20.2.4 ;;
  database) IP=10.20.2.5 ;;
  mail)     IP=10.20.2.6 ;;
  web)      IP=10.20.2.7 ;;
  *) echo "Use: settings.sh mail|file|database|web"; exit 1 ;;
esac
E=$HOME/evidence/phase-8; mkdir -p "$E"; LOG=$E/settings-$S.txt

echo "1. Snapshot of $S"
if ! gcloud compute snapshots describe "before-settings-$S" --project="$LAB" >/dev/null 2>&1; then
  gcloud compute snapshots create "before-settings-$S" --source-disk="$S" --source-disk-zone=$Z --project="$LAB" --storage-location=us-central1 --quiet >/dev/null 2>&1
fi
[ "$(gcloud compute snapshots describe "before-settings-$S" --project="$LAB" --format='value(status)' 2>/dev/null)" = READY ] || { echo "STOP. No snapshot, nothing was changed. Run it again."; exit 1; }
echo "   before-settings-$S is READY"

# New passwords are made once and kept in Secret Manager.
secret() {
  gcloud secrets describe "$1" --project="$LAB" >/dev/null 2>&1 ||
    openssl rand -hex 16 | tr -d '\n' | gcloud secrets create "$1" --project="$LAB" --replication-policy=user-managed --locations=us-central1 --data-file=- >/dev/null 2>&1
  gcloud secrets versions access latest --secret="$1" --project="$LAB" 2>/dev/null
}
V=""
case "$S" in
  database) A=$(secret redis-app); M=$(secret mariadb-labadmin); V="REDIS_PW=$A MARIA_PW=$M" ;;
  file)     A=$(secret samba-labstaff); M=$A; V="SMB_PW=$A" ;;
  *)        A=none; M=none ;;
esac
{ [ -n "$A" ] && [ -n "$M" ]; } || { echo "STOP. Could not make or read a password. Nothing was changed."; exit 1; }

# Runs on the target.
TARGET=$(cat <<'T'
umask 022; export LC_ALL=C PATH=/usr/sbin:/usr/bin:/sbin:/bin
H=$(hostname -s); echo "START $H $(date -u)"
ok()  { if eval "$2" >/dev/null 2>&1; then echo "PASS $1"; else echo "FAIL $1"; fi; }
no()  { if eval "$2" >/dev/null 2>&1; then echo "FAIL $1"; else echo "PASS $1"; fi; }
cert() { # FILE OWNER: self-signed, lab only
  [ -s "$1.key" ] || openssl req -x509 -newkey rsa:2048 -nodes -days 30 -subj "/CN=$H.lab.bigbadlonewolf.com" -keyout "$1.key" -out "$1.crt" 2>/dev/null
  chown "$2" "$1.key" "$1.crt"; chmod 600 "$1.key"; }
IP=$(hostname -I | awk '{print $1}')

case "$H" in
database)
  sed -i -E '/^requirepass /d; s/^protected-mode .*/protected-mode yes/' /etc/redis/redis.conf
  echo "requirepass $REDIS_PW" >> /etc/redis/redis.conf
  systemctl restart redis-server
  install -d -m 755 /etc/mysql/lab; cert /etc/mysql/lab/db mysql:mysql
  printf '[mysqld]\nbind-address = 0.0.0.0\nssl_cert = /etc/mysql/lab/db.crt\nssl_key = /etc/mysql/lab/db.key\nrequire_secure_transport = ON\n' > /etc/mysql/mariadb.conf.d/99-lab.cnf
  systemctl restart mariadb; sleep 4
  mysql -e "ALTER USER 'labadmin'@'10.20.%' IDENTIFIED BY '$MARIA_PW' REQUIRE SSL; FLUSH PRIVILEGES;"
  no "Redis refuses access without a password" "redis-cli -h $IP ping | grep -q PONG"
  ok "Redis works with the password" "REDISCLI_AUTH=$REDIS_PW redis-cli ping | grep -q PONG"
  no "MariaDB refuses the old password" "mysql -h $IP -u labadmin -ppassword --ssl -e 'SELECT 1'"
  no "MariaDB refuses unencrypted logins" "mysql -h $IP -u labadmin -p$MARIA_PW --skip-ssl -e 'SELECT 1'"
  ok "MariaDB works with the new password, encrypted" "mysql -h $IP -u labadmin -p$MARIA_PW --ssl -N -e 'SELECT COUNT(*) FROM labshop.customers' | grep -qx 2" ;;
file)
  id labstaff || useradd --no-create-home --shell /usr/sbin/nologin labstaff
  printf '%s\n%s\n' "$SMB_PW" "$SMB_PW" | smbpasswd -s -a labstaff
  chown -R labstaff /srv/public; chmod 700 /srv/public
  cat > /etc/samba/smb.conf <<'C'
[global]
  workgroup = LAB
  server string = Lab file server
  map to guest = Never
  restrict anonymous = 2
  server signing = mandatory
  server min protocol = SMB2
  log file = /var/log/samba/log.%m
[public]
  path = /srv/public
  browseable = yes
  guest ok = no
  valid users = labstaff
  read only = no
C
  systemctl restart smbd nmbd; sleep 3
  no "file share refuses guests" "smbclient -N -m SMB3 //$IP/public -c ls"
  ok "file share works with a login" "smbclient -m SMB3 -U 'labstaff%$SMB_PW' //$IP/public -c ls | grep -q readme-fake"
  ok "SMB signing is required" "testparm -s 2>/dev/null | grep -qiE 'server signing = (required|mandatory)'"
  no "SMBv1 is refused" "smbclient -m NT1 -U 'labstaff%$SMB_PW' //$IP/public -c ls" ;;
mail)
  sed -i "s|^dc_relay_nets=.*|dc_relay_nets=''|" /etc/exim4/update-exim4.conf.conf
  update-exim4.conf; systemctl restart exim4
  cert /etc/dovecot/lab root:root
  printf 'listen = *\nssl = required\nssl_cert = </etc/dovecot/lab.crt\nssl_key = </etc/dovecot/lab.key\ndisable_plaintext_auth = yes\n' > /etc/dovecot/conf.d/99-lab.conf
  systemctl restart dovecot; sleep 3
  ok "mail relay is closed" "printf 'EHLO test\r\nMAIL FROM:<a@example.com>\r\nRCPT TO:<b@example.net>\r\nQUIT\r\n' | timeout 90 exim4 -bh 10.20.1.4 2>&1 | grep -qi 'relay not permitted'"
  ok "mail for this server is still accepted" "printf 'EHLO test\r\nMAIL FROM:<>\r\nRCPT TO:<postmaster@mail.lab.bigbadlonewolf.com>\r\nQUIT\r\n' | timeout 90 exim4 -bh 10.20.1.4 2>&1 | grep -q '^250 Accepted'"
  # Dovecot trusts connections from its own address, so this reads the live setting. The next scan tests it from outside.
  ok "mailbox login needs encryption" "doveconf -n | grep -qx 'ssl = required' && ! doveconf -n | grep -q 'disable_plaintext_auth = no'"
  ok "encrypted mailbox connection works" "echo 'a LOGOUT' | timeout 15 openssl s_client -connect $IP:143 -starttls imap 2>&1 | grep -q 'BEGIN CERTIFICATE'" ;;
web)
  sed -i 's/Options Indexes/Options None/; /<Location \/server-status>/,/<\/Location>/s/Require all granted/Require ip 127.0.0.1/' /etc/apache2/lab-site.inc
  sed -i 's/SSLProtocol .*/SSLProtocol -all +TLSv1.2/' /etc/apache2/sites-available/lab.conf
  apache2ctl configtest && systemctl restart apache2; sleep 3
  no "file listing is hidden" "curl -s http://$IP/backup/ | grep -q backup-fake.txt"
  no "status page is closed to others" "curl -s http://$IP/server-status | grep -q 'Apache Server Status'"
  no "TLS 1.0 is refused" "echo | openssl s_client -connect $IP:443 -tls1 2>/dev/null | grep -qE 'Protocol *: TLSv1\$'"
  ok "TLS 1.2 works" "echo | openssl s_client -connect $IP:443 -tls1_2 2>/dev/null | grep -qE 'Protocol *: TLSv1.2'"
  ok "website works" "curl -sf -m 20 'http://localhost/?q=user/register' | grep -q user-register-form" ;;
esac 2>/dev/null
rm -f /root/lab-settings.sh
echo "END $H $(date -u)"
T
)
TARGET="$V
$TARGET"
B=$(printf '%s\n' "$TARGET" | base64 -w0)

PLAY=$(cat <<Y
- hosts: all
  gather_facts: false
  become: true
  tasks:
    - name: Close the weak settings
      raw: "umask 077; echo $B | base64 -d > /root/lab-settings.sh; rm -f /var/log/lab-settings.log; setsid nohup bash /root/lab-settings.sh > /var/log/lab-settings.log 2>&1 < /dev/null & sleep 2"
    - name: Wait for the result
      raw: cat /var/log/lab-settings.log
      register: r
      until: "'END ' in r.stdout"
      retries: 90
      delay: 10
    - name: Result
      debug:
        msg: "{{ r.stdout_lines }}"
Y
)

echo "2. Changing settings on $S with Ansible. About 2 minutes."
{ gcloud secrets versions access latest --secret=scansvc --project="$LAB"; echo; printf '%s\n' "$PLAY"; } |
gcloud compute ssh scanner-1 --project="$LAB" --zone=$Z --tunnel-through-iap --quiet --ssh-flag="-o ServerAliveInterval=30" --command='
umask 077; D=$(mktemp -d); trap "rm -rf $D" EXIT
IFS= read -r P; printf "%s\n" "$P" > $D/p; cat > $D/settings.yml
command -v sshpass >/dev/null || sudo apt-get install -y sshpass >/dev/null 2>&1
export LC_ALL=C.UTF-8 ANSIBLE_NOCOLOR=1 ANSIBLE_SSH_ARGS="-o StrictHostKeyChecking=accept-new -o PubkeyAuthentication=no -o ServerAliveInterval=30"
ansible-playbook -i "'$IP'," -u scansvc --connection-password-file $D/p --become-password-file $D/p $D/settings.yml' 2>/dev/null > "$LOG"
echo "3. Result"
if grep -q '"END ' "$LOG"; then grep -oE '"(START|PASS|FAIL|INFO|END)[^"]*"' "$LOG" | tr -d '"'
else echo "Not finished or the connection dropped.  Last lines:"; grep -v "FAILED - RETRYING" "$LOG" | tail -n 8 | cut -c1-300; echo "Run it again. That is safe."; fi
