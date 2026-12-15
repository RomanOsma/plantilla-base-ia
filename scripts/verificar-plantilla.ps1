<#
.SYNOPSIS
  Comprueba la plantilla Base en local (PowerShell 5.1).
.DESCRIPTION
  Acumula todos los fallos en una sola pasada y termina con
  codigo 0 solo si no hay fallos. Chequeos: sintaxis de los
  scripts .ps1 de la carpeta scripts, JSON estricto, JSONC,
  frontmatter de agentes y comandos, sincronia de skills,
  ausencia de BOM, ausencia de secretos reales, scripts
  nombrados en la documentacion publica y chequeos de
  arranque: Comandos utiles identicos entre AGENTS.md y
  CLAUDE.md, titulo de la checklist antes del indice y
  exclusiones solo-Base en la linea activa de robocopy.
.NOTES
  Uso (desde la raiz de la plantilla, en PowerShell):
    powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1
  Modo proyecto nuevo ya rellenado (desde su raiz):
    powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1 -ProyectoNuevo
#>
param(
  [switch]$ProyectoNuevo
)
$ErrorActionPreference = 'Continue'

$script:Failures = New-Object System.Collections.ArrayList

function Add-Failure {
  param([string]$Kind, [string]$Detail)
  [void]$script:Failures.Add([pscustomobject]@{ Kind = $Kind; Detail = $Detail })
}

function Test-Bom {
  param([byte[]]$Bytes)
  if ($null -eq $Bytes -or $Bytes.Length -lt 3) { return $false }
  return (($Bytes[0] -eq 0xEF) -and ($Bytes[1] -eq 0xBB) -and ($Bytes[2] -eq 0xBF))
}

function Test-Frontmatter {
  param([string[]]$Lines)
  if ($null -eq $Lines -or $Lines.Length -eq 0) { return 'archivo vacio, sin frontmatter' }
  if ($Lines[0].Trim() -ne '---') { return 'la primera linea no es ---' }
  $closeIndex = -1
  for ($i = 1; $i -lt $Lines.Length; $i++) {
    if ($Lines[$i].Trim() -eq '---') { $closeIndex = $i; break }
  }
  if ($closeIndex -lt 0) { return 'sin linea de cierre --- del frontmatter' }
  for ($i = 1; $i -lt $closeIndex; $i++) {
    if ($Lines[$i] -match '^\s*description\s*:\s*(.+?)\s*$') {
      $value = $Matches[1].Trim().Trim([char[]]@([char]34, [char]39))
      if ($value.Length -gt 0) { return $null }
    }
  }
  return 'sin clave description no vacia en el frontmatter'
}

function Convert-JsoncToJson {
  param([Parameter(Mandatory = $true)][AllowEmptyString()][string]$Text)
  $builder = New-Object System.Text.StringBuilder
  $inString = $false
  $escaped = $false
  $i = 0
  while ($i -lt $Text.Length) {
    $ch = $Text[$i]
    if ($inString) {
      [void]$builder.Append($ch)
      if ($escaped) { $escaped = $false }
      elseif ($ch -eq '\') { $escaped = $true }
      elseif ($ch -eq '"') { $inString = $false }
      $i++
      continue
    }
    if ($ch -eq '"') {
      $inString = $true
      [void]$builder.Append($ch)
      $i++
      continue
    }
    if ($ch -eq '/' -and ($i + 1) -lt $Text.Length -and $Text[$i + 1] -eq '/') {
      while ($i -lt $Text.Length -and $Text[$i] -ne "`n") { $i++ }
      if ($i -lt $Text.Length) { [void]$builder.Append("`n"); $i++ }
      continue
    }
    if ($ch -eq '/' -and ($i + 1) -lt $Text.Length -and $Text[$i + 1] -eq '*') {
      $i += 2
      while ($i -lt ($Text.Length - 1) -and -not ($Text[$i] -eq '*' -and $Text[$i + 1] -eq '/')) { $i++ }
      if ($i -lt ($Text.Length - 1)) { $i += 2 } else { $i = $Text.Length }
      [void]$builder.Append(' ')
      continue
    }
    if ($ch -eq ',') {
      $j = $i + 1
      $trailing = $false
      while ($j -lt $Text.Length) {
        $look = $Text[$j]
        if ($look -match '\s') { $j++; continue }
        if ($look -eq '/' -and ($j + 1) -lt $Text.Length -and $Text[$j + 1] -eq '/') {
          while ($j -lt $Text.Length -and $Text[$j] -ne "`n") { $j++ }
          continue
        }
        if ($look -eq '/' -and ($j + 1) -lt $Text.Length -and $Text[$j + 1] -eq '*') {
          $j += 2
          while ($j -lt ($Text.Length - 1) -and -not ($Text[$j] -eq '*' -and $Text[$j + 1] -eq '/')) { $j++ }
          if ($j -lt ($Text.Length - 1)) { $j += 2 } else { $j = $Text.Length }
          continue
        }
        if ($look -eq ']' -or $look -eq '}') { $trailing = $true }
        break
      }
      if (-not $trailing) { [void]$builder.Append($ch) }
      $i++
      continue
    }
    [void]$builder.Append($ch)
    $i++
  }
  return $builder.ToString()
}

function Test-SecretLine {
  param([string]$Line)
  if ([string]::IsNullOrEmpty($Line)) { return $false }
  $trimmedLine = $Line.Trim()
  $isCommentLine = $trimmedLine.StartsWith('#') -or $trimmedLine.StartsWith('//')
  if (-not $isCommentLine) {
    $allowedAssignments = @('ADMIN_TOKEN=cambia-esto-por-un-secreto')
    $trimChars = [char[]]@([char]34, [char]39, [char]96)
    $trailingTrimChars = [char[]]@([char]34, [char]39, [char]96, [char]59, [char]41, [char]44, [char]93)
    $assignmentMatches = [regex]::Matches($Line, '(?<![A-Za-z0-9_$])([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(\S*)')
    foreach ($assignmentMatch in $assignmentMatches) {
      $name = $assignmentMatch.Groups[1].Value
      $upperName = $name.ToUpperInvariant()
      $isSensitiveName = ($upperName -match 'TOKEN|SECRET|PASSWORD|PASSWD') -or $upperName.EndsWith('_KEY')
      if (-not $isSensitiveName) { continue }
      $coreValue = $assignmentMatch.Groups[2].Value.Trim($trimChars)
      $coreValue = $coreValue.TrimEnd($trailingTrimChars)
      if ($coreValue.Length -eq 0) { continue }
      if ($coreValue -eq '{env:GITHUB_PERSONAL_ACCESS_TOKEN}') { continue }
      $assignment = $name + '=' + $coreValue
      $isAllowed = $false
      foreach ($allowedAssignment in $allowedAssignments) {
        if ($assignment -ceq $allowedAssignment) { $isAllowed = $true }
      }
      if ($isAllowed) { continue }
      return $true
    }
  }
  $knownPatterns = @(
    'ghp_[A-Za-z0-9_]{20,}',
    'github_pat_[A-Za-z0-9_]{20,}',
    'gho_[A-Za-z0-9_]{20,}',
    'ghu_[A-Za-z0-9_]{20,}',
    'ghs_[A-Za-z0-9_]{20,}',
    'ghr_[A-Za-z0-9_]{20,}',
    'sk-ant-[A-Za-z0-9_-]{20,}',
    'sk-proj-[A-Za-z0-9_-]{20,}',
    'sk-[A-Za-z0-9_-]{24,}',
    'AIza[0-9A-Za-z_-]{20,}',
    'xox[baprs]-[A-Za-z0-9-]{10,}',
    'BEGIN\s+[A-Z0-9 ]*PRIVATE KEY'
  )
  foreach ($knownPattern in $knownPatterns) {
    if ($Line -match $knownPattern) { return $true }
  }
  $bearerMatch = [regex]::Match($Line, 'Bearer\s+(\S+)')
  if ($bearerMatch.Success) {
    $bearerToken = $bearerMatch.Groups[1].Value.Trim([char[]]@([char]34, [char]39, [char]96))
    $bearerToken = $bearerToken.TrimEnd([char[]]@([char]34, [char]39, [char]96, [char]59, [char]44))
    if ($bearerToken.Length -gt 0 -and -not $bearerToken.StartsWith('{env:')) { return $true }
  }
  return $false
}

function Get-SkillDivergences {
  param([string]$Root)
  $result = New-Object System.Collections.ArrayList
  $sides = @(
    [pscustomobject]@{ Label = '.agents/skills'; Path = (Join-Path $Root '.agents\skills') },
    [pscustomobject]@{ Label = '.claude/skills'; Path = (Join-Path $Root '.claude\skills') }
  )
  $maps = @{}
  $dirNames = @{}
  foreach ($side in $sides) {
    $map = @{}
    $names = New-Object System.Collections.ArrayList
    if (Test-Path -LiteralPath $side.Path) {
      foreach ($dir in (Get-ChildItem -LiteralPath $side.Path -Directory -Force -ErrorAction SilentlyContinue)) {
        [void]$names.Add($dir.Name)
      }
      if (([IO.Directory]::Exists($side.Path))) {
        foreach ($foundFile in ([IO.Directory]::GetFiles($side.Path, '*', [IO.SearchOption]::AllDirectories))) {
          $relative = $foundFile.Substring($side.Path.Length)
          if ($relative.StartsWith('\') -or $relative.StartsWith('/')) { $relative = $relative.Substring(1) }
          $relative = $relative.Replace('\', '/')
          $hash = (Get-FileHash -LiteralPath $foundFile -Algorithm SHA256).Hash
          $map[$relative] = $hash
        }
      }
    }
    $maps[$side.Label] = $map
    $dirNames[$side.Label] = $names
  }
  $leftDirs = $dirNames['.agents/skills']
  $rightDirs = $dirNames['.claude/skills']
  $missingLeftDirs = @{}
  $missingRightDirs = @{}
  foreach ($name in $leftDirs) {
    if ($rightDirs -notcontains $name) {
      [void]$result.Add('skill solo en .agents/skills: ' + $name + ' (falta en .claude/skills)')
      $missingRightDirs[$name] = $true
    }
  }
  foreach ($name in $rightDirs) {
    if ($leftDirs -notcontains $name) {
      [void]$result.Add('skill solo en .claude/skills: ' + $name + ' (falta en .agents/skills)')
      $missingLeftDirs[$name] = $true
    }
  }
  $leftMap = $maps['.agents/skills']
  $rightMap = $maps['.claude/skills']
  $allRelative = @(($leftMap.Keys + $rightMap.Keys) | Sort-Object -Unique)
  foreach ($relative in $allRelative) {
    $skillName = ($relative -split '/')[0]
    if ($missingLeftDirs.ContainsKey($skillName) -or $missingRightDirs.ContainsKey($skillName)) { continue }
    if (-not $leftMap.ContainsKey($relative)) {
      [void]$result.Add('.claude/skills/' + $relative + ' (falta en .agents/skills)')
    } elseif (-not $rightMap.ContainsKey($relative)) {
      [void]$result.Add('.agents/skills/' + $relative + ' (falta en .claude/skills)')
    } elseif ($leftMap[$relative] -ne $rightMap[$relative]) {
      [void]$result.Add('.agents/skills/' + $relative + ' frente a .claude/skills/' + $relative + ' (contenido distinto)')
    }
  }
  return $result.ToArray()
}

function Get-SectionBody {
  param([string[]]$Lines, [string]$StartPattern)
  $body = New-Object System.Collections.ArrayList
  if ($null -eq $Lines) { return $body.ToArray() }
  $inSection = $false
  foreach ($line in $Lines) {
    if (-not $inSection) {
      if ($line -match $StartPattern) { $inSection = $true }
      continue
    }
    if ($line -match '^\s*##\s') { break }
    [void]$body.Add($line.TrimEnd())
  }
  while ($body.Count -gt 0 -and [string]::IsNullOrWhiteSpace([string]$body[$body.Count - 1])) {
    $body.RemoveAt($body.Count - 1)
  }
  return $body.ToArray()
}

function Test-ChecklistHeader {
  param([string[]]$Lines)
  if ($null -eq $Lines -or $Lines.Length -eq 0) { return 'sin lineas de cabecera en LEEME-PRIMERO.txt' }
  $indexPos = -1
  for ($i = 0; $i -lt $Lines.Length; $i++) {
    if ($Lines[$i].Contains('ndice:')) { $indexPos = $i; break }
  }
  if ($indexPos -lt 0) { return 'sin linea de indice en LEEME-PRIMERO.txt' }
  for ($i = 0; $i -lt $indexPos; $i++) {
    if ($Lines[$i].Contains('Primeros 10 minutos')) { return $null }
  }
  return 'titulo Primeros 10 minutos ausente antes del indice'
}

function Test-ActiveCopyExclusions {
  param([string[]]$Lines)
  if ($null -eq $Lines) { return 'sin lineas en scripts/nuevo-proyecto.ps1' }
  $activeLine = $null
  foreach ($line in $Lines) {
    $trimmedLine = $line.TrimStart()
    if ($trimmedLine.StartsWith('#')) { continue }
    if ($trimmedLine.StartsWith('robocopy ')) { $activeLine = $trimmedLine; break }
  }
  if ($null -eq $activeLine) { return 'sin linea activa de robocopy en scripts/nuevo-proyecto.ps1' }
  $tokens = @($activeLine -split '\s+' | Where-Object { $_ -ne '' })
  $xdPos = [Array]::IndexOf($tokens, '/XD')
  $xfPos = [Array]::IndexOf($tokens, '/XF')
  $xdGroup = @()
  if ($xdPos -ge 0) {
    for ($i = $xdPos + 1; $i -lt $tokens.Count; $i++) {
      if ($tokens[$i].StartsWith('/')) { break }
      $xdGroup += $tokens[$i]
    }
  }
  $xfGroup = @()
  if ($xfPos -ge 0) {
    for ($i = $xfPos + 1; $i -lt $tokens.Count; $i++) {
      if ($tokens[$i].StartsWith('/')) { break }
      $xfGroup += $tokens[$i]
    }
  }
  $missing = New-Object System.Collections.ArrayList
  if ($xdGroup -notcontains 'ejemplo-mini') { [void]$missing.Add('ejemplo-mini tras /XD') }
  if ($xfGroup -notcontains 'resumen-v1.2.6.md') { [void]$missing.Add('resumen-v1.2.6.md tras /XF') }
  if ($missing.Count -gt 0) {
    return 'falta exclusion en la linea activa de robocopy: ' + ($missing.ToArray() -join ', ')
  }
  return $null
}

function Get-StartupFieldLabels {
  $queEs = 'Qu' + [char]0xE9 + ' es:'
  $paraQuienEs = 'Para qui' + [char]0xE9 + 'n es:'
  $tecnologias = 'Tecnolog' + [char]0xED + 'as:'
  return @($queEs, $paraQuienEs, $tecnologias)
}

function Test-PlaceholderLine {
  param([string]$Line)
  if ($null -eq $Line) { return $null }
  if ($Line.Contains('[NOMBRE DEL PROYECTO]')) {
    return 'titulo sin rellenar: marcador [NOMBRE DEL PROYECTO] presente'
  }
  $trimmedLine = $Line.Trim()
  $fieldLine = $trimmedLine
  if ($fieldLine.StartsWith('- ')) { $fieldLine = $fieldLine.Substring(2).TrimStart() }
  foreach ($label in @(Get-StartupFieldLabels)) {
    if ($fieldLine.StartsWith($label)) {
      $value = $fieldLine.Substring($label.Length).Trim()
      if ($value -eq '') { return ('campo sin rellenar: ' + $label) }
    }
  }
  $exampleLine = '- Tests de un proyecto JavaScript (ejemplo, si aplica): `node --test`'
  if ($trimmedLine -ceq $exampleLine) {
    return 'linea-ejemplo de Comandos utiles sin tocar'
  }
  return $null
}

function Get-UsedTitleLine {
  param([string[]]$Lines)
  if ($null -eq $Lines -or $Lines.Length -eq 0) { return $null }
  return $Lines[0].Trim()
}

function Test-InheritedTitle {
  param([string[]]$Lines, [string]$Expected)
  $usedTitle = Get-UsedTitleLine $Lines
  if ($null -eq $usedTitle) { return $false }
  return ($usedTitle -ceq $Expected)
}

function Test-DataIgnored {
  param([string]$Root, [string[]]$GitignoreLines)
  if ($null -eq $GitignoreLines) { return $false }
  $hasActiveEntry = $false
  foreach ($gitignoreLine in $GitignoreLines) {
    if ($gitignoreLine.Trim() -ceq 'data/') { $hasActiveEntry = $true; break }
  }
  if (-not $hasActiveEntry) { return $false }
  $dataPath = Join-Path $Root 'data'
  if (-not (Test-Path -LiteralPath $dataPath)) { return $false }
  $dataFiles = @([IO.Directory]::GetFiles($dataPath, '*', [IO.SearchOption]::AllDirectories))
  return ($dataFiles.Count -gt 0)
}

# --- Programa principal ---

if (-not [string]::IsNullOrEmpty($PSScriptRoot)) {
  $root = Split-Path $PSScriptRoot -Parent
} else {
  $root = (Get-Location).Path
}
if ([string]::IsNullOrEmpty($root)) { $root = (Get-Location).Path }

Write-Host ''
Write-Host '=== Verificacion de la plantilla Base ==='
Write-Host "Raiz comprobada: $root"
Write-Host ''

# Sintaxis de los scripts .ps1 de la carpeta scripts (incluido este).
$scriptsPath = Join-Path $root 'scripts'
$scriptFiles = @()
if (Test-Path -LiteralPath $scriptsPath) {
  $scriptFiles = @(Get-ChildItem -LiteralPath $scriptsPath -Filter '*.ps1' -File | Sort-Object Name)
}
foreach ($scriptFile in $scriptFiles) {
  $parseTokens = $null
  $parseErrors = $null
  [void][System.Management.Automation.Language.Parser]::ParseFile($scriptFile.FullName, [ref]$parseTokens, [ref]$parseErrors)
  if ($null -ne $parseErrors -and $parseErrors.Count -gt 0) {
    foreach ($parseError in $parseErrors) {
      Add-Failure 'sintaxis' ($scriptFile.Name + ' linea ' + $parseError.Extent.StartLineNumber + ': ' + $parseError.Message)
    }
  }
}

# Recogida de archivos para JSON y JSONC (sin .git ni node_modules).
$allFilesForJson = @()
if (Test-Path -LiteralPath $root) {
  $allFilesForJson = @(Get-ChildItem -LiteralPath $root -Recurse -File -Force -ErrorAction SilentlyContinue | Sort-Object FullName)
}
$relativeJsonFiles = foreach ($candidate in $allFilesForJson) {
  $candidateRelative = $candidate.FullName.Substring($root.Length)
  if ($candidateRelative.StartsWith('\') -or $candidateRelative.StartsWith('/')) { $candidateRelative = $candidateRelative.Substring(1) }
  $candidateRelative = $candidateRelative.Replace('\', '/')
  if ($candidateRelative -match '(^|/)(\.git|node_modules)(/|$)') { continue }
  [pscustomobject]@{ File = $candidate; Relative = $candidateRelative }
}

# JSON estricto: todo .json salvo el de configuracion de OpenCode.
foreach ($item in $relativeJsonFiles) {
  if ($item.File.Extension -ne '.json') { continue }
  if ($item.File.Name -eq 'opencode.json') { continue }
  # Manifiestos generados en local e ignorados por git (ver .opencode/.gitignore):
  # no son archivos de la plantilla versionada.
  if ($item.Relative -eq '.opencode/package.json' -or $item.Relative -eq '.opencode/package-lock.json') { continue }
  $jsonText = Get-Content -LiteralPath $item.File.FullName -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
  try {
    [void]($jsonText | ConvertFrom-Json -ErrorAction Stop)
  } catch {
    Add-Failure 'json-estricto' ($item.Relative + ': ' + $_.Exception.Message)
  }
}

# JSONC: el de configuracion de OpenCode y todo .jsonc.
foreach ($item in $relativeJsonFiles) {
  $isJsonc = ($item.File.Name -eq 'opencode.json') -or ($item.File.Extension -eq '.jsonc')
  if (-not $isJsonc) { continue }
  $jsoncText = Get-Content -LiteralPath $item.File.FullName -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
  if ($null -eq $jsoncText) { $jsoncText = '' }
  $cleanJsonText = Convert-JsoncToJson $jsoncText
  try {
    [void]($cleanJsonText | ConvertFrom-Json -ErrorAction Stop)
  } catch {
    Add-Failure 'jsonc' ($item.Relative + ': ' + $_.Exception.Message)
  }
}

# Frontmatter de agentes y comandos de OpenCode.
$frontmatterDirs = @('.opencode\agents', '.opencode\commands')
foreach ($frontmatterDir in $frontmatterDirs) {
  $frontmatterPath = Join-Path $root $frontmatterDir
  if (-not (Test-Path -LiteralPath $frontmatterPath)) {
    Add-Failure 'frontmatter' ('falta la carpeta ' + $frontmatterDir.Replace('\', '/'))
    continue
  }
  $frontmatterFiles = @(Get-ChildItem -LiteralPath $frontmatterPath -Filter '*.md' -File | Sort-Object Name)
  foreach ($frontmatterFile in $frontmatterFiles) {
    $lines = @(Get-Content -LiteralPath $frontmatterFile.FullName -Encoding UTF8 -ErrorAction SilentlyContinue)
    $frontmatterFailure = Test-Frontmatter $lines
    if ($null -ne $frontmatterFailure) {
      $displayPath = $frontmatterDir.Replace('\', '/') + '/' + $frontmatterFile.Name
      Add-Failure 'frontmatter' ($displayPath + ': ' + $frontmatterFailure)
    }
  }
}

# Sincronia de skills entre las dos copias.
foreach ($divergence in @(Get-SkillDivergences $root)) {
  Add-Failure 'skills' $divergence
}

# Conjunto de texto para BOM y secretos (sin .git, node_modules ni .env.local).
$textExtensions = @('.md', '.txt', '.json', '.jsonc', '.ps1', '.psm1', '.yml', '.yaml', '.toml')
$textNames = @('.gitignore', '.gitattributes', '.editorconfig', '.env.example', 'LICENSE')
$textFiles = @()
if (Test-Path -LiteralPath $root) {
  $textFiles = @(Get-ChildItem -LiteralPath $root -Recurse -File -Force -ErrorAction SilentlyContinue | Sort-Object FullName)
}
foreach ($textFile in $textFiles) {
  $textRelative = $textFile.FullName.Substring($root.Length)
  if ($textRelative.StartsWith('\') -or $textRelative.StartsWith('/')) { $textRelative = $textRelative.Substring(1) }
  $textRelative = $textRelative.Replace('\', '/')
  if ($textRelative -match '(^|/)(\.git|node_modules)(/|$)') { continue }
  if ($textFile.Name -eq '.env.local') { continue }
  $extension = $textFile.Extension.ToLowerInvariant()
  if (($textExtensions -notcontains $extension) -and ($textNames -notcontains $textFile.Name)) { continue }
  $bytes = [IO.File]::ReadAllBytes($textFile.FullName)
  if (Test-Bom $bytes) {
    Add-Failure 'bom' $textRelative
  }
  $textLines = @(Get-Content -LiteralPath $textFile.FullName -Encoding UTF8 -ErrorAction SilentlyContinue)
  for ($lineIndex = 0; $lineIndex -lt $textLines.Length; $lineIndex++) {
    if (Test-SecretLine $textLines[$lineIndex]) {
      Add-Failure 'secretos' ($textRelative + ' linea ' + ($lineIndex + 1))
    }
  }
}

# Documentacion publica: cada script nombrado en README y en la lista del manual.
$readmePath = Join-Path $root 'README.md'
$manualPath = Join-Path $root 'LEEME-PRIMERO.txt'
$readmeText = ''
if (Test-Path -LiteralPath $readmePath) {
  $readmeText = (Get-Content -LiteralPath $readmePath -Raw -Encoding UTF8 -ErrorAction SilentlyContinue)
} else {
  Add-Failure 'documentacion' 'falta README.md'
}
$manualText = ''
if (Test-Path -LiteralPath $manualPath) {
  $manualText = (Get-Content -LiteralPath $manualPath -Raw -Encoding UTF8 -ErrorAction SilentlyContinue)
} else {
  Add-Failure 'documentacion' 'falta LEEME-PRIMERO.txt'
}

$readmeSectionText = ''
if (-not [string]::IsNullOrEmpty($readmeText)) {
  $readmeLines = @($readmeText -split "\r?\n")
  $inScriptsSection = $false
  $readmeSectionLines = New-Object System.Collections.ArrayList
  foreach ($readmeLine in $readmeLines) {
    if ($readmeLine -match '^##\s') {
      if ($inScriptsSection) { break }
      if ($readmeLine -match 'Scripts de primera') { $inScriptsSection = $true }
      continue
    }
    if ($inScriptsSection) { [void]$readmeSectionLines.Add($readmeLine) }
  }
  $readmeSectionText = ($readmeSectionLines.ToArray() -join "`n")
  if ([string]::IsNullOrEmpty($readmeSectionText)) {
    Add-Failure 'documentacion' 'README.md sin seccion de scripts de primera configuracion'
  }
}

$manualSectionText = ''
if (-not [string]::IsNullOrEmpty($manualText)) {
  $manualLines = @($manualText -split "\r?\n")
  $inManualScripts = $false
  $manualSectionLines = New-Object System.Collections.ArrayList
  foreach ($manualLine in $manualLines) {
    if ($manualLine -match 'Scripts de primera') { $inManualScripts = $true }
    if ($inManualScripts) { [void]$manualSectionLines.Add($manualLine) }
  }
  $manualSectionText = ($manualSectionLines.ToArray() -join "`n")
  if ([string]::IsNullOrEmpty($manualSectionText)) {
    Add-Failure 'documentacion' 'LEEME-PRIMERO.txt sin lista de scripts en su seccion 9'
  }
}

foreach ($scriptFile in $scriptFiles) {
  if (-not [string]::IsNullOrEmpty($readmeSectionText) -and ($readmeSectionText.IndexOf($scriptFile.Name) -lt 0)) {
    Add-Failure 'documentacion' ('script sin nombrar en la tabla de README.md: ' + $scriptFile.Name)
  }
  if (-not [string]::IsNullOrEmpty($manualSectionText) -and ($manualSectionText.IndexOf($scriptFile.Name) -lt 0)) {
    Add-Failure 'documentacion' ('script sin nombrar en la lista de la seccion 9 de LEEME-PRIMERO.txt: ' + $scriptFile.Name)
  }
}

# Arranque: Comandos utiles identicos, cabecera del manual y exclusiones de la copia.
$agentsPath = Join-Path $root 'AGENTS.md'
$claudePath = Join-Path $root 'CLAUDE.md'
$agentsLines = @()
if (Test-Path -LiteralPath $agentsPath) {
  $agentsLines = @(Get-Content -LiteralPath $agentsPath -Encoding UTF8 -ErrorAction SilentlyContinue)
}
$claudeLines = @()
if (Test-Path -LiteralPath $claudePath) {
  $claudeLines = @(Get-Content -LiteralPath $claudePath -Encoding UTF8 -ErrorAction SilentlyContinue)
}
$agentsBody = @(Get-SectionBody $agentsLines '^\s*##\s+Comandos')
$claudeBody = @(Get-SectionBody $claudeLines '^\s*##\s+Comandos')
if ($agentsBody.Count -eq 0) {
  Add-Failure 'comandos-utiles' 'falta la seccion Comandos utiles en AGENTS.md'
}
if ($claudeBody.Count -eq 0) {
  Add-Failure 'comandos-utiles' 'falta la seccion Comandos utiles en CLAUDE.md'
}
if ($agentsBody.Count -gt 0 -and $claudeBody.Count -gt 0 -and (($agentsBody -join "`n") -cne ($claudeBody -join "`n"))) {
  Add-Failure 'comandos-utiles' 'la seccion Comandos utiles difiere entre AGENTS.md y CLAUDE.md'
}

$leemeLines = @()
if (-not [string]::IsNullOrEmpty($manualText)) {
  $leemeLines = @($manualText -split "\r?\n")
}
$headerFailure = Test-ChecklistHeader $leemeLines
if ($null -ne $headerFailure) {
  Add-Failure 'cabecera' ('LEEME-PRIMERO.txt: ' + $headerFailure)
}

$newProjectPath = Join-Path $root 'scripts\nuevo-proyecto.ps1'
$newProjectLines = @()
if (Test-Path -LiteralPath $newProjectPath) {
  $newProjectLines = @(Get-Content -LiteralPath $newProjectPath -Encoding UTF8 -ErrorAction SilentlyContinue)
}
$exclusionFailure = Test-ActiveCopyExclusions $newProjectLines
if ($null -ne $exclusionFailure) {
  Add-Failure 'exclusiones' ('scripts/nuevo-proyecto.ps1: ' + $exclusionFailure)
}

# Placeholders de arranque: solo en modo proyecto nuevo.
if ($ProyectoNuevo) {
  $startupTargets = @(
    [pscustomobject]@{ Name = 'AGENTS.md'; Path = $agentsPath; IsInstructions = $true },
    [pscustomobject]@{ Name = 'CLAUDE.md'; Path = $claudePath; IsInstructions = $true },
    [pscustomobject]@{ Name = 'MEMORY.md'; Path = (Join-Path $root 'MEMORY.md'); IsInstructions = $false }
  )
  foreach ($target in $startupTargets) {
    if (-not (Test-Path -LiteralPath $target.Path)) {
      Add-Failure 'proyecto-nuevo' ($target.Name + ': falta el archivo')
      continue
    }
    $targetLines = @(Get-Content -LiteralPath $target.Path -Encoding UTF8 -ErrorAction SilentlyContinue)
    if ($targetLines.Count -eq 0) {
      Add-Failure 'proyecto-nuevo' ($target.Name + ': titulo sin rellenar (archivo vacio)')
      continue
    }
    $titleFailure = Test-PlaceholderLine $targetLines[0]
    if ($null -ne $titleFailure -and $titleFailure.StartsWith('titulo')) {
      Add-Failure 'proyecto-nuevo' ($target.Name + ': ' + $titleFailure)
    }
    if ($target.IsInstructions) {
      foreach ($targetLine in $targetLines) {
        $lineFailure = Test-PlaceholderLine $targetLine
        if ($null -ne $lineFailure -and ($lineFailure.StartsWith('campo') -or $lineFailure.StartsWith('linea-ejemplo'))) {
          Add-Failure 'proyecto-nuevo' ($target.Name + ': ' + $lineFailure)
        }
      }
    }
  }
  $constitutionTitle = '# Constituci' + [char]0xF3 + 'n ' + [char]0x2014 + ' [NOMBRE DEL PROYECTO]'
  $constitutionLines = @()
  $constitutionPath = Join-Path $root 'docs\constitution.md'
  if (Test-Path -LiteralPath $constitutionPath) {
    $constitutionLines = @(Get-Content -LiteralPath $constitutionPath -Encoding UTF8 -ErrorAction SilentlyContinue)
  }
  if (Test-InheritedTitle $constitutionLines $constitutionTitle) {
    Add-Failure 'proyecto-nuevo' 'docs/constitution.md: titulo heredado sin rellenar'
  }
  $readmeTitle = '# Plantilla Base ' + [char]0x2014 + ' Programa con IA desde el primer d' + [char]0xED + 'a'
  $readmeTitleLines = @()
  if (Test-Path -LiteralPath $readmePath) {
    $readmeTitleLines = @(Get-Content -LiteralPath $readmePath -Encoding UTF8 -ErrorAction SilentlyContinue)
  }
  if (Test-InheritedTitle $readmeTitleLines $readmeTitle) {
    Add-Failure 'proyecto-nuevo' 'README.md: titulo heredado de Base sin rellenar'
  }
  $gitignoreLines = @()
  $gitignorePath = Join-Path $root '.gitignore'
  if (Test-Path -LiteralPath $gitignorePath) {
    $gitignoreLines = @(Get-Content -LiteralPath $gitignorePath -Encoding UTF8 -ErrorAction SilentlyContinue)
  }
  if (Test-DataIgnored $root $gitignoreLines) {
    Add-Failure 'proyecto-nuevo' 'data/: hay archivos que git ignoraria; quita o ajusta la entrada data/ de .gitignore si deben versionarse'
  }
}

# Resumen por chequeo y detalle acumulado.
Write-Host ''
$checkLabels = @(
  [pscustomobject]@{ Kind = 'sintaxis'; Label = 'Sintaxis de scripts (.ps1)' },
  [pscustomobject]@{ Kind = 'json-estricto'; Label = 'JSON estricto' },
  [pscustomobject]@{ Kind = 'jsonc'; Label = 'JSONC (opencode.json y .jsonc)' },
  [pscustomobject]@{ Kind = 'frontmatter'; Label = 'Frontmatter de agentes y comandos' },
  [pscustomobject]@{ Kind = 'skills'; Label = 'Sincronia de skills' },
  [pscustomobject]@{ Kind = 'bom'; Label = 'Sin BOM' },
  [pscustomobject]@{ Kind = 'secretos'; Label = 'Sin secretos reales' },
  [pscustomobject]@{ Kind = 'documentacion'; Label = 'Documentacion publica de scripts' },
  [pscustomobject]@{ Kind = 'comandos-utiles'; Label = 'Comandos utiles identicos en AGENTS.md y CLAUDE.md' },
  [pscustomobject]@{ Kind = 'cabecera'; Label = 'Cabecera Primeros 10 minutos antes del indice' },
  [pscustomobject]@{ Kind = 'exclusiones'; Label = 'Exclusiones solo-Base en la copia' }
)
if ($ProyectoNuevo) {
  $checkLabels += [pscustomobject]@{ Kind = 'proyecto-nuevo'; Label = 'Placeholders de arranque en proyecto nuevo' }
}
foreach ($check in $checkLabels) {
  $checkFailures = @($script:Failures | Where-Object { $_.Kind -eq $check.Kind })
  if ($checkFailures.Count -eq 0) {
    Write-Host ('[OK]    ' + $check.Label) -ForegroundColor Green
  } else {
    Write-Host ('[FALLO] ' + $check.Label + ' (' + $checkFailures.Count + ')') -ForegroundColor Red
  }
}

if ($script:Failures.Count -gt 0) {
  Write-Host ''
  Write-Host ('Fallos acumulados (' + $script:Failures.Count + '):') -ForegroundColor Red
  foreach ($failure in $script:Failures) {
    Write-Host ('- [' + $failure.Kind + '] ' + $failure.Detail)
  }
  Write-Host ''
  Write-Host 'Resultado: HAY FALLOS' -ForegroundColor Red
  exit 1
}

Write-Host ''
Write-Host 'Resultado: sin fallos' -ForegroundColor Green
exit 0
