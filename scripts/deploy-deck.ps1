param(
    [string]$HostName = "deck@192.168.18.43",
    [string]$IdentityFile = "$env:USERPROFILE\.ssh\anyaspectratio_decky"
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
Set-Location $root

& npx --no-install tsc --noEmit
if ($LASTEXITCODE -ne 0) { throw "Typecheck failed." }
& npx --no-install rollup -c
if ($LASTEXITCODE -ne 0) { throw "Frontend build failed." }

$zip = (& python (Join-Path $PSScriptRoot "package.py")).Trim()
if ($LASTEXITCODE -ne 0) { throw "Packaging failed." }
$name = Split-Path $zip -Leaf
$plugin = (Get-Content -Raw plugin.json | ConvertFrom-Json).name

& scp -i $IdentityFile -o IdentitiesOnly=yes $zip "${HostName}:/tmp/$name"
if ($LASTEXITCODE -ne 0) { throw "Upload failed." }

$remote = "set -e; rm -rf /tmp/vt-stage; mkdir /tmp/vt-stage; unzip -q /tmp/$name -d /tmp/vt-stage; " +
    "sudo systemctl stop plugin_loader.service; " +
    "sudo rm -rf `"`$HOME/homebrew/plugins/$plugin`"; " +
    "sudo mv /tmp/vt-stage/$plugin `"`$HOME/homebrew/plugins/$plugin`"; " +
    "sudo systemctl start plugin_loader.service; rm -rf /tmp/vt-stage /tmp/$name; echo Installed $plugin"
& ssh -t -i $IdentityFile -o IdentitiesOnly=yes $HostName $remote
if ($LASTEXITCODE -ne 0) { throw "Remote install failed." }
