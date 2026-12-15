param(
  [string]$CloneDir = 'C:\vibe-config',
  [string]$VibeHome = (Join-Path $env:USERPROFILE '.vibe')
)
# Importe la config portable du depot vibe-config dans ~/.vibe.
# Durci 2026-12-14 : apres copie, valide la config (scripts/validate-vibe-config.sh
# via WSL) ; en cas d'echec, restaure les *.pre-import.bak et sort en erreur.
$ErrorActionPreference = 'Stop'
$profile = $env:USERPROFILE
$profileEsc = $profile.Replace('\', '\\')
$profileFwd = $profile.Replace('\', '/')

function UnTemplate([string]$txt) {
  return $txt.Replace('__USERPROFILE_ESC__', $profileEsc).Replace('__USERPROFILE__', $profile).Replace('__USERPROFILE_FWD__', $profileFwd)
}

function Copy-Item-Templated([string]$src, [string]$dest) {
  # PS 5.1 : Get-Content lit en ANSI et Set-Content -Encoding utf8 ecrit AVEC BOM.
  # -> lecture/ecriture .NET en UTF-8 SANS BOM (sinon verify-import post echoue :
  #    BOM rejete par tomllib + mojibake cp1252 sur les accents).
  $utf8NoBom = [System.Text.UTF8Encoding]::new($false)
  $txt = [System.IO.File]::ReadAllText($src, $utf8NoBom)
  $txt = UnTemplate $txt
  $dir = Split-Path $dest -Parent
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
  if ((Test-Path $dest) -and -not (Test-Path ($dest + '.pre-import.bak'))) { Copy-Item $dest ($dest + '.pre-import.bak') }
  [System.IO.File]::WriteAllText($dest, $txt, $utf8NoBom)
}

$items = @('config.toml', 'ui_startup_config.json', 'trusted_folders.toml', 'AGENTS.md')
foreach ($it in $items) { Copy-Item-Templated (Join-Path $CloneDir $it) (Join-Path $VibeHome $it) }

# hooks.toml : variante WSL si wsl.exe present, sinon variante Windows native
$hooksSrc = Join-Path $CloneDir 'hooks.toml'
if (Get-Command 'wsl.exe' -ErrorAction SilentlyContinue) { $hooksSrc = Join-Path $CloneDir 'hooks-windows-wsl.toml' }
Copy-Item-Templated $hooksSrc (Join-Path $VibeHome 'hooks.toml')
Copy-Item-Templated (Join-Path $CloneDir 'hooks-windows-wsl.toml') (Join-Path $VibeHome 'hooks-windows-wsl.toml')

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

# --- validation post-import : bloque toute regression de schema ---
# Sur Windows+WSL : lance scripts/validate-vibe-config.sh via wsl. Sans WSL (ou Linux/macOS
# avec import-vibe-config.sh), le validateur se lance en direct si dispo.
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
Write-Output "Import termine dans $VibeHome (backups: *.pre-import.bak, validation: OK). Lance Vibe ou /reload."
