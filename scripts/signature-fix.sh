#!/usr/bin/env bash
# Turns on strict signature checking on payroll (CVE-2013-3900), restarts it once, and checks the result.
# Undo: delete the EnableCertPaddingCheck values. Use: signature-fix.sh
set -uo pipefail
. "$HOME/lab.env"; E=$HOME/evidence/phase-9; mkdir -p "$E"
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
    - ansible.windows.win_shell: |
        $ErrorActionPreference = 'Stop'
        foreach ($k in 'HKLM:\SOFTWARE\Microsoft\Cryptography\Wintrust\Config', 'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Cryptography\Wintrust\Config') {
          if (-not (Test-Path $k)) { New-Item $k -Force | Out-Null }
          Set-ItemProperty $k EnableCertPaddingCheck 1 -Type DWord
        }
    - debug: { msg: "PAY setting changed, restarting" }
    - ansible.windows.win_reboot:
        reboot_timeout: 1200
    - ansible.windows.win_shell: |
        function T($t, $ok) { if ($ok) { "PASS $t" } else { "FAIL $t" } }
        T 'strict signature check is on, 64-bit' ((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Cryptography\Wintrust\Config' -ErrorAction SilentlyContinue).EnableCertPaddingCheck -eq 1)
        T 'strict signature check is on, 32-bit' ((Get-ItemProperty 'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Cryptography\Wintrust\Config' -ErrorAction SilentlyContinue).EnableCertPaddingCheck -eq 1)
        T 'payroll share and file are there' ((Get-SmbShare -Name payroll -ErrorAction SilentlyContinue) -and (Test-Path C:\payroll\payroll-fake.csv))
        $w = $false; try { $w = (Invoke-WebRequest http://localhost -UseBasicParsing).StatusCode -eq 200 } catch { }
        T 'web page works' $w
      register: c
    - debug: { msg: "PAY {{ item }}" }
      loop: "{{ c.stdout_lines }}"
Y
)
date -u | tee "$E/signature-fix.txt"
{ gcloud secrets versions access latest --secret=scansvc --project="$LAB"; echo; printf '%s\n' "$PLAY"; } |
gcloud compute ssh scanner-1 --project="$LAB" --zone=us-central1-a --tunnel-through-iap --quiet --command='
umask 077; D=$(mktemp -d); trap "rm -rf $D" EXIT; IFS= read -r P; printf "%s\n" "$P" > $D/p; cat > $D/x.yml
export LC_ALL=C.UTF-8 ANSIBLE_NOCOLOR=1
ansible-playbook -i "10.20.2.8," $D/x.yml > $D/o 2>&1 < /dev/null; R=$?
grep -oE "PAY [^\"]*" $D/o | sed "s/^PAY //"; echo "FINISHED code $R"
[ $R = 0 ] || tail -15 $D/o | cut -c1-500' 2>/dev/null | tee -a "$E/signature-fix.txt"
