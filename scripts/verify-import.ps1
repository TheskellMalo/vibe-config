param(
  [string]$Repo = '',
  [string]$VibeHome = (Join-Path $env:USERPROFILE '.vibe'),
  [ValidateSet('Pre','Post','Both')]
  [string]$Mode = 'Both'
)
# verify-import.ps1 - Verifie l'encodage de vibe-config avant (Pre : depot source) et apres (Post : ~/.vibe) import.
# Regles : UTF-8 sans BOM, UTF-8 strict, placeholders __USERPROFILE* attendus dans
# config.toml et hooks.toml du depot (optionnels dans hooks/*), interdits dans ~/.vibe apres
# import, aucun mojibake cp1252 (accents double-encodes).
# ui_startup_config.json est exempte du controle mojibake : cache UI regenere par l'app.
# Usage :
#   powershell -NoProfile -ExecutionPolicy Bypass -File scripts/verify-import.ps1 -Repo C:\vibe-config -Mode Both
#   powershell -NoProfile -ExecutionPolicy Bypass -File scripts/verify-import.ps1 -Mode Post
# Sortie : une ligne OK/FAIL par fichier + resume ; exit 0 si tout est OK, 1 sinon.
$ErrorActionPreference = 'Continue'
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

$script:failures = 0

function Check-File([string]$label, [string]$path, [int]$phExpected, [int]$checkMojibake) {
  if (-not (Test-Path $path)) { Write-Output ("FAIL {0} : ABSENT ({1})" -f $label, $path); $script:failures++; return }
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
}

if ($Mode -eq 'Pre' -or $Mode -eq 'Both') {
  if (-not $Repo) {
    Write-Output 'PRE IGNORE : -Repo absent (donner le chemin du depot vibe-config)'
  } else {
    Write-Output ('=== PRE : depot source (' + $Repo + ') ===')
    Check-File 'repo/AGENTS.md'              (Join-Path $Repo 'AGENTS.md')              0 1
    Check-File 'repo/config.toml'            (Join-Path $Repo 'config.toml')            1 1
    Check-File 'repo/hooks.toml'             (Join-Path $Repo 'hooks.toml')             1 1
    Check-File 'repo/ui_startup_config.json' (Join-Path $Repo 'ui_startup_config.json')  0 0
    Check-File 'repo/trusted_folders.toml'   (Join-Path $Repo 'trusted_folders.toml')   0 1
    foreach ($f in @('patterns.txt','token-optimization.ps1','token-optimization.md','token-optimization.sh','README.md')) {
      Check-File ('repo/hooks/' + $f) (Join-Path $Repo ('hooks\' + $f)) 2 1
    }
  }
}

if ($Mode -eq 'Post' -or $Mode -eq 'Both') {
  Write-Output ('=== POST : (' + $VibeHome + ') apres import ===')
  Check-File 'vibe/AGENTS.md'              (Join-Path $VibeHome 'AGENTS.md')              0 1
  Check-File 'vibe/config.toml'           (Join-Path $VibeHome 'config.toml')            0 1
  Check-File 'vibe/hooks.toml'            (Join-Path $VibeHome 'hooks.toml')             0 1
  Check-File 'vibe/ui_startup_config.json'(Join-Path $VibeHome 'ui_startup_config.json')  0 0
  Check-File 'vibe/trusted_folders.toml'  (Join-Path $VibeHome 'trusted_folders.toml')    0 1
  foreach ($f in @('patterns.txt','token-optimization.ps1','token-optimization.md','token-optimization.sh','README.md')) {
    Check-File ('vibe/hooks/' + $f) (Join-Path $VibeHome ('hooks\' + $f)) 0 1
  }
}

if ($script:failures -gt 0) {
  Write-Output ('RESULTAT : ' + $script:failures + ' fichier(s) en echec. Corriger avant de continuer (README, regles d encodage).')
  exit 1
}
Write-Output 'RESULTAT : tous les controles sont OK.'
exit 0
