# Installs blood-money on Windows, or brings it up to date, in PowerShell:
#   irm https://kamn.github.io/blood-money/install.ps1 | iex
# It goes to %LOCALAPPDATA%\Programs\blood-money, or to the folder that BLOOD_MONEY_BIN names, and needs no
# administrator. The folder is added to your Path. To remove it, delete the folder and take it out of there.
function Install-BloodMoney {
    $ErrorActionPreference = 'Stop'
    $from = if ($env:BLOOD_MONEY_FROM) { $env:BLOOD_MONEY_FROM } else { 'https://github.com/kamn/blood-money/releases/latest/download' }
    $to = if ($env:BLOOD_MONEY_BIN) { $env:BLOOD_MONEY_BIN } else { "$env:LOCALAPPDATA\Programs\blood-money" }
    $file = 'blood-money-x86_64-pc-windows-msvc.zip'
    $work = Join-Path ([IO.Path]::GetTempPath()) "blood-money-$([Guid]::NewGuid())"
    try {
        if (-not [Environment]::Is64BitOperatingSystem) { throw 'there is no download for 32-bit Windows' }
        New-Item -ItemType Directory $work | Out-Null
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        Write-Host "Downloading $file"
        foreach ($f in $file, "$file.sha256") {
            try { (New-Object Net.WebClient).DownloadFile("$from/$f", "$work\$f") } catch { throw "cannot download $from/$f" }
        }
        $sum = (Get-FileHash -Algorithm SHA256 "$work\$file").Hash
        if ($sum -ne (-split (Get-Content -Raw "$work\$file.sha256"))[0]) { throw 'the download is damaged: its checksum is wrong' }

        Expand-Archive "$work\$file" "$work\new"
        $runs = try { & "$work\new\blood-money.exe" version | Out-Null; $LASTEXITCODE -eq 0 } catch { $false }
        if (-not $runs) { throw 'the program does not run on this computer' }
        New-Item -ItemType Directory -Force $to | Out-Null
        $exe = "$to\blood-money.exe"
        Copy-Item "$work\new\blood-money.exe" "$exe.new"
        # The old one may be running. It can have another name then, but not be deleted.
        Remove-Item "$exe.old" -Force -ErrorAction Ignore
        if (Test-Path $exe) { Move-Item $exe "$exe.old" }
        try { Move-Item "$exe.new" $exe } catch { Move-Item "$exe.old" $exe; throw }
        Remove-Item "$exe.old" -Force -ErrorAction Ignore

        Write-Host "Installed $(& $exe version) in $to"
        if (($env:Path -split ';').TrimEnd('\') -notcontains $to.TrimEnd('\')) {
            $env:Path += ";$to"
            $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey('Environment')
            # As it is written there, with names such as %USERPROFILE%.
            $path = $key.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
            if (($path -split ';') -notcontains $to) { $key.SetValue('Path', "$path;$to".TrimStart(';'), 'ExpandString') }
            $key.Close()
            # This tells the programs that run about it.
            [Environment]::SetEnvironmentVariable('BLOOD_MONEY_NEW', $null, 'User')
            Write-Host "Added $to to your Path"
        }
        Write-Host 'Next: blood-money guide'
    } catch {
        throw "blood-money was not installed: $($_.Exception.Message).`nThe downloads are at https://github.com/kamn/blood-money/releases"
    } finally {
        Remove-Item $work -Recurse -Force -ErrorAction Ignore
    }
}
# At the end, so that a download that breaks off does nothing.
Install-BloodMoney
