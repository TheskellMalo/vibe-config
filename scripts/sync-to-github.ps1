param(
  [string]$CloneDir = 'C:\vibe-config',
  [string]$VibeHome = (Join-Path $env:USERPROFILE '.vibe'),
  [string]$Message = "sync config $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
)
# Pousse la partie portable de ~/.vibe vers le depot vibe-config (templating des chemins)
$ErrorActionPreference = 'Stop'
$profile = $env:USERPROFILE

function Template([string]$txt) {
  return $txt.Replace($profile.Replace('\', '\\'), '__USERPROFILE_ESC__').Replace($profile, '__USERPROFILE__').Replace($profile.Replace('\', '/'), '__USERPROFILE_FWD__')
}
function Copy-ToClone([string]$src, [string]$rel) {
  $txt = Get-Content $src -Raw -Encoding UTF8 # decodage UTF-8 explicite (sans cela, PS 5.1 relit en cp1252 -> mojibake)
  $txt = Template $txt
  $dest = Join-Path $CloneDir $rel
  $dir = Split-Path $dest -Parent
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
  # UTF-8 sans BOM obligatoire : Set-Content -Encoding utf8 (PS 5.1) ecrit un BOM dans le depot
  [IO.File]::WriteAllText($dest, $txt, [Text.UTF8Encoding]::new($false))
}

foreach ($it in @('AGENTS.md', 'config.toml', 'hooks.toml', 'ui_startup_config.json', 'trusted_folders.toml')) {
  Copy-ToClone (Join-Path $VibeHome $it) $it
}
foreach ($f in (Get-ChildItem (Join-Path $VibeHome 'hooks') -File -ErrorAction SilentlyContinue)) {
  Copy-ToClone $f.FullName ('hooks\' + $f.Name)
}
# skills/ et skills-registry-cache/store/ en binaire (pas de templating)
foreach ($d in @('skills', 'skills-registry-cache\store')) {
  $src = Join-Path $VibeHome $d
  $dst = Join-Path $CloneDir $d
  if (Test-Path $src) { Copy-Item (Join-Path $src '*') -Destination $dst -Recurse -Force }
}
Set-Location $CloneDir
git add -A
git commit -m $Message
git push
Write-Output 'Config synchronisee vers TheskellMalo/vibe-config.'
