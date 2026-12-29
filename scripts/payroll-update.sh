#!/usr/bin/env bash
# Second method for payroll's updates. Windows does the work itself, through a startup task,
# so a dropped connection or a restart cannot stop it. Use: payroll-update.sh start|check
set -uo pipefail
. "$HOME/lab.env"; E=$HOME/evidence/phase-8; mkdir -p "$E"
WU=$(cat <<'W'
$log = 'C:\ProgramData\lab-wu.log'; $done = 'C:\ProgramData\lab-wu.done'; $count = 'C:\ProgramData\lab-wu.round'
function L($t) { "$((Get-Date).ToUniversalTime().ToString('HH:mm')) $t" | Add-Content $log }
if (Test-Path $done) { exit }
$mutex = New-Object Threading.Mutex($false, 'Global\lab-wu'); if (-not $mutex.WaitOne(0)) { exit }
Start-Sleep 45
while ($true) {
  $n = 1; if (Test-Path $count) { $n = [int](Get-Content $count) + 1 }; Set-Content $count $n
  $u = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').UBR
  if ($n -gt 12) { L "STOPPED after 12 rounds, build 17763.$u"; New-Item $done -Force | Out-Null; exit }
  try {
    Set-Service wuauserv -StartupType Manual; Start-Service wuauserv
    if ((New-Object -ComObject Microsoft.Update.SystemInfo).RebootRequired) { L "round $n build 17763.$u, restart was waiting, restarting"; Restart-Computer -Force; exit }
    $s = New-Object -ComObject Microsoft.Update.Session
    $q = $s.CreateUpdateSearcher(); $q.ServerSelection = 2
    $r = $q.Search("IsInstalled=0 and IsHidden=0 and BrowseOnly=0 and Type='Software'")
    L "round $n build 17763.$u, found $($r.Updates.Count)"
    if ($r.Updates.Count -eq 0) { L "DONE build 17763.$u"; New-Item $done -Force | Out-Null; exit }
    $c = New-Object -ComObject Microsoft.Update.UpdateColl
    foreach ($x in $r.Updates) { if (-not $x.EulaAccepted) { $x.AcceptEula() }; $c.Add($x) | Out-Null; L "  $($x.Title)" }
    $d = $s.CreateUpdateDownloader(); $d.Updates = $c; $dr = $d.Download(); L "  downloaded, code $($dr.ResultCode)"
    $i = $s.CreateUpdateInstaller(); $i.Updates = $c; $ir = $i.Install()
    $ok = 0; for ($k = 0; $k -lt $c.Count; $k++) { if ($ir.GetUpdateResult($k).ResultCode -eq 2) { $ok++ } }
    L "  installed $ok of $($c.Count), restart needed: $($ir.RebootRequired)"
    if ($ir.RebootRequired) { Restart-Computer -Force; exit }
  } catch { L "  problem: $($_.Exception.Message)"; Start-Sleep 90 }
}
W
)
VARS=$(cat <<'Y'
- hosts: all
  gather_facts: false
  vars:
    ansible_connection: winrm
    ansible_port: 5986
    ansible_user: scansvc
    ansible_password: "{{ lookup('file', playbook_dir + '/p') }}"
    ansible_winrm_transport: ntlm
    ansible_winrm_server_cert_validation: ignore
    ansible_winrm_operation_timeout_sec: 60
    ansible_winrm_read_timeout_sec: 90
  tasks:
Y
)
START="$VARS
    - ansible.windows.win_shell: |
        \$b = '$(printf '%s' "$WU" | base64 -w0)'
        [IO.File]::WriteAllBytes('C:\\ProgramData\\lab-wu.ps1', [Convert]::FromBase64String(\$b))
        Remove-Item C:\\ProgramData\\lab-wu.done, C:\\ProgramData\\lab-wu.round, C:\\ProgramData\\lab-wu.log -ErrorAction SilentlyContinue
        \$a = New-ScheduledTaskAction -Execute powershell.exe -Argument '-NoProfile -ExecutionPolicy Bypass -File C:\\ProgramData\\lab-wu.ps1'
        \$t = New-ScheduledTaskTrigger -AtStartup
        \$p = New-ScheduledTaskPrincipal -UserId SYSTEM -RunLevel Highest
        \$s = New-ScheduledTaskSettingsSet -ExecutionTimeLimit (New-TimeSpan -Hours 0) -AllowStartIfOnBatteries
        Register-ScheduledTask -TaskName lab-wu -Action \$a -Trigger \$t -Principal \$p -Settings \$s -Force | Out-Null
        Start-ScheduledTask -TaskName lab-wu; Start-Sleep 5
        'PAYLINE task ' + (Get-ScheduledTask lab-wu).State
        'PAYLINE build 17763.' + (Get-ItemProperty 'HKLM:\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion').UBR
        'PAYLINE internet ' + (Test-NetConnection update.microsoft.com -Port 443 -WarningAction SilentlyContinue).TcpTestSucceeded
        'PAYLINE free disk GB ' + [math]::Round((Get-PSDrive C).Free / 1GB)
      register: r
    - debug: { msg: \"{{ r.stdout_lines }}\" }
"
CHECK="$VARS
    - ansible.windows.win_shell: |
        Get-Content C:\\ProgramData\\lab-wu.log -Tail 30 -ErrorAction SilentlyContinue | ForEach-Object { 'PAYLINE ' + (\$_ -replace '[\"\\\\]', '') }
        \$u = (Get-ItemProperty 'HKLM:\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion').UBR
        \"PAYLINE build now 17763.\$u, started \$((Get-CimInstance Win32_OperatingSystem).LastBootUpTime.ToUniversalTime().ToString('HH:mm')) UTC\"
        if (Test-Path C:\\ProgramData\\lab-wu.done) {
          function T(\$n, \$ok) { if (\$ok) { \"PAYLINE PASS \$n\" } else { \"PAYLINE FAIL \$n\" } }
          T 'CVE-2020-0601 fixed' (\$u -ge 973)
          T 'CVE-2021-34527 fixed' (\$u -ge 2029)
          T 'payroll share and file are there' ((Get-SmbShare payroll -ErrorAction SilentlyContinue) -and (Test-Path C:\\payroll\\payroll-fake.csv))
          \$w = \$false; try { \$w = (Invoke-WebRequest http://localhost -UseBasicParsing).StatusCode -eq 200 } catch { }
          T 'web page works' \$w
          T 'Flash is gone' (-not (Test-Path C:\\Windows\\System32\\Macromed\\Flash\\*.ocx))
        }
      register: r
    - debug: { msg: \"{{ r.stdout_lines }}\" }
"
run() {
  { gcloud secrets versions access latest --secret=scansvc --project="$LAB"; echo; printf '%s\n' "$1"; } |
  gcloud compute ssh scanner-1 --project="$LAB" --zone=us-central1-a --tunnel-through-iap --quiet --command='
umask 077; D=$(mktemp -d); trap "rm -rf $D" EXIT; IFS= read -r P; printf "%s\n" "$P" > $D/p; cat > $D/x.yml
export LC_ALL=C.UTF-8 ANSIBLE_NOCOLOR=1; date -u +"now %H:%M UTC"
ansible-playbook -i "10.20.2.8," $D/x.yml > $D/o 2>&1 < /dev/null
if grep -q PAYLINE $D/o; then grep -oE "\"PAYLINE [^\"]*\"" $D/o | tr -d "\"" | sed "s/PAYLINE //"
elif grep -qiE "unreachable\": true|timed out|refused" $D/o; then echo "Windows is not answering. It is probably restarting. Try again in 10 minutes."
else echo "--- raw result"; tail -20 $D/o | cut -c1-600; echo "--- scanner"; df -h / | tail -1; free -m | sed -n 2p; fi' 2>/dev/null
}
case "${1:-}" in
  start) gcloud compute snapshots describe before-fix-payroll --project="$LAB" --format='value(status)' 2>/dev/null | grep -q READY || { echo "STOP. No snapshot."; exit 1; }
         run "$START" | tee "$E/payroll-update-start.txt" ;;
  check) run "$CHECK" | tee "$E/payroll-update-check.txt" ;;
  *) echo "Use: payroll-update.sh start|check" ;;
esac
