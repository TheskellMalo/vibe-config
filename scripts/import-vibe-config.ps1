#Requires -Version 5.1
param(
  [string]$CloneDir = 'C:\vibe-config',
  [string]$VibeHome = (Join-Path $env:USERPROFILE '.vibe')
)
# Importe la config portable du depot vibe-config dans ~/.vibe
# Fichiers geres pilotes par manifest.toml (source unique de verite, aucun fallback embarque).
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$userProfile = $env:USERPROFILE
$profileEsc = $userProfile.Replace('\', '\\')
$profileFwd = $userProfile.Replace('\', '/')

function UnTemplate([string]$txt) {
  return $txt.Replace('__USERPROFILE_ESC__', $profileEsc).Replace('__USERPROFILE__', $userProfile).Replace('__USERPROFILE_FWD__', $profileFwd)
}
function Copy-Item-Templated([string]$src, [string]$dest) {
  if (-not (Test-Path -LiteralPath $src)) { throw ('fichier source absent : ' + $src + ' (clone incomplet ?)') }
  $txt = Get-Content -LiteralPath $src -Raw -Encoding UTF8 # decodage UTF-8 explicite (sans cela, PS 5.1 relit en cp1252 -> mojibake)
  $txt = UnTemplate $txt
  $dir = Split-Path $dest -Parent
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
  if ((Test-Path $dest) -and -not (Test-Path ($dest + '.pre-import.bak'))) { Copy-Item $dest ($dest + '.pre-import.bak') }
  # UTF-8 sans BOM obligatoire : Set-Content -Encoding utf8 (PS 5.1) ecrit un BOM que tomllib rejette
  [IO.File]::WriteAllText($dest, $txt, [Text.UTF8Encoding]::new($false))
}
function Copy-Item-Binary([string]$src, [string]$dest) {
  if (-not (Test-Path -LiteralPath $src)) { throw ('fichier source absent : ' + $src + ' (clone incomplet ?)') }
  $dir = Split-Path $dest -Parent
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
  if ((Test-Path $dest) -and -not (Test-Path ($dest + '.pre-import.bak'))) { Copy-Item $dest ($dest + '.pre-import.bak') }
  Copy-Item -LiteralPath $src -Destination $dest -Force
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

# Preconditions : depot complet + manifeste (source unique de verite des fichiers geres)
if (-not (Test-Path -LiteralPath $CloneDir)) { Write-Output ('ERREUR : depot introuvable : ' + $CloneDir); exit 1 }
try { $mf = Read-Manifest -Path (Join-Path $CloneDir 'manifest.toml') }
catch { Write-Output ('ERREUR : ' + $_.Exception.Message); exit 1 }
if (-not (Test-Path -LiteralPath $VibeHome)) { New-Item -ItemType Directory -Path $VibeHome -Force | Out-Null }

# Fichiers top-level : variante Windows du depot -> nom deploye, pilote par manifest.toml
# Windows + WSL : si wsl.exe est present, le harness execute les hooks via /bin/bash (WSL),
# pas via PowerShell. On deploie alors la variante WSL de hooks.toml (chemin sans espace via
# le symlink /mnt/c/vibe-hooks) et on cree ce symlink.
$wslExe = Get-Command wsl.exe -ErrorAction SilentlyContinue
foreach ($rec in $mf.Files) {
  $winSrc = Get-MfStr -Rec $rec -Key 'win'
  $dstName = Get-MfStr -Rec $rec -Key 'dest'
  if ($wslExe -and $dstName -eq 'hooks.toml' -and $winSrc -eq 'hooks.toml') {
    $hooksDirWsl = ('/mnt' + (Join-Path $VibeHome 'hooks').Substring(2)).Replace('\', '/')
    & wsl.exe ln -sfn $hooksDirWsl /mnt/c/vibe-hooks 2>$null
    $winSrc = 'hooks-windows-wsl.toml'
    Write-Output "WSL detecte : hooks.toml deploye depuis hooks-windows-wsl.toml (symlink /mnt/c/vibe-hooks -> $hooksDirWsl)."
  }
  $src = Join-Path $CloneDir $winSrc
  $dst = Join-Path $VibeHome $dstName
  if ((Get-MfInt -Rec $rec -Key 'tpl' -Default 1) -eq 1) { Copy-Item-Templated $src $dst }
  else { Copy-Item-Binary $src $dst }
}

# hooks/ : TOUS les fichiers top-level du depot (la liste [[hook]] du manifeste ne pilote que verify)
$hooksSrc = Join-Path $CloneDir 'hooks'
if (-not (Test-Path -LiteralPath $hooksSrc)) { Write-Output ('ERREUR : repertoire hooks/ absent du depot : ' + $hooksSrc + ' (clone incomplet ?)'); exit 1 }
foreach ($f in (Get-ChildItem -LiteralPath $hooksSrc -File)) {
  Copy-Item-Templated $f.FullName (Join-Path $VibeHome ('hooks\' + $f.Name))
}

# Repertoires copies en binaire (recursif), pilotes par manifest.toml
foreach ($rec in $mf.Dirs) {
  $rel = (Get-MfStr -Rec $rec -Key 'path').Replace('/', '\')
  $src = Join-Path $CloneDir $rel
  $dst = Join-Path $VibeHome $rel
  if (-not (Test-Path -LiteralPath $src)) { Write-Output ('ATTENTION : repertoire absent du depot, ignore : ' + $src); continue }
  if (@(Get-ChildItem -LiteralPath $src -Force -ErrorAction SilentlyContinue).Count -eq 0) { Write-Output ('ATTENTION : repertoire vide, ignore : ' + $src); continue }
  if (-not (Test-Path -LiteralPath $dst)) { New-Item -ItemType Directory -Path $dst -Force | Out-Null }
  Copy-Item -Path (Join-Path $src '*') -Destination $dst -Recurse -Force
}
Write-Output "Import termine dans $VibeHome (backups: *.pre-import.bak). Lance Vibe ou /reload."
