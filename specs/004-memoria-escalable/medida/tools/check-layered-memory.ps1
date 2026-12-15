<#
.SYNOPSIS
  Comprueba una memoria en capas (PowerShell 5.1, sin dependencias).

.DESCRIPTION
  Recibe la ruta de una memoria y valida:
  - presupuesto de contexto inicial: resumen <= 30, indice <= 20,
    total <= 50 lineas visibles no vacias;
  - campos obligatorios de cada apunte (decision: que, por que,
    alternativa descartada, fecha y estado) con la fecha validada
    contra el parametro -Hoy (nunca contra el reloj del sistema);
  - coherencia indice de areas <-> archivos de area e indice de
    cada area <-> encabezados de ese area;
  - sustitucion, copia, duplicado exacto y posible conflicto
    entre decisiones vigentes sin enlace entre si;
  - secretos o datos personales: avisa solo por tipo, sin valor;
  - si se pasan puntuaciones, totales de la medida (capas >= 8
    y diferencia neta >= 2; ver Get-MeasureVerdict).
  Cada fallo se imprime con su motivo. Sale con codigo 0 solo si
  no hay fallos; con codigo 1 si algo falla.

  Formato esperado de la memoria (ruta pasada en -Path):
    MEMORY.md               resumen inicial (max. 30 visibles)
    memory/index.md         indice de areas (max. 20 visibles)
    memory/areas/*.md       detalle por area
  Tambien se aceptan resumen.md/summary.md, indice en la raiz y
  una carpeta areas/ en la raiz, como alternativas de la ruta.

  Formato de un apunte dentro de un archivo de area:
    ## <area>-NNN - Titulo corto
    - Tipo: decision|hecho|error
    - Estado: vigente|sustituida
    - Fecha: AAAA-MM-DD (local, nunca futura respecto a -Hoy)
    - Que: ...
    - Por que: ...                  (obligatorio si es decision;
                                     en error vale Como evitar)
    - Alternativa descartada: ...  (obligatorio si es decision)
    - Sustituye a: <area>-NNN o (ninguna)
    - Sustituida por: <area>-NNN o (ninguna)
    - Copia de: <area>-NNN o (ninguna)
  Antes del primer encabezado "##" de cada area va su indice:
  una linea por apunte, "- <area>-NNN - Titulo exacto".

.NOTES
  Uso (desde la raiz del repo):
    powershell -ExecutionPolicy Bypass -File .\specs\004-memoria-escalable\medida\tools\check-layered-memory.ps1 -Path .\specs\004-memoria-escalable\medida\tools\ejemplos\correcto -Hoy 2026-12-15
  Con puntuaciones de la medida (10 por condicion), ejemplo:
    ... -ScoresCapas 1,1,1,1,1,1,1,1,0.5,0.5 -ScoresCurada 0.5,0.5,0.5,0.5,0.5,0.5,0.5,0.5,0.5,0.5
  Las funciones puras (Get-VisibleLineCount, Test-ContextBudget,
  Test-DecisionEntry, Test-AreaIndex, Test-CoherencePairs,
  Find-SecretIssueType, Get-MeasureVerdict) no leen disco ni reloj:
  reciben lineas y la fecha como parametros. Al cargar este archivo
  con dot-sourcing no se ejecuta la parte principal.
#>
param(
  [string]$Path = '',
  [string]$Hoy = '',
  [AllowNull()][object]$ScoresCapas,
  [AllowNull()][object]$ScoresCurada,
  [switch]$GraveCapas,
  [switch]$RnfOk
)
$ErrorActionPreference = 'Continue'

$script:Failures = New-Object System.Collections.ArrayList

function Add-Failure {
  param([string]$Kind, [string]$Detail)
  [void]$script:Failures.Add([pscustomobject]@{ Kind = $Kind; Detail = $Detail })
}

function Remove-Accents {
  param([AllowNull()][string]$Text)
  if ($null -eq $Text) { return '' }
  $result = $Text.Replace([string][char]0xE1, 'a').Replace([string][char]0xE9, 'e')
  $result = $result.Replace([string][char]0xED, 'i').Replace([string][char]0xF3, 'o')
  $result = $result.Replace([string][char]0xFA, 'u').Replace([string][char]0xFC, 'u')
  $result = $result.Replace([string][char]0xF1, 'n').Replace([string][char]0xE0, 'a')
  $result = $result.Replace([string][char]0xE8, 'e').Replace([string][char]0xEC, 'i')
  $result = $result.Replace([string][char]0xF2, 'o').Replace([string][char]0xF9, 'u')
  $result = $result.Replace([string][char]0xC1, 'A').Replace([string][char]0xC9, 'E')
  $result = $result.Replace([string][char]0xCD, 'I').Replace([string][char]0xD3, 'O')
  $result = $result.Replace([string][char]0xDA, 'U').Replace([string][char]0xDC, 'U')
  $result = $result.Replace([string][char]0xD1, 'N').Replace([string][char]0x2014, '-')
  $result = $result.Replace([string][char]0x2013, '-').Replace([string][char]0xA0, ' ')
  return $result
}

function ConvertTo-NormalizedKey {
  param([AllowNull()][string]$Text)
  if ($null -eq $Text) { return '' }
  $folded = (Remove-Accents $Text).ToLowerInvariant()
  $folded = $folded -replace '[^a-z0-9 ]', ' '
  $folded = $folded -replace '\s+', ' '
  return $folded.Trim()
}

function ConvertTo-NormalizedText {
  param([AllowNull()][string]$Text)
  return (ConvertTo-NormalizedKey $Text)
}

function Test-EmptyFieldValue {
  param([AllowNull()][string]$Value)
  if ($null -eq $Value) { return $true }
  $key = ConvertTo-NormalizedKey $Value
  return ($key -eq '' -or $key -eq '-' -or $key -eq 'vacio' -or $key -eq 'ninguna' -or
    $key -eq 'sin rellenar' -or $key -eq 'na' -or $key -eq 'n a')
}

function ConvertTo-LinkId {
  param([AllowNull()][string]$Value)
  if (Test-EmptyFieldValue $Value) { return '' }
  return (ConvertTo-NormalizedKey $Value.Trim())
}

function Get-VisibleLineCount {
  param([AllowNull()][string[]]$Lines)
  $count = 0
  if ($null -eq $Lines) { return 0 }
  foreach ($line in $Lines) {
    if (-not [string]::IsNullOrWhiteSpace([string]$line)) { $count++ }
  }
  return $count
}

function Test-ContextBudget {
  param(
    [AllowNull()][string[]]$SummaryLines,
    [AllowNull()][string[]]$IndexLines
  )
  $problems = New-Object System.Collections.ArrayList
  $summaryCount = Get-VisibleLineCount $SummaryLines
  $indexCount = Get-VisibleLineCount $IndexLines
  if ($summaryCount -gt 30) {
    [void]$problems.Add('el resumen supera 30 lineas visibles (tiene ' + $summaryCount + ')')
  }
  if ($indexCount -gt 20) {
    [void]$problems.Add('el indice de areas supera 20 lineas visibles (tiene ' + $indexCount + ')')
  }
  if (($summaryCount + $indexCount) -gt 50) {
    [void]$problems.Add('el contexto inicial supera 50 lineas visibles en total (tiene ' +
      ($summaryCount + $indexCount) + ': resumen ' + $summaryCount + ' + indice ' + $indexCount + ')')
  }
  return $problems.ToArray()
}

function Get-TitleText {
  param([AllowNull()][string]$Text)
  if ($null -eq $Text) { return '' }
  $trimmed = $Text.Trim()
  $trimmed = $trimmed.Trim([char[]]@([char]0x2D, [char]0x2014, [char]0x2013))
  return $trimmed.Trim()
}

function ConvertTo-Entry {
  param(
    [AllowNull()][string[]]$Lines,
    [string]$FileLabel = '',
    [string]$AreaName = '',
    [int]$StartLine = 1
  )
  $entryId = ''
  $entryTitle = ''
  $fields = @{}
  if ($null -ne $Lines -and $Lines.Length -gt 0) {
    if ([string]$Lines[0] -match '^\s*##\s+(\S+)\s+(.+?)\s*$') {
      $entryId = ([string]$Matches[1]).Trim()
      $entryTitle = (Get-TitleText ([string]$Matches[2]))
    }
    foreach ($line in $Lines) {
      if ([string]$line -match '^\s*-\s+([^:]+):\s*(.*?)\s*$') {
        $labelKey = ConvertTo-NormalizedKey ([string]$Matches[1])
        if (-not $fields.ContainsKey($labelKey)) {
          $fields[$labelKey] = ([string]$Matches[2]).Trim()
        }
      }
    }
  }
  $getField = {
    param([string]$Key)
    if ($fields.ContainsKey($Key)) { return [string]$fields[$Key] }
    return ''
  }
  $idPrefix = ''
  if ($entryId -match '^([A-Za-z]+)-') { $idPrefix = ([string]$Matches[1]).ToLowerInvariant() }
  return [pscustomobject]@{
    Id = $entryId
    IdKey = (ConvertTo-NormalizedKey $entryId)
    IdPrefix = $idPrefix
    Title = $entryTitle
    TipoRaw = (& $getField 'tipo')
    Tipo = (ConvertTo-NormalizedKey (& $getField 'tipo'))
    EstadoRaw = (& $getField 'estado')
    Estado = (ConvertTo-NormalizedKey (& $getField 'estado'))
    FechaRaw = (& $getField 'fecha')
    Que = (& $getField 'que')
    PorQue = (& $getField 'por que')
    ComoEvitar = (& $getField 'como evitar')
    Alternativa = (& $getField 'alternativa descartada')
    SustituyeA = (ConvertTo-LinkId (& $getField 'sustituye a'))
    SustituidaPor = (ConvertTo-LinkId (& $getField 'sustituida por'))
    CopiaDe = (ConvertTo-LinkId (& $getField 'copia de'))
    FileLabel = $FileLabel
    AreaName = $AreaName
    StartLine = $StartLine
  }
}

function Test-DecisionEntry {
  param(
    [AllowNull()][string[]]$Lines,
    [AllowNull()][object]$Today
  )
  $problems = New-Object System.Collections.ArrayList
  $entry = ConvertTo-Entry -Lines $Lines
  $label = $entry.Id
  if ([string]::IsNullOrEmpty($label)) { $label = 'apunte sin id' }
  if ($entry.Id -notmatch '^[a-z]+-[0-9]{3}$') {
    [void]$problems.Add($label + ': el id no tiene formato <area>-NNN')
  }
  if ([string]::IsNullOrEmpty($entry.TipoRaw)) {
    [void]$problems.Add($label + ': falta el campo Tipo')
  } elseif ($entry.Tipo -notin @('decision', 'hecho', 'error')) {
    [void]$problems.Add($label + ': Tipo no valido (debe ser decision, hecho o error)')
  }
  if ([string]::IsNullOrEmpty($entry.EstadoRaw)) {
    [void]$problems.Add($label + ': falta el campo Estado')
  } elseif ($entry.Estado -notin @('vigente', 'sustituida')) {
    [void]$problems.Add($label + ': Estado no valido (debe ser vigente o sustituida)')
  }
  if (Test-EmptyFieldValue $entry.FechaRaw) {
    [void]$problems.Add($label + ': falta el campo Fecha')
  } elseif ($entry.FechaRaw -notmatch '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') {
    [void]$problems.Add($label + ': la Fecha no tiene formato AAAA-MM-DD')
  } else {
    $parsedFecha = [datetime]::MinValue
    $fechaOk = [datetime]::TryParseExact($entry.FechaRaw, 'yyyy-MM-dd',
      [System.Globalization.CultureInfo]::InvariantCulture,
      [System.Globalization.DateTimeStyles]::None, [ref]$parsedFecha)
    if (-not $fechaOk) {
      [void]$problems.Add($label + ': la Fecha no es un dia valido del calendario')
    } else {
      $todayDate = $null
      if ($null -ne $Today) {
        if ($Today -is [string]) {
          $parsedToday = [datetime]::MinValue
          $todayOk = [datetime]::TryParseExact([string]$Today, 'yyyy-MM-dd',
            [System.Globalization.CultureInfo]::InvariantCulture,
            [System.Globalization.DateTimeStyles]::None, [ref]$parsedToday)
          if ($todayOk) { $todayDate = $parsedToday.Date }
        } elseif ($Today -is [datetime]) {
          $todayDate = ([datetime]$Today).Date
        }
      }
      if ($null -ne $todayDate -and $parsedFecha.Date -gt $todayDate) {
        [void]$problems.Add($label + ': la Fecha ' + $entry.FechaRaw +
          ' es posterior a hoy (' + $todayDate.ToString('yyyy-MM-dd') + ')')
      }
    }
  }
  if (Test-EmptyFieldValue $entry.Que) {
    [void]$problems.Add($label + ': falta el campo Que (vacio)')
  }
  if ($entry.Tipo -eq 'decision') {
    if (Test-EmptyFieldValue $entry.PorQue) {
      [void]$problems.Add($label + ': una decision registrada necesita el campo Por que')
    }
    # "(ninguna)" explicito vale si el origen no registra alternativa.
    if ((Test-EmptyFieldValue $entry.Alternativa) -and
        ([string]$entry.Alternativa).Trim() -ine '(ninguna)') {
      [void]$problems.Add($label + ': una decision registrada necesita el campo Alternativa descartada')
    }
  }
  if ($entry.Tipo -eq 'error') {
    if ((Test-EmptyFieldValue $entry.PorQue) -and (Test-EmptyFieldValue $entry.ComoEvitar)) {
      [void]$problems.Add($label + ': un error registrado necesita Como evitar (o Por que)')
    }
  }
  return $problems.ToArray()
}

function Get-IndexEntries {
  param([AllowNull()][string[]]$Lines)
  $result = New-Object System.Collections.ArrayList
  if ($null -eq $Lines) { return $result.ToArray() }
  for ($i = 0; $i -lt $Lines.Length; $i++) {
    $line = [string]$Lines[$i]
    if ($line -notmatch '^\s*-\s+(.+?)\s*$') { continue }
    $rest = ([string]$Matches[1]).Trim()
    $idxId = ''
    $idxTitle = $rest
    if ($rest -match '^([A-Za-z]+-[0-9]{3})\s+(.+?)\s*$') {
      $idxId = ([string]$Matches[1]).Trim()
      $idxTitle = (Get-TitleText ([string]$Matches[2]))
    }
    [void]$result.Add([pscustomobject]@{
      Id = $idxId
      IdKey = (ConvertTo-NormalizedKey $idxId)
      Title = $idxTitle
      LineNumber = ($i + 1)
    })
  }
  return $result.ToArray()
}

function Test-AreaIndex {
  param(
    [AllowNull()][object[]]$IndexLines,
    [AllowNull()][object[]]$Headings
  )
  $problems = New-Object System.Collections.ArrayList
  $headingByKey = @{}
  if ($null -ne $Headings) {
    foreach ($heading in $Headings) {
      $hKey = ConvertTo-NormalizedKey ([string]$heading.Id)
      if (-not [string]::IsNullOrEmpty($hKey) -and -not $headingByKey.ContainsKey($hKey)) {
        $headingByKey[$hKey] = [string]$heading.Title
      }
    }
  }
  $seenIndexKeys = @{}
  if ($null -ne $IndexLines) {
    foreach ($indexEntry in $IndexLines) {
      $iKey = ConvertTo-NormalizedKey ([string]$indexEntry.Id)
      if ([string]::IsNullOrEmpty($iKey)) {
        [void]$problems.Add('entrada de indice sin id valido (linea del indice: ' +
          $indexEntry.LineNumber + '); formato esperado: - <area>-NNN - Titulo')
        continue
      }
      if ($seenIndexKeys.ContainsKey($iKey)) {
        [void]$problems.Add('entrada de indice repetida: ' + $indexEntry.Id)
        continue
      }
      $seenIndexKeys[$iKey] = $true
      if (-not $headingByKey.ContainsKey($iKey)) {
        [void]$problems.Add('la entrada del indice apunta a un detalle inexistente: ' + $indexEntry.Id)
      } elseif ([string]$indexEntry.Title -cne [string]$headingByKey[$iKey]) {
        [void]$problems.Add('el titulo del indice no coincide con el encabezado: ' + $indexEntry.Id)
      }
    }
  }
  if ($null -ne $Headings) {
    foreach ($heading in $Headings) {
      $hKey = ConvertTo-NormalizedKey ([string]$heading.Id)
      if (-not [string]::IsNullOrEmpty($hKey) -and -not $seenIndexKeys.ContainsKey($hKey)) {
        [void]$problems.Add('apunte sin entrada en el indice del area: ' + $heading.Id)
      }
    }
  }
  return $problems.ToArray()
}

function Get-SignificantWords {
  param([AllowNull()][string]$Text)
  $stopWords = @{}
  foreach ($word in @('siempre', 'tambien', 'proyecto', 'sistema', 'memoria',
      'ejemplo', 'correcto', 'incorrecto', 'propio', 'toda', 'todo', 'sobre')) {
    $stopWords[$word] = $true
  }
  $result = New-Object System.Collections.ArrayList
  $normalized = ConvertTo-NormalizedText $Text
  foreach ($word in ($normalized -split ' ')) {
    if ([string]::IsNullOrEmpty($word)) { continue }
    if ($word.Length -lt 6) { continue }
    if ($word -match '^[0-9]+$') { continue }
    if ($stopWords.ContainsKey($word)) { continue }
    if ($result -notcontains $word) { [void]$result.Add($word) }
  }
  return $result.ToArray()
}

function Test-LinkedPair {
  param([object]$A, [object]$B)
  $aId = ConvertTo-NormalizedKey ([string]$A.Id)
  $bId = ConvertTo-NormalizedKey ([string]$B.Id)
  if ($A.SustituyeA -eq $bId -or $B.SustituyeA -eq $aId) { return $true }
  if ($A.SustituidaPor -eq $bId -or $B.SustituidaPor -eq $aId) { return $true }
  if ($A.CopiaDe -eq $bId -or $B.CopiaDe -eq $aId) { return $true }
  return $false
}

function Test-CoherencePairs {
  param([AllowNull()][object[]]$Entries)
  $problems = New-Object System.Collections.ArrayList
  if ($null -eq $Entries -or $Entries.Length -eq 0) { return $problems.ToArray() }
  $byKey = @{}
  foreach ($entry in $Entries) {
    $key = ConvertTo-NormalizedKey ([string]$entry.Id)
    if (-not [string]::IsNullOrEmpty($key) -and -not $byKey.ContainsKey($key)) {
      $byKey[$key] = $entry
    }
  }
  foreach ($entry in $Entries) {
    $label = $entry.Id
    if ([string]::IsNullOrEmpty($label)) { $label = 'apunte sin id' }
    $ownKey = ConvertTo-NormalizedKey ([string]$entry.Id)
    if (-not [string]::IsNullOrEmpty($entry.SustituyeA)) {
      if ($entry.SustituyeA -eq $ownKey) {
        [void]$problems.Add($label + ': no puede sustituirse a si misma')
      } elseif (-not $byKey.ContainsKey($entry.SustituyeA)) {
        [void]$problems.Add($label + ': Sustituye a apunta a un apunte inexistente: ' + $entry.SustituyeA)
      } else {
        $target = $byKey[$entry.SustituyeA]
        if ($target.Estado -ne 'sustituida') {
          [void]$problems.Add('sustitucion incoherente: ' + $label + ' dice sustituir a ' +
            $target.Id + ', pero ' + $target.Id + ' sigue registrada como vigente')
        }
        if ($target.SustituidaPor -ne $ownKey) {
          [void]$problems.Add('enlace de sustitucion sin reciprocidad: ' + $target.Id +
            ' no declara Sustituida por: ' + $entry.Id)
        }
      }
    }
    if (-not [string]::IsNullOrEmpty($entry.SustituidaPor)) {
      if ($entry.SustituidaPor -eq $ownKey) {
        [void]$problems.Add($label + ': no puede estar sustituida por si misma')
      } elseif (-not $byKey.ContainsKey($entry.SustituidaPor)) {
        [void]$problems.Add($label + ': Sustituida por apunta a un apunte inexistente: ' + $entry.SustituidaPor)
      } else {
        $replacement = $byKey[$entry.SustituidaPor]
        if ($replacement.SustituyeA -ne $ownKey) {
          [void]$problems.Add('enlace de sustitucion sin reciprocidad: ' + $entry.Id +
            ' dice estar sustituida por ' + $replacement.Id +
            ', pero ' + $replacement.Id + ' no declara Sustituye a: ' + $entry.Id)
        }
        if ($entry.Estado -ne 'sustituida') {
          [void]$problems.Add($label + ' figura como vigente pero declara estar sustituida por ' +
            $replacement.Id + '; una sustituida no puede aparecer como vigente')
        }
      }
    }
    if ($entry.Estado -eq 'sustituida' -and [string]::IsNullOrEmpty($entry.SustituidaPor)) {
      [void]$problems.Add($label + ': esta sustituida pero no enlaza con la decision que la reemplaza (Sustituida por vacio)')
    }
    if (-not [string]::IsNullOrEmpty($entry.CopiaDe)) {
      if ($entry.CopiaDe -eq $ownKey) {
        [void]$problems.Add($label + ': no puede ser copia de si misma')
      } elseif (-not $byKey.ContainsKey($entry.CopiaDe)) {
        [void]$problems.Add($label + ': Copia de apunta a un apunte inexistente: ' + $entry.CopiaDe)
      }
    }
  }
  for ($i = 0; $i -lt $Entries.Length; $i++) {
    for ($j = $i + 1; $j -lt $Entries.Length; $j++) {
      $first = $Entries[$i]
      $second = $Entries[$j]
      $firstQueKey = ConvertTo-NormalizedText $first.Que
      $secondQueKey = ConvertTo-NormalizedText $second.Que
      $linked = Test-LinkedPair -A $first -B $second
      if (-not $linked -and -not [string]::IsNullOrEmpty($firstQueKey) -and
          $firstQueKey -eq $secondQueKey -and $first.Tipo -eq $second.Tipo) {
        [void]$problems.Add('duplicado exacto sin marcar: ' + $first.Id + ' y ' + $second.Id +
          ' repiten el mismo Que con el mismo efecto practico (marca uno como Copia de)');
      }
      if ($linked) { continue }
      if ($first.Tipo -ne 'decision' -or $second.Tipo -ne 'decision') { continue }
      if ($first.Estado -ne 'vigente' -or $second.Estado -ne 'vigente') { continue }
      $sameTitle = $false
      $firstTitleKey = ConvertTo-NormalizedText $first.Title
      if (-not [string]::IsNullOrEmpty($firstTitleKey) -and
          $firstTitleKey -eq (ConvertTo-NormalizedText $second.Title)) {
        $sameTitle = $true
      }
      $firstWords = @(Get-SignificantWords $first.Que)
      $sharedCount = 0
      foreach ($word in @(Get-SignificantWords $second.Que)) {
        if ($firstWords -contains $word) { $sharedCount++ }
      }
      if ($sameTitle -or $sharedCount -ge 3) {
        $reason = 'mismo titulo'
        if (-not $sameTitle) { $reason = $sharedCount.ToString() + ' palabras clave comunes en el Que' }
        [void]$problems.Add('posible conflicto entre vigentes sin enlace: ' + $first.Id +
          ' y ' + $second.Id + ' (' + $reason + '); decide la persona mantenedora cual manda')
      }
    }
  }
  return $problems.ToArray()
}

function Find-SecretIssueType {
  param([AllowNull()][string[]]$Lines)
  $foundTypes = New-Object System.Collections.ArrayList
  if ($null -eq $Lines) { return $foundTypes.ToArray() }
  $patterns = @(
    [pscustomobject]@{ Type = 'correo electronico'; Pattern = '[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}' },
    [pscustomobject]@{ Type = 'documento de identidad'; Pattern = '\b[0-9]{8}[A-Za-z]\b' },
    [pscustomobject]@{ Type = 'telefono'; Pattern = '(\+34[\s-]*)?[6-9][0-9]{2}[\s-][0-9]{3}[\s-][0-9]{3}\b' },
    [pscustomobject]@{ Type = 'clave o token en texto'; Pattern = '(?i)\b(password|passwd|secret|token|api[_-]?key|clave)\s*[:=]\s*\S+' },
    [pscustomobject]@{ Type = 'clave privada'; Pattern = '(?i)PRIVATE\s+KEY' }
  )
  foreach ($lineText in $Lines) {
    $lineString = [string]$lineText
    if ([string]::IsNullOrEmpty($lineString)) { continue }
    foreach ($patternItem in $patterns) {
      if ($lineString -match $patternItem.Pattern) {
        if ($foundTypes -notcontains $patternItem.Type) {
          [void]$foundTypes.Add([string]$patternItem.Type)
        }
      }
    }
  }
  return $foundTypes.ToArray()
}

function ConvertTo-ScoreArray {
  param([AllowNull()][object]$Value)
  $result = New-Object System.Collections.ArrayList
  if ($null -eq $Value) { return $result.ToArray([double]) }
  $rawItems = New-Object System.Collections.ArrayList
  if ($Value -is [string]) {
    foreach ($rawToken in (([string]$Value) -split '[,;\s]+')) {
      if (-not [string]::IsNullOrEmpty($rawToken.Trim())) { [void]$rawItems.Add($rawToken.Trim()) }
    }
  } else {
    foreach ($rawItem in @($Value)) { [void]$rawItems.Add([string]$rawItem) }
  }
  foreach ($rawText in $rawItems) {
    $parsedScore = 0.0
    $scoreOk = [double]::TryParse([string]$rawText,
      [System.Globalization.NumberStyles]::Float,
      [System.Globalization.CultureInfo]::InvariantCulture, [ref]$parsedScore)
    if (-not $scoreOk) {
      $scoreOk = [double]::TryParse([string]$rawText,
        [System.Globalization.NumberStyles]::Float,
        [System.Globalization.CultureInfo]::CurrentCulture, [ref]$parsedScore)
    }
    if ($scoreOk) {
      [void]$result.Add([double]$parsedScore)
    } else {
      Add-Failure 'totales-medida' 'una puntuacion pasada por parametro no es un numero valido'
      [void]$result.Add(0.0)
    }
  }
  return $result.ToArray([double])
}

function Format-Score {
  param([double]$Value)
  return [string]::Format([System.Globalization.CultureInfo]::InvariantCulture, '{0:0.0}', $Value)
}

function Get-MeasureVerdict {
  param(
    [AllowNull()][double[]]$ScoresCapas,
    [AllowNull()][double[]]$ScoresCurada,
    [switch]$GraveCapas,
    [switch]$RnfOk
  )
  $totalCapas = 0.0
  if ($null -ne $ScoresCapas) {
    foreach ($scoreItem in $ScoresCapas) { $totalCapas += [double]$scoreItem }
  }
  $totalCurada = 0.0
  if ($null -ne $ScoresCurada) {
    foreach ($scoreItem in $ScoresCurada) { $totalCurada += [double]$scoreItem }
  }
  $netDifference = $totalCapas - $totalCurada
  $adopt = ($totalCapas -ge 8.0) -and ($netDifference -ge 2.0) -and (-not $GraveCapas) -and $RnfOk
  return [pscustomobject]@{
    TotalCapas = $totalCapas
    TotalCurada = $totalCurada
    NetDifference = $netDifference
    Adopt = [bool]$adopt
  }
}

function Get-RelativeLabel {
  param([string]$RootPath, [string]$FullPath)
  $label = $FullPath
  if ($FullPath.StartsWith($RootPath)) {
    $label = $FullPath.Substring($RootPath.Length)
  }
  if ($label.StartsWith('\') -or $label.StartsWith('/')) { $label = $label.Substring(1) }
  return $label.Replace('\', '/')
}

# --- Parte principal (solo al ejecutar el archivo, no al cargarlo) ---
if ($MyInvocation.InvocationName -ne '.') {
  Write-Host ''
  Write-Host '=== Comprobacion de memoria en capas ==='

  $todayDate = $null
  $todayText = ''
  if ([string]::IsNullOrWhiteSpace($Hoy)) {
    Add-Failure 'parametro-hoy' 'falta el parametro -Hoy con formato AAAA-MM-DD (fecha local de referencia)'
  } else {
    $parsedHoy = [datetime]::MinValue
    $hoyOk = [datetime]::TryParseExact($Hoy.Trim(), 'yyyy-MM-dd',
      [System.Globalization.CultureInfo]::InvariantCulture,
      [System.Globalization.DateTimeStyles]::None, [ref]$parsedHoy)
    if (-not $hoyOk) {
      Add-Failure 'parametro-hoy' 'el parametro -Hoy no tiene formato AAAA-MM-DD valido'
    } else {
      $todayDate = $parsedHoy.Date
      $todayText = $todayDate.ToString('yyyy-MM-dd')
    }
  }

  $rootPath = ''
  if ([string]::IsNullOrWhiteSpace($Path)) {
    Add-Failure 'parametro-ruta' 'falta el parametro -Path con la ruta de la memoria a comprobar'
  } elseif (-not (Test-Path -LiteralPath $Path -PathType Container)) {
    Add-Failure 'parametro-ruta' 'la ruta de la memoria no existe o no es una carpeta'
  } else {
    $rootPath = (Resolve-Path -LiteralPath $Path).Path
  }

  if (-not [string]::IsNullOrEmpty($rootPath)) {
    Write-Host ('Ruta comprobada: ' + $rootPath)
    if (-not [string]::IsNullOrEmpty($todayText)) {
      Write-Host ('Hoy (parametro): ' + $todayText)
    }

    $summaryFile = $null
    foreach ($candidate in @('MEMORY.md', 'resumen.md', 'summary.md')) {
      $candidatePath = Join-Path $rootPath $candidate
      if (Test-Path -LiteralPath $candidatePath -PathType Leaf) { $summaryFile = $candidatePath; break }
    }
    $indexFile = $null
    foreach ($candidate in @('memory\index.md', 'indice-areas.md', 'indice.md', 'index.md')) {
      $candidatePath = Join-Path $rootPath $candidate
      if (Test-Path -LiteralPath $candidatePath -PathType Leaf) { $indexFile = $candidatePath; break }
    }
    $areasDir = $null
    foreach ($candidate in @('memory\areas', 'areas')) {
      $candidatePath = Join-Path $rootPath $candidate
      if (Test-Path -LiteralPath $candidatePath -PathType Container) { $areasDir = $candidatePath; break }
    }

    $summaryLines = @()
    if ($null -eq $summaryFile) {
      Add-Failure 'archivos' 'falta el resumen inicial (MEMORY.md, resumen.md o summary.md en la raiz de la memoria)'
    } else {
      $summaryLines = @(Get-Content -LiteralPath $summaryFile -Encoding UTF8 -ErrorAction SilentlyContinue)
    }
    $indexLines = @()
    if ($null -eq $indexFile) {
      Add-Failure 'archivos' 'falta el indice de areas (memory/index.md o indice-areas.md en la raiz de la memoria)'
    } else {
      $indexLines = @(Get-Content -LiteralPath $indexFile -Encoding UTF8 -ErrorAction SilentlyContinue)
    }
    $areaFiles = @()
    if ($null -eq $areasDir) {
      Add-Failure 'archivos' 'falta la carpeta de detalle por areas (memory/areas/ o areas/)'
    } else {
      $areaFiles = @(Get-ChildItem -LiteralPath $areasDir -Filter '*.md' -File | Sort-Object Name)
    }

    if ($null -ne $summaryFile -or $null -ne $indexFile) {
      foreach ($budgetProblem in @(Test-ContextBudget -SummaryLines $summaryLines -IndexLines $indexLines)) {
        Add-Failure 'presupuesto-contexto' ([string]$budgetProblem)
      }
    }

    $checkedFiles = New-Object System.Collections.ArrayList
    if ($null -ne $summaryFile) { [void]$checkedFiles.Add($summaryFile) }
    if ($null -ne $indexFile) { [void]$checkedFiles.Add($indexFile) }
    foreach ($areaFileItem in $areaFiles) { [void]$checkedFiles.Add($areaFileItem.FullName) }
    foreach ($checkedPath in $checkedFiles) {
      $checkedLabel = Get-RelativeLabel -RootPath $rootPath -FullPath ([string]$checkedPath)
      $checkedLines = @(Get-Content -LiteralPath ([string]$checkedPath) -Encoding UTF8 -ErrorAction SilentlyContinue)
      for ($scanIndex = 0; $scanIndex -lt $checkedLines.Length; $scanIndex++) {
        foreach ($foundType in @(Find-SecretIssueType -Lines @([string]$checkedLines[$scanIndex]))) {
          Add-Failure 'secretos' ($checkedLabel + ' linea ' + ($scanIndex + 1) +
            ': posible secreto o dato personal de tipo ' + [string]$foundType + ' (valor no mostrado)')
        }
      }
    }

    $allEntries = New-Object System.Collections.ArrayList
    $entryHeadingPattern = '^\s*##\s+[A-Za-z]+-[0-9]{3}\b'
    $anyHeadingPattern = '^\s*##\s+'
    foreach ($areaFileItem in $areaFiles) {
      $areaLabel = Get-RelativeLabel -RootPath $rootPath -FullPath $areaFileItem.FullName
      $areaName = [IO.Path]::GetFileNameWithoutExtension($areaFileItem.Name)
      $areaLines = @(Get-Content -LiteralPath $areaFileItem.FullName -Encoding UTF8 -ErrorAction SilentlyContinue)
      $firstHeadingIndex = $areaLines.Length
      $entryStarts = New-Object System.Collections.ArrayList
      for ($lineIdx = 0; $lineIdx -lt $areaLines.Length; $lineIdx++) {
        if ([string]$areaLines[$lineIdx] -match $anyHeadingPattern -and $firstHeadingIndex -eq $areaLines.Length) {
          $firstHeadingIndex = $lineIdx
        }
        if ([string]$areaLines[$lineIdx] -match $entryHeadingPattern) {
          [void]$entryStarts.Add($lineIdx)
        }
      }
      $preambleLines = @()
      if ($firstHeadingIndex -gt 0) {
        $preambleLines = @($areaLines[0..($firstHeadingIndex - 1)])
      }
      $areaIndexEntries = @(Get-IndexEntries -Lines $preambleLines)
      $areaEntryObjects = New-Object System.Collections.ArrayList
      foreach ($startIdx in $entryStarts) {
        $endIdx = $areaLines.Length
        for ($nextIdx = [int]$startIdx + 1; $nextIdx -lt $areaLines.Length; $nextIdx++) {
          if ([string]$areaLines[$nextIdx] -match $anyHeadingPattern) { $endIdx = $nextIdx; break }
        }
        $blockLines = @()
        if ($endIdx -gt [int]$startIdx) {
          $blockLines = @($areaLines[[int]$startIdx..($endIdx - 1)])
        }
        $entryObject = ConvertTo-Entry -Lines $blockLines -FileLabel $areaLabel -AreaName $areaName -StartLine ([int]$startIdx + 1)
        [void]$areaEntryObjects.Add($entryObject)
        [void]$allEntries.Add($entryObject)
        $entryLabel = $entryObject.Id
        if ([string]::IsNullOrEmpty($entryLabel)) { $entryLabel = 'apunte sin id' }
        foreach ($entryProblem in @(Test-DecisionEntry -Lines $blockLines -Today $todayDate)) {
          Add-Failure 'apuntes' ($areaLabel + ' linea ' + $entryObject.StartLine + ': ' + [string]$entryProblem)
        }
        if (-not [string]::IsNullOrEmpty($entryObject.Id) -and
            -not [string]::IsNullOrEmpty($areaName) -and
            $entryObject.IdPrefix -ne $areaName.ToLowerInvariant()) {
          Add-Failure 'coherencia' ($areaLabel + ' linea ' + $entryObject.StartLine + ': ' +
            $entryLabel + ' no coincide con el area del archivo (' + $areaName + ')')
        }
      }
      foreach ($indexProblem in @(Test-AreaIndex -IndexLines $areaIndexEntries -Headings $areaEntryObjects.ToArray())) {
        Add-Failure 'indice-area' ($areaLabel + ': ' + [string]$indexProblem)
      }
    }

    $idCounts = @{}
    foreach ($globalEntry in $allEntries) {
      $idKeyCheck = ConvertTo-NormalizedKey ([string]$globalEntry.Id)
      if ([string]::IsNullOrEmpty($idKeyCheck)) { continue }
      if ($idCounts.ContainsKey($idKeyCheck)) { $idCounts[$idKeyCheck]++ } else { $idCounts[$idKeyCheck] = 1 }
    }
    foreach ($idKeyCheck in $idCounts.Keys) {
      if ($idCounts[$idKeyCheck] -gt 1) {
        Add-Failure 'coherencia' ('id de apunte duplicado en el conjunto: ' + $idKeyCheck)
      }
    }

    foreach ($coherenceProblem in @(Test-CoherencePairs -Entries $allEntries.ToArray())) {
      $problemText = [string]$coherenceProblem
      $foundLabel = ''
      foreach ($globalEntry in $allEntries) {
        if ($problemText.Contains([string]$globalEntry.Id)) { $foundLabel = $globalEntry.FileLabel; break }
      }
      if (-not [string]::IsNullOrEmpty($foundLabel)) {
        Add-Failure 'coherencia' ($foundLabel + ': ' + $problemText)
      } else {
        Add-Failure 'coherencia' $problemText
      }
    }

    if ($null -ne $indexFile) {
      $indexLabel = Get-RelativeLabel -RootPath $rootPath -FullPath $indexFile
      $referencedPaths = @{}
      $referencedSeen = @{}
      for ($indexIdx = 0; $indexIdx -lt $indexLines.Length; $indexIdx++) {
        $indexLine = [string]$indexLines[$indexIdx]
        if ($indexLine -notmatch '^\s*-\s+') { continue }
        $pathToken = ''
        if ($indexLine -match '([A-Za-z0-9_\-\./\\]+\.md)') { $pathToken = ([string]$Matches[1]).Trim() }
        if ([string]::IsNullOrEmpty($pathToken)) {
          Add-Failure 'indice-areas' ($indexLabel + ' linea ' + ($indexIdx + 1) +
            ': la entrada de area no indica la ruta de su archivo .md')
          continue
        }
        $tokenSlashes = $pathToken.Replace('/', '\')
        $resolvedCandidates = @(
          (Join-Path $rootPath $tokenSlashes),
          (Join-Path $rootPath ('memory\' + $tokenSlashes))
        )
        if ($null -ne $areasDir) {
          $resolvedCandidates += (Join-Path $areasDir ([IO.Path]::GetFileName($tokenSlashes)))
        }
        $resolvedPath = $null
        foreach ($resolvedCandidate in $resolvedCandidates) {
          if (Test-Path -LiteralPath $resolvedCandidate -PathType Leaf) {
            $resolvedPath = (Resolve-Path -LiteralPath $resolvedCandidate).Path
            break
          }
        }
        $referenceKey = $pathToken.ToLowerInvariant()
        if ($null -ne $resolvedPath) { $referenceKey = $resolvedPath.ToLowerInvariant() }
        if ($referencedSeen.ContainsKey($referenceKey)) {
          Add-Failure 'indice-areas' ($indexLabel + ' linea ' + ($indexIdx + 1) +
            ': entrada de area repetida: ' + $pathToken)
          continue
        }
        $referencedSeen[$referenceKey] = $true
        if ($null -eq $resolvedPath) {
          Add-Failure 'indice-areas' ($indexLabel + ' linea ' + ($indexIdx + 1) +
            ': la entrada de area apunta a un archivo inexistente: ' + $pathToken)
        } else {
          $referencedPaths[$resolvedPath.ToLowerInvariant()] = $true
        }
      }
      foreach ($areaFileItem in $areaFiles) {
        $areaFullKey = $areaFileItem.FullName.ToLowerInvariant()
        if (-not $referencedPaths.ContainsKey($areaFullKey)) {
          $orphanLabel = Get-RelativeLabel -RootPath $rootPath -FullPath $areaFileItem.FullName
          Add-Failure 'indice-areas' ('area sin entrada en el indice de areas: ' + $orphanLabel)
        }
      }
    }

    if ($PSBoundParameters.ContainsKey('ScoresCapas') -or $PSBoundParameters.ContainsKey('ScoresCurada')) {
      $capasScores = @(ConvertTo-ScoreArray $ScoresCapas)
      $curadaScores = @(ConvertTo-ScoreArray $ScoresCurada)
      $rnfEffective = $true
      if ($PSBoundParameters.ContainsKey('RnfOk')) { $rnfEffective = [bool]$RnfOk.IsPresent }
      $verdict = Get-MeasureVerdict -ScoresCapas $capasScores -ScoresCurada $curadaScores `
        -GraveCapas:$GraveCapas.IsPresent -RnfOk:$rnfEffective
      $totalsText = 'capas ' + (Format-Score $verdict.TotalCapas) +
        ', curada ' + (Format-Score $verdict.TotalCurada) +
        ', diferencia neta ' + (Format-Score $verdict.NetDifference)
      if ($verdict.TotalCapas -lt 8.0) {
        Add-Failure 'totales-medida' ('la puntuacion de capas no llega a 8 (' + $totalsText + '; esperado capas >= 8,0)')
      }
      if ($verdict.NetDifference -lt 2.0) {
        Add-Failure 'totales-medida' ('la diferencia neta no llega a 2 (' + $totalsText + '; esperado diferencia >= 2,0)')
      }
      if ($GraveCapas.IsPresent) {
        Add-Failure 'totales-medida' ('hay un fallo grave en capas (' + $totalsText + ')')
      }
      if (-not $rnfEffective) {
        Add-Failure 'totales-medida' ('los requisitos de coste, arranque o contexto inicial no se cumplen (' + $totalsText + ')')
      }
      Write-Host ('Totales de medida: ' + $totalsText)
    }
  }

  Write-Host ''
  if ($script:Failures.Count -gt 0) {
    Write-Host ('Fallos acumulados (' + $script:Failures.Count + '):') -ForegroundColor Red
    foreach ($failureItem in $script:Failures) {
      Write-Host ('- [' + $failureItem.Kind + '] ' + $failureItem.Detail)
    }
    Write-Host ''
    Write-Host 'Resultado: HAY FALLOS' -ForegroundColor Red
    exit 1
  }
  Write-Host 'Resultado: sin fallos' -ForegroundColor Green
  exit 0
}
