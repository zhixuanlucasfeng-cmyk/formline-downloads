param([Parameter(Mandatory)][string]$Installer)
$ErrorActionPreference = 'Stop'
$root = Join-Path $env:LOCALAPPDATA 'Programs\Formline'
$exe = Join-Path $root 'Formline.exe'
$desktop = Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'Formline.lnk'
$menu = Join-Path ([Environment]::GetFolderPath('Programs')) 'Formline.lnk'
if (Test-Path $root) { throw 'Use a clean Windows test account.' }

function Invoke-Setup([string]$Path) {
    $result = Start-Process -FilePath $Path -ArgumentList '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -PassThru -Wait
    if ($result.ExitCode -ne 0) { throw "Setup exited with $($result.ExitCode)" }
}

Invoke-Setup $Installer
$processor = [Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()
$expectedMachine = @{ X64 = 0x8664; Arm64 = 0xaa64 }[$processor]
if (!$expectedMachine) { throw "Unsupported test platform $processor" }
$binary = [System.IO.BinaryReader]::new([System.IO.File]::OpenRead($exe))
try {
    $binary.BaseStream.Position = 0x3c
    $binary.BaseStream.Position = $binary.ReadUInt32() + 4
    if ($binary.ReadUInt16() -ne $expectedMachine) { throw "Incorrect executable for $processor" }
} finally {
    $binary.Close()
}
$shell = New-Object -ComObject WScript.Shell
foreach ($link in @($desktop, $menu)) {
    if (!(Test-Path $link) -or $shell.CreateShortcut($link).TargetPath -ne $exe) {
        throw "Shortcut failed: $link"
    }
}
Write-Host "Verified native $processor executable and both shortcuts"
$before = Get-Date
Start-Process -FilePath $desktop
$window = $null
for ($i = 0; $i -lt 60; $i++) {
    Start-Sleep -Seconds 1
    $window = Get-Process -Name Formline -ErrorAction SilentlyContinue |
        Where-Object { $_.Path -eq $exe -and $_.StartTime -ge $before -and $_.MainWindowTitle -eq 'Formline' } |
        Select-Object -First 1
    if ($window) { break }
}
if (!$window -or !$window.Responding) { throw "No responsive Formline window on $processor" }
Write-Host "Formline opened from its desktop shortcut on $processor"
if (!$window.CloseMainWindow() -or !$window.WaitForExit(20000)) { throw 'App failed to close' }
Invoke-Setup $Installer
Invoke-Setup (Join-Path $root 'unins000.exe')
foreach ($path in @($desktop, $menu, $exe)) {
    if (Test-Path $path) { throw "Uninstall left $path behind" }
}
Write-Host "Reinstallation and uninstallation passed on $processor"
