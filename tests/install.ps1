# docs/install.ps1 with a download made here: it installs, brings up to date, and refuses what is damaged.
# tests/install.ps1 PROGRAM
param([string]$program)
$ErrorActionPreference = 'Stop'
$script = Resolve-Path "$PSScriptRoot\..\docs\install.ps1"
$T = Join-Path ([IO.Path]::GetTempPath()) ([Guid]::NewGuid())
New-Item -ItemType Directory "$T\from", "$T\tmp" | Out-Null
$zip = "$T\from\blood-money-x86_64-pc-windows-msvc.zip"
$old = $env:TMP, $env:TEMP, $env:Path
$key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey('Environment')
function UserPath { $key.GetValue('Path', '', 'DoNotExpandEnvironmentNames') }
$before = UserPath
$key.SetValue('Path', '%USERPROFILE%\x', 'ExpandString')
$env:BLOOD_MONEY_FROM = "file:///$($T -replace '\\', '/')/from"
$env:BLOOD_MONEY_BIN = "$T\a folder\bin"
$env:TMP = $env:TEMP = "$T\tmp"
$exe = "$env:BLOOD_MONEY_BIN\blood-money.exe"

function Pack($file) {
    Copy-Item $file "$T\blood-money.exe" -Force
    Compress-Archive "$T\blood-money.exe" $zip -Force
    "$((Get-FileHash $zip).Hash.ToLower())  $(Split-Path -Leaf $zip)" | Set-Content "$zip.sha256"
}
# As irm | iex runs it.
function Install { try { Invoke-Expression (Get-Content -Raw $script) 6>&1 | Out-String } catch { "$_" } }
function Check($fine, $what) { if (-not $fine) { throw "FAILED: $what" } }
function Same { (Get-FileHash $program).Hash -eq (Get-FileHash $exe).Hash }

try {
    Pack $program
    $said = Install; Check ($said -match 'Added .* to your Path' -and (Same)) "first time: $said"
    Check ((Get-Command blood-money).Source -eq $exe) 'not found by its name'
    'old' | Set-Content $exe
    $said = Install; Check ($said -notmatch 'Added' -and $said -match 'Next: blood-money guide' -and (Same)) "again: $said"
    $env:Path = $old[2]
    Install | Out-Null; Check ((UserPath) -eq "%USERPROFILE%\x;$env:BLOOD_MONEY_BIN") "Path: $(UserPath)"
    # The old one is running: it waits for its input.
    $start = New-Object Diagnostics.ProcessStartInfo $exe, '--args-only -f - balance'
    $start.UseShellExecute = $false; $start.RedirectStandardInput = $true
    $running = [Diagnostics.Process]::Start($start)
    $said = Install; Check ($said -match 'Installed' -and (Same) -and -not $running.HasExited) "while it runs: $said"
    $running.StandardInput.Close(); $running.WaitForExit()
    # One byte more, a program that does not run, and no download at all: what is there stays.
    Add-Content $zip 'x'
    $said = Install; Check ($said -match 'checksum' -and (Same)) "damaged: $said"
    'no program' | Set-Content "$T\none"; Pack "$T\none"
    $said = Install; Check ($said -match 'does not run' -and (Same)) "does not run: $said"
    Remove-Item $zip
    $said = Install; Check ($said -match '/releases' -and (Same)) "missing: $said"
    Check (-not (Get-ChildItem "$T\tmp")) 'left something behind'
    '7 passed'
} finally {
    if ($before) { $key.SetValue('Path', $before, 'ExpandString') } else { $key.DeleteValue('Path') }
    $env:TMP, $env:TEMP, $env:Path = $old
    Remove-Item Env:BLOOD_MONEY_FROM, Env:BLOOD_MONEY_BIN
    Remove-Item $T -Recurse -Force
}
