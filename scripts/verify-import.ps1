#Requires -Version 5.1
param(
  [string]$Repo = '',
  [string]$VibeHome = (Join-Path $env:USERPROFILE '.vibe'),
  [string]$Manifest = '',
  [ValidateSet('Pre','Post','Both')]
  [string]$Mode = 'Both',
  [ValidateSet('all','desktop','cli','')]
  [string]$Profile = ''
)
# verify-import.ps1 - Verifie l'encodage de vibe-config avant (Pre : depot source) et apres (Post : ~/.vibe) import.
# Fichiers et drapeaux pilotes par manifest.toml (source unique de verite, cf. racine du depot).
# Regles : UTF-8 sans BOM, UTF-8 strict, placeholders __USERPROFILE* selon les drapeaux du manifeste
# (ph_pre dans le depot, ph_post dans ~/.vibe), aucun mojibake cp1252 (accents double-encodes).
# ui_startup_config.json est exempte du controle mojibake : cache UI regenere par l'app (moj = 0).
# Resolution du manifeste : -Manifest <chemin>, sinon <Repo>/manifest.toml, sinon celui du clone
# hebergeant ce script ($PSScriptRoot/..). Le manifeste n'est PAS deploye dans ~/.vibe.
# Usage :
#   powershell -NoProfile -ExecutionPolicy Bypass -File scripts/verify-import.ps1 -Repo C:\vibe-config -Mode Both
#   powershell -NoProfile -ExecutionPolicy Bypass -File scripts/verify-import.ps1 -Mode Post
# Sortie : une ligne OK/FAIL par fichier + resume ; exit 0 si tout est OK, 1 sinon.
$ErrorActionPreference = 'Continue' # volonte : un fichier illisible ne doit pas avorter le rapport (echecs comptes un a un)
Set-StrictMode -Version Latest
$utf8Strict = [Text.UTF8Encoding]::new($false, $true)
$latin1 = [Text.Encoding]::GetEncoding(28591)

function Hex2Str([string]$hex) {
  $s = ''
  foreach ($p in ($hex -split '\s+')) { if ($p) { $s += [char][Convert]::ToByte($p, 16) } }
  return $s
}

# sequences mojibake (UTF-8 relu en cp1252 puis re-ecrit en UTF-8) : e, e-grave, a-grave, e-circonflexe,
# i-trema, u-circonflexe, u-grave, c-cedille, o-circonflexe, i-circonflexe, puis tiret/apostrophe typographique
$script:mojibake = @(
  'C3 83 C2 A9','C3 83 C2 A8','C3 83 C2 A0','C3 83 C2 AA','C3 83 C2 AF',
  'C3 83 C2 BB','C3 83 C2 B9','C3 83 C2 A7','C3 83 C2 B4','C3 83 C2 AE','C3 A2 E2 82 AC'
) | ForEach-Object { Hex2Str $_ }

function CountPat([string]$hay, [string]$pat) {
  if ($pat.Length -eq 0) { return 0 }
  $n = 0; $i = 0
  while ($true) {
    $i = $hay.IndexOf($pat, $i, [StringComparison]::Ordinal)
    if ($i -lt 0) { break }
    $n++; $i++
  }
  return $n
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
function Get-MfProfile { param($Rec) if ($Rec.ContainsKey('profile')) { return [string]$Rec['profile'] } return 'all' }

$script:failures = 0

function Check-File([string]$label, [string]$path, [int]$phExpected, [int]$checkMojibake) {
  try {
    if (-not (Test-Path -LiteralPath $path)) { Write-Output ("FAIL {0} : ABSENT ({1})" -f $label, $path); $script:failures++; return }
    $b = [IO.File]::ReadAllBytes($path)
    $problems = @()
    if ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF) { $problems += 'BOM UTF-8 en tete (tomllib le rejette)' }
    elseif ($b.Length -ge 2 -and $b[0] -eq 0xFF -and $b[1] -eq 0xFE) { $problems += 'BOM UTF-16 (FF FE)' }
    try { [void]$utf8Strict.GetString($b) } catch { $problems += 'UTF-8 invalide' }
    $s = $latin1.GetString($b)
    $ph = CountPat $s '__USERPROFILE'
    if ($phExpected -eq 1 -and $ph -eq 0) { $problems += 'placeholders __USERPROFILE* absents (fichier detemple ?)' }
    if ($phExpected -eq 0 -and $ph -gt 0) { $problems += ('placeholders __USERPROFILE* restants : ' + $ph) }
    if ($checkMojibake -eq 1) {
      foreach ($p in $script:mojibake) {
        if ((CountPat $s $p) -gt 0) { $problems += 'mojibake cp1252 detecte (accents double-encodes, voir README regles d encodage)'; break }
      }
    }
    if ($problems.Count -gt 0) { Write-Output ('FAIL ' + $label + ' : ' + ($problems -join ' ; ')); $script:failures++ }
    else { Write-Output ('OK   ' + $label + ' (' + $b.Length + ' octets)') }
  } catch {
    Write-Output ('FAIL ' + $label + ' : erreur de lecture : ' + $_.Exception.Message)
    $script:failures++
  }
}

# --- manifeste : resolution puis chargement (fatal explicite, aucun fallback embarque) ---
if (-not $Manifest) {
  if ($Repo -and (Test-Path -LiteralPath (Join-Path $Repo 'manifest.toml'))) {
    $Manifest = (Resolve-Path -LiteralPath (Join-Path $Repo 'manifest.toml')).Path
  } elseif ($PSScriptRoot -and (Test-Path -LiteralPath (Join-Path (Split-Path -Parent $PSScriptRoot) 'manifest.toml'))) {
    $Manifest = (Resolve-Path -LiteralPath (Join-Path (Split-Path -Parent $PSScriptRoot) 'manifest.toml')).Path
  }
}
if (-not $Manifest) { Write-Output 'ERREUR : manifest.toml introuvable (-Manifest <chemin> ou -Repo <depot>).' ; exit 1 }
try { $mf = Read-Manifest -Path $Manifest }
catch { Write-Output ('ERREUR : ' + $_.Exception.Message); exit 1 }

# --- profil de surface : -Profile > $VIBE_PROFILE > $VibeHome/.vibe-profile > defaut desktop ---
if (-not $Profile) { $Profile = [string]$env:VIBE_PROFILE }
if (-not $Profile) {
  $pp = Join-Path $VibeHome '.vibe-profile'
  if (Test-Path -LiteralPath $pp) { $Profile = (Get-Content -LiteralPath $pp -Raw).Trim() }
}
if (-not $Profile) { $Profile = 'desktop' }
Write-Output ('Profil de surface : ' + $Profile + ' (pre : tout le depot ; post : entrees du profil uniquement)')

if ($Mode -eq 'Pre' -or $Mode -eq 'Both') {
  if (-not $Repo) {
    Write-Output 'PRE IGNORE : -Repo absent (donner le chemin du depot vibe-config)'
  } elseif (-not (Test-Path -LiteralPath $Repo)) {
    Write-Output ('ERREUR : depot introuvable : ' + $Repo)
    $script:failures++
  } else {
    Write-Output ('=== PRE : depot source (' + $Repo + ') ===')
    Check-File 'manifest.toml' $Manifest 2 1
    foreach ($rec in $mf.Files) {
      $n = Get-MfStr -Rec $rec -Key 'win'
      Check-File ('repo/' + $n) (Join-Path $Repo $n) (Get-MfInt -Rec $rec -Key 'ph_pre') (Get-MfInt -Rec $rec -Key 'moj')
    }
    foreach ($rec in $mf.Hooks) {
      $n = Get-MfStr -Rec $rec -Key 'name'
      Check-File ('repo/hooks/' + $n) (Join-Path $Repo ('hooks\' + $n)) (Get-MfInt -Rec $rec -Key 'ph_pre') (Get-MfInt -Rec $rec -Key 'moj')
    }
    $profDir = Join-Path $Repo 'profiles'
    if (Test-Path -LiteralPath $profDir) {
      foreach ($f in (Get-ChildItem -LiteralPath $profDir -Recurse -File)) {
        Check-File ('repo/' + $f.FullName.Substring($Repo.Length + 1)) $f.FullName 2 1
      }
    }
  }
}

if ($Mode -eq 'Post' -or $Mode -eq 'Both') {
  Write-Output ('=== POST : (' + $VibeHome + ') apres import (profil ' + $Profile + ') ===')
  foreach ($rec in $mf.Files) {
    $prof = Get-MfProfile -Rec $rec
    if ($prof -ne 'all' -and $prof -ne $Profile) { Write-Output ('SKIP (profile=' + $prof + ' != ' + $Profile + ') : ' + (Get-MfStr -Rec $rec -Key 'dest')); continue }
    $n = Get-MfStr -Rec $rec -Key 'dest'
    Check-File ('vibe/' + $n) (Join-Path $VibeHome $n) (Get-MfInt -Rec $rec -Key 'ph_post') (Get-MfInt -Rec $rec -Key 'moj')
  }
  foreach ($rec in $mf.Hooks) {
    $prof = Get-MfProfile -Rec $rec
    $n = Get-MfStr -Rec $rec -Key 'name'
    if ($prof -ne 'all' -and $prof -ne $Profile) { Write-Output ('SKIP (profile=' + $prof + ' != ' + $Profile + ') : hooks/' + $n); continue }
    Check-File ('vibe/hooks/' + $n) (Join-Path $VibeHome ('hooks\' + $n)) (Get-MfInt -Rec $rec -Key 'ph_post') (Get-MfInt -Rec $rec -Key 'moj')
  }
}

if ($script:failures -gt 0) {
  Write-Output ('RESULTAT : ' + $script:failures + ' fichier(s) en echec. Corriger avant de continuer (README, regles d encodage).')
  exit 1
}
Write-Output 'RESULTAT : tous les controles sont OK.'
exit 0
