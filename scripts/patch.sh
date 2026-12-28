#!/usr/bin/env bash
# Patches one Linux target with Ansible, run from scanner-1. Use: patch.sh mail|file|database|web
# Takes a snapshot first. The patch window must be open (scripts/window.sh open).
set -uo pipefail
. "$HOME/lab.env"; Z=us-central1-a; S="${1:-}"
case "$S" in
  file)     IP=10.20.2.4 ;;
  database) IP=10.20.2.5 ;;
  mail)     IP=10.20.2.6 ;;
  web)      IP=10.20.2.7 ;;
  *) echo "Use: patch.sh mail|file|database|web"; exit 1 ;;
esac
E=$HOME/evidence/phase-8; mkdir -p "$E"; LOG=$E/patch-$S.txt

echo "1. Snapshot of $S"
if ! gcloud compute snapshots describe "before-fix-$S" --project="$LAB" >/dev/null 2>&1; then
  gcloud compute snapshots create "before-fix-$S" --source-disk="$S" --source-disk-zone=$Z --project="$LAB" --storage-location=us-central1 --quiet >/dev/null 2>&1
fi
[ "$(gcloud compute snapshots describe "before-fix-$S" --project="$LAB" --format='value(status)' 2>/dev/null)" = READY ] || { echo "STOP. No snapshot, nothing was patched. Run it again."; exit 1; }
echo "   before-fix-$S is READY"

# Runs on the target. Kept separate from the login, so a dropped connection cannot stop it halfway.
TARGET=$(cat <<'T'
#!/bin/bash
export DEBIAN_FRONTEND=noninteractive LC_ALL=C PATH=/usr/sbin:/usr/bin:/sbin:/bin
v() { dpkg-query -W -f='${Version}' "$1" 2>/dev/null; }
need() { # package, first fixed version, name
  if dpkg --compare-versions "$(v "$1")" ge "$2"; then echo "PASS $3: $1 $(v "$1")"; else echo "FAIL $3: $1 $(v "$1"), needs $2"; fi; }
up() { if eval "$2" >/dev/null 2>&1; then echo "PASS $1 works"; else echo "FAIL $1 does not work"; fi; }
H=$(hostname -s); echo "START $H $(date -u)"
rm -f /etc/apt/preferences.d/lab
if curl -s -m 20 -o /dev/null http://archive.debian.org/; then
  apt-get update >/var/log/lab-patch-apt.log 2>&1
  apt-get -y -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold dist-upgrade >>/var/log/lab-patch-apt.log 2>&1 && echo "PASS updates installed" || { echo "FAIL updates"; tail -n 5 /var/log/lab-patch-apt.log; }
else echo "FAIL no internet. Is the patch window open?"; fi
sleep 5
[ "$H" = database ] || need sudo 1.8.19p1-2.1+deb9u3 CVE-2021-3156
case "$H" in
  mail) need exim4-daemon-light 4.89-2+deb9u4 CVE-2019-10149
        up "mail (port 25)" "ss -ltn | grep -q ':25 '"; up "mailbox login (port 143)" "ss -ltn | grep -q ':143 '" ;;
  file) need samba 2:4.5.8+dfsg-2 CVE-2017-7494
        up "file share" "smbclient -N //localhost/public -c ls" ;;
  database) need redis-server 5:6.0.16-1+deb11u2 CVE-2022-0543; need policykit-1 0.105-31+deb11u1 CVE-2021-4034
        up Redis "redis-cli ping | grep -q PONG"; up "MariaDB data" "mysql -N -e 'SELECT COUNT(*) FROM labshop.customers' | grep -qx 2" ;;
  web)  need drupal7 7.52-2+deb9u3 CVE-2018-7600
        up "Drupal site" "curl -sf -m 20 'http://localhost/?q=user/register' | grep -q user-register-form" ;;
esac
echo "INFO updates still waiting: $(apt-get -s dist-upgrade 2>/dev/null | grep -c '^Inst')"
K=$(ls -1v /boot/vmlinuz-* 2>/dev/null | tail -n 1 | sed 's|.*/vmlinuz-||')
[ "$K" = "$(uname -r)" ] || echo "INFO restart needed: running $(uname -r), installed $K"
echo "END $H $(date -u)"
T
)
B=$(printf '%s\n' "$TARGET" | base64 -w0)

PLAY=$(cat <<Y
- hosts: all
  gather_facts: false
  become: true
  tasks:
    - name: Start the updates
      raw: "echo $B | base64 -d > /root/lab-patch.sh; rm -f /var/log/lab-patch.log; setsid nohup bash /root/lab-patch.sh > /var/log/lab-patch.log 2>&1 < /dev/null & sleep 2"
    - name: Wait for the updates to finish
      raw: cat /var/log/lab-patch.log
      register: r
      until: "'END ' in r.stdout"
      retries: 90
      delay: 10
    - name: Result
      debug:
        msg: "{{ r.stdout_lines }}"
Y
)

echo "2. Patching $S with Ansible. This can take 5 to 15 minutes."
{ gcloud secrets versions access latest --secret=scansvc --project="$LAB"; echo; printf '%s\n' "$PLAY"; } |
gcloud compute ssh scanner-1 --project="$LAB" --zone=$Z --tunnel-through-iap --quiet --ssh-flag="-o ServerAliveInterval=30" --command='
umask 077; D=$(mktemp -d); trap "rm -rf $D" EXIT
IFS= read -r P; printf "%s\n" "$P" > $D/p; cat > $D/patch.yml
command -v sshpass >/dev/null || sudo apt-get install -y sshpass >/dev/null 2>&1
export LC_ALL=C.UTF-8 ANSIBLE_NOCOLOR=1 ANSIBLE_SSH_ARGS="-o StrictHostKeyChecking=accept-new -o PubkeyAuthentication=no -o ServerAliveInterval=30"
ansible-playbook -i "'$IP'," -u scansvc --connection-password-file $D/p --become-password-file $D/p $D/patch.yml' 2>/dev/null > "$LOG"
echo "3. Result"
if grep -q '"END ' "$LOG"; then grep -oE '"(START|PASS|FAIL|INFO|END)[^"]*"' "$LOG" | tr -d '"'
else echo "Not finished or the connection dropped. The server may still be patching. Last lines:"; grep -v "FAILED - RETRYING" "$LOG" | tail -n 8 | cut -c1-300; echo "Wait 5 minutes, then run it again. That is safe."; fi
