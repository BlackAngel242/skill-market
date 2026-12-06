$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$cli = Join-Path $root 'cli/market.ps1'
$installer = Join-Path $root 'scripts/install-windows.ps1'
$engine = (Get-Process -Id $PID).Path
$testRoot = Join-Path ([IO.Path]::GetTempPath()) ('market-v2-' + [guid]::NewGuid().ToString('N'))

$oldUser = $env:USERPROFILE; $oldHome = $env:HOME; $oldMarket = $env:MARKET_HOME; $oldTool = $env:MARKET_TOOL
$env:USERPROFILE = Join-Path $testRoot 'profile'
$env:HOME = $env:USERPROFILE
$env:MARKET_HOME = Join-Path $testRoot 'market'
$env:MARKET_TOOL = ''

function Invoke-Market([string[]]$MarketArgs, [int]$Expected = 0) {
  $previous = $ErrorActionPreference
  try {
    $ErrorActionPreference = 'Continue'
    $out = & $engine -NoProfile -ExecutionPolicy Bypass -File $cli @MarketArgs 2>&1 | Out-String
    $code = $LASTEXITCODE
  } finally {
    $ErrorActionPreference = $previous
  }
  if ($null -eq $code -or $code -ne $Expected) {
    throw "Commande ($($MarketArgs -join ' ')) : code $code attendu $Expected ; $out"
  }
  return $out
}

try {
  New-Item -ItemType Directory -Path $env:USERPROFILE, $env:MARKET_HOME -Force | Out-Null

  # 1. Alias clients modernes (antigravity, agy, opencode) -> .agents/skills
  $agDir = Join-Path $env:USERPROFILE '.agents/skills/demo-alias'
  New-Item -ItemType Directory -Path $agDir -Force | Out-Null
  '{"name":"demo-alias","version":"1.0.0","installed_at":"2026-12-06"}' | Set-Content -LiteralPath (Join-Path $agDir 'installed.json') -Encoding UTF8
  foreach ($alias in @('antigravity', 'agy', 'opencode')) {
    $out = Invoke-Market @('installed', '--tool', $alias)
    if ($out -notmatch 'demo-alias 1\.0\.0') { throw "Alias --tool $alias ne lit pas .agents/skills : $out" }
  }

  # 2. Auto-detection (--tool auto) : .agents existe -> selectionne .agents/skills
  $autoOut = Invoke-Market @('installed', '--tool', 'auto')
  if ($autoOut -notmatch 'Client auto-détecté' -or $autoOut -notmatch 'demo-alias 1\.0\.0') {
    throw "--tool auto n'a pas détecté .agents/skills : $autoOut"
  }

  # 3. Auto-detection fallback sur .claude quand .agents est absent
  Remove-Item -LiteralPath (Join-Path $env:USERPROFILE '.agents') -Recurse -Force
  $clDir = Join-Path $env:USERPROFILE '.claude/skills/demo-claude'
  New-Item -ItemType Directory -Path $clDir -Force | Out-Null
  '{"name":"demo-claude","version":"1.0.0","installed_at":"2026-12-06"}' | Set-Content -LiteralPath (Join-Path $clDir 'installed.json') -Encoding UTF8
  $autoClaude = Invoke-Market @('installed', '--tool', 'auto')
  if ($autoClaude -notmatch 'demo-claude 1\.0\.0') {
    throw "--tool auto n'a pas basculé sur .claude/skills : $autoClaude"
  }

  # 4. doctor --all-clients detecte un skill non suivi (style npx skills) et renvoie code 1
  $npxSkill = Join-Path $env:USERPROFILE '.agents/skills/untracked-npx'
  New-Item -ItemType Directory -Path $npxSkill -Force | Out-Null
  '{"name":"untracked-npx","version":"1.0.0","requires":{"bins":[]}}' | Set-Content -LiteralPath (Join-Path $npxSkill 'skill.json') -Encoding UTF8
  $docDriver = Join-Path $testRoot 'doctor-driver.ps1'
  @'
param($Cli)
function Invoke-RestMethod {
  param($Uri)
  return [pscustomobject]@{
    skills = @([pscustomobject]@{ name = 'demo-claude'; version = '1.0.0'; path = 'skills/demo-claude' })
  }
}
. $Cli -Command doctor -Arg1 '--all-clients'
exit $LASTEXITCODE
'@ | Set-Content -LiteralPath $docDriver -Encoding UTF8
  $previous = $ErrorActionPreference
  try { $ErrorActionPreference = 'Continue'; $docOut = & $engine -NoProfile -ExecutionPolicy Bypass -File $docDriver $cli 2>&1 | Out-String; $docCode = $LASTEXITCODE }
  finally { $ErrorActionPreference = $previous }
  if ($docCode -ne 1 -or $docOut -notmatch 'untracked-npx : non suivi') {
    throw "doctor --all-clients inattendu (code=$docCode) : $docOut"
  }

  # 5. Multi-skill install + --pack + packs (pilote mock sans reseau)
  $packDriver = Join-Path $testRoot 'pack-driver.ps1'
  @'
param($Cli)
. $Cli -Command help | Out-Null
function Get-RawIndex {
  return [pscustomobject]@{
    skills = @(
      [pscustomobject]@{ name = 'alpha'; version = '1.0.0'; path = 'skills/alpha'; description = 'Skill A' },
      [pscustomobject]@{ name = 'beta'; version = '2.0.0'; path = 'skills/beta'; description = 'Skill B' }
    )
    packs = [pscustomobject]@{
      starter = [pscustomobject]@{ description = 'Pack test'; skills = @('alpha', 'beta') }
    }
  }
}
function Get-SkillFiles($RepoPath, $Dest) {
  $n = Split-Path -Leaf $RepoPath
  $v = if ($n -eq 'alpha') { '1.0.0' } else { '2.0.0' }
  New-Item -ItemType Directory -Path $Dest -Force | Out-Null
  ('{"name":"' + $n + '","version":"' + $v + '","requires":{"bins":[]}}') | Set-Content -LiteralPath (Join-Path $Dest 'skill.json') -Encoding UTF8
  'contenu' | Set-Content -LiteralPath (Join-Path $Dest 'SKILL.md') -Encoding UTF8
}
$packs = Get-Packs
foreach ($sn in @($packs.starter.skills)) { Install-Skill $sn $false }
if (-not (Test-Path (Join-Path $SkillsDir 'alpha\installed.json'))) { throw 'alpha manquant' }
if (-not (Test-Path (Join-Path $SkillsDir 'beta\installed.json'))) { throw 'beta manquant' }
# Verifier UTF-8 sans BOM sur installed.json
$bytes = [IO.File]::ReadAllBytes((Join-Path $SkillsDir 'alpha\installed.json'))
if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
  throw 'installed.json ne doit pas contenir de BOM UTF-8'
}
Write-Output 'PACK-OK'
'@ | Set-Content -LiteralPath $packDriver -Encoding UTF8
  $packOut = & $engine -NoProfile -ExecutionPolicy Bypass -File $packDriver $cli | Out-String
  if ($LASTEXITCODE -ne 0 -or $packOut -notmatch 'PACK-OK') { throw "Échec test pack/UTF-8 : $packOut" }

  # 6. Refus d'un pack inexistant (mode CLI complet)
  $badPackOut = Invoke-Market @('install', '--pack', 'pack-inexistant-xyz') 1
  if ($badPackOut -notmatch 'Pack inconnu') { throw "Pack inconnu mal géré : $badPackOut" }

  # 7. clean-backups --keep 2 conserve les 2 plus recents et supprime les anciens
  $bkDir = Join-Path $env:MARKET_HOME 'backup'
  New-Item -ItemType Directory -Path $bkDir -Force | Out-Null
  $names = @(
    'fixit-2.0.0-20261101010101-aaa',
    'fixit-2.1.0-20261102010101-bbb',
    'fixit-2.2.0-20261103010101-ccc',
    'fixit-2.3.0-20261104010101-ddd'
  )
  for ($i = 0; $i -lt $names.Count; $i++) {
    $p = Join-Path $bkDir $names[$i]
    New-Item -ItemType Directory -Path $p -Force | Out-Null
    (Get-Item -LiteralPath $p).LastWriteTimeUtc = (Get-Date).ToUniversalTime().AddDays($i - 10)
  }
  $cleanOut = Invoke-Market @('clean-backups', '--keep', '2')
  $left = @(Get-ChildItem -LiteralPath $bkDir -Directory | Sort-Object Name)
  if ($left.Count -ne 2 -or $cleanOut -notmatch 'Sauvegardes supprimées : 2') {
    throw "clean-backups incorrect (restant=$($left.Count)) : $cleanOut"
  }

  # 8. Installateur guide Windows : modes -Tool native et -Tool chatgpt en -DryRun
  $previous = $ErrorActionPreference
  try {
    $ErrorActionPreference = 'Continue'
    $natOut = & $engine -NoProfile -ExecutionPolicy Bypass -File $installer -Tool native -Pack quality -DryRun -Yes 2>&1 | Out-String
    $natCode = $LASTEXITCODE
    $gptOut = & $engine -NoProfile -ExecutionPolicy Bypass -File $installer -Tool chatgpt -DryRun -Yes 2>&1 | Out-String
    $gptCode = $LASTEXITCODE
  } finally { $ErrorActionPreference = $previous }
  if ($natCode -ne 0 -or $natOut -notmatch '--pack quality --tool auto') { throw "install-windows native DryRun échoué : $natOut" }
  if ($gptCode -ne 0 -or $gptOut -notmatch 'simulation') { throw "install-windows chatgpt DryRun échoué : $gptOut" }

  Write-Output 'OK: v2 CLI (alias, auto-detect, doctor --all-clients, packs, UTF-8, clean-backups, installateur natif).'
} finally {
  $env:USERPROFILE = $oldUser; $env:HOME = $oldHome; $env:MARKET_HOME = $oldMarket; $env:MARKET_TOOL = $oldTool
  if (Test-Path -LiteralPath $testRoot) { Remove-Item -LiteralPath $testRoot -Recurse -Force }
}
