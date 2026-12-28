#!/usr/bin/env bash
# Installs all Windows updates on payroll with Ansible, run from scanner-1.
# Use: patch-payroll.sh start   then   patch-payroll.sh check
# The patch window must be open. The job runs on scanner-1, so Cloud Shell can close.
set -uo pipefail
. "$HOME/lab.env"; Z=us-central1-a; E=$HOME/evidence/phase-8; mkdir -p "$E"
on_scanner() { gcloud compute ssh scanner-1 --project="$LAB" --zone=$Z --tunnel-through-iap --quiet --command="$1" 2>/dev/null; }

case "${1:-}" in
start)
  echo "1. Snapshot of payroll"
  if ! gcloud compute snapshots describe before-fix-payroll --project="$LAB" >/dev/null 2>&1; then
    gcloud compute snapshots create before-fix-payroll --source-disk=payroll --source-disk-zone=$Z --project="$LAB" --storage-location=us-central1 --quiet >/dev/null 2>&1
  fi
  [ "$(gcloud compute snapshots describe before-fix-payroll --project="$LAB" --format='value(status)' 2>/dev/null)" = READY ] || { echo "STOP. No snapshot, nothing was changed. Run it again."; exit 1; }
  echo "   before-fix-payroll is READY"
  PLAY=$(cat <<'Y'
- hosts: all
  gather_facts: false
  vars:
    ansible_connection: winrm
    ansible_port: 5986
    ansible_user: scansvc
    ansible_password: "{{ lookup('file', playbook_dir + '/p') }}"
    ansible_winrm_transport: ntlm
    ansible_winrm_server_cert_validation: ignore
    ansible_winrm_operation_timeout_sec: 120
    ansible_winrm_read_timeout_sec: 180
  tasks:
    - name: Log in
      ansible.windows.win_ping:
    - name: Build before
      ansible.windows.win_shell: &build |
        $v = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
        "BUILD $($v.CurrentBuildNumber).$($v.UBR)"
      register: before
    - debug: { msg: "PAY before {{ before.stdout | trim }}" }
    - name: Allow Windows Update again
      ansible.windows.win_shell: |
        Set-Service wuauserv -StartupType Manual
        Start-Service wuauserv
        try { $c = New-Object Net.Sockets.TcpClient; $c.Connect('update.microsoft.com', 443); 'NET ok' } catch { throw 'No internet. Is the patch window open?' }
    - debug: { msg: "PAY login and internet work, updates starting" }
    - name: Install every update, restarting as needed
      ansible.windows.win_updates:
        category_names: [SecurityUpdates, CriticalUpdates, UpdateRollups, DefinitionUpdates, Updates]
        reboot: true
        reboot_timeout: 5400
        log_path: C:\ProgramData\lab-updates.log
      register: u
      retries: 3
      delay: 120
      until: u is succeeded
    - debug: { msg: "PAY installed {{ u.installed_update_count }} of {{ u.found_update_count }}, failed {{ u.failed_update_count | default(0) }}" }
    - name: Build after
      ansible.windows.win_shell: *build
      register: after
    - debug: { msg: "PAY after {{ after.stdout | trim }}" }
    - name: Checks
      ansible.windows.win_shell: |
        $r = [int](Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').UBR
        if ($r -ge 973) { 'PASS CVE-2020-0601 fixed' } else { 'FAIL CVE-2020-0601' }
        if ($r -ge 2029) { 'PASS CVE-2021-34527 fixed' } else { 'FAIL CVE-2021-34527' }
        if (Get-SmbShare -Name payroll -ErrorAction SilentlyContinue) { 'PASS payroll share is there' } else { 'FAIL payroll share' }
        if (Test-Path C:\payroll\payroll-fake.csv) { 'PASS payroll file is there' } else { 'FAIL payroll file' }
        try { if ((Invoke-WebRequest http://localhost -UseBasicParsing).StatusCode -eq 200) { 'PASS web page works' } } catch { 'FAIL web page' }
        if (Test-Path C:\Windows\System32\Macromed\Flash\*.ocx) { 'INFO Flash is still there' } else { 'PASS Flash is gone' }
      register: c
    - debug: { msg: "PAY {{ item }}" }
      loop: "{{ c.stdout_lines }}"
Y
)
  echo "2. Starting the update on scanner-1"
  { gcloud secrets versions access latest --secret=scansvc --project="$LAB"; echo; printf '%s\n' "$PLAY"; } | on_scanner '
umask 077; D=/dev/shm/pay-$USER
if [ -f $D/pid ] && kill -0 $(cat $D/pid) 2>/dev/null; then echo "Already running."; exit 0; fi
rm -rf $D; mkdir $D; IFS= read -r P; printf "%s\n" "$P" > $D/p; cat > $D/pay.yml
cat > $D/run.sh <<R
export LC_ALL=C.UTF-8 ANSIBLE_NOCOLOR=1
date; ansible-playbook -i "10.20.2.8," $D/pay.yml; echo "PAY FINISHED code \$? \$(date)"; rm -rf $D
R
setsid nohup bash $D/run.sh > ~/payroll-update.log 2>&1 < /dev/null &
echo $! > $D/pid
for i in $(seq 18); do sleep 5; grep -qE "updates starting|FINISHED" ~/payroll-update.log && break; done
grep -oE "PAY [^\"]*" ~/payroll-update.log; grep -E "fatal:|unreachable" ~/payroll-update.log | cut -c1-400'
  echo "Check it with: patch-payroll.sh check" ;;
check)
  on_scanner 'date; grep -oE "PAY [^\"]*" ~/payroll-update.log; grep -E "fatal:|FAILED" ~/payroll-update.log | tail -2 | cut -c1-400
D=/dev/shm/pay-$USER; if [ -f $D/pid ] && kill -0 $(cat $D/pid) 2>/dev/null; then echo "Still running."; else echo "Not running."; fi' | tee "$E/patch-payroll.txt" ;;
*) echo "Use: patch-payroll.sh start|check" ;;
esac
