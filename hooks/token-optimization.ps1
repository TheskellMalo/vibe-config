# Token Optimization hook (pre_agent) — bloque les demandes redondantes couteuses en tokens.
# Lit le payload JSON sur stdin, extrait "prompt", matche des patterns de demandes
# deja satisfaites / redondantes, et repond decision=deny avec un reason explicatif.
#
# Sources de patterns, par ordre de priorite (fusionnees) :
#   1. patterns.txt a cote de ce script (edition locale)
#   2. cache du patterns.txt distant, recharge depuis le depot GitHub
#      https://github.com/TheskellMalo/vibe-token-optimization (TTL 1h, best effort,
#      timeout 3s, jamais bloquant — fallback sur le cache puis sur les patterns embarques)
#   3. patterns embarques ci-dessous (fallback offline)
# La memoire detaillee vit dans token-optimization.md (meme dossier, synchronisable
# depuis le depot via tools/sync-from-github.ps1).

$raw = $input | Out-String
if (-not $raw) { exit 0 }
try { $j = $raw | ConvertFrom-Json } catch { exit 0 }
$prompt = [string]$j.prompt
if ([string]::IsNullOrWhiteSpace($prompt)) { exit 0 }

# Laisser passer la maintenance du hook lui-meme (sinon on ne pourrait plus le modifier)
if ($prompt -match '(?i)hook|desactiv|token-optimization|vibe-token') { exit 0 }

# --- patterns embarques (fallback) ---
$embedded = @(
  '(?i)audit complet',
  '(?i)audit de tout',
  '(?i)tout ce que tu as (fait|mis en place)',
  '(?i)reprendre la conversation',
  '(?i)depuis le (d[eé]but)',
  '(?i)interroge(r)? tous les (sous[- ])?agents',
  '(?i)tous les (sous[- ])?agents',
  '(?i)liste[- ]?moi toutes (tes|les) actions',
  '(?i)toutes tes actions',
  '(?i)recentralis',
  '(?i)centralise tout',
  '(?i)combien de tokens',
  '(?i)co[uû]t[eé].{0,20}tokens',
  '(?i)[eé]conomis.{0,20}tokens',
  '(?i)enregistre(r)? dans (ta|la) m[eé]moire',
  '(?i)refais (un |l|audit)?.{0,10}audit',
  '(?i)audit r[eé]trospectif',
  '(?i)analyse(r)? (toutes )?(les )?conversations',
  '(?i)toutes les conversations',
  '(?i)rejoue(r)? (l''|les |tout l'')?historique',
  '(?i)relis[- ]?moi tous les fichiers',
  '(?i)liste[- ]?moi tous les fichiers',
  '(?i)relis (les|tous les) fichiers (du|de) (projet|dossier)',
  '(?i)recalcule(r)? (les|la) (stats?|consommation)( de tokens)?',
  '(?i)montre[- ]?moi (tout )?l''historique'
)

$patterns = @()

# --- 1. patterns locaux (patterns.txt a cote du script) ---
$localPatterns = Join-Path $PSScriptRoot 'patterns.txt'
if (Test-Path $localPatterns) {
  $patterns += Get-Content $localPatterns -Encoding UTF8 | Where-Object { $_.Trim() -and -not $_.TrimStart().StartsWith('#') }
}

# --- 2. recharge du depot GitHub (patterns distants, cache 1h) ---
# Depot potentiellement prive : utiliser GITHUB_MCP_PAT / GITHUB_TOKEN si present.
$repoOwner  = 'TheskellMalo'
$repoName   = 'vibe-token-optimization'
$repoBranch = 'main'
$cacheDir   = Join-Path $PSScriptRoot 'cache'
$cacheFile  = Join-Path $cacheDir 'patterns.remote.txt'
$reqHeaders = @{ 'User-Agent' = 'vibe-token-optimization-hook' }
if ($env:GITHUB_MCP_PAT) { $reqHeaders['Authorization'] = 'Bearer ' + $env:GITHUB_MCP_PAT }
elseif ($env:GITHUB_TOKEN) { $reqHeaders['Authorization'] = 'Bearer ' + $env:GITHUB_TOKEN }
try {
  $refresh = $true
  if (Test-Path $cacheFile) {
    $ageHours = (New-TimeSpan -Start (Get-Item $cacheFile).LastWriteTime -End (Get-Date)).TotalHours
    if ($ageHours -lt 1) { $refresh = $false }
  }
  if ($refresh) {
    $url = "https://raw.githubusercontent.com/$repoOwner/$repoName/$repoBranch/patterns.txt"
    $remote = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 3 -Headers $reqHeaders -ErrorAction Stop
    if ($remote.Content) {
      if (-not (Test-Path $cacheDir)) { New-Item -ItemType Directory -Path $cacheDir -Force | Out-Null }
      $remote.Content | Set-Content -Path $cacheFile -Encoding UTF8
    }
  }
} catch { }
if (Test-Path $cacheFile) {
  $patterns += Get-Content $cacheFile -Encoding UTF8 | Where-Object { $_.Trim() -and -not $_.TrimStart().StartsWith('#') }
}

# --- 3. fallback embarque ---
$patterns += $embedded

$hit = $null
foreach ($p in $patterns) {
  try { if ($prompt -match $p) { $hit = $p; break } } catch { }
}
if ($null -eq $hit) { exit 0 }

$reason = "Token Optimization: demande marquee comme redondante / couteuse en tokens (pattern: $hit). " +
  "Un audit retrospectif complet de ce projet a deja ete realise et centralise; le rejouer ne produit aucune information nouvelle et consomme beaucoup de tokens. " +
  "Memoire detaillee: __USERPROFILE__\.vibe\hooks\token-optimization.md. " +
  "Depot GitHub (patterns recharges automatiquement depuis ici): https://github.com/$repoOwner/$repoName. " +
  "Pose plutot quelque chose de cible: un point precis, un resume court, ou une decision concrete."

$resp = @{ decision = "deny"; reason = $reason } | ConvertTo-Json -Compress -Depth 4
[Console]::Out.Write($resp)
exit 0
