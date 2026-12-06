#!/usr/bin/env pwsh
<#
.SYNOPSIS
  market - installe et met à jour des skills depuis le marketplace skill-market (Windows).

.COMMANDES
  market.ps1 list                              catalogue distant
  market.ps1 packs                             packs curatés disponibles
  market.ps1 search <mot>                      recherche dans le catalogue
  market.ps1 info <skill>                      fiche d'un skill
  market.ps1 install <skill...> [--pack <nom>] [--tool <client|auto>] [--force] [-y]
  market.ps1 upgrade <skill> [--force] [-y]    met à jour un skill installé
  market.ps1 update                            met à jour tous les skills installés
  market.ps1 remove <skill>                    désinstalle
  market.ps1 installed                         skills installés localement
  market.ps1 doctor [--all-clients]            diagnostic en lecture seule
  market.ps1 clean-backups [--keep N]          purge les anciennes sauvegardes (défaut : garde 3)
  market.ps1 publish [chemin]                  valide un skill avant soumission (PR)

.VARIABLES D'ENVIRONNEMENT
  MARKET_REPO    dépôt GitHub (défaut : BlackAngel242/skill-market)
  MARKET_BRANCH  branche (défaut : main)
  MARKET_HOME    dossier d'installation (défaut : $HOME\.skill-market)
  MARKET_TOOL    client : claude, codex, antigravity, agy, opencode, cursor, gemini, agents ou auto
  ASSUME_YES=1   répond oui à toutes les questions (équivaut à -y)

.EXEMPLE
  powershell -ExecutionPolicy Bypass -File .\market.ps1 install --pack quality --tool auto
#>
param(
  [string]$Command = "",
  [string]$Arg1 = "",
  [string]$Arg2 = "",
  [Parameter(ValueFromRemainingArguments=$true)][string[]]$ExtraArgs,
  [switch]$Force,
  [string]$Tool = ""
)

$ErrorActionPreference = "Stop"

$Repo       = if ($env:MARKET_REPO)   { $env:MARKET_REPO }   else { "BlackAngel242/skill-market" }
$Branch     = if ($env:MARKET_BRANCH) { $env:MARKET_BRANCH } else { "main" }
$MarketHome = if ($env:MARKET_HOME)   { $env:MARKET_HOME }   else { Join-Path $HOME ".skill-market" }
$client = if ($Tool) { $Tool } else { $env:MARKET_TOOL }
$rawArgs = @($Arg1, $Arg2) + @($ExtraArgs)
$remaining = [System.Collections.Generic.List[string]]::new()
for ($i = 0; $i -lt $rawArgs.Count; $i++) {
  if (-not $rawArgs[$i]) { continue }
  if ($rawArgs[$i] -eq '--tool') {
    $i++
    if ($i -ge $rawArgs.Count -or -not $rawArgs[$i] -or $rawArgs[$i].StartsWith('-')) { throw '--tool exige un client.' }
    $client = $rawArgs[$i]
  } else { $remaining.Add($rawArgs[$i]) }
}
$Arg1 = if ($remaining.Count -gt 0) { $remaining[0] } else { '' }
$Arg2 = if ($remaining.Count -gt 1) { $remaining[1] } else { '' }
$ExtraArgs = if ($remaining.Count -gt 2) { @($remaining.ToArray()[2..($remaining.Count-1)]) } else { @() }
$AllPositionalArgs = @($remaining.ToArray())
$clientHome = if ($env:OS -eq 'Windows_NT' -and $env:USERPROFILE) { $env:USERPROFILE } elseif ($env:HOME) { $env:HOME } else { $HOME }

function Detect-ClientDir {
  foreach ($cand in @('.agents', '.claude', '.cursor', '.gemini')) {
    $rootDir = Join-Path $clientHome $cand
    if (Test-Path -LiteralPath $rootDir -PathType Container) {
      return (Join-Path $rootDir 'skills')
    }
  }
  return (Join-Path (Join-Path $clientHome '.agents') 'skills')
}

$AutoDetectedLabel = ""
$SkillsDir = switch ($client) {
  { -not $_ } { Join-Path $MarketHome 'skills'; break }
  { $_ -ceq 'auto' } {
    $detected = Detect-ClientDir
    $AutoDetectedLabel = $detected
    $detected; break
  }
  { $_ -cin @('codex','agents','antigravity','agy','opencode') } {
    Join-Path (Join-Path $clientHome '.agents') 'skills'; break
  }
  { $_ -cin @('claude','cursor','gemini') } {
    Join-Path (Join-Path $clientHome ".$client") 'skills'; break
  }
  default { throw "Client inconnu : $client" }
}
$IndexUrl   = "https://raw.githubusercontent.com/$Repo/$Branch/index.json"
$RepoUrl    = "https://github.com/$Repo.git"

function Confirm-Yes($Prompt) {
  if ($env:ASSUME_YES -eq "1") { return $true }
  $ans = Read-Host "$Prompt [o/N]"
  return $ans -match '^[oOyY]$'
}

function Get-RawIndex {
  $index = Invoke-RestMethod -Uri $IndexUrl
  if ($null -eq $index.skills -or $index.skills -isnot [array]) { throw 'Catalogue invalide.' }
  return $index
}

function Get-Index {
  (Get-RawIndex).skills
}

function Get-Packs {
  $raw = Get-RawIndex
  if ($null -eq $raw.packs) { return $null }
  return $raw.packs
}

function Test-SafeSkillName($Name) {
  return ($Name -match '\A[A-Za-z0-9][A-Za-z0-9._-]*\z' -and $Name -notin @(".", ".."))
}

function Test-SafeSkillPath($Path) {
  if ($Path -notmatch '\Askills/[A-Za-z0-9._/-]+\z') { return $false }
  foreach ($part in ($Path -split '/')) {
    if ($part -in @("", ".", "..")) { return $false }
  }
  return $true
}

function Assert-BackupPathSafe {
  $backupPath = [IO.Path]::GetFullPath((Join-Path $MarketHome 'backup')).TrimEnd([char[]]'\/')
  $comparison = if ($env:OS -eq 'Windows_NT') { [StringComparison]::OrdinalIgnoreCase } else { [StringComparison]::Ordinal }
  foreach ($candidate in @('claude','codex','cursor','gemini','agents')) {
    $root = [IO.Path]::GetFullPath((Join-Path (Join-Path $clientHome ".$candidate") 'skills')).TrimEnd([char[]]'\/')
    if ($backupPath.Equals($root, $comparison) -or $backupPath.StartsWith($root + [IO.Path]::DirectorySeparatorChar, $comparison)) {
      throw "Sauvegarde interdite dans un dossier de skills client : $backupPath"
    }
  }
  return $backupPath
}

function Get-Skill($Name) {
  Get-Index | Where-Object { $_.name -eq $Name } | Select-Object -First 1
}

function Test-VersionNewer($Installed, $Remote) {
  if ($Installed -eq $Remote) { return $false }
  return ([version]$Remote -gt [version]$Installed)
}

function Get-SkillFiles($RepoPath, $Dest) {
  # Télécharge un sous-dossier du dépôt : git sparse-checkout si dispo, sinon zip.
  if (-not (Test-SafeSkillPath $RepoPath)) { throw "Chemin de skill invalide dans le catalogue." }
  $tmp = Join-Path ([IO.Path]::GetTempPath()) ([IO.Path]::GetRandomFileName())
  New-Item -ItemType Directory -Path $tmp | Out-Null
  try {
    if (Get-Command git -ErrorAction SilentlyContinue) {
      $r = Join-Path $tmp "repo"
      $previous = $ErrorActionPreference
      try { $ErrorActionPreference = 'Continue'; & git -C $tmp clone -q --branch $Branch --depth 1 --filter=blob:none --sparse $RepoUrl repo 2>$null }
      finally { $ErrorActionPreference = $previous }
      if ($LASTEXITCODE -ne 0) { throw "git clone a échoué." }
      try { $ErrorActionPreference = 'Continue'; & git -C $r sparse-checkout set $RepoPath 2>$null | Out-Null }
      finally { $ErrorActionPreference = $previous }
      if ($LASTEXITCODE -ne 0) { throw "git sparse-checkout a échoué." }
      Copy-Item (Join-Path $r $RepoPath) -Destination $Dest -Recurse -Force
    } else {
      $zip = Join-Path $tmp "repo.zip"
      try {
        Invoke-WebRequest -UseBasicParsing -Uri "https://github.com/$Repo/archive/refs/heads/$Branch.zip" -OutFile $zip
      } catch { throw "Téléchargement ZIP impossible : $($_.Exception.Message)" }
      try {
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $tmp)
      } catch { throw "Extraction ZIP impossible : $($_.Exception.Message)" }
      $bases = @(Get-ChildItem -LiteralPath $tmp -Directory)
      if ($bases.Count -ne 1) { throw 'Archive ZIP invalide : dossier racine absent ou ambigu.' }
      $source = Join-Path $bases[0].FullName $RepoPath
      if (-not (Test-Path -LiteralPath $source -PathType Container)) { throw "Skill absent de l'archive ZIP : $RepoPath" }
      Copy-Item -LiteralPath $source -Destination $Dest -Recurse -Force
    }
  } finally {
    Remove-Item -Path $tmp -Recurse -Force -ErrorAction SilentlyContinue
  }
}

function Test-Requires($ManifestPath) {
  # Vérifie les outils requis par le skill, propose d'installer ce qui manque.
  $m = Get-Content -LiteralPath $ManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
  $req = $m.requires
  if (-not $req) { return $true }
  foreach ($b in @($req.bins) | Where-Object { $_ }) {
    if (-not (Get-Command $b -ErrorAction SilentlyContinue)) {
      Write-Host "Binaire manquant : '$b'. Installe-le manuellement, je ne peux pas deviner la source."
      Write-Host "Abandon de l'installation."
      return $false
    }
  }
  $npmList = @($req.npm) | Where-Object { $_ }
  if ($npmList.Count -gt 0) {
    if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
      Write-Host "Binaire manquant : 'npm' (requis pour installer les paquets npm). Installe Node.js puis relance."
      Write-Host "Abandon de l'installation."
      return $false
    }
    foreach ($p in $npmList) {
      $previous = $ErrorActionPreference
      try { $ErrorActionPreference = 'Continue'; & npm ls -g $p 2>$null | Out-Null }
      finally { $ErrorActionPreference = $previous }
      if ($LASTEXITCODE -ne 0) {
        Write-Host "Paquet npm manquant : '$p'"
        if (Confirm-Yes "Installer '$p' en global avec npm ?") { & npm install -g $p | Out-Host; if ($LASTEXITCODE -ne 0) { return $false } }
        else { Write-Host "Abandon : '$p' est requis."; return $false }
      }
    }
  }
  foreach ($p in @($req.pip) | Where-Object { $_ }) {
    $pip = Get-Command pip -ErrorAction SilentlyContinue
    if (-not $pip) { $pip = Get-Command pip3 -ErrorAction SilentlyContinue }
    if (-not $pip) { Write-Host "pip introuvable et requis. Abandon."; return $false }
    $previous = $ErrorActionPreference
    try { $ErrorActionPreference = 'Continue'; & $pip show $p 2>$null | Out-Null }
    finally { $ErrorActionPreference = $previous }
    if ($LASTEXITCODE -ne 0) {
      Write-Host "Paquet pip manquant : '$p'"
      if (Confirm-Yes "Installer '$p' avec pip ?") { & $pip install $p | Out-Host; if ($LASTEXITCODE -ne 0) { return $false } }
      else { Write-Host "Abandon : '$p' est requis."; return $false }
    }
  }
  return $true
}

function Write-Installed($Name, $Version) {
  $meta = @{ name = $Name; version = $Version; installed_at = (Get-Date).ToString("yyyy-MM-dd") }
  $json = $meta | ConvertTo-Json
  $target = Join-Path $SkillsDir "$Name\installed.json"
  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [IO.File]::WriteAllText($target, $json, $utf8NoBom)
}

function Install-Skill($Name, $ReplaceUntracked = $false) {
  if (-not (Test-SafeSkillName $Name)) { throw "Nom de skill invalide." }
  Assert-BackupPathSafe | Out-Null
  $s = Get-Skill $Name
  if (-not $s) { Write-Host "Skill '$Name' introuvable. Essaie 'market.ps1 list'."; exit 1 }
  $version = $s.version; $path = $s.path
  if ($version -notmatch '\A[0-9]+\.[0-9]+\.[0-9]+\z') { throw "Version de skill invalide dans le catalogue." }

  $dest = Join-Path $SkillsDir $Name
  $metaFile = Join-Path $SkillsDir "$Name\installed.json"
  $iv = 'untracked'
  if (Test-Path -LiteralPath $metaFile) {
    $iv = (Get-Content -LiteralPath $metaFile -Raw -Encoding UTF8 | ConvertFrom-Json).version
    if ($iv -notmatch '\A[0-9]+\.[0-9]+\.[0-9]+\z') { throw 'Version installée invalide.' }
    if ($iv -eq $version) { Write-Host "$Name $version est déjà installé."; return }
    Write-Host "Mise à jour de ${Name} : $iv -> $version"
  } else {
    if ((Test-Path -LiteralPath $dest) -and -not $ReplaceUntracked) { throw "Destination non suivie : $dest. Utilise --force pour sauvegarder et remplacer." }
    Write-Host "Installation de $Name $version..."
  }

  $tmp = Join-Path ([IO.Path]::GetTempPath()) ([IO.Path]::GetRandomFileName())
  $pkg = Join-Path $tmp "pkg"
  try {
    Get-SkillFiles $path $pkg
    $manifest = Get-Content -LiteralPath (Join-Path $pkg 'skill.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    if (-not (Test-Path -LiteralPath (Join-Path $pkg 'SKILL.md')) -or $manifest.name -ne $Name -or $manifest.version -ne $version) { throw 'Skill téléchargé invalide.' }
    if (-not (Test-Requires (Join-Path $pkg "skill.json"))) { throw 'Prérequis manquant ou refusé.' }
    if (-not (Test-Path -LiteralPath $SkillsDir)) { New-Item -ItemType Directory -Path $SkillsDir -Force | Out-Null }
    $backup = $null
    if (Test-Path -LiteralPath $dest) {
      $backupDir = Join-Path $MarketHome 'backup'
      New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
      $backup = Join-Path $backupDir ("$Name-$iv-" + (Get-Date -Format 'yyyyMMddHHmmss') + '-' + [guid]::NewGuid().ToString('N'))
      Move-Item -LiteralPath $dest -Destination $backup
      Write-Host "Sauvegarde : $backup"
    }
    try {
      Copy-Item -LiteralPath $pkg -Destination $dest -Recurse
      Write-Installed $Name $version
    } catch {
      if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
      if ($backup) { try { Move-Item -LiteralPath $backup -Destination $dest } catch { Write-Host "Restauration impossible : sauvegarde conservée dans $backup" } }
      throw
    }
    Write-Host "OK : $Name $version installé dans $dest"
    if (-not $client) {
      Write-Host "Astuce : sans --tool, le skill est stocké hors client. Utilise --tool auto (ou claude/codex/antigravity/cursor/gemini) pour qu'un agent le charge."
    }
  } finally {
    Remove-Item -Path $tmp -Recurse -Force -ErrorAction SilentlyContinue
  }
}

function Show-Usage {
  @"
Usage : market.ps1 <commande> [arguments]

  list                                              catalogue distant
  packs                                             packs curatés disponibles
  search <mot>                                      recherche dans le catalogue
  info <skill>                                      fiche d'un skill
  install <skill...> [--pack <nom>] [--tool <client|auto>] [--force] [-y]
  upgrade <skill> [--force] [-y]                    met à jour un skill installé
  update                                            met à jour tous les skills installés
  remove <skill>                                    désinstalle
  installed                                         skills installés localement
  doctor [--all-clients]                            diagnostic en lecture seule
  clean-backups [--keep N]                          purge les anciennes sauvegardes (défaut : 3)
  publish [chemin]                                  valide un skill avant soumission (PR)
"@
}

function Inspect-SkillsDirectory($DirPath, $Idx, $CatalogUnavailable) {
  $code = 0; $count = 0
  if (Test-Path -LiteralPath $DirPath) {
    foreach ($d in @(Get-ChildItem -LiteralPath $DirPath -Directory)) {
      $count++
      $metaFile = Join-Path $d.FullName 'installed.json'
      if (-not (Test-Path -LiteralPath $metaFile)) { Write-Host "$($d.Name) : non suivi"; $code = 1 }
      else {
        try {
          $m = Get-Content -LiteralPath $metaFile -Raw -Encoding UTF8 | ConvertFrom-Json
          if (-not $m.version) { throw 'version absente' }
          if (-not $CatalogUnavailable) {
            $r = $Idx | Where-Object { $_.name -eq $d.Name } | Select-Object -First 1
            if (-not $r) { Write-Host "$($d.Name) : absent du catalogue"; $code = 1 }
            elseif (Test-VersionNewer $m.version $r.version) { Write-Host "$($d.Name) : mise à jour disponible ($($m.version) -> $($r.version))"; $code = 1 }
            else { Write-Host "$($d.Name) : à jour ($($m.version) ; catalogue $($r.version))" }
          }
        } catch { Write-Host "$($d.Name) : métadonnées invalides"; $code = 1 }
      }
      try {
        $manifest = Get-Content -LiteralPath (Join-Path $d.FullName 'skill.json') -Raw -Encoding UTF8 | ConvertFrom-Json
        if (-not $manifest.requires) { throw 'prérequis inconnus' }
        foreach ($bin in @($manifest.requires.bins) | Where-Object { $_ }) {
          if (Get-Command $bin -ErrorAction SilentlyContinue) { Write-Host "$($d.Name) : $bin présent" }
          else { Write-Host "$($d.Name) : $bin manquant"; $code = 1 }
        }
      } catch { Write-Host "$($d.Name) : prérequis inconnus"; $code = 1 }
    }
  }
  return @{ Code = $code; Count = $count }
}

function Show-Doctor($AllClients = $false) {
  $code = 0; $idx = $null; $catalogDown = $false
  try { $idx = @(Get-Index) } catch { Write-Host 'Catalogue inaccessible : diagnostic incomplet.'; $code = 2; $catalogDown = $true }
  if (-not $AllClients) {
    $res = Inspect-SkillsDirectory $SkillsDir $idx $catalogDown
    if ($res.Count -eq 0) { Write-Host 'Aucun skill installé.' }
    if ($code -ne 2 -and $res.Code -ne 0) { $code = $res.Code }
    return $code
  }
  $dirs = @(
    @{ Label = 'agents/codex/antigravity'; Path = (Join-Path (Join-Path $clientHome '.agents') 'skills') },
    @{ Label = 'claude'; Path = (Join-Path (Join-Path $clientHome '.claude') 'skills') },
    @{ Label = 'cursor'; Path = (Join-Path (Join-Path $clientHome '.cursor') 'skills') },
    @{ Label = 'gemini'; Path = (Join-Path (Join-Path $clientHome '.gemini') 'skills') },
    @{ Label = 'market-home'; Path = (Join-Path $MarketHome 'skills') }
  )
  $totalCount = 0
  foreach ($entry in $dirs) {
    if (-not (Test-Path -LiteralPath $entry.Path -PathType Container)) { continue }
    Write-Host "=== $($entry.Label) ($($entry.Path)) ==="
    $res = Inspect-SkillsDirectory $entry.Path $idx $catalogDown
    $totalCount += $res.Count
    if ($res.Count -eq 0) { Write-Host '  (vide)' }
    if ($code -ne 2 -and $res.Code -ne 0) { $code = $res.Code }
  }
  if ($totalCount -eq 0) { Write-Host 'Aucun skill installé.' }
  return $code
}

function Clean-Backups([int]$Keep = 3) {
  if ($Keep -lt 0) { throw '--keep doit être un entier positif ou nul.' }
  $backupDir = Assert-BackupPathSafe
  if (-not (Test-Path -LiteralPath $backupDir -PathType Container)) {
    Write-Host 'Aucune sauvegarde à nettoyer.'
    return
  }
  $groups = @{}
  foreach ($d in @(Get-ChildItem -LiteralPath $backupDir -Directory)) {
    if ($d.Name -match '^(?<skill>.+)-(?<ver>[0-9]+\.[0-9]+\.[0-9]+|untracked|pre-[0-9.]+)-(?<stamp>[0-9]{8,14})') {
      $key = $Matches['skill']
    } else {
      $key = $d.Name
    }
    if (-not $groups.ContainsKey($key)) { $groups[$key] = [System.Collections.Generic.List[object]]::new() }
    $groups[$key].Add($d)
  }
  $removed = 0
  foreach ($key in $groups.Keys) {
    $ordered = @($groups[$key] | Sort-Object LastWriteTimeUtc -Descending)
    if ($ordered.Count -gt $Keep) {
      for ($i = $Keep; $i -lt $ordered.Count; $i++) {
        Remove-Item -LiteralPath $ordered[$i].FullName -Recurse -Force
        $removed++
      }
    }
  }
  Write-Host "Sauvegardes supprimées : $removed (conservé jusqu'à $Keep par skill)."
}

function Publish-Skill($Src) {
  # Valide un skill avant soumission : SKILL.md, skill.json, version, secrets, taille.
  if (-not $Src) { $Src = "." }
  if (-not (Test-Path $Src -PathType Container)) { Write-Host "Dossier introuvable : $Src"; exit 1 }
  $Src = (Resolve-Path $Src).Path
  $nameDir = Split-Path $Src -Leaf

  # racine du dépôt (pour index.json) : remonte jusqu'à trouver index.json
  $root = $Src
  while ($root -and -not (Test-Path (Join-Path $root "index.json"))) {
    $parent = Split-Path $root -Parent
    if ($parent -eq $root) { $root = $null; break }
    $root = $parent
  }

  $errors = [System.Collections.Generic.List[string]]::new()
  $warns  = [System.Collections.Generic.List[string]]::new()
  $oks    = [System.Collections.Generic.List[string]]::new()

  # 1. SKILL.md + frontmatter
  $sk = Join-Path $Src "SKILL.md"
  $fm = @{}
  if (-not (Test-Path $sk)) { $errors.Add("SKILL.md manquant") }
  else {
    $txt = Get-Content -LiteralPath $sk -Raw -Encoding UTF8
    if ($txt -match '(?s)\A---\s*\r?\n(.*?)\r?\n---\s*(\r?\n|$)') {
      foreach ($line in ($Matches[1] -split "`n")) {
        if ($line -match '^\s*([A-Za-z0-9_-]+)\s*:\s*(.+?)\s*$') {
          $fm[$Matches[1]] = $Matches[2].Trim().Trim("'").Trim('"')
        }
      }
      if ($fm["name"]) { $oks.Add("frontmatter : name = '$($fm["name"])'") } else { $errors.Add("frontmatter : 'name' manquant") }
      if ($fm["description"]) { $oks.Add("frontmatter : description présente") } else { $errors.Add("frontmatter : 'description' manquante") }
    } else { $errors.Add("SKILL.md : frontmatter YAML '---' manquant ou malformé") }
  }

  # 2. skill.json
  $sj = Join-Path $Src "skill.json"
  $manifest = $null
  if (-not (Test-Path $sj)) { $errors.Add("skill.json manquant") }
  else {
    try { $manifest = Get-Content -LiteralPath $sj -Raw -Encoding UTF8 | ConvertFrom-Json; $oks.Add("skill.json : JSON valide") }
    catch { $errors.Add("skill.json : JSON invalide ($($_.Exception.Message))") }
  }
  if ($manifest) {
    foreach ($f in @("name", "version", "description")) {
      if ($manifest.$f) { $oks.Add("skill.json : '$f' présent") } else { $errors.Add("skill.json : '$f' manquant") }
    }
    $n = "$($manifest.name)"
    if ($n -and $fm["name"] -and $n -ne $fm["name"]) { $errors.Add("incohérence : skill.json name='$n' != SKILL.md name='$($fm["name"])'") }
    elseif ($n) { $oks.Add("skill.json : name cohérent avec SKILL.md") }
    if ($n -and $n -ne $nameDir) { $errors.Add("incohérence : skill.json name='$n' != nom du dossier '$nameDir'") }
    elseif ($n) { $oks.Add("skill.json : name cohérent avec le dossier") }
    $v = "$($manifest.version)"
    if ($v -match '^\d+\.\d+\.\d+$') { $oks.Add("skill.json : version '$v' valide (semver)") }
    elseif ($v) { $errors.Add("skill.json : version '$v' invalide (attendu X.Y.Z)") }

    # 3. index.json : collision de version
    if ($root) {
      try {
        $idx = Get-Content -LiteralPath (Join-Path $root "index.json") -Raw -Encoding UTF8 | ConvertFrom-Json
        $found = $idx.skills | Where-Object { $_.name -eq $n } | Select-Object -First 1
        if ($found) {
          if ("$($found.version)" -eq $v) { $errors.Add("index.json : la version $v de '$n' est déjà publiée (bumpe la version)") }
          else { $oks.Add("index.json : '$n' existe ($($found.version)), nouvelle version $v") }
        } else { $oks.Add("index.json : '$n' est un nouveau skill (aucune collision)") }
      } catch { $warns.Add("index.json illisible : $($_.Exception.Message)") }
    }
  }

  # 4. scan secrets (avertissement, revue manuelle)
  $pats = @('sk-[A-Za-z0-9]{20,}', 'ghp_[A-Za-z0-9]{20,}', 'BEGIN [A-Z ]*PRIVATE KEY',
            '(?i)(api[_-]?key|secret|token)\s*[:=]\s*[''"][^''"]{8,}[''"]')
  $hits = @()
  Get-ChildItem -Path $Src -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' } | ForEach-Object {
      $t = Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
      if ($t) { foreach ($pat in $pats) {
        $m = [regex]::Match($t, $pat)
        if ($m.Success) { $hits += "$($_.FullName.Substring($Src.Length + 1)): $($m.Value.Substring(0, [Math]::Min(24, $m.Value.Length)))..."; break }
      } }
    }
  if ($hits.Count -gt 0) { $warns.Add("possible secret détecté ($($hits.Count)) : $($hits[0..([Math]::Min(2, $hits.Count - 1))] -join ', ') — vérifie avant de publier") }
  else { $oks.Add("aucun secret détecté") }

  # 5. taille
  $total = (Get-ChildItem -Path $Src -Recurse -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
  if ($total -gt 5MB) { $warns.Add("skill volumineux : $([math]::Round($total / 1MB, 1)) Mo (> 5 Mo)") }
  else { $oks.Add("taille raisonnable : $([math]::Round($total / 1KB)) Ko") }

  foreach ($m in $oks)    { Write-Host "  ✓ $m" }
  foreach ($m in $warns)  { Write-Host "  ! $m" }
  foreach ($m in $errors) { Write-Host "  ✗ $m" }
  Write-Host ""
  if ($errors.Count -gt 0) {
    Write-Host "RÉSULTAT : $($errors.Count) erreur(s), $($warns.Count) avertissement(s) — corrige avant la PR."
    exit 1
  }
  Write-Host "RÉSULTAT : prêt à publier ($($oks.Count) vérifications, $($warns.Count) avertissement(s))."
  if ($manifest) {
    $n = $manifest.name; $v = $manifest.version
    $author = if ($manifest.author) { $manifest.author } else { "BlackAngel242" }
    Write-Host ""
    Write-Host "Prochaines étapes :"
    Write-Host "  1. Ajoute ou mets à jour cette entrée dans index.json :"
    Write-Host "     {`"name`": `"$n`", `"version`": `"$v`", `"description`": `"$($manifest.description)`", `"author`": `"$author`", `"path`": `"skills/$n`"}"
    Write-Host "  2. Régénère le marketplace Claude Code (et les miroirs si besoin) : python scripts/build-distributions.py"
    Write-Host "  3. git add skills/$n index.json .claude-plugin/marketplace.json && git commit -m `"publish: $n $v`""
    Write-Host "  4. Ouvre une PR vers main."
  }
}

if ($AutoDetectedLabel -and $Command -in @('install','upgrade','update','installed','doctor','remove')) {
  Write-Host "Client auto-détecté : $AutoDetectedLabel"
}

switch ($Command) {
  "list" {
    Get-Index | ForEach-Object { "$($_.name) $($_.version) - $($_.description)" }
  }
  "packs" {
    $packs = Get-Packs
    if (-not $packs) { Write-Host 'Aucun pack défini dans le catalogue.'; break }
    foreach ($prop in $packs.PSObject.Properties) {
      $p = $prop.Value
      "$($prop.Name) ($($p.skills -join ', ')) - $($p.description)"
    }
  }
  "search" {
    if (-not $Arg1) { Write-Host "Usage : market.ps1 search <mot>"; exit 1 }
    $q = $Arg1.ToLower()
    Get-Index | Where-Object { ("$($_.name) $($_.description)").ToLower().Contains($q) } |
      ForEach-Object { "$($_.name) $($_.version) - $($_.description)" }
  }
  "info" {
    if (-not $Arg1) { Write-Host "Usage : market.ps1 info <skill>"; exit 1 }
    $s = Get-Skill $Arg1
    if (-not $s) { Write-Host "Skill introuvable."; exit 1 }
    "Nom         : $($s.name)"
    "Version     : $($s.version)"
    "Auteur      : $($s.author)"
    "Description : $($s.description)"
    if (-not (Test-SafeSkillPath $s.path)) { throw 'Chemin invalide.' }
    try { $m = Invoke-RestMethod -Uri "https://raw.githubusercontent.com/$Repo/$Branch/$($s.path)/skill.json" }
    catch { 'Fiche inaccessible (réseau).'; break }
    try {
      if (-not $m) { throw 'Manifeste illisible.' }
      $licence = if ($m.license) { $m.license } else { 'non renseigné' }
      $requires = 'prérequis inconnus'
      if ($null -ne $m.requires) {
        if ($m.requires -isnot [pscustomobject]) { throw 'Prérequis invalides.' }
        $parts = foreach ($entry in $m.requires.PSObject.Properties) {
          if ($entry.Value -isnot [array] -or @($entry.Value | Where-Object { $_ -isnot [string] }).Count) { throw 'Prérequis invalides.' }
          if ($entry.Value.Count) { $entry.Name + ': ' + ($entry.Value -join ', ') }
        }
        $requires = if ($parts) { $parts -join '; ' } else { 'aucun déclaré' }
      }
      "Licence     : $licence"; "Prérequis   : $requires"
    } catch { 'Licence     : non renseigné'; 'Prérequis   : prérequis inconnus' }
  }
  "install" {
    $replace = $Force.IsPresent
    $targets = [System.Collections.Generic.List[string]]::new()
    $packNames = [System.Collections.Generic.List[string]]::new()
    for ($i = 0; $i -lt $AllPositionalArgs.Count; $i++) {
      $arg = $AllPositionalArgs[$i]
      if ($arg -in '-y','--yes') { $env:ASSUME_YES = '1' }
      elseif ($arg -in '--force','-Force') { $replace = $true }
      elseif ($arg -eq '--pack') {
        $i++
        if ($i -ge $AllPositionalArgs.Count -or -not $AllPositionalArgs[$i] -or $AllPositionalArgs[$i].StartsWith('-')) { throw '--pack exige un nom de pack.' }
        $packNames.Add($AllPositionalArgs[$i])
      }
      elseif ($arg.StartsWith('-')) { throw "Option inconnue : $arg" }
      elseif ($arg) { $targets.Add($arg) }
    }
    if ($packNames.Count -gt 0) {
      $packs = Get-Packs
      foreach ($pn in $packNames) {
        if (-not $packs -or -not $packs.PSObject.Properties[$pn]) { throw "Pack inconnu : $pn. Essaie 'market.ps1 packs'." }
        foreach ($sn in @($packs.PSObject.Properties[$pn].Value.skills)) {
          if (-not $targets.Contains($sn)) { $targets.Add($sn) }
        }
      }
    }
    if ($targets.Count -eq 0) { Write-Host "Usage : market.ps1 install <skill...> [--pack <nom>] [--tool <client|auto>] [--force] [-y]"; exit 1 }
    foreach ($t in $targets) { Install-Skill $t $replace }
  }
  "upgrade" {
    if (-not $Arg1) { Write-Host "Usage : market.ps1 upgrade <skill> [--force] [-y]"; exit 1 }
    $replace = $Force.IsPresent
    foreach ($arg in @($Arg2) + @($ExtraArgs)) {
      if ($arg -in '-y','--yes') { $env:ASSUME_YES = '1' }
      elseif ($arg -in '--force','-Force') { $replace = $true }
      elseif ($arg) { throw "Option inconnue : $arg" }
    }
    Install-Skill $Arg1 $replace
  }
  "doctor" {
    $allClients = $false
    foreach ($arg in $AllPositionalArgs) {
      if ($arg -eq '--all-clients') { $allClients = $true }
      elseif ($arg) { throw "Option inconnue : $arg" }
    }
    exit (Show-Doctor $allClients)
  }
  "clean-backups" {
    $keep = 3
    for ($i = 0; $i -lt $AllPositionalArgs.Count; $i++) {
      $arg = $AllPositionalArgs[$i]
      if ($arg -eq '--keep') {
        $i++
        if ($i -ge $AllPositionalArgs.Count -or $AllPositionalArgs[$i] -notmatch '^\d+$') { throw '--keep exige un entier positif ou nul.' }
        $keep = [int]$AllPositionalArgs[$i]
      }
      elseif ($arg) { throw "Option inconnue : $arg" }
    }
    Clean-Backups $keep
  }
  "update" {
    if ($Arg1 -or $Arg2 -or $ExtraArgs.Count) { throw 'Option inconnue.' }
    if (-not (Test-Path -LiteralPath $SkillsDir)) { Write-Host "Aucun skill installé."; break }
    $idx = Get-Index
    $n = 0; $failed = 0
    Get-ChildItem -Path $SkillsDir -Directory | ForEach-Object {
      $metaFile = Join-Path $_.FullName "installed.json"
      if (Test-Path -LiteralPath $metaFile) {
        try {
          $meta = Get-Content -LiteralPath $metaFile -Raw -Encoding UTF8 | ConvertFrom-Json
          if ($meta.name -ne $_.Name) { throw 'Nom installé incohérent.' }
          $remote = $idx | Where-Object { $_.name -eq $meta.name } | Select-Object -First 1
          if ($remote -and (Test-VersionNewer $meta.version $remote.version)) { Install-Skill $meta.name; $n++ }
        } catch { Write-Host "Échec $($_.Exception.Message)"; $failed++ }
      }
    }
    Write-Host "Mises à jour réussies : $n ; échecs : $failed"
    if ($failed) { exit 1 }
  }
  "remove" {
    if (-not $Arg1) { Write-Host "Usage : market.ps1 remove <skill>"; exit 1 }
    if ($Arg2 -or $ExtraArgs.Count) { throw 'Option inconnue.' }
    if (-not (Test-SafeSkillName $Arg1)) { throw "Nom de skill invalide." }
    if ($client -and -not (Test-Path -LiteralPath (Join-Path (Join-Path $SkillsDir $Arg1) 'installed.json') -PathType Leaf)) { throw "Skill non suivi par market : $Arg1" }
    Remove-Item (Join-Path $SkillsDir $Arg1) -Recurse -Force
    Write-Host "$Arg1 désinstallé."
  }
  "installed" {
    if ($Arg1 -or $Arg2 -or $ExtraArgs.Count) { throw 'Option inconnue.' }
    if (-not (Test-Path -LiteralPath $SkillsDir)) { Write-Host "Aucun skill installé."; break }
    Get-ChildItem -Path $SkillsDir -Directory | ForEach-Object {
      $metaFile = Join-Path $_.FullName "installed.json"
      if (Test-Path -LiteralPath $metaFile) {
        $m = Get-Content -LiteralPath $metaFile -Raw -Encoding UTF8 | ConvertFrom-Json
        "$($m.name) $($m.version) (installé le $($m.installed_at))"
      }
    }
  }
  "publish" { Publish-Skill $Arg1 }
  { $_ -in "-h", "--help", "help", "" } { Show-Usage }
  default { Write-Host "Commande inconnue : $Command"; Show-Usage; exit 1 }
}
