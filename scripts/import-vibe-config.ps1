param(
  [string]$CloneDir = 'C:\vibe-config',
  [string]$VibeHome = (Join-Path $env:USERPROFILE '.vibe')
)
# Importe la config portable du depot vibe-config dans ~/.vibe
$ErrorActionPreference = 'Stop'
$profile = $env:USERPROFILE
$profileEsc = $profile.Replace('\', '\\')
$profileFwd = $profile.Replace('\', '/')

function UnTemplate([string]$txt) {
  return $txt.Replace('__USERPROFILE_ESC__', $profileEsc).Replace('__USERPROFILE__', $profile).Replace('__USERPROFILE_FWD__', $profileFwd)
}
function Copy-Item-Templated([string]$src, [string]$dest) {
  $txt = Get-Content $src -Raw -Encoding UTF8 # decodage UTF-8 explicite (sans cela, PS 5.1 relit en cp1252 -> mojibake)
  $txt = UnTemplate $txt
  $dir = Split-Path $dest -Parent
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
  if ((Test-Path $dest) -and -not (Test-Path ($dest + '.pre-import.bak'))) { Copy-Item $dest ($dest + '.pre-import.bak') }
  # UTF-8 sans BOM obligatoire : Set-Content -Encoding utf8 (PS 5.1) ecrit un BOM que tomllib rejette
  [IO.File]::WriteAllText($dest, $txt, [Text.UTF8Encoding]::new($false))
}

$items = @('AGENTS.md', 'config.toml', 'hooks.toml', 'ui_startup_config.json', 'trusted_folders.toml')
foreach ($it in $items) { Copy-Item-Templated (Join-Path $CloneDir $it) (Join-Path $VibeHome $it) }

# hooks/ top-level files
foreach ($f in (Get-ChildItem (Join-Path $CloneDir 'hooks') -File)) {
  Copy-Item-Templated $f.FullName (Join-Path $VibeHome ('hooks\' + $f.Name))
}
# skills/ (recursive, binary-safe) et skills-registry-cache/store/
foreach ($d in @('skills', 'skills-registry-cache\store')) {
  $src = Join-Path $CloneDir $d
  $dst = Join-Path $VibeHome $d
  if (Test-Path $src) {
    if (-not (Test-Path $dst)) { New-Item -ItemType Directory -Path $dst -Force | Out-Null }
    Copy-Item (Join-Path $src '*') -Destination $dst -Recurse -Force
  }
}
Write-Output "Import termine dans $VibeHome (backups: *.pre-import.bak). Lance Vibe ou /reload."
