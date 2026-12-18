<#
=============================================================================
 setup_robotics_stack.ps1  (version 2.0)
 OneModel Robotics AI Simulation project - software setup for Windows 10/11

 What it does:
   - Checks each item. Installs it if it is missing.
   - Updates it to a suitable version if it is installed (or too old).
   - Tries each install or update up to 3 times. If all tries fail, it
     skips the item and continues.
   - Writes a report (setup_report_*.txt) and a full log (setup_log_*.log).
   - Items run in sequence from the smallest and quickest to the largest
     and slowest.

 Easiest start: double-click run_windows_setup.bat

 Manual start (PowerShell):
   powershell -ExecutionPolicy Bypass -File .\setup_robotics_stack.ps1
 Options:
   -CheckOnly      check only, change nothing
   -NoUpdate       install missing items only, do not update
   -SkipTerraform  do not install Terraform
   -SkipVSCode     do not install VS Code
   -SkipImage      do not download the ROS 2 image
   -Retries 2      number of tries (1-5, default 3)
   -NoPause        do not wait for Enter at the end
=============================================================================
#>
[CmdletBinding()]
param(
    [switch]$CheckOnly,
    [switch]$NoUpdate,
    [switch]$SkipTerraform,
    [switch]$SkipVSCode,
    [switch]$SkipImage,
    [ValidateRange(1, 5)][int]$Retries = 3,
    [switch]$NoPause
)

$ScriptVersion = '2.0'

# ---- Run as administrator (start again with elevation if needed) -----------
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'Administrator rights are necessary. Windows will ask for permission.' -ForegroundColor Yellow
    $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"")
    foreach ($k in $PSBoundParameters.Keys) {
        $v = $PSBoundParameters[$k]
        if ($v -is [System.Management.Automation.SwitchParameter]) { if ($v.IsPresent) { $argList += "-$k" } }
        else { $argList += "-$k"; $argList += "$v" }
    }
    try { Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList $argList } catch {
        Write-Host 'Permission was not given. The script stops.' -ForegroundColor Red
    }
    exit
}

# ---- Suitable versions ------------------------------------------------------
$RosImage  = 'osrf/ros:jazzy-desktop-full'
$WslDistro = 'Ubuntu-24.04'
$Min = @{ Git = '2.34'; Python = '3.10'; Terraform = '1.5.0'; Docker = '24.0' }
$MinDiskGB = 30; $MinImageDiskGB = 12; $MinRamGB = 8
$DockerExe = Join-Path $env:ProgramFiles 'Docker\Docker\Docker Desktop.exe'

# winget exit codes (decimal form of the 0x8A15.... codes)
$WG_NO_UPDATE      = -1978335189   # 0x8A15002B  no newer version
$WG_ALREADY        = -1978335135   # 0x8A150061  already installed
$WG_NOT_FOUND      = -1978335212   # 0x8A150014  not installed by a known source
$MSI_REBOOT        = 3010

# ---- Report and log files ---------------------------------------------------
$OutDir = $PSScriptRoot
try { [IO.File]::WriteAllText((Join-Path $OutDir '.write_test'), 'x'); Remove-Item (Join-Path $OutDir '.write_test') -Force }
catch { $OutDir = [Environment]::GetFolderPath('Desktop') }
$Stamp      = Get-Date -Format 'yyyyMMdd_HHmmss'
$ReportFile = Join-Path $OutDir "setup_report_$($env:COMPUTERNAME)_$Stamp.txt"
$LogFile    = Join-Path $OutDir "setup_log_$($env:COMPUTERNAME)_$Stamp.log"
$StartTime  = Get-Date
try { Start-Transcript -Path $LogFile -Force | Out-Null } catch { }

# ---- Only one copy at a time ------------------------------------------------
$mutex = New-Object System.Threading.Mutex($false, 'Global\RoboticsSetupKit')
if (-not $mutex.WaitOne(0)) {
    Write-Host 'Another copy of this script runs now. Wait for it to finish.' -ForegroundColor Red
    exit 1
}

# ---- Output and report helpers ----------------------------------------------
function Write-Ok($m)   { Write-Host "  OK    $m" -ForegroundColor Green }
function Write-Warn($m) { Write-Host "  WARN  $m" -ForegroundColor Yellow }
function Write-Bad($m)  { Write-Host "  FAIL  $m" -ForegroundColor Red }

$script:Preflight = New-Object System.Collections.Generic.List[string]
$script:Rows      = New-Object System.Collections.Generic.List[object]
$script:Smoke     = New-Object System.Collections.Generic.List[string]
$script:NFailed = 0; $script:NAction = 0; $script:NSkip = 0; $script:NMissing = 0; $script:NWarn = 0
$script:Step = 0; $script:Total = 0; $script:LastTries = 0; $script:Note = ''; $script:CheckState = 'OK'
$script:Interrupted = $true    # set to $false at the normal end
$script:RebootNeeded = $false
$script:PreflightFailed = $false

function Add-Preflight([string]$Level, [string]$Msg) {
    $script:Preflight.Add(('{0,-6} {1}' -f $Level, $Msg))
    switch ($Level) { 'PASS' { Write-Ok $Msg } 'WARN' { Write-Warn $Msg; $script:NWarn++ } 'FAIL' { Write-Bad $Msg } }
}

function Update-SessionPath {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
                [Environment]::GetEnvironmentVariable('Path', 'User')
}

# Run a command, return the first version number in its output, or $null.
function Get-CmdVersion([string]$Cmd, [string[]]$CmdArgs) {
    if (-not (Get-Command $Cmd -ErrorAction SilentlyContinue)) { return $null }
    try { $out = & $Cmd @CmdArgs 2>&1 | Out-String } catch { return $null }
    if ($out -match '(\d+\.\d+(\.\d+)?)') { return $Matches[1] }
    return $null
}
function Test-MinVersion([string]$Have, [string]$Need) {
    try { return ([version]$Have -ge [version]$Need) } catch { return $false }
}
function New-Check([string]$State, [string]$Detail) { return [pscustomobject]@{ State = $State; Detail = $Detail } }

# Run winget, show the last lines, return the exit code.
$script:WingetFlags = @('--accept-source-agreements')   # '--disable-interactivity' is added for winget 1.4 or newer
function Invoke-Winget([string[]]$WArgs) {
    $all = $WArgs + $script:WingetFlags
    $out = & winget @all 2>&1 | Out-String
    $code = $LASTEXITCODE
    $lines = ($out -split "`r?`n") | Where-Object { $_ -match '\w' -and $_ -notmatch '^\s*[-\\|/]\s*$' -and $_ -notmatch '[\u2588\u2592]' }
    $lines | Select-Object -Last 4 | ForEach-Object { Write-Host "        $_" }
    Update-SessionPath
    return $code
}
# Results: 'ok', 'uptodate', 'notwinget', 'fail'
function Install-WingetPackage([string]$Id) {
    $c = Invoke-Winget @('install', '--id', $Id, '-e', '--silent', '--accept-package-agreements')
    if ($c -eq 0 -or $c -eq $WG_ALREADY) { return 'ok' }
    if ($c -eq $MSI_REBOOT) { $script:RebootNeeded = $true; return 'ok' }
    return 'fail'
}
function Update-WingetPackage([string]$Id) {
    $c = Invoke-Winget @('upgrade', '--id', $Id, '-e', '--silent', '--accept-package-agreements')
    if ($c -eq 0) { return 'ok' }
    if ($c -eq $MSI_REBOOT) { $script:RebootNeeded = $true; return 'ok' }
    if ($c -eq $WG_NO_UPDATE) { return 'uptodate' }
    if ($c -eq $WG_NOT_FOUND) { return 'notwinget' }
    return 'fail'
}

# Results that stop the retries: ok, uptodate, notwinget, action, skip, na
function Invoke-WithRetry([string]$Label, [scriptblock]$Action) {
    for ($i = 1; $i -le $Retries; $i++) {
        $script:LastTries = $i
        if ($i -gt 1) {
            $d = 15 * ($i - 1)
            Write-Warn "Try $i of $Retries for $Label in $d s ..."
            Start-Sleep -Seconds $d
            & winget source update *> $null
        }
        $res = & $Action
        if ($res -is [array]) { $res = $res[-1] }
        if ($res -in @('ok', 'uptodate', 'notwinget', 'action', 'skip', 'na')) { return $res }
        Write-Warn "Try $i of $Retries failed."
    }
    return 'fail'
}

function Add-Row($Name, $Before, $After, $Action, $Status, $Secs) {
    $script:Rows.Add([pscustomobject]@{ Step = $script:Step; Item = $Name; Status = $Status; Before = $Before; After = $After; Action = $Action; Time = "$([int]$Secs)s" })
}

# ---- One item ---------------------------------------------------------------
function Invoke-Item([string]$Name, [string]$Size, [string]$Time, [scriptblock]$Check, [scriptblock]$Install, [scriptblock]$Update) {
    $script:Step++; $script:LastTries = 0; $script:Note = ''
    $t0 = Get-Date
    Write-Host ''
    Write-Host "[$($script:Step)/$($script:Total)] $Name   (download about $Size, about $Time)" -ForegroundColor Cyan
    $b = & $Check; $script:CheckState = $b.State
    switch ($b.State) {
        'OK'      { Write-Ok   "Found: $($b.Detail)" }
        'MISSING' { Write-Warn "Missing: $($b.Detail)" }
        'OLD'     { Write-Warn "Too old: $($b.Detail)" }
        default   { Write-Warn "Not working: $($b.Detail)" }
    }
    $secs = { ((Get-Date) - $t0).TotalSeconds }

    if ($CheckOnly) {
        if ($b.State -eq 'OK') { $st = 'OK' } else { $st = "$($b.State)"; $script:NMissing++ }
        Add-Row $Name $b.Detail '-' 'check only' $st (& $secs); return
    }

    if ($b.State -eq 'OK') {
        if ($NoUpdate -or -not $Update) { Add-Row $Name $b.Detail $b.Detail 'none' 'OK' (& $secs); return }
        Write-Host '  Looking for a newer suitable version ...'
        $res = Invoke-WithRetry "$Name update" $Update
        $a = & $Check
        if ($a.State -eq 'OK') {
            switch ($res) {
                'ok'        { if ($a.Detail -ne $b.Detail) { Write-Ok "Updated: $($a.Detail)"; $st = 'UPDATED' } else { Write-Ok 'Already the newest suitable version.'; $st = 'UP TO DATE' } }
                'uptodate'  { Write-Ok 'Already the newest suitable version.'; $st = 'UP TO DATE' }
                'notwinget' { Write-Warn 'Installed without winget. The script cannot update it. It stays as it is.'; $st = 'OK (not updated: installed without winget)'; $script:NWarn++ }
                'na'        { Write-Ok $script:Note; $st = 'OK' }
                default     { Write-Warn "Update failed after $($script:LastTries) tries. The installed version stays."; $st = 'OK (update failed, skipped)'; $script:NWarn++ }
            }
        } elseif ($res -eq 'action') { $st = 'ACTION NEEDED'; $script:NAction++ }
        else { Write-Bad "The item does not work after the update: $($a.Detail)"; $st = 'FAILED'; $script:NFailed++ }
        Add-Row $Name $b.Detail $a.Detail "update (tries: $($script:LastTries))" $st (& $secs); return
    }

    if ($b.State -eq 'OLD' -and $Update) { $fn = $Update; $act = 'update' } else { $fn = $Install; $act = 'install' }
    Write-Host "  Starting $act ..."
    $res = Invoke-WithRetry "$Name $act" $fn
    $a = & $Check
    if ($a.State -eq 'OK') { Write-Ok "Ready: $($a.Detail)"; if ($act -eq 'update') { $st = 'UPDATED' } else { $st = 'INSTALLED' } }
    elseif ($res -eq 'action') { $st = 'ACTION NEEDED'; $script:NAction++ }
    elseif ($res -eq 'skip') { Write-Warn "Skipped: $($script:Note)"; $st = "SKIPPED ($($script:Note))"; $script:NSkip++ }
    elseif ($res -eq 'notwinget' -or $res -eq 'uptodate') { Write-Bad "winget cannot update this copy. Remove it, then run the script again. Detail: $($a.Detail)"; $st = 'FAILED (update by hand)'; $script:NFailed++ }
    else { Write-Bad "Failed after $($script:LastTries) tries. Skipped. Detail: $($a.Detail)"; $st = 'FAILED (skipped)'; $script:NFailed++ }
    Add-Row $Name $b.Detail $a.Detail "$act (tries: $($script:LastTries))" $st (& $secs)
}

# =============================================================================
# Checks, installs and updates
# =============================================================================
function Test-DockerReady {
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { return $false }
    $job = Start-Job { docker info *> $null; $LASTEXITCODE }
    if (Wait-Job $job -Timeout 30) { $r = Receive-Job $job } else { $r = 1; Stop-Job $job }
    Remove-Job $job -Force
    return ($r -eq 0)
}
function Start-DockerDesktop {
    if (-not (Test-Path $DockerExe)) { return $false }
    if (-not (Get-Process 'Docker Desktop' -ErrorAction SilentlyContinue)) {
        Write-Host '  Starting Docker Desktop (this can take 1-3 minutes) ...'
        Start-Process -FilePath $DockerExe | Out-Null
    }
    for ($i = 0; $i -lt 36; $i++) { Update-SessionPath; if (Test-DockerReady) { return $true }; Start-Sleep -Seconds 5 }
    return $false
}

# 1. Python 3.12 --------------------------------------------------------------
$CheckPython = {
    $v = Get-CmdVersion 'py' @('-3', '--version')
    if (-not $v) { $v = Get-CmdVersion 'python' @('--version') }   # the Microsoft Store alias gives no version
    if (-not $v) { return New-Check 'MISSING' 'Python not installed' }
    if (-not (Test-MinVersion $v $Min.Python)) { return New-Check 'OLD' "Python $v (minimum $($Min.Python))" }
    return New-Check 'OK' "Python $v"
}
$InstallPython = { Install-WingetPackage 'Python.Python.3.12' }
$UpdatePython  = {
    if ($script:CheckState -eq 'OLD') { return (Install-WingetPackage 'Python.Python.3.12') }   # add 3.12 beside the old one
    Update-WingetPackage 'Python.Python.3.12'                                                  # stays on 3.12.x
}

# 2. Terraform ---------------------------------------------------------------
$CheckTerraform = {
    $v = Get-CmdVersion 'terraform' @('version')
    if (-not $v) { return New-Check 'MISSING' 'Terraform not installed' }
    if (-not (Test-MinVersion $v $Min.Terraform)) { return New-Check 'OLD' "Terraform $v (minimum $($Min.Terraform))" }
    return New-Check 'OK' "Terraform $v"
}
$InstallTerraform = { Install-WingetPackage 'Hashicorp.Terraform' }
$UpdateTerraform  = { Update-WingetPackage 'Hashicorp.Terraform' }

# 3. Git ---------------------------------------------------------------------
$CheckGit = {
    $v = Get-CmdVersion 'git' @('--version')
    if (-not $v) { return New-Check 'MISSING' 'Git not installed' }
    if (-not (Test-MinVersion $v $Min.Git)) { return New-Check 'OLD' "Git $v (minimum $($Min.Git))" }
    return New-Check 'OK' "Git $v"
}
$InstallGit = { Install-WingetPackage 'Git.Git' }
$UpdateGit  = { Update-WingetPackage 'Git.Git' }

# 4. VS Code -----------------------------------------------------------------
$CheckVSCode = {
    $v = Get-CmdVersion 'code' @('--version')
    if (-not $v) { return New-Check 'MISSING' 'VS Code not installed' }
    return New-Check 'OK' "VS Code $v"
}
$InstallVSCode = { Install-WingetPackage 'Microsoft.VisualStudioCode' }
$UpdateVSCode  = { Update-WingetPackage 'Microsoft.VisualStudioCode' }

# 5. WSL2 + Ubuntu 24.04 -----------------------------------------------------
function Get-WslText([string[]]$WArgs) { ((& wsl.exe @WArgs 2>&1 | Out-String) -replace "`0", '') }
$CheckWsl = {
    if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) { return New-Check 'MISSING' 'WSL not available' }
    & wsl.exe --status *> $null
    if ($LASTEXITCODE -ne 0) { return New-Check 'MISSING' 'WSL2 not installed' }
    $list = Get-WslText @('-l', '-v')
    $line = ($list -split "`r?`n") | Where-Object { $_ -match [regex]::Escape($WslDistro) } | Select-Object -First 1
    if (-not $line) { return New-Check 'MISSING' "WSL2 present, $WslDistro not set up" }
    if ($line -notmatch '\s2\s*$') { return New-Check 'BROKEN' "$WslDistro uses WSL version 1" }
    $kv = Get-WslText @('--version')
    if ($kv -match 'WSL[^\d]*(\d+\.\d+\.\d+)') { $wv = "WSL $($Matches[1])" } else { $wv = 'WSL2' }
    return New-Check 'OK' "$wv with $WslDistro"
}
$InstallWsl = {
    if ($script:CheckState -eq 'BROKEN') {
        & wsl.exe --set-version $WslDistro 2 | Out-Host
        if ($LASTEXITCODE -eq 0) { return 'ok' } else { return 'fail' }
    }
    $out = Get-WslText @('--install', '-d', $WslDistro, '--no-launch')
    $code = $LASTEXITCODE
    Write-Host $out
    if ($code -ne 0 -and $out -notmatch 'already|exists') { return 'fail' }
    & wsl.exe --set-default-version 2 *> $null
    $script:RebootNeeded = $true
    Write-Warn 'WSL is installed. Restart Windows if it asks.'
    Write-Warn "Then open '$($WslDistro -replace '-', ' ')' from the Start menu once, and make a user name and a password."
    Write-Warn 'Then run this script again.'
    return 'action'
}
$UpdateWsl = {
    & wsl.exe --update | Out-Host
    if ($LASTEXITCODE -eq 0) { return 'ok' } else { return 'fail' }
}

# 6. Docker Desktop ----------------------------------------------------------
$CheckDocker = {
    Update-SessionPath
    $v = Get-CmdVersion 'docker' @('--version')
    if (-not $v -and -not (Test-Path $DockerExe)) { return New-Check 'MISSING' 'Docker Desktop not installed' }
    if ($v -and -not (Test-MinVersion $v $Min.Docker)) { return New-Check 'OLD' "Docker $v (minimum $($Min.Docker))" }
    if (-not (Test-DockerReady)) { return New-Check 'BROKEN' "Docker $v installed, but Docker Desktop does not run" }
    $c = Get-CmdVersion 'docker' @('compose', 'version', '--short')
    return New-Check 'OK' "Docker $v, compose $c, running"
}
function Confirm-DockerUsersGroup {
    try {
        $me = "$env:USERDOMAIN\$env:USERNAME"
        $members = Get-LocalGroupMember -Group 'docker-users' -ErrorAction Stop | ForEach-Object { $_.Name }
        if ($members -notcontains $me) {
            Add-LocalGroupMember -Group 'docker-users' -Member $me -ErrorAction Stop
            Write-Warn "You were added to the 'docker-users' group. Sign out of Windows and sign in again."
            return $false
        }
    } catch { }
    return $true
}
$InstallDocker = {
    if (-not (Test-Path $DockerExe)) {
        if ((Install-WingetPackage 'Docker.DockerDesktop') -ne 'ok') { return 'fail' }
    }
    $groupOk = Confirm-DockerUsersGroup
    if (Start-DockerDesktop) { if ($groupOk) { return 'ok' } else { return 'action' } }
    Write-Warn 'Docker Desktop did not become ready. Open it, accept the terms and wait for "Engine running".'
    Write-Warn "In Docker Desktop: Settings > Resources > WSL integration > turn on $WslDistro > Apply."
    Write-Warn 'Then run this script again.'
    return 'action'
}
$UpdateDocker = {
    $r = Update-WingetPackage 'Docker.DockerDesktop'
    if ($r -eq 'fail') { return 'fail' }
    if (-not (Start-DockerDesktop)) { Write-Warn 'Docker Desktop did not start again after the update. Start it by hand.'; return 'action' }
    return $r
}

# 7. ROS 2 Jazzy + Gazebo image ----------------------------------------------
$CheckImage = {
    if (-not (Test-DockerReady)) { return New-Check 'MISSING' 'Docker not ready' }
    docker image inspect $RosImage *> $null
    if ($LASTEXITCODE -ne 0) { return New-Check 'MISSING' "$RosImage not downloaded" }
    $id    = (docker image inspect --format '{{.Id}}' $RosImage).Substring(7, 12)
    $bytes = [double](docker image inspect --format '{{.Size}}' $RosImage)
    return New-Check 'OK' ('image {0}, {1:N1} GB' -f $id, ($bytes / 1GB))
}
$PullImage = {
    if (-not (Test-DockerReady)) { $script:Note = 'Docker is not ready'; return 'skip' }
    $free = [math]::Floor((Get-PSDrive C).Free / 1GB)
    if ($free -lt $MinImageDiskGB) { $script:Note = "only $free GB free on C:, $MinImageDiskGB GB needed"; return 'skip' }
    Write-Host "  Downloading $RosImage. A new try continues from the last complete layer."
    docker pull $RosImage | Out-Host
    if ($LASTEXITCODE -eq 0) { return 'ok' } else { return 'fail' }
}

# =============================================================================
# Report
# =============================================================================
function Write-Report {
    if ($script:ReportDone) { return }; $script:ReportDone = $true
    if ($script:PreflightFailed)                       { $result = 'STOPPED: A PRE-FLIGHT CHECK FAILED (see below)' }
    elseif ($script:Interrupted)                       { $result = 'STOPPED BEFORE THE END' }
    elseif ($script:NFailed -gt 0)                     { $result = 'SOME ITEMS FAILED' }
    elseif ($script:NAction -gt 0 -or $script:NSkip -gt 0) { $result = 'ACTION NEEDED, THEN RUN AGAIN' }
    elseif ($script:NMissing -gt 0)                    { $result = 'CHECK ONLY: ITEMS ARE MISSING' }
    else                                               { $result = 'ALL ITEMS READY' }
    $os = (Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue)
    $mode = $(if ($CheckOnly) { 'check only' } else { 'install and update' }) + $(if ($NoUpdate) { ', no update' } else { '' })
    $t = New-Object System.Collections.Generic.List[string]
    $t.Add("ROBOTICS SETUP REPORT (Windows script $ScriptVersion)")
    $t.Add('======================================================================')
    $t.Add("Computer : $env:COMPUTERNAME   User: $env:USERNAME")
    $t.Add("System   : $($os.Caption) (build $([Environment]::OSVersion.Version.Build))")
    $t.Add("Started  : $($StartTime.ToString('yyyy-MM-dd HH:mm:ss'))     Ended: $((Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))")
    $t.Add("Mode     : $mode, tries: $Retries")
    $t.Add("RESULT   : $result")
    $t.Add("Counts   : failed=$($script:NFailed)  action needed=$($script:NAction)  skipped (waiting for another item)=$($script:NSkip)  warnings=$($script:NWarn)")
    if ($script:RebootNeeded) { $t.Add('NOTE     : Restart Windows before you run the script again.') }
    $t.Add(''); $t.Add('PRE-FLIGHT CHECKS'); $t.Add('----------------------------------------------------------------------')
    $script:Preflight | ForEach-Object { $t.Add($_) }
    $t.Add(''); $t.Add('SUMMARY (in run sequence)'); $t.Add('----------------------------------------------------------------------')
    $t.Add(('{0,-30} {1}' -f 'Item', 'Status'))
    $script:Rows | ForEach-Object { $t.Add(('{0,-30} {1}' -f $_.Item, $_.Status)) }
    $t.Add(''); $t.Add('DETAILS'); $t.Add('----------------------------------------------------------------------')
    foreach ($r in $script:Rows) {
        $t.Add("[$($r.Step)] $($r.Item)")
        $t.Add("    Status : $($r.Status)"); $t.Add("    Before : $($r.Before)"); $t.Add("    After  : $($r.After)")
        $t.Add("    Action : $($r.Action)"); $t.Add("    Time   : $($r.Time)"); $t.Add('')
    }
    $t.Add('SMOKE TESTS'); $t.Add('----------------------------------------------------------------------')
    if ($script:Smoke.Count -gt 0) { $script:Smoke | ForEach-Object { $t.Add($_) } } else { $t.Add('Not run') }
    $t.Add(''); $t.Add("Full log: $LogFile")
    $t | Out-File -FilePath $ReportFile -Encoding UTF8
    Write-Host ''; Write-Host 'REPORT' -ForegroundColor Cyan
    $t | ForEach-Object { Write-Host $_ }
    Write-Host ''; Write-Host "Report saved: $ReportFile" -ForegroundColor Cyan
}

# =============================================================================
# Main
# =============================================================================
try {
    Write-Host "OneModel Robotics AI Simulation - software setup for Windows (script $ScriptVersion)" -ForegroundColor Cyan
    Write-Host "Report: $ReportFile"
    if ($CheckOnly) { Write-Host 'Mode: check only. The script changes nothing.' }
    Write-Host ''; Write-Host 'Pre-flight checks' -ForegroundColor Cyan

    # Windows version and 64-bit
    $build = [Environment]::OSVersion.Version.Build
    if (-not [Environment]::Is64BitOperatingSystem) { Add-Preflight 'FAIL' 'Windows is 32-bit. Docker and WSL2 need 64-bit Windows.'; throw 'stop' }
    if ($build -ge 19041) { Add-Preflight 'PASS' "Windows build $build (WSL2 supported)" }
    else { Add-Preflight 'FAIL' "Windows build $build. WSL2 needs build 19041 or newer. Update Windows first."; throw 'stop' }

    # winget
    $wv = Get-CmdVersion 'winget' @('--version')
    if (-not $wv) { Add-Preflight 'FAIL' "winget is not available. Install or update 'App Installer' from the Microsoft Store."; throw 'stop' }
    if (Test-MinVersion $wv '1.4') { $script:WingetFlags += '--disable-interactivity'; Add-Preflight 'PASS' "winget $wv" }
    else { Add-Preflight 'WARN' "winget $wv is old. Update 'App Installer' from the Microsoft Store if installs fail." }
    if (-not $CheckOnly) { & winget source update *> $null }

    # Virtualisation (when Hyper-V or WSL2 already runs, the firmware flag reads False, so check the hypervisor first)
    $cs = Get-CimInstance Win32_ComputerSystem
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    if ($cs.HypervisorPresent) { Add-Preflight 'PASS' 'Virtualisation is on (hypervisor running)' }
    elseif ($cpu.VirtualizationFirmwareEnabled) { Add-Preflight 'PASS' 'Virtualisation is on in the BIOS/UEFI' }
    else { Add-Preflight 'WARN' 'Virtualisation looks off. Turn it on in the BIOS/UEFI (Intel VT-x or AMD-V). WSL2 and Docker need it.' }

    # Disk, RAM, power, pending restart
    $disk = [math]::Floor((Get-PSDrive C).Free / 1GB)
    if ($disk -ge $MinDiskGB) { Add-Preflight 'PASS' "Free disk on C: $disk GB" } else { Add-Preflight 'WARN' "Free disk on C: $disk GB. $MinDiskGB GB is recommended." }
    $ram = [math]::Round($cs.TotalPhysicalMemory / 1GB)
    if ($ram -ge $MinRamGB) { Add-Preflight 'PASS' "RAM: $ram GB" } else { Add-Preflight 'WARN' "RAM: $ram GB. Gazebo needs $MinRamGB GB or more (16 GB recommended)." }
    $bat = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($bat -and $bat.BatteryStatus -eq 1) { Add-Preflight 'WARN' 'The laptop runs on battery. Connect the charger before the large downloads.' }
    $pending = (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending') -or
               (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired')
    if ($pending) { Add-Preflight 'WARN' 'Windows waits for a restart. Restart first if an install fails.' } else { Add-Preflight 'PASS' 'No restart pending' }
    if ((Get-Date).Year -lt 2025) { Add-Preflight 'WARN' 'The system clock looks wrong. Downloads can fail. Correct the date.' }

    # Internet sources
    $hosts = @('cdn.winget.microsoft.com', 'github.com', 'releases.hashicorp.com', 'desktop.docker.com', 'registry-1.docker.io', 'wslstorestorage.blob.core.windows.net')
    foreach ($h in $hosts) {
        $okNet = $false
        try { $c = New-Object Net.Sockets.TcpClient; $okNet = $c.ConnectAsync($h, 443).Wait(5000) -and $c.Connected; $c.Close() } catch { }
        if ($okNet) { Add-Preflight 'PASS' "Can reach $h" } else { Add-Preflight 'WARN' "Cannot reach $h. Items that need it can fail." }
    }

    # Order: smallest and quickest first
    $script:Total = 4 + [int](-not $SkipTerraform) + [int](-not $SkipVSCode) + [int](-not $SkipImage)
    Invoke-Item 'Python 3.12'                '30 MB'      '1-2 min'   $CheckPython    $InstallPython    $UpdatePython
    if (-not $SkipTerraform) {
    Invoke-Item 'Terraform (optional)'       '30 MB'      '1 min'     $CheckTerraform $InstallTerraform $UpdateTerraform }
    Invoke-Item 'Git'                        '65 MB'      '1-2 min'   $CheckGit       $InstallGit       $UpdateGit
    if (-not $SkipVSCode) {
    Invoke-Item 'VS Code (optional)'         '100 MB'     '2 min'     $CheckVSCode    $InstallVSCode    $UpdateVSCode }
    Invoke-Item "WSL2 + $WslDistro"          '500 MB'     '5-10 min'  $CheckWsl       $InstallWsl       $UpdateWsl
    Invoke-Item 'Docker Desktop'             '600 MB'     '5-10 min'  $CheckDocker    $InstallDocker    $UpdateDocker
    if (-not $SkipImage) {
    Invoke-Item 'ROS 2 Jazzy + Gazebo image' '1.5-2.5 GB' '10-40 min' $CheckImage     $PullImage        $PullImage }

    # Smoke tests
    if (-not $CheckOnly) {
        Write-Host ''; Write-Host 'Smoke tests' -ForegroundColor Cyan
        if (Test-DockerReady) {
            docker run --rm hello-world *> $null
            if ($LASTEXITCODE -eq 0) { Write-Ok 'Docker runs a test container.'; $script:Smoke.Add('PASS   docker run hello-world') }
            else { Write-Bad 'Docker cannot run a test container.'; $script:Smoke.Add('FAIL   docker run hello-world'); $script:NFailed++ }
            docker image inspect $RosImage *> $null
            if ($LASTEXITCODE -eq 0) {
                $out = docker run --rm $RosImage bash -c 'source /opt/ros/jazzy/setup.bash && echo ROS_DISTRO=$ROS_DISTRO && (command -v gz >/dev/null && echo GZ=found || echo GZ=missing)' 2>&1 | Out-String
                if ($out -match 'ROS_DISTRO=jazzy') { Write-Ok 'ROS 2 Jazzy starts in the container.'; $script:Smoke.Add("PASS   ROS 2 Jazzy starts in $RosImage") }
                else { Write-Bad 'ROS 2 does not start in the container.'; $script:Smoke.Add("FAIL   ROS 2 in $RosImage"); $script:NFailed++ }
                if ($out -match 'GZ=found') { Write-Ok 'Gazebo (gz) is in the image.'; $script:Smoke.Add('PASS   Gazebo (gz) found in the image') }
                else { Write-Warn 'Gazebo (gz) is not in the image.'; $script:Smoke.Add('WARN   Gazebo (gz) not found in the image') }
            }
            $wslDocker = Get-WslText @('-d', $WslDistro, '--', 'docker', 'version', '--format', '{{.Server.Version}}')
            if ($wslDocker -match '^\s*\d+\.\d+') { Write-Ok "Docker works inside $WslDistro (WSL integration is on)."; $script:Smoke.Add("PASS   Docker works inside $WslDistro") }
            else { Write-Warn "Docker does not work inside $WslDistro. Turn on WSL integration in Docker Desktop."; $script:Smoke.Add("WARN   Docker not available inside $WslDistro (turn on WSL integration)") }
        } else {
            Write-Warn 'Docker is not ready. Smoke tests skipped.'; $script:Smoke.Add('SKIP   Docker is not ready')
        }
    }
    $script:Interrupted = $false
}
catch {
    if ("$_" -eq 'stop') { $script:PreflightFailed = $true } else { Write-Bad "Unexpected error: $_"; $script:NFailed++ }
    $script:Interrupted = $false
}
finally {
    Write-Report
    try { Stop-Transcript | Out-Null } catch { }
    $mutex.ReleaseMutex(); $mutex.Dispose()
}

if (-not $NoPause) { Write-Host ''; Read-Host 'Press Enter to close' | Out-Null }
if     ($script:NFailed -gt 0 -or $script:PreflightFailed) { exit 1 }
elseif ($script:NAction -gt 0 -or $script:NSkip -gt 0) { exit 3 }
elseif ($script:NMissing -gt 0)                        { exit 4 }
else                                                   { exit 0 }
