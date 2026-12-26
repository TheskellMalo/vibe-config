#Requires -Version 5.1
param(
  [string]$CloneDir = 'C:\vibe-config',
  [string]$VibeHome = (Join-Path $env:USERPROFILE '.vibe'),
  [ValidateSet('all','desktop','cli','')]
  [string]$Profile = ''
)
# Importe la config portable du depot vibe-config dans ~/.vibe (Windows).
# Pendant de scripts/import-vibe-config.sh : memes fichiers pilotes par manifest.toml,
# filtre par profil de surface (-Profile > $VIBE_PROFILE > ~/.vibe/.vibe-profile > "desktop").
# Le choix retenu est persiste dans $VibeHome/.vibe-profile. "web" est refuse (profil serveur).
# Durci 2026-12-14 : apres copie, valide la config (scripts/validate-vibe-config.sh
# via WSL) ; en cas d'echec, restaure les *.pre-import.bak et sort en erreur.
$ErrorActionPreference = 'Stop'
$userProfilePath = $env:USERPROFILE
$profileEsc = $userProfilePath.Replace('\\', '\\\\')
$profileFwd = $userProfilePath.Replace('\\', '/')
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

if (-not $Profile) { $Profile = [string]$env:VIBE_PROFILE }
if (-not $Profile) {
  $pp = Join-Path $VibeHome '.vibe-profile'
  if (Test-Path -LiteralPath $pp) { $Profile = (Get-Content -LiteralPath $pp -Raw).Trim() }
}
if (-not $Profile) { $Profile = 'desktop' }
if ($Profile -notin @('all','desktop','cli')) { Write-Error "Profil inconnu : $Profile (attendu : all|desktop|cli ; web = serveur, jamais importe en local)"; exit 1 }
Write-Output "Profil de surface retenu : $Profile"

# --- manifest.toml : source unique de verite (parseur simple PS 5.1, sans dependance) ---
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
  if ($version -ne 1) { throw ($Source + ' : version non supportee ou absente') }
  if ($files.Count -eq 0) { throw ($Source + ' : aucune section [[file]]') }
  return [pscustomobject]@{ Version = $version; Files = @($files); Hooks = @($hooks); Dirs = @($dirs) }
}
$manifestPath = Join-Path $CloneDir 'manifest.toml'
if (-not (Test-Path -LiteralPath $manifestPath)) { Write-Error "manifest.toml introuvable : $manifestPath (clone incomplet ?)"; exit 1 }
$mf = ConvertFrom-ManifestText -Text ([IO.File]::ReadAllText($manifestPath, $utf8NoBom)) -Source $manifestPath

function UnTemplate([string]$txt) {
  return $txt.Replace('__USERPROFILE_ESC__', $profileEsc).Replace('__USERPROFILE__', $userProfilePath).Replace('__USERPROFILE_FWD__', $profileFwd)
}
function Get-MfStr { param($Rec, [string]$Key) return [string]$Rec[$Key] }
function Get-MfInt { param($Rec, [string]$Key) if ($Rec.ContainsKey($Key)) { return [int]$Rec[$Key] } return 0 }
function Get-MfProfile { param($Rec) if ($Rec.ContainsKey('profile')) { return [string]$Rec['profile'] } return 'all' }

function Copy-Item-Templated([string]$src, [string]$dest, [int]$tpl) {
  # PS 5.1 : Get-Content lit en ANSI et Set-Content -Encoding utf8 ecrit AVEC BOM.
  # -> lecture/ecriture .NET en UTF-8 SANS BOM (sinon verify-import post echoue :
  #    BOM rejete par tomllib + mojibake cp1252 sur les accents).
  if (-not (Test-Path -LiteralPath $src)) { Write-Error "fichier source absent : $src (clone incomplet ?)"; exit 1 }
  $txt = [System.IO.File]::ReadAllText($src, $utf8NoBom)
  if ($tpl -eq 1) { $txt = UnTemplate $txt }
  $dir = Split-Path $dest -Parent
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
  if ((Test-Path $dest) -and -not (Test-Path ($dest + '.pre-import.bak'))) { Copy-Item $dest ($dest + '.pre-import.bak') }
  [System.IO.File]::WriteAllText($dest, $txt, $utf8NoBom)
}

# Fichiers top-level pilotes par le manifest, filtres par profil de surface
foreach ($rec in $mf.Files) {
  $prof = Get-MfProfile -Rec $rec
  if ($prof -ne 'all' -and $prof -ne $Profile) { Write-Output ("SKIP (profile=" + $prof + " != " + $Profile + ") : " + (Get-MfStr -Rec $rec -Key 'dest')); continue }
  $src = Join-Path $CloneDir (Get-MfStr -Rec $rec -Key 'win')
  # variante WSL de hooks.toml : uniquement en profil desktop quand wsl.exe est present
  if ((Get-MfStr -Rec $rec -Key 'dest') -eq 'hooks.toml' -and $Profile -eq 'desktop' -and (Get-Command 'wsl.exe' -ErrorAction SilentlyContinue)) {
    $wslSrc = Join-Path $CloneDir 'profiles\desktop\hooks-windows-wsl.toml'
    if (Test-Path -LiteralPath $wslSrc) { $src = $wslSrc }
  }
  Copy-Item-Templated $src (Join-Path $VibeHome (Get-MfStr -Rec $rec -Key 'dest')) (Get-MfInt -Rec $rec -Key 'tpl')
}

# hooks/ top-level files (tous, profil all)
$hooksDir = Join-Path $CloneDir 'hooks'
if (Test-Path -LiteralPath $hooksDir) {
  foreach ($f in (Get-ChildItem $hooksDir -File)) {
    Copy-Item-Templated $f.FullName (Join-Path $VibeHome ('hooks\' + $f.Name)) 0
  }
}

# Repertoires du manifest, filtres par profil
foreach ($rec in $mf.Dirs) {
  $prof = Get-MfProfile -Rec $rec
  $rel = Get-MfStr -Rec $rec -Key 'path'
  if ($prof -ne 'all' -and $prof -ne $Profile) { Write-Output ("SKIP (profile=" + $prof + " != " + $Profile + ") : " + $rel); continue }
  $src = Join-Path $CloneDir ($rel -replace '/', '\')
  $dst = Join-Path $VibeHome ($rel -replace '/', '\')
  if (Test-Path $src) {
    if (-not (Test-Path $dst)) { New-Item -ItemType Directory -Path $dst -Force | Out-Null }
    Copy-Item (Join-Path $src '*') -Destination $dst -Recurse -Force
  }
}

# Persiste le profil de surface pour les imports suivants
if (-not (Test-Path $VibeHome)) { New-Item -ItemType Directory -Path $VibeHome -Force | Out-Null }
[IO.File]::WriteAllText((Join-Path $VibeHome '.vibe-profile'), $Profile + "`n", $utf8NoBom)

# --- validation post-import : bloque toute regression de schema ---
$validator = Join-Path $VibeHome 'scripts\validate-vibe-config.sh'
$exit = $null
if (Get-Command 'wsl.exe' -ErrorAction SilentlyContinue) {
  $wslValidator = ($validator -replace '^([A-Za-z]):', { param($m) '/mnt/' + $m[1].ToLower() }) -replace '\\', '/'
  $proc = Start-Process -FilePath 'wsl.exe' -ArgumentList @('-d', 'Ubuntu', 'bash', $wslValidator) -Wait -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\validate-vibe-config.out" -RedirectStandardError "$env:TEMP\validate-vibe-config.err"
  Write-Output (Get-Content "$env:TEMP\validate-vibe-config.out" -ErrorAction SilentlyContinue)
  $exit = $proc.ExitCode
} elseif (Test-Path $validator) {
  $proc = Start-Process -FilePath 'bash' -ArgumentList @($validator) -Wait -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\validate-vibe-config.out" -RedirectStandardError "$env:TEMP\validate-vibe-config.err"
  Write-Output (Get-Content "$env:TEMP\validate-vibe-config.out" -ErrorAction SilentlyContinue)
  $exit = $proc.ExitCode
} else {
  Write-Warning "Validateur absent ($validator) : validation post-import ignoree."
}
if ($exit -ne $null -and $exit -ne 0) {
  Write-Error "Validation post-import ECHOUEE : restauration des backups *.pre-import.bak"
  Get-ChildItem -Path $VibeHome -Filter '*.pre-import.bak' -Recurse | ForEach-Object {
    $dest = $_.FullName -replace '\.pre-import\.bak$', ''
    Copy-Item $_.FullName $dest -Force
    Write-Output "restaure: $dest"
  }
  exit 1
}
Write-Output "Import termine dans $VibeHome (profil: $Profile, backups: *.pre-import.bak, validation: OK). Lance Vibe ou /reload."
