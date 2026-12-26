# publicar-version.test.ps1
# Harness de pruebas (sin Pester) para scripts/publicar-version.ps1 (spec 006).
# Requiere: PowerShell 5.1 y Git en el PATH. Archivo .ps1 en ASCII sin BOM.
#
# Uso (desde la raiz del repositorio):
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\specs\006-publicar-version\tests\publicar-version.test.ps1
#
# Que hace:
#   - Crea repositorios git temporales bajo %TEMP% (nunca toca este repo ni
#     publica nada de verdad).
#   - Ejecuta el script real (por ruta absoluta) con el repo temporal como
#     directorio de trabajo y comprueba codigo de salida, salida y estado de git.
#   - Borra siempre la carpeta temporal al terminar, tambien si algo falla.
#   - Codigo de salida: 0 si todos los escenarios pasan, 1 si alguno falla,
#     2 si el harness no puede ejecutarse (sin git, sin script, error propio).
#
# La confirmacion interactiva se responde por entrada estandar: el harness
# prueba primero "si" y, si el script no continua, "s" + i acentuada. Si la
# implementacion final exige otra respuesta afirmativa, se ajusta aqui.

$ErrorActionPreference = 'Stop'

# Codificacion UTF-8 para leer la salida de git y de los procesos hijos y
# poder comparar textos exactos (guion largo y tildes del mensaje de etiqueta).
$script:Utf8 = New-Object System.Text.UTF8Encoding($false)
try {
  [Console]::OutputEncoding = $script:Utf8
  $OutputEncoding = $script:Utf8
} catch {
  # Sin consola adjunta (p. ej. en un servicio) no se puede cambiar la pagina
  # de codigos; se continua y las comparaciones usan solo texto ASCII.
}

$script:RaizRepo = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..\..')).Path
$script:RutaScript = Join-Path $script:RaizRepo 'scripts\publicar-version.ps1'
$script:ExePowerShell = Join-Path $PSHOME 'powershell.exe'
if (-not (Test-Path -LiteralPath $script:ExePowerShell)) { $script:ExePowerShell = 'powershell.exe' }

# Carpeta temporal: se prefiere %TEMP%\opencode cuando existe.
$script:BaseTemporal = Join-Path $env:TEMP 'opencode'
if (-not (Test-Path -LiteralPath $script:BaseTemporal)) { $script:BaseTemporal = $env:TEMP }
$script:RaizTemp = Join-Path $script:BaseTemporal ('publicar-version-tests-' + [guid]::NewGuid().ToString('N').Substring(0, 8))

# Datos comunes de los escenarios (sin acentos: los .ps1 van en ASCII).
$VersionValida = '1.0.0'
$MensajeCommit = 'Publicar la version 1.0.0'
$MensajeChangelog = 'Primera publicacion de prueba'
$ArgumentosValidos = @(
  '-Version', $VersionValida,
  '-MensajeCommit', $MensajeCommit,
  '-MensajeChangelog', $MensajeChangelog
)

$script:ChangelogInicial = @(
  '# Changelog',
  '',
  '## v0.1.0 - 2023-01-01',
  '',
  '- Version inicial de prueba.',
  ''
)

#region Contadores y aserciones

$script:Resultados = New-Object System.Collections.ArrayList
$script:Ok = 0
$script:Fallos = 0
$script:FallosActuales = New-Object System.Collections.ArrayList

function Add-Fallo {
  param([string]$Mensaje)
  [void]$script:FallosActuales.Add($Mensaje)
}

function Test-Condicion {
  param([bool]$Condicion, [string]$Mensaje)
  if (-not $Condicion) { Add-Fallo $Mensaje }
}

function Test-Igual {
  param($Esperado, $Obtenido, [string]$Mensaje)
  $esperadoTexto = if ($null -eq $Esperado) { '<vacio>' } else { [string]$Esperado }
  $obtenidoTexto = if ($null -eq $Obtenido) { '<vacio>' } else { [string]$Obtenido }
  if ($esperadoTexto -ne $obtenidoTexto) {
    Add-Fallo ($Mensaje + ' Esperado: [' + $esperadoTexto + '] Obtenido: [' + $obtenidoTexto + '].')
  }
}

function Test-SinCambios {
  param($Antes, $Despues, [string]$Contexto)
  Test-Igual $Antes.Status $Despues.Status ($Contexto + ': cambio git status --porcelain.')
  Test-Igual $Antes.Head $Despues.Head ($Contexto + ': HEAD cambio (se creo o movio un commit).')
  Test-Igual $Antes.Commits $Despues.Commits ($Contexto + ': cambio el numero de commits.')
  Test-Igual $Antes.Etiquetas $Despues.Etiquetas ($Contexto + ': cambiaron las etiquetas.')
  Test-Igual $Antes.HashChangelog $Despues.HashChangelog ($Contexto + ': cambio el contenido de CHANGELOG.md.')
}

function Ejecutar-Escenario {
  param([string]$Nombre, [scriptblock]$Cuerpo)
  $script:FallosActuales = New-Object System.Collections.ArrayList
  try {
    & $Cuerpo
  } catch {
    Add-Fallo ('Excepcion no controlada en el harness: ' + $_.Exception.Message)
  }
  if ($script:FallosActuales.Count -eq 0) {
    Write-Host ('[OK]    ' + $Nombre) -ForegroundColor Green
    $script:Ok++
    [void]$script:Resultados.Add([pscustomobject]@{ Nombre = $Nombre; Ok = $true })
  } else {
    Write-Host ('[FALLO] ' + $Nombre) -ForegroundColor Red
    foreach ($fallo in $script:FallosActuales) {
      Write-Host ('        - ' + $fallo) -ForegroundColor Yellow
    }
    $script:Fallos++
    [void]$script:Resultados.Add([pscustomobject]@{ Nombre = $Nombre; Ok = $false })
  }
}

#endregion

#region Utilidades de git y de repos temporales

function Invoke-Git {
  param(
    [string]$Repo,
    [string[]]$Argumentos
  )
  # Se silencia stderr: varios escenarios esperan fallos de git a proposito.
  return (& git -C $Repo @Argumentos 2>$null)
}

function New-RepoPrueba {
  param([string]$Nombre, [string]$Rama = 'main')
  $ruta = Join-Path $script:RaizTemp $Nombre
  New-Item -ItemType Directory -Path $ruta -Force | Out-Null
  Invoke-Git $ruta @('init', '--quiet') | Out-Null
  Invoke-Git $ruta @('symbolic-ref', 'HEAD', ('refs/heads/' + $Rama)) | Out-Null
  Invoke-Git $ruta @('config', 'user.name', 'Pruebas SDD') | Out-Null
  Invoke-Git $ruta @('config', 'user.email', 'pruebas@example.com') | Out-Null
  Invoke-Git $ruta @('config', 'commit.gpgsign', 'false') | Out-Null
  Invoke-Git $ruta @('config', 'tag.gpgsign', 'false') | Out-Null
  Set-Content -LiteralPath (Join-Path $ruta 'CHANGELOG.md') -Value $script:ChangelogInicial -Encoding Ascii
  Invoke-Git $ruta @('add', '--', 'CHANGELOG.md') | Out-Null
  Invoke-Git $ruta @('commit', '--quiet', '-m', 'Commit inicial') | Out-Null
  return $ruta
}

function Get-EstadoRepo {
  param([string]$Repo)
  $commits = 0
  $cuenta = (Invoke-Git $Repo @('rev-list', '--count', 'HEAD')) -join ''
  if ($cuenta -match '^\d+$') { $commits = [int]$cuenta }
  $hashChangelog = ''
  $rutaChangelog = Join-Path $Repo 'CHANGELOG.md'
  if (Test-Path -LiteralPath $rutaChangelog) {
    $hashChangelog = (Get-FileHash -LiteralPath $rutaChangelog -Algorithm SHA256).Hash
  }
  return [pscustomobject]@{
    Status = ((Invoke-Git $Repo @('status', '--porcelain')) -join '|')
    Head = ((Invoke-Git $Repo @('rev-parse', 'HEAD')) -join '')
    Commits = $commits
    Etiquetas = ((Invoke-Git $Repo @('tag', '--list')) -join ',')
    HashChangelog = $hashChangelog
  }
}

function Invoke-PublicarVersion {
  param(
    [string]$Repo,
    [string[]]$Argumentos,
    $Entrada = $null,
    [int]$TimeoutMs = 120000
  )
  $partes = @('-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $script:RutaScript + '"'))
  foreach ($argumento in $Argumentos) {
    $partes += ('"' + ($argumento -replace '"', '\"') + '"')
  }
  $comando = ($partes -join ' ')

  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = $script:ExePowerShell
  $psi.Arguments = $comando
  $psi.WorkingDirectory = $Repo
  $psi.UseShellExecute = $false
  $psi.CreateNoWindow = $true
  $psi.RedirectStandardInput = $true
  $psi.RedirectStandardOutput = $true
  $psi.RedirectStandardError = $true

  $proceso = New-Object System.Diagnostics.Process
  $proceso.StartInfo = $psi
  [void]$proceso.Start()
  if ($null -ne $Entrada) { $proceso.StandardInput.WriteLine([string]$Entrada) }
  $proceso.StandardInput.Close()
  $tareaOut = $proceso.StandardOutput.ReadToEndAsync()
  $tareaErr = $proceso.StandardError.ReadToEndAsync()

  if (-not $proceso.WaitForExit($TimeoutMs)) {
    try { $proceso.Kill() } catch { }
    return [pscustomobject]@{
      CodigoSalida = -999
      Salida = 'TIEMPO DE ESPERA AGOTADO: el script no termino (posible espera de entrada).'
      Comando = $comando
    }
  }
  $proceso.WaitForExit()
  $salida = ($tareaOut.Result + $tareaErr.Result)
  return [pscustomobject]@{
    CodigoSalida = $proceso.ExitCode
    Salida = $salida
    Comando = $comando
  }
}

#endregion

#region Cuerpos de escenario reutilizables

function Escenario-VersionInvalida {
  param([string]$NombreRepo, [string]$VersionInvalida)
  $repo = New-RepoPrueba $NombreRepo
  $antes = Get-EstadoRepo $repo
  $resultado = Invoke-PublicarVersion -Repo $repo -Argumentos @(
    '-Version', $VersionInvalida,
    '-MensajeCommit', $MensajeCommit,
    '-MensajeChangelog', $MensajeChangelog
  )
  Test-Condicion ($resultado.CodigoSalida -ne 0) ('Version "' + $VersionInvalida + '": se esperaba codigo de salida distinto de 0. Obtenido: ' + $resultado.CodigoSalida + '.')
  Test-SinCambios $antes (Get-EstadoRepo $repo) ('Version "' + $VersionInvalida + '"')
}

function Escenario-DuplicadoChangelog {
  param([string]$NombreRepo, [switch]$DryRun)
  $repo = New-RepoPrueba $NombreRepo
  $contenido = @(
    '# Changelog',
    '',
    '## v1.0.0 - 2024-01-02',
    '',
    '- Ya publicada.',
    '',
    '## v0.1.0 - 2023-01-01',
    '',
    '- Version inicial de prueba.',
    ''
  )
  Set-Content -LiteralPath (Join-Path $repo 'CHANGELOG.md') -Value $contenido -Encoding Ascii
  Invoke-Git $repo @('add', '--', 'CHANGELOG.md') | Out-Null
  Invoke-Git $repo @('commit', '--quiet', '-m', 'Changelog con la version 1.0.0') | Out-Null
  $antes = Get-EstadoRepo $repo
  $argumentos = @($ArgumentosValidos)
  if ($DryRun) { $argumentos += '-DryRun' }
  $resultado = Invoke-PublicarVersion -Repo $repo -Argumentos $argumentos
  Test-Condicion ($resultado.CodigoSalida -ne 0) ('Se esperaba abortar por duplicado en CHANGELOG.md. Codigo obtenido: ' + $resultado.CodigoSalida + '.')
  Test-Condicion ($resultado.Salida -match 'CHANGELOG') 'La salida no menciona CHANGELOG.md al explicar el duplicado.'
  Test-SinCambios $antes (Get-EstadoRepo $repo) 'Duplicado en CHANGELOG.md'
}

function Escenario-DryRun {
  param([string]$NombreRepo)
  $repo = New-RepoPrueba $NombreRepo
  $antes = Get-EstadoRepo $repo
  $resultado = Invoke-PublicarVersion -Repo $repo -Argumentos @($ArgumentosValidos + '-DryRun')
  Test-Igual 0 $resultado.CodigoSalida '-DryRun debe terminar con codigo 0 en un repo valido.'
  Test-SinCambios $antes (Get-EstadoRepo $repo) '-DryRun'
  Test-Condicion ($resultado.Salida -match 'git push origin main') 'Falta imprimir "git push origin main" en -DryRun.'
  Test-Condicion ($resultado.Salida -match 'git push origin v1\.0\.0') 'Falta imprimir "git push origin v1.0.0" en -DryRun.'
}

function Escenario-CaminoFeliz {
  param([string]$NombreRepo)
  $repo = New-RepoPrueba $NombreRepo
  $antes = Get-EstadoRepo $repo

  # La confirmacion se responde por stdin. Se prueba "si" y, si no continua,
  # "s" + i acentuada (el .ps1 no puede llevar acentos: se construye con [char]).
  $respuestas = @('si', ('s' + [char]0xED))
  $resultado = $null
  foreach ($respuesta in $respuestas) {
    $intento = Invoke-PublicarVersion -Repo $repo -Argumentos $ArgumentosValidos -Entrada $respuesta
    if ($intento.CodigoSalida -eq 0) { $resultado = $intento; break }
    $resultado = $intento
    if ((Get-EstadoRepo $repo).Head -ne $antes.Head) { break }
  }

  if ($resultado.CodigoSalida -ne 0) {
    $resumenSalida = [string]$resultado.Salida
    if ($resumenSalida.Length -gt 700) { $resumenSalida = $resumenSalida.Substring(0, 700) + '...' }
    Add-Fallo ('Se esperaba publicacion correcta (codigo 0). Obtenido: ' + $resultado.CodigoSalida + '. Salida: ' + $resumenSalida)
    return
  }

  $despues = Get-EstadoRepo $repo

  # Un unico commit nuevo, solo con CHANGELOG.md y con el mensaje exacto.
  Test-Igual ($antes.Commits + 1) $despues.Commits 'Se esperaba exactamente un commit nuevo.'
  $mensajeObtenido = ((Invoke-Git $repo @('log', '-1', '--pretty=%B')) -join "`n").Trim()
  Test-Igual $MensajeCommit $mensajeObtenido 'El mensaje del commit debe ser exactamente -MensajeCommit.'
  $archivos = @(Invoke-Git $repo @('show', '--name-only', '--pretty=format:', 'HEAD') | Where-Object { $_ -ne '' })
  Test-Igual 'CHANGELOG.md' ($archivos -join ',') 'El commit de publicacion debe contener solo CHANGELOG.md.'

  # Etiqueta anotada v1.0.0 sobre el commit de publicacion, con su mensaje.
  Test-Igual 'v1.0.0' $despues.Etiquetas 'Se esperaba la etiqueta v1.0.0.'
  $tipoEtiqueta = ((Invoke-Git $repo @('cat-file', '-t', 'v1.0.0')) -join '').Trim()
  Test-Igual 'tag' $tipoEtiqueta 'v1.0.0 debe ser una etiqueta anotada.'
  $commitEtiqueta = ((Invoke-Git $repo @('rev-list', '-n', '1', 'v1.0.0')) -join '').Trim()
  Test-Igual $despues.Head $commitEtiqueta 'La etiqueta debe apuntar al commit de publicacion.'
  $mensajeEtiqueta = ((Invoke-Git $repo @('for-each-ref', 'refs/tags/v1.0.0', '--format=%(contents)')) -join "`n")
  Test-Condicion ($mensajeEtiqueta -match '1\.0\.0') 'El mensaje de la etiqueta no incluye la version.'
  Test-Condicion ($mensajeEtiqueta -match [regex]::Escape($MensajeChangelog)) 'El mensaje de la etiqueta no incluye -MensajeChangelog.'

  # CHANGELOG: cabecera intacta, entrada nueva antes que las anteriores y vineta.
  $lineas = @(Get-Content -LiteralPath (Join-Path $repo 'CHANGELOG.md'))
  Test-Igual '# Changelog' ([string]$lineas[0]).TrimStart([char]0xFEFF).Trim() 'La primera linea del CHANGELOG debe seguir siendo "# Changelog".'
  $primerEncabezado = ([string[]]($lineas | Where-Object { $_ -match '^## ' }) | Select-Object -First 1)
  Test-Condicion ($primerEncabezado -match '^## v1\.0\.0 ') 'La entrada nueva debe ir antes del primer encabezado "## v..." existente.'
  Test-Condicion (($lineas -join "`n") -match [regex]::Escape('- ' + $MensajeChangelog)) 'Falta la vineta con -MensajeChangelog bajo la entrada nueva.'

  # Comandos de push impresos y nada pusheado.
  Test-Condicion ($resultado.Salida -match 'git push origin main') 'Falta imprimir "git push origin main" al terminar bien.'
  Test-Condicion ($resultado.Salida -match 'git push origin v1\.0\.0') 'Falta imprimir "git push origin v1.0.0" al terminar bien.'
  Test-Igual '' (((Invoke-Git $repo @('remote')) -join '').Trim()) 'El script no debe configurar remotos.'
  Test-Igual '' (((Invoke-Git $repo @('for-each-ref', 'refs/remotes')) -join '').Trim()) 'No debe existir ninguna referencia remota (el script nunca pushea).'
}

#endregion

#region Escenarios

$codigoSalida = 2
try {
  if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw 'No se encontro git en el PATH.'
  }
  if (-not (Test-Path -LiteralPath $script:RutaScript)) {
    throw ('No existe el script bajo prueba: ' + $script:RutaScript)
  }

  New-Item -ItemType Directory -Path $script:RaizTemp -Force | Out-Null

  Write-Host 'Harness de publicar-version.ps1 (spec 006)'
  Write-Host ('Script bajo prueba: ' + $script:RutaScript)
  Write-Host ('Repos temporales en: ' + $script:RaizTemp)
  Write-Host ''

  # --- Caso base: firma de parametros (RF-9) ---
  Ejecutar-Escenario 'Parametros obligatorios faltantes aborta sin cambios' {
    $repo = New-RepoPrueba 'parametros-faltantes'
    $antes = Get-EstadoRepo $repo
    $resultado = Invoke-PublicarVersion -Repo $repo -Argumentos @('-Version', $VersionValida)
    Test-Condicion ($resultado.CodigoSalida -ne 0) ('Se esperaba codigo de salida distinto de 0. Obtenido: ' + $resultado.CodigoSalida + '.')
    Test-SinCambios $antes (Get-EstadoRepo $repo) 'Parametros faltantes'
  }

  # --- RF-1: estado inicial ---
  Ejecutar-Escenario 'Aborta en rama distinta de main' {
    $repo = New-RepoPrueba 'rama-incorrecta'
    Invoke-Git $repo @('checkout', '--quiet', '-b', 'develop') | Out-Null
    $antes = Get-EstadoRepo $repo
    $resultado = Invoke-PublicarVersion -Repo $repo -Argumentos $ArgumentosValidos
    Test-Condicion ($resultado.CodigoSalida -ne 0) ('Se esperaba abortar fuera de main. Codigo obtenido: ' + $resultado.CodigoSalida + '.')
    Test-Condicion ($resultado.Salida -match 'main') 'La salida no explica que solo se publica desde main.'
    Test-SinCambios $antes (Get-EstadoRepo $repo) 'Rama incorrecta'
  }

  Ejecutar-Escenario 'Aborta con arbol sucio (archivo sin trackear)' {
    $repo = New-RepoPrueba 'arbol-sucio-sin-trackear'
    $rutaSucio = Join-Path $repo 'nota-sin-trackear.txt'
    Set-Content -LiteralPath $rutaSucio -Value 'pendiente' -Encoding Ascii
    $antes = Get-EstadoRepo $repo
    $resultado = Invoke-PublicarVersion -Repo $repo -Argumentos $ArgumentosValidos
    Test-Condicion ($resultado.CodigoSalida -ne 0) ('Se esperaba abortar con el arbol sucio. Codigo obtenido: ' + $resultado.CodigoSalida + '.')
    Test-Condicion ($resultado.Salida -match 'limpio') 'La salida no explica que el arbol debe estar limpio.'
    Test-Condicion (Test-Path -LiteralPath $rutaSucio) 'El script no debe borrar archivos sin trackear.'
    Test-SinCambios $antes (Get-EstadoRepo $repo) 'Arbol sucio (sin trackear)'
  }

  Ejecutar-Escenario 'Aborta con arbol sucio (cambio en stage)' {
    $repo = New-RepoPrueba 'arbol-sucio-stage'
    $contenido = @($script:ChangelogInicial) + @('', '- Linea preparada sin commitear.')
    Set-Content -LiteralPath (Join-Path $repo 'CHANGELOG.md') -Value $contenido -Encoding Ascii
    Invoke-Git $repo @('add', '--', 'CHANGELOG.md') | Out-Null
    $antes = Get-EstadoRepo $repo
    $resultado = Invoke-PublicarVersion -Repo $repo -Argumentos $ArgumentosValidos
    Test-Condicion ($resultado.CodigoSalida -ne 0) ('Se esperaba abortar con cambios en stage. Codigo obtenido: ' + $resultado.CodigoSalida + '.')
    Test-SinCambios $antes (Get-EstadoRepo $repo) 'Arbol sucio (stage)'
  }

  # --- RF-2: validacion de version ---
  Ejecutar-Escenario 'Aborta con version con prefijo v' {
    Escenario-VersionInvalida 'version-prefijo-v' 'v1.0.0'
  }
  Ejecutar-Escenario 'Aborta con version con ceros a la izquierda' {
    Escenario-VersionInvalida 'version-ceros' '1.02.3'
  }
  Ejecutar-Escenario 'Aborta con version con formato invalido' {
    Escenario-VersionInvalida 'version-formato' '1.0'
  }
  Ejecutar-Escenario 'Aborta con version con sufijo' {
    Escenario-VersionInvalida 'version-sufijo' '1.0.0-beta'
  }

  # --- RF-2: duplicados canonicos ---
  Ejecutar-Escenario 'Aborta si la version ya esta en CHANGELOG.md' {
    Escenario-DuplicadoChangelog 'duplicado-changelog'
  }
  Ejecutar-Escenario '-DryRun tambien aborta con version duplicada en CHANGELOG.md' {
    Escenario-DuplicadoChangelog 'duplicado-changelog-dryrun' -DryRun
  }

  Ejecutar-Escenario 'Aborta si la etiqueta ya existe' {
    $repo = New-RepoPrueba 'etiqueta-duplicada'
    Invoke-Git $repo @('tag', '-a', 'v1.0.0', '-m', 'Etiqueta existente') | Out-Null
    $antes = Get-EstadoRepo $repo
    $resultado = Invoke-PublicarVersion -Repo $repo -Argumentos $ArgumentosValidos
    Test-Condicion ($resultado.CodigoSalida -ne 0) ('Se esperaba abortar por etiqueta duplicada. Codigo obtenido: ' + $resultado.CodigoSalida + '.')
    Test-Condicion ($resultado.Salida -match 'etiqueta') 'La salida no explica el duplicado de etiqueta.'
    Test-SinCambios $antes (Get-EstadoRepo $repo) 'Etiqueta duplicada'
  }

  # --- RF-2: referencias externas (solo aviso, no bloquea) ---
  Ejecutar-Escenario 'Aviso de referencia externa no bloquea (-DryRun)' {
    $repo = New-RepoPrueba 'referencia-externa'
    Set-Content -LiteralPath (Join-Path $repo 'README.md') -Value @('# Nota', '', 'Este texto menciona v1.0.0 sin publicarla.') -Encoding Ascii
    Invoke-Git $repo @('add', '--', 'README.md') | Out-Null
    Invoke-Git $repo @('commit', '--quiet', '-m', 'README con referencia a la version') | Out-Null
    $antes = Get-EstadoRepo $repo
    $resultado = Invoke-PublicarVersion -Repo $repo -Argumentos @($ArgumentosValidos + '-DryRun')
    Test-Igual 0 $resultado.CodigoSalida 'Una referencia externa solo debe avisar: se esperaba codigo 0.'
    Test-Condicion ($resultado.Salida -match 'README\.md') 'La salida no avisa de la referencia encontrada en README.md.'
    Test-SinCambios $antes (Get-EstadoRepo $repo) 'Referencia externa'
  }

  # --- RF-10: DryRun ---
  Ejecutar-Escenario '-DryRun no deja cambios ni crea commit ni etiqueta' {
    Escenario-DryRun 'dryrun-limpio'
  }

  # --- RF-3: confirmacion ---
  Ejecutar-Escenario 'Confirmacion negativa aborta sin cambios' {
    $repo = New-RepoPrueba 'confirmacion-negativa'
    $antes = Get-EstadoRepo $repo
    $resultado = Invoke-PublicarVersion -Repo $repo -Argumentos $ArgumentosValidos -Entrada 'no'
    Test-Condicion ($resultado.CodigoSalida -ne 0) ('Se esperaba abortar con respuesta negativa. Codigo obtenido: ' + $resultado.CodigoSalida + '.')
    # Sin esta comprobacion el escenario podria pasar por otro motivo de aborto.
    Test-Condicion ($resultado.Salida -match 'seguro|confirm') 'La salida no muestra peticion de confirmacion ("Seguro") antes de abortar.'
    Test-SinCambios $antes (Get-EstadoRepo $repo) 'Confirmacion negativa'
  }

  # --- RF-4 a RF-8: camino feliz en repo temporal ---
  Ejecutar-Escenario 'Camino feliz: commit, etiqueta y comandos de push' {
    Escenario-CaminoFeliz 'camino-feliz'
  }

  Write-Host ''
  Write-Host '--- Resumen ---'
  Write-Host ('Escenarios ejecutados: ' + ($script:Ok + $script:Fallos))
  Write-Host ('OK:    ' + $script:Ok) -ForegroundColor Green
  if ($script:Fallos -gt 0) {
    Write-Host ('FALLO: ' + $script:Fallos) -ForegroundColor Red
    Write-Host ''
    Write-Host 'Escenarios en rojo (revisa scripts/publicar-version.ps1):'
    foreach ($item in $script:Resultados) {
      if (-not $item.Ok) { Write-Host ('  - ' + $item.Nombre) }
    }
    $codigoSalida = 1
  } else {
    Write-Host 'FALLO: 0'
    $codigoSalida = 0
  }
} catch {
  Write-Host ('[ERROR] ' + $_.Exception.Message) -ForegroundColor Red
  $codigoSalida = 2
} finally {
  Write-Host ''
  Write-Host '--- Limpieza ---'
  $eliminada = $false
  if (Test-Path -LiteralPath $script:RaizTemp) {
    for ($intento = 1; $intento -le 3; $intento++) {
      try {
        Remove-Item -LiteralPath $script:RaizTemp -Recurse -Force -ErrorAction Stop
        $eliminada = $true
        break
      } catch {
        # Algunos objetos de .git quedan bloqueados un instante: reintento con rd.
        & cmd.exe /c ('rd /s /q "' + $script:RaizTemp + '"') 2>$null
        Start-Sleep -Milliseconds 250
      }
    }
  } else {
    $eliminada = $true
  }
  if ($eliminada -and -not (Test-Path -LiteralPath $script:RaizTemp)) {
    Write-Host ('Carpeta temporal eliminada: ' + $script:RaizTemp)
  } else {
    Write-Host ('AVISO: no se pudo eliminar del todo: ' + $script:RaizTemp) -ForegroundColor Yellow
  }
}

exit $codigoSalida

#endregion
