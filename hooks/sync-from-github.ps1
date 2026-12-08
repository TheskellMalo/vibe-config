# sync-from-github.ps1 â€” recharge le depot GitHub TheskellMalo/vibe-token-optimization
# dans le dossier local du hook (par defaut ~/.vibe/hooks/vibe-token-optimization),
# et copie patterns.txt a cote du hook pour que token-optimization.ps1 l'utilise.
#
# Usage :  powershell -NoProfile -ExecutionPolicy Bypass -File sync-from-github.ps1 [-Dest <chemin>]
# Sans git : passe par l'API GitHub (liste des fichiers) + raw.githubusercontent.com.

param(
  [string]$Dest = (Join-Path $PSScriptRoot 'vibe-token-optimization'),
  [string]$HookDir = $PSScriptRoot
)

$repoOwner  = 'TheskellMalo'
$repoName   = 'vibe-token-optimization'
$repoBranch = 'main'
# Depot potentiellement prive : utiliser GITHUB_MCP_PAT / GITHUB_TOKEN si present.
$headers = @{ 'User-Agent' = 'vibe-token-optimization-hook' }
if ($env:GITHUB_MCP_PAT) { $headers['Authorization'] = 'Bearer ' + $env:GITHUB_MCP_PAT }
elseif ($env:GITHUB_TOKEN) { $headers['Authorization'] = 'Bearer ' + $env:GITHUB_TOKEN }

Write-Host "Rechargement du depot https://github.com/$repoOwner/$repoName ($repoBranch) -> $Dest"

try {
  $treeApi = "https://api.github.com/repos/$repoOwner/$repoName/git/trees/${repoBranch}?recursive=1"
  $tree = Invoke-RestMethod -Uri $treeApi -Headers $headers -TimeoutSec 15 -ErrorAction Stop
  if ($tree.truncated) { Write-Warning "L'arbre GitHub est tronque (>1000 fichiers) : sync partiel." }

  $n = 0
  foreach ($item in $tree.tree) {
    if ($item.type -ne 'blob') { continue }
    $targetFile = Join-Path $Dest ($item.path -replace '/', '\')
    $dir = Split-Path $targetFile -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $url = "https://raw.githubusercontent.com/$repoOwner/$repoName/$repoBranch/$($item.path)"
    try {
      $content = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 15 -Headers $headers -ErrorAction Stop
      $content.Content | Set-Content -Path $targetFile -Encoding UTF8 -NoNewline
      $n++
    } catch {
      Write-Warning "Echec du telechargement de $($item.path) : $($_.Exception.Message)"
    }
  }
  Write-Host "$n fichiers synchronises."

  # Copie patterns.txt a cote du hook pour usage immediat
  $patternsSrc = Join-Path $Dest 'patterns.txt'
  if (Test-Path $patternsSrc) {
    Copy-Item $patternsSrc (Join-Path $HookDir 'patterns.txt') -Force
    Write-Host "patterns.txt copie dans $HookDir"
  }
  # Invalide le cache distant pour forcer le prochain rechargement depuis le depot a jour
  $cacheFile = Join-Path (Join-Path $HookDir 'cache') 'patterns.remote.txt'
  if (Test-Path $cacheFile) { Remove-Item $cacheFile -Force }
} catch {
  Write-Warning "Sync impossible (offline ?) : $($_.Exception.Message). Le hook utilisera son cache local."
}
