#Requires -Version 5.1
<#
Installateur guidé de Skill Market (Windows). Il ne modifie jamais le compte ChatGPT.
Modes :
  - agents  : assistant interactif `npx skills add` (liste à cocher multi-agents ; repli natif possible sans Node.js).
  - native  : installation directe via `cli/market.ps1` sans Node.js ni Python, avec auto-détection du client et packs curatés.
  - chatgpt : génère les ZIP localement (si Python + dépôt présents) ou télécharge les ZIP de la dernière release GitHub.
#>
[CmdletBinding()]
param(
  [ValidateSet('','agents','native','chatgpt')][string]$Tool = '',
  [string]$Pack = '',
  [switch]$DryRun,
  [switch]$Yes
)
$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
$NativeCli = Join-Path $RepoRoot 'cli\market.ps1'

function Node-Version {
  $cmd = Get-Command node -ErrorAction SilentlyContinue
  if (-not $cmd) { return 0 }
  try { if ((& node --version) -match '^v(\d+)\.') { return [int]$Matches[1] } }
  catch {}
  return 0
}
function Confirm-Action([string]$message) {
  if ($Yes) { return $true }
  return (Read-Host "$message (o/N)") -match '^(?i:o|oui|y|yes)$'
}
function Python-Command {
  if (Get-Command py -ErrorAction SilentlyContinue) { return @{ Exe = 'py'; Args = @('-3') } }
  if (Get-Command python -ErrorAction SilentlyContinue) { return @{ Exe = 'python'; Args = @() } }
  return $null
}

function Invoke-NativeInstall([string]$SelectedPack) {
  if (-not (Test-Path -LiteralPath $NativeCli -PathType Leaf)) {
    throw "CLI natif introuvable : $NativeCli. Télécharge cli/market.ps1 depuis GitHub."
  }
  if (-not $SelectedPack) {
    Write-Host ''
    Write-Host 'Choisis un pack curaté (ou tape le nom d''un skill précis) :' -ForegroundColor Cyan
    Write-Host '  1. quality       (prd-table-ronde + fixit) — recommandé'
    Write-Host '  2. repo-hygiene  (wassup + collect + secretscan + merge-gate)'
    Write-Host '  3. design-ui     (afficheux + uxfix + fixit)'
    Write-Host '  4. video-starter (explainer-storyboard + motion-launch + motion-sound + fixit)'
    $pChoice = if ($Yes) { '1' } else { Read-Host 'Ton choix [1]' }
    switch ($pChoice) {
      '' { $SelectedPack = 'quality' }
      '1' { $SelectedPack = 'quality' }
      '2' { $SelectedPack = 'repo-hygiene' }
      '3' { $SelectedPack = 'design-ui' }
      '4' { $SelectedPack = 'video-starter' }
      default { $SelectedPack = $pChoice.Trim() }
    }
  }
  $knownPacks = @('quality','repo-hygiene','design-ui','video-starter')
  if ($DryRun) {
    if ($knownPacks -contains $SelectedPack) {
      Write-Host "[simulation] market.ps1 install --pack $SelectedPack --tool auto"
    } else {
      Write-Host "[simulation] market.ps1 install $SelectedPack --tool auto"
    }
    return
  }
  $cliArgs = @('install')
  if ($knownPacks -contains $SelectedPack) { $cliArgs += @('--pack', $SelectedPack) }
  else { $cliArgs += $SelectedPack }
  $cliArgs += @('--tool', 'auto')
  if ($Yes) { $cliArgs += '-y' }
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $NativeCli @cliArgs
  if ($LASTEXITCODE -ne 0) { throw "L'installation native a échoué ($LASTEXITCODE)." }
}

try {
  Write-Host '=== Skill Market — installateur guidé ===' -ForegroundColor Cyan
  if (-not $Tool) {
    Write-Host '1. Agents locaux via npx skills : liste à cocher multi-agents (Claude, Codex, Cursor, Antigravity...)'
    Write-Host '2. Installation rapide SANS Node.js (natif Windows : packs curatés + vérification des outils)'
    Write-Host '3. ChatGPT (préparer ou télécharger les ZIP à importer)'
    $choice = Read-Host 'Votre choix [1]'
    $Tool = switch ($choice) {
      '2' { 'native' }
      '3' { 'chatgpt' }
      default { 'agents' }
    }
  }

  if ($Tool -eq 'native') {
    Invoke-NativeInstall $Pack
    Write-Host 'Terminé. Relance ou actualise ton client IA pour charger les skills.' -ForegroundColor Green
    exit 0
  }

  if ($Tool -eq 'chatgpt') {
    Write-Host "ChatGPT : le compte n'est pas modifié automatiquement." -ForegroundColor Yellow
    $py = Python-Command
    $builder = Join-Path $PSScriptRoot 'build-chatgpt.py'
    if ($py -and (Test-Path -LiteralPath $builder -PathType Leaf)) {
      if ($DryRun) { Write-Host '[simulation] Génération locale des ZIP via build-chatgpt.py.'; exit 0 }
      & $py.Exe @($py.Args) $builder
      if ($LASTEXITCODE -ne 0) { throw "La génération des archives a échoué." }
      Write-Host 'ZIP générés dans le dossier dist.' -ForegroundColor Green
    } else {
      Write-Host 'Python 3 ou build-chatgpt.py absent : téléchargement direct des ZIP depuis la dernière release GitHub.' -ForegroundColor Yellow
      if ($DryRun) { Write-Host '[simulation] Téléchargement Fixit-ChatGPT.zip et TableRonde-ChatGPT.zip depuis releases/latest.'; exit 0 }
      $distDir = Join-Path $RepoRoot 'dist'
      New-Item -ItemType Directory -Path $distDir -Force | Out-Null
      foreach ($zipName in @('Fixit-ChatGPT.zip', 'TableRonde-ChatGPT.zip')) {
        $url = "https://github.com/BlackAngel242/skill-market/releases/latest/download/$zipName"
        $out = Join-Path $distDir $zipName
        Write-Host "Téléchargement : $zipName..."
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $out
      }
      Write-Host "ZIP téléchargés dans : $distDir" -ForegroundColor Green
    }
    Write-Host 'Sur un compte éligible : Plugins > Compétences > Créer > Importer depuis votre ordinateur.'
    exit 0
  }

  if ((Node-Version) -lt 22) {
    Write-Host 'Node.js 22+ est requis pour l''assistant npx skills.' -ForegroundColor Yellow
    $usedFallback = $false
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
      if ((Test-Path -LiteralPath $NativeCli -PathType Leaf) -and (Confirm-Action 'Winget absent. Utiliser plutôt l''installation native Windows (sans Node.js) ?')) {
        Invoke-NativeInstall $Pack
        $usedFallback = $true
      } else {
        throw 'Winget absent : installe Node.js LTS depuis https://nodejs.org/ ou relance avec -Tool native.'
      }
    } elseif (-not (Confirm-Action 'Installer Node.js LTS avec winget ?')) {
      if ((Test-Path -LiteralPath $NativeCli -PathType Leaf) -and (Confirm-Action 'Basculer vers l''installation native Windows (sans Node.js) ?')) {
        Invoke-NativeInstall $Pack
        $usedFallback = $true
      } else {
        throw 'Installation annulée.'
      }
    } else {
      if ($DryRun) { Write-Host '[simulation] Installation Node.js via winget, aucune écriture.'; exit 0 }
      & winget install --id OpenJS.NodeJS.LTS -e --accept-source-agreements --accept-package-agreements
      if ($LASTEXITCODE -ne 0) { throw "L'installation de Node.js a échoué." }
      $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
      if ((Node-Version) -lt 22) { throw 'Node.js non détecté dans cette session. Ouvrir un nouveau terminal puis relancer.' }
    }
    if ($usedFallback) {
      Write-Host 'Terminé. Relance ou actualise ton client IA pour charger les skills.' -ForegroundColor Green
      exit 0
    }
  }

  # --list en simulation : affiche le catalogue sans rien écrire.
  $npxArgs = @('-y', 'skills', 'add', 'BlackAngel242/skill-market')
  if ($DryRun) { $npxArgs += '--list' }
  & npx @npxArgs
  if ($LASTEXITCODE -ne 0) { throw "L'installation a échoué ($LASTEXITCODE)." }
  Write-Host 'Terminé. Relancer ou actualiser le client pour charger les skills.' -ForegroundColor Green
} catch {
  Write-Error $_.Exception.Message
  exit 1
}
