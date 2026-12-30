param(
    [Parameter(Mandatory=$true)][string]$GodotExe,
    [Parameter(Mandatory=$true)][string]$MakeNsis
)
$ErrorActionPreference = 'Stop'
$godot = (Resolve-Path -LiteralPath $GodotExe).Path
$compiler = (Resolve-Path -LiteralPath $MakeNsis).Path
if ($godot.EndsWith('_console.exe')) { throw 'Gunakan Godot standar, bukan pembungkus console.' }
$root = Split-Path $PSScriptRoot -Parent
$source = Join-Path $root 'game'
$build = Join-Path $root 'build'
New-Item -ItemType Directory -Path $build -Force | Out-Null
function Invoke-GodotStage([string]$options) {
    $proc = Start-Process -FilePath $godot -WorkingDirectory $source -ArgumentList "--headless $options" -Wait -PassThru -WindowStyle Hidden
    if ($proc.ExitCode -ne 0) { throw "Godot gagal ($options)" }
}
Invoke-GodotStage '--import'
Invoke-GodotStage '--export-pack "Windows Desktop" "../build/Lentera Rimba II.pck"'
Copy-Item -LiteralPath $godot -Destination (Join-Path $build 'Lentera Rimba II.exe') -Force
& $compiler /INPUTCHARSET UTF8 /V3 (Join-Path $PSScriptRoot 'setup.nsi')
if ($LASTEXITCODE -ne 0) { throw 'Pembuatan installer gagal.' }
Get-FileHash -LiteralPath (Join-Path $build 'Lentera-Rimba-II-Setup.exe') -Algorithm SHA256
