# VOXIUM v2.1.3 local installation
# Run in Windows PowerShell as your normal user after closing VOXIUM.
$ErrorActionPreference = 'Stop'
$target = Join-Path $env:LOCALAPPDATA 'Programs\AL-TAJ VOXIUM'
$work = Join-Path ([IO.Path]::GetTempPath()) ('voxium-' + [guid]::NewGuid())
$zip = Join-Path $work 'voxium.zip'
New-Item -ItemType Directory -Path $work -Force | Out-Null
try {
    if (Get-Process | Where-Object { $_.ProcessName -match '^AL[-_ ]?TAJ[-_ ]?VOXIUM|^VOXIUM$' }) { throw 'Close all VOXIUM windows first, then retry.' }
    Invoke-WebRequest -UseBasicParsing -Uri 'https://raw.githubusercontent.com/alisam64000-cloud/AL-taj-voxam/main/VOXIUM_v2.1.3_Verified_Launch.zip' -OutFile $zip
    Expand-Archive -LiteralPath $zip -DestinationPath (Join-Path $work 'extract')
    $files = @(Get-ChildItem (Join-Path $work 'extract') -Recurse -File -Filter 'AL-TAJ_VOXIUM_v2.1.3_Full_Library.exe')
    if ($files.Count -ne 1) { throw 'Expected exactly one v2.1.3 executable.' }
    if ((Get-FileHash -LiteralPath $files[0].FullName -Algorithm SHA256).Hash -ne '0A7300FF3A4CAA4B2F550B04D84B96E668567B1640DCEB8323E881E6B4CFF405') { throw 'Checksum mismatch; no installation performed.' }
    New-Item -ItemType Directory -Path $target -Force | Out-Null
    $dest = Join-Path $target $files[0].Name
    if (Test-Path -LiteralPath $dest) { Copy-Item -LiteralPath $dest -Destination ($dest + '.backup-' + [guid]::NewGuid()) }
    Copy-Item -LiteralPath $files[0].FullName -Destination $dest -Force
    $shell = New-Object -ComObject WScript.Shell
    $desktop = [Environment]::GetFolderPath('DesktopDirectory')
    $programs = [Environment]::GetFolderPath('Programs')
    foreach ($folder in @($desktop,$programs)) {
        $link = $shell.CreateShortcut((Join-Path $folder 'AL-TAJ VOXIUM.lnk'))
        $link.TargetPath = $dest
        $link.WorkingDirectory = $target
        $link.IconLocation = "$dest,0"
        $link.Save()
    }
    Start-Process -FilePath $dest -WorkingDirectory $target
    Write-Host 'Installed v2.1.3 and updated shortcuts. Existing program data was not deleted.'
} finally {
    Remove-Item -LiteralPath $work -Recurse -Force
}
