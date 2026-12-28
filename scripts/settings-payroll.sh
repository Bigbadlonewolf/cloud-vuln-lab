#!/usr/bin/env bash
# Closes the approved weak settings on payroll with Ansible, run from scanner-1. Run after the updates finish.
# Use: settings-payroll.sh start   then   settings-payroll.sh check
# It restarts payroll once. The job runs on scanner-1, so Cloud Shell can close.
set -uo pipefail
. "$HOME/lab.env"; Z=us-central1-a; E=$HOME/evidence/phase-8; mkdir -p "$E"
on_scanner() { gcloud compute ssh scanner-1 --project="$LAB" --zone=$Z --tunnel-through-iap --quiet --command="$1" 2>/dev/null; }

case "${1:-}" in
start)
  echo "1. Snapshot of payroll"
  if ! gcloud compute snapshots describe before-settings-payroll --project="$LAB" >/dev/null 2>&1; then
    gcloud compute snapshots create before-settings-payroll --source-disk=payroll --source-disk-zone=$Z --project="$LAB" --storage-location=us-central1 --quiet >/dev/null 2>&1
  fi
  [ "$(gcloud compute snapshots describe before-settings-payroll --project="$LAB" --format='value(status)' 2>/dev/null)" = READY ] || { echo "STOP. No snapshot, nothing was changed. Run it again."; exit 1; }
  echo "   before-settings-payroll is READY"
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
    - name: Close the approved weak settings
      ansible.windows.win_shell: |
        $ErrorActionPreference = 'Stop'
        $p = 'HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL'
        foreach ($v in 'TLS 1.0', 'TLS 1.1') { foreach ($side in 'Server', 'Client') {
          $k = "$p\Protocols\$v\$side"; New-Item $k -Force | Out-Null
          Set-ItemProperty $k Enabled 0 -Type DWord; Set-ItemProperty $k DisabledByDefault 1 -Type DWord } }
        $c = [Microsoft.Win32.Registry]::LocalMachine.CreateSubKey('SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Ciphers\Triple DES 168')
        $c.SetValue('Enabled', 0, 'DWord')
        Get-TlsCipherSuite | Where-Object Name -like '*3DES*' | ForEach-Object { Disable-TlsCipherSuite -Name $_.Name }
        foreach ($n in 'HKLM:\SOFTWARE\Microsoft\.NETFramework\v4.0.30319', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\.NETFramework\v4.0.30319') { Set-ItemProperty $n SchUseStrongCrypto 1 -Type DWord }
        Set-SmbServerConfiguration -EnableSMB1Protocol $false -EnableSecuritySignature $true -RequireSecuritySignature $true -Force
        Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol -NoRestart -WarningAction SilentlyContinue | Out-Null
        Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' UserAuthentication 1
        $all = (New-Object Security.Principal.SecurityIdentifier 'S-1-1-0').Translate([Security.Principal.NTAccount]).Value
        $adm = (New-Object Security.Principal.SecurityIdentifier 'S-1-5-32-544').Translate([Security.Principal.NTAccount]).Value
        Grant-SmbShareAccess -Name payroll -AccountName $adm -AccessRight Read -Force | Out-Null
        Revoke-SmbShareAccess -Name payroll -AccountName $all -Force | Out-Null
    - debug: { msg: "PAY settings changed, restarting" }
    - ansible.windows.win_reboot:
        reboot_timeout: 1800
    - name: Checks
      ansible.windows.win_shell: |
        function T($t, $ok) { if ($ok) { "PASS $t" } else { "FAIL $t" } }
        $p = 'HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL'
        T 'TLS 1.0 is off' ((Get-ItemProperty "$p\Protocols\TLS 1.0\Server").Enabled -eq 0)
        T 'TLS 1.1 is off' ((Get-ItemProperty "$p\Protocols\TLS 1.1\Server").Enabled -eq 0)
        T '3DES is off' (-not (Get-TlsCipherSuite | Where-Object Name -like '*3DES*'))
        $s = Get-SmbServerConfiguration
        T 'SMBv1 is off' (-not $s.EnableSMB1Protocol)
        T 'SMB signing is required' $s.RequireSecuritySignature
        T 'Remote Desktop needs NLA' ((Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp').UserAuthentication -eq 1)
        $all = (New-Object Security.Principal.SecurityIdentifier 'S-1-1-0').Translate([Security.Principal.NTAccount]).Value
        T 'payroll share is closed to everyone' (-not (Get-SmbShareAccess -Name payroll | Where-Object AccountName -eq $all))
        T 'payroll share and file are there' ((Get-SmbShare -Name payroll -ErrorAction SilentlyContinue) -and (Test-Path C:\payroll\payroll-fake.csv))
        $w = $false; try { $w = (Invoke-WebRequest http://localhost -UseBasicParsing).StatusCode -eq 200 } catch { }
        T 'web page works' $w
      register: c
    - debug: { msg: "PAY {{ item }}" }
      loop: "{{ c.stdout_lines }}"
Y
)
  echo "2. Changing settings, with one restart"
  { gcloud secrets versions access latest --secret=scansvc --project="$LAB"; echo; printf '%s\n' "$PLAY"; } | on_scanner '
umask 077; D=/dev/shm/pay-$USER
if [ -f $D/pid ] && kill -0 $(cat $D/pid) 2>/dev/null; then echo "Already running."; exit 0; fi
rm -rf $D; mkdir $D; IFS= read -r P; printf "%s\n" "$P" > $D/p; cat > $D/pay.yml
cat > $D/run.sh <<R
export LC_ALL=C.UTF-8 ANSIBLE_NOCOLOR=1
date; ansible-playbook -i "10.20.2.8," $D/pay.yml; echo "PAY FINISHED code \$? \$(date)"; rm -rf $D
R
setsid nohup bash $D/run.sh > ~/payroll-settings.log 2>&1 < /dev/null &
echo $! > $D/pid
for i in $(seq 100); do sleep 5; grep -qE "FINISHED" ~/payroll-settings.log && break; done
grep -oE "PAY [^\"]*" ~/payroll-settings.log; grep -E "fatal:|unreachable" ~/payroll-settings.log | cut -c1-400'
  echo "Check it with: settings-payroll.sh check" ;;
check)
  on_scanner 'date; grep -oE "PAY [^\"]*" ~/payroll-settings.log; grep -E "fatal:|FAILED" ~/payroll-settings.log | tail -2 | cut -c1-400
D=/dev/shm/pay-$USER; if [ -f $D/pid ] && kill -0 $(cat $D/pid) 2>/dev/null; then echo "Still running."; else echo "Not running."; fi' | tee "$E/settings-payroll.txt" ;;
*) echo "Use: settings-payroll.sh start|check" ;;
esac
