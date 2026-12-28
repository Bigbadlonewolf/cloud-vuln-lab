# LAB SIMULATION. Weak settings on purpose. Never use on a real network.
$ErrorActionPreference = 'Stop'
$labDone = 'C:\ProgramData\lab-setup.done'
$labStage = 'C:\ProgramData\lab-setup.stage1'
function Say($t) { Write-Output "LAB: $t" }

if (-not (Test-Path $labDone)) {
  # First: stop automatic updates, or Windows would patch itself during the build.
  $au = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'
  New-Item -Path $au -Force | Out-Null
  Set-ItemProperty -Path $au -Name NoAutoUpdate -Value 1 -Type DWord
  Set-Service wuauserv -StartupType Disabled
  Stop-Service wuauserv -Force -ErrorAction SilentlyContinue

  if (-not (Test-Path $labStage)) {
    Say 'START payroll'
    Install-WindowsFeature Web-Server | Out-Null
    Install-WindowsFeature FS-SMB1 | Out-Null # P3

    New-Item -ItemType Directory -Path C:\payroll -Force | Out-Null
    Set-Content C:\payroll\payroll-fake.csv "name,employee_id,salary`r`nTest Person One,FAKE-001,1`r`nTest Person Two,FAKE-002,2"
    Set-Content C:\inetpub\wwwroot\index.html '<h1>Payroll. Lab simulation, fake data only.</h1>'

    # P5: Remote Desktop without Network Level Authentication.
    Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name UserAuthentication -Value 0
    New-Item -ItemType File -Path $labStage -Force | Out-Null
    Say 'restarting once to finish SMBv1'
    Restart-Computer -Force
    Start-Sleep 300
  }

  # P3 and P4, after the restart.
  Set-SmbServerConfiguration -EnableSMB1Protocol $true -Force
  $everyone = (New-Object Security.Principal.SecurityIdentifier 'S-1-1-0').Translate([Security.Principal.NTAccount]).Value
  if (-not (Get-SmbShare -Name payroll -ErrorAction SilentlyContinue)) {
    New-SmbShare -Name payroll -Path C:\payroll -ReadAccess $everyone | Out-Null
  }

  $script:fails = 0
  function Result($id, $text, $ok) { if ($ok) { Say "PASS $id $text" } else { Say "FAIL $id $text"; $script:fails++ } }
  $v = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
  $build = [int]$v.CurrentBuildNumber; $ubr = [int]$v.UBR
  Say "INFO Windows build $build.$ubr"
  Result 'P1' 'missing July 2021 update (17763.2029), CVE-2021-34527' ($build -eq 17763 -and $ubr -lt 2029)
  Result 'P1b' 'Print Spooler running' ((Get-Service Spooler).Status -eq 'Running')
  Result 'P2' 'missing January 2020 update (17763.973), CVE-2020-0601' ($build -eq 17763 -and $ubr -lt 973)
  Result 'P3' 'SMBv1 on' ((Get-SmbServerConfiguration).EnableSMB1Protocol)
  Result 'P4' 'payroll share readable by everyone' ([bool](Get-SmbShareAccess -Name payroll | Where-Object AccountName -eq $everyone))
  Result 'P5' 'Remote Desktop without NLA' ((Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp').UserAuthentication -eq 0)
  if ($script:fails -eq 0) { New-Item -ItemType File -Path $labDone -Force | Out-Null; Say 'RESULT payroll planted, all checks passed' }
  else { Say "RESULT payroll $($script:fails) checks failed" }
} else { Say 'RESULT payroll was planted earlier' }
