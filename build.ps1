$ErrorActionPreference = 'Stop'
$toml = Get-Content "$PSScriptRoot/src/META-INF/neoforge.mods.toml" -Raw
if ($toml -notmatch '(?m)^version="([0-9.]+)"') { throw 'Missing version' }
$dest = Join-Path $PSScriptRoot "build/NeoTechReborn-LoadFix-$($Matches[1]).jar"
New-Item -ItemType Directory -Force "$PSScriptRoot/build" | Out-Null
jar --create --file $dest --date=2026-01-01T00:00:00Z --no-manifest -C "$PSScriptRoot/src" META-INF/neoforge.mods.toml
if ($LASTEXITCODE) { throw 'JAR build failed' }
Get-FileHash $dest
