#Requires -Version 5.1
param(
  [string]$CloneDir = 'C:\vibe-config',
  [string]$VibeHome = (Join-Path $env:USERPROFILE '.vibe'),
  [string]$Message = "sync config $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
)
# Pousse la partie portable de ~/.vibe vers le depot vibe-config (templating des chemins)
# Fichiers geres pilotes par manifest.toml (source unique de verite, aucun fallback embarque).
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$userProfile = $env:USERPROFILE

function Template([string]$txt) {
  return $txt.Replace($userProfile.Replace('\', '\\'), '__USERPROFILE_ESC__').Replace($userProfile, '__USERPROFILE__').Replace($userProfile.Replace('\', '/'), '__USERPROFILE_FWD__')
}
function Copy-ToClone([string]$src, [string]$rel) {
  if (-not (Test-Path -LiteralPath $src)) { Write-Output ('ATTENTION : fichier local absent, ignore : ' + $src); return }
  $txt = Get-Content -LiteralPath $src -Raw -Encoding UTF8 # decodage UTF-8 explicite (sans cela, PS 5.1 relit en cp1252 -> mojibake)
  $txt = Template $txt
  $dest = Join-Path $CloneDir $rel
  $dir = Split-Path $dest -Parent
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
  # UTF-8 sans BOM obligatoire : Set-Content -Encoding utf8 (PS 5.1) ecrit un BOM dans le depot
  [IO.File]::WriteAllText($dest, $txt, [Text.UTF8Encoding]::new($false))
}
function Copy-Dir-ToClone([string]$src, [string]$rel) {
  if (-not (Test-Path -LiteralPath $src)) { Write-Output ('ATTENTION : repertoire local absent, ignore : ' + $src); return }
  $dst = Join-Path $CloneDir $rel
  if (-not (Test-Path -LiteralPath $dst)) { New-Item -ItemType Directory -Path $dst -Force | Out-Null }
  Copy-Item -Path (Join-Path $src '*') -Destination $dst -Recurse -Force
}

# --- manifest.toml : source unique de verite (parseur simple PS 5.1, sans dependance) ---
# Tolere CRLF et BOM en lecture ; refuse tout ecart de format par une erreur explicite.
# Aucun fallback embarque : un manifeste absent ou invalide est une erreur fatale.
function ConvertFrom-ManifestText {
  param([string]$Text, [string]$Source = 'manifest.toml')
  $files = New-Object System.Collections.ArrayList
  $hooks = New-Object System.Collections.ArrayList
  $dirs = New-Object System.Collections.ArrayList
  $cur = $null
  $version = -1
  foreach ($line in ($Text -split "`n")) {
    $t = $line.Trim()
    if ($t.Length -eq 0) { continue }
    if ($t[0] -eq '#') { continue }
    if ($t.StartsWith('[[') -and $t.EndsWith(']]') -and $t.Length -ge 4) {
      $name = $t.Substring(2, $t.Length - 4).Trim()
      $cur = @{}
      if ($name -eq 'file') { [void]$files.Add($cur) }
      elseif ($name -eq 'hook') { [void]$hooks.Add($cur) }
      elseif ($name -eq 'dir') { [void]$dirs.Add($cur) }
      else { throw ($Source + ' : section inconnue [[' + $name + ']]') }
      continue
    }
    $eq = $t.IndexOf('=')
    if ($eq -lt 1) { throw ($Source + ' : ligne sans cle : ' + $t) }
    $k = $t.Substring(0, $eq).Trim()
    $v = $t.Substring($eq + 1).Trim()
    if ($k -cnotmatch '^[a-z_]+$') { throw ($Source + ' : cle invalide : ' + $k) }
    if ($v.Length -ge 2 -and $v.StartsWith('"') -and $v.EndsWith('"')) {
      $val = $v.Substring(1, $v.Length - 2)
      if ($val.IndexOf('"') -ge 0) { throw ($Source + ' : valeur non supportee : ' + $k) }
    } else {
      $n = 0
      if (-not [int]::TryParse($v, [ref]$n)) { throw ($Source + ' : valeur non supportee : ' + $k + ' = ' + $v) }
      $val = $n
    }
    if ($null -eq $cur) {
      if ($k -ne 'version') { throw ($Source + ' : cle hors section : ' + $k) }
      $version = [int]$val
    } else { $cur[$k] = $val }
  }
  if ($version -ne 1) { throw ($Source + ' : version non supportee ou absente : ' + [string]$version) }
  if ($files.Count -eq 0) { throw ($Source + ' : aucune section [[file]]') }
  $i = 0
  foreach ($f in $files) {
    $i++
    foreach ($k in @('win','linux','dest')) { if (-not $f.ContainsKey($k)) { throw ($Source + ' : [[file]] #' + $i + ' sans cle ' + $k) } }
  }
  $i = 0
  foreach ($h in $hooks) {
    $i++
    if (-not $h.ContainsKey('name')) { throw ($Source + ' : [[hook]] #' + $i + ' sans cle name') }
  }
  foreach ($d in $dirs) {
    if (-not $d.ContainsKey('path')) { throw ($Source + ' : [[dir]] sans cle path') }
  }
  return [pscustomobject]@{ Version = $version; Files = @($files); Hooks = @($hooks); Dirs = @($dirs) }
}

function Read-Manifest {
  param([Parameter(Mandatory = $true)][string]$Path)
  if (-not (Test-Path -LiteralPath $Path)) {
    throw ('introuvable : ' + $Path + ' (clone incomplet ou trop ancien : git pull dans le depot vibe-config)')
  }
  $txt = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
  if ($null -eq $txt -or $txt.Length -eq 0) { throw ('vide : ' + $Path) }
  return (ConvertFrom-ManifestText -Text $txt -Source $Path)
}

function Get-MfValue {
  param($Rec, [string]$Key, [int]$Default = -1)
  if (-not $Rec.ContainsKey($Key)) {
    if ($Default -ge 0) { return $Default }
    throw ('manifest.toml : cle obligatoire absente : ' + $Key)
  }
  return $Rec[$Key]
}
function Get-MfStr { param($Rec, [string]$Key) return [string](Get-MfValue -Rec $Rec -Key $Key) }
function Get-MfInt { param($Rec, [string]$Key, [int]$Default = -1) return [int](Get-MfValue -Rec $Rec -Key $Key -Default $Default) }

# Preconditions : clone git + manifeste + VibeHome + git disponible
if (-not (Test-Path -LiteralPath $CloneDir)) { Write-Output ('ERREUR : depot introuvable : ' + $CloneDir); exit 1 }
if (-not (Test-Path -LiteralPath (Join-Path $CloneDir '.git'))) { Write-Output ('ERREUR : pas un clone git : ' + $CloneDir + ' (git clone d abord)'); exit 1 }
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Write-Output 'ERREUR : git introuvable dans le PATH.'; exit 1 }
if (-not (Test-Path -LiteralPath $VibeHome)) { Write-Output ('ERREUR : ' + $VibeHome + ' absent — rien a synchroniser.'); exit 1 }
try { $mf = Read-Manifest -Path (Join-Path $CloneDir 'manifest.toml') }
catch { Write-Output ('ERREUR : ' + $_.Exception.Message); exit 1 }

# Fichiers top-level : deploye -> variante Windows du depot, pilote par manifest.toml
foreach ($rec in $mf.Files) {
  $dest = Get-MfStr -Rec $rec -Key 'dest'
  $win = Get-MfStr -Rec $rec -Key 'win'
  # hooks.toml local en variante WSL (contient /mnt/c/vibe-hooks) -> variante WSL du depot
  if ($dest -eq 'hooks.toml') {
    $localHooks = Join-Path $VibeHome $dest
    if ((Test-Path -LiteralPath $localHooks) -and ((Get-Content -LiteralPath $localHooks -Raw -Encoding UTF8) -match '/mnt/c/vibe-hooks')) { $win = 'hooks-windows-wsl.toml' }
  }
  if ((Get-MfInt -Rec $rec -Key 'tpl' -Default 1) -eq 1) {
    Copy-ToClone (Join-Path $VibeHome $dest) $win
  } else {
    $src = Join-Path $VibeHome $dest
    if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination (Join-Path $CloneDir $win) -Force }
    else { Write-Output ('ATTENTION : fichier local absent, ignore : ' + $src) }
  }
}
foreach ($f in (Get-ChildItem -LiteralPath (Join-Path $VibeHome 'hooks') -File -ErrorAction SilentlyContinue)) {
  Copy-ToClone $f.FullName ('hooks\' + $f.Name)
}

# Repertoires en binaire (pas de templating), pilotes par manifest.toml
foreach ($rec in $mf.Dirs) {
  $rel = Get-MfStr -Rec $rec -Key 'path'
  Copy-Dir-ToClone (Join-Path $VibeHome $rel) $rel
}

# Commit + push. EAP Continue : git ecrit sur stderr sans que ce soient des erreurs PS (piege PS 5.1).
$ErrorActionPreference = 'Continue'
Set-Location -LiteralPath $CloneDir
git add -A
if ($LASTEXITCODE -ne 0) { Write-Output ('ERREUR : git add a echoue (code ' + $LASTEXITCODE + ').'); exit 1 }
$st = (git status --porcelain) | Out-String
if ($st.Trim().Length -eq 0) {
  Write-Output 'Rien a committer.'
} else {
  git commit -m $Message
  if ($LASTEXITCODE -ne 0) { Write-Output ('ERREUR : git commit a echoue (code ' + $LASTEXITCODE + ') — voir messages git ci-dessus.'); exit 1 }
}
git push
if ($LASTEXITCODE -ne 0) { Write-Output ('ERREUR : git push a echoue (code ' + $LASTEXITCODE + ') — voir messages git ci-dessus.'); exit 1 }
Write-Output 'Config synchronisee vers TheskellMalo/vibe-config.'
