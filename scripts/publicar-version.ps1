# REQUIERE: PowerShell 5.1, Git
# -*- encoding: ascii -*-

# Script para publicar una nueva version (spec 006).
# Implementa RF-1 a RF-10: validaciones iniciales (rama main, arbol limpio,
# formato y duplicados de version, referencias externas solo como aviso),
# confirmacion explicita, actualizacion de CHANGELOG.md, stage y commit,
# etiqueta anotada, manejo de fallos por etapas, comandos de push manuales
# y modo -DryRun.

param(
    [Parameter(Mandatory=$true)]
    [string]$Version, # Version sin prefijo 'v', ej. '1.2.3'

    [Parameter(Mandatory=$true)]
    [string]$MensajeCommit, # Mensaje para el commit

    [Parameter(Mandatory=$true)]
    [string]$MensajeChangelog, # Mensaje para el CHANGELOG.md

    [Parameter(Mandatory=$false)]
    [switch]$DryRun
)

$ErrorActionPreference = 'Continue'
$EmDash = [string][char]0x2014

# --- RF-7: revertir solo CHANGELOG.md tras un fallo ---
# El arbol partia limpio (RF-1), asi que restaurar desde HEAD deja el repo
# como estaba. Si el archivo llego a stagearse, primero se limpia el indice.

function Restore-Changelog {
    param(
        [string]$Ruta,
        [bool]$Staged = $false
    )
    $Ok = $true
    if ($Staged) {
        & git restore --staged -- $Ruta 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) { $Ok = $false }
    }
    & git restore -- $Ruta 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { $Ok = $false }
    return $Ok
}

function Write-RollbackStatus {
    param(
        [string]$Ruta,
        [bool]$Ok
    )
    if ($Ok) {
        Write-Host ("Se revirtio el cambio en '" + $Ruta + "'.") -ForegroundColor Yellow
    } else {
        Write-Host ("ADVERTENCIA: No se pudo revertir automaticamente '" + $Ruta + "'. Ejecuta manualmente: git restore -- " + $Ruta) -ForegroundColor Yellow
    }
}

# --- RF-1: la rama actual debe ser exactamente 'main' ---

$CurrentBranchRaw = & git branch --show-current 2>$null
$BranchExitCode = $LASTEXITCODE
$CurrentBranch = ([string]$CurrentBranchRaw).Trim()

if ($BranchExitCode -ne 0) {
    Write-Host "ERROR: No se pudo consultar la rama actual con git." -ForegroundColor Red
    exit 1
}

if ($CurrentBranch -cne "main") {
    if ($CurrentBranch -eq "") {
        Write-Host "ERROR: Solo se puede publicar desde la rama 'main' (HEAD esta separado o sin rama)." -ForegroundColor Red
    } else {
        Write-Host "ERROR: Solo se puede publicar desde la rama 'main'. Rama actual: '$CurrentBranch'." -ForegroundColor Red
    }
    exit 1
}

# --- RF-1: arbol de trabajo limpio (staged, sin stagear y sin trackear) ---

$GitStatusRaw = @(& git status --porcelain 2>$null)
$StatusExitCode = $LASTEXITCODE

if ($StatusExitCode -ne 0) {
    Write-Host "ERROR: No se pudo consultar el estado del arbol de trabajo con git." -ForegroundColor Red
    exit 1
}

$GitStatusText = ($GitStatusRaw -join "`n").Trim()
if ($GitStatusText.Length -gt 0) {
    Write-Host "ERROR: El arbol de trabajo no esta limpio. Revisa o confirma los cambios pendientes antes de publicar:" -ForegroundColor Red
    foreach ($StatusLine in $GitStatusRaw) {
        if ($null -ne $StatusLine -and ([string]$StatusLine).Trim() -ne "") {
            Write-Host ("  " + $StatusLine) -ForegroundColor Red
        }
    }
    exit 1
}

# --- RF-2: formato de version ---

$VersionPattern = '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'
if (-not ($Version -match $VersionPattern)) {
    Write-Host "ERROR: La version '$Version' no es valida. Debe tener formato X.Y.Z sin prefijo 'v' y sin ceros a la izquierda (ej. 1.2.3)." -ForegroundColor Red
    exit 1
}

$VersionWithV = "v$Version"

# --- RF-2 / RF-4: CHANGELOG.md debe existir y tener encabezados '## ' ---
# RF-4 exige abortar sin cambios si el changelog no existe, esta vacio o no
# contiene ningun encabezado '## '.

$ChangelogPath = "CHANGELOG.md"
if (-not (Test-Path -LiteralPath $ChangelogPath)) {
    Write-Host "ERROR: No existe '$ChangelogPath'. Crea el changelog antes de publicar una version." -ForegroundColor Red
    exit 1
}

$ChangelogFullPath = (Resolve-Path -LiteralPath $ChangelogPath).Path
$ChangelogRaw = [string][System.IO.File]::ReadAllText($ChangelogFullPath)

if ([string]::IsNullOrWhiteSpace($ChangelogRaw)) {
    Write-Host "ERROR: '$ChangelogPath' esta vacio; no se puede insertar la nueva version." -ForegroundColor Red
    exit 1
}

# --- RF-2: duplicado en CHANGELOG.md ---

$VersionLinePattern = '(?m)^## ' + [regex]::Escape($VersionWithV) + '(?: |' + [regex]::Escape($EmDash) + '|\r?$)'

if ($ChangelogRaw -match $VersionLinePattern) {
    Write-Host "ERROR: La version '$VersionWithV' ya existe en '$ChangelogPath'." -ForegroundColor Red
    exit 1
}

# --- RF-4: punto de insercion (antes del primer '## v', o del primer '## ') ---

$ChangelogLines = @($ChangelogRaw -split "\r?\n")
$InsertIndex = -1
for ($i = 0; $i -lt $ChangelogLines.Count; $i++) {
    if ([string]$ChangelogLines[$i] -match '^## v') {
        $InsertIndex = $i
        break
    }
}
if ($InsertIndex -lt 0) {
    for ($i = 0; $i -lt $ChangelogLines.Count; $i++) {
        if ([string]$ChangelogLines[$i] -match '^## ') {
            $InsertIndex = $i
            break
        }
    }
}
if ($InsertIndex -lt 0) {
    Write-Host "ERROR: '$ChangelogPath' no contiene ningun encabezado '## '; no se puede insertar la nueva version." -ForegroundColor Red
    exit 1
}

# --- RF-2: duplicado de la etiqueta Git exacta v<Version> ---

& git show-ref --verify --quiet "refs/tags/$VersionWithV" 2>$null
$TagCheckExit = $LASTEXITCODE

if ($TagCheckExit -eq 0) {
    Write-Host "ERROR: La etiqueta git '$VersionWithV' ya existe." -ForegroundColor Red
    exit 1
} elseif ($TagCheckExit -ne 1) {
    Write-Host "ERROR: No se pudieron consultar las etiquetas de git." -ForegroundColor Red
    exit 1
}

# --- RF-2: otras referencias a la version en archivos de texto (solo aviso) ---

Write-Host "INFO: Buscando otras referencias a '$VersionWithV' en archivos de texto (solo aviso)..." -ForegroundColor Cyan

$GrepArgs = @(
    "-n",
    "-I",
    "-F",
    "-e",
    $VersionWithV,
    "--",
    ".",
    ":(exclude)node_modules/**",
    ":(exclude)specs/004-memoria-escalable/medida/corpus/**"
)

$GrepOutput = @(& git grep @GrepArgs 2>$null)
$GrepCode = $LASTEXITCODE

if ($GrepCode -eq 0) {
    Write-Host "ADVERTENCIA: Se encontraron referencias a '$VersionWithV' en archivos de texto del repositorio (no se modifica nada):" -ForegroundColor Yellow
    foreach ($GrepLine in $GrepOutput) {
        if ($null -ne $GrepLine -and ([string]$GrepLine).Trim() -ne "") {
            Write-Host ("  " + $GrepLine) -ForegroundColor Yellow
        }
    }
} elseif ($GrepCode -eq 1) {
    Write-Host "INFO: No se encontraron otras referencias a '$VersionWithV' en archivos de texto." -ForegroundColor Cyan
} else {
    Write-Host "ADVERTENCIA: No se pudo completar la busqueda de referencias con git grep (codigo $GrepCode)." -ForegroundColor Yellow
}

# --- RF-6: mensaje exacto de la etiqueta anotada ---
# "Version X.Y.Z <em dash> <MensajeChangelog>". El .ps1 es ASCII, asi que
# la 'o' acentuada se construye con [char].

$VersionLabel = 'Versi' + [char]0xF3 + 'n ' + $Version
$TagMessage = $VersionLabel + ' ' + $EmDash + ' ' + $MensajeChangelog

# --- RF-10: modo -DryRun (mismas validaciones, sin cambios reales) ---

if ($DryRun) {
    $Fecha = Get-Date -Format 'yyyy-MM-dd'
    Write-Host ""
    Write-Host "INFO: Modo -DryRun activado: no se escribira ningun archivo ni se creara commit o etiqueta." -ForegroundColor Cyan

    # Punto de insercion simulado en CHANGELOG.md (misma regla que RF-4).
    Write-Host "Simulacion de la entrada que se insertaria en $ChangelogPath :" -ForegroundColor Green
    Write-Host ("## " + $VersionWithV + " " + $EmDash + " " + $Fecha)
    Write-Host ""
    Write-Host ("- " + $MensajeChangelog)

    Write-Host ("INFO: Se insertaria antes de la linea " + ($InsertIndex + 1) + ": " + $ChangelogLines[$InsertIndex])

    Write-Host ""
    Write-Host "Comandos que se ejecutarian en modo real:" -ForegroundColor Green
    Write-Host "git add -- CHANGELOG.md"
    Write-Host ('git commit -m "' + $MensajeCommit + '"')
    Write-Host ('git tag -a ' + $VersionWithV + ' -m "' + $TagMessage + '"')

    Write-Host ""
    Write-Host "Comandos de push manuales que se imprimirian al terminar:" -ForegroundColor Green
    Write-Host "git push origin main"
    Write-Host ("git push origin " + $VersionWithV)

    exit 0
}

# --- RF-3: confirmacion explicita antes del primer cambio real ---
# En -DryRun no se pide (ya se salio arriba). Solo una respuesta afirmativa
# explicita continua; cualquier otra aborta sin cambios.

$SignoInterrogacion = [string][char]0xBF
$SiAcentuado = "s" + [char]0xED
$PreguntaConfirmacion = "Vas a publicar la " + $VersionWithV + " en main. " + $SignoInterrogacion + "Seguro? (escribe 'si' para continuar): "

Write-Host ""
Write-Host $PreguntaConfirmacion -ForegroundColor Cyan -NoNewline
$Respuesta = [Console]::ReadLine()
if ($null -eq $Respuesta) {
    $Respuesta = ""
}
$RespuestaNormalizada = $Respuesta.Trim().ToLowerInvariant()

if (@("si", $SiAcentuado) -notcontains $RespuestaNormalizada) {
    Write-Host "Operacion cancelada: no se realizo ningun cambio." -ForegroundColor Yellow
    exit 1
}

Write-Host "INFO: Validaciones iniciales completadas exitosamente." -ForegroundColor Green

# --- RF-4: actualizacion real de CHANGELOG.md (solo tras la confirmacion) ---

$Fecha = Get-Date -Format 'yyyy-MM-dd'

$Eol = "`n"
if ($ChangelogRaw.Contains("`r`n")) {
    $Eol = "`r`n"
}

$EntradaNueva = @(
    ("## " + $VersionWithV + " " + $EmDash + " " + $Fecha),
    "",
    ("- " + $MensajeChangelog),
    ""
)

$LineasFinales = New-Object System.Collections.ArrayList
if ($InsertIndex -gt 0) {
    for ($i = 0; $i -lt $InsertIndex; $i++) {
        [void]$LineasFinales.Add($ChangelogLines[$i])
    }
}
foreach ($LineaNueva in $EntradaNueva) {
    [void]$LineasFinales.Add($LineaNueva)
}
for ($i = $InsertIndex; $i -lt $ChangelogLines.Count; $i++) {
    [void]$LineasFinales.Add($ChangelogLines[$i])
}

$NuevoContenido = ($LineasFinales.ToArray() -join $Eol)
$Utf8SinBom = New-Object System.Text.UTF8Encoding($false)

try {
    [System.IO.File]::WriteAllText($ChangelogFullPath, $NuevoContenido, $Utf8SinBom)
} catch {
    Write-Host ("ERROR: No se pudo escribir '$ChangelogPath': " + $_.Exception.Message) -ForegroundColor Red
    $RollbackOk = Restore-Changelog -Ruta $ChangelogPath
    Write-RollbackStatus -Ruta $ChangelogPath -Ok $RollbackOk
    Write-Host "No se creo ningun commit ni etiqueta." -ForegroundColor Red
    exit 1
}

Write-Host ("INFO: Entrada de la " + $VersionWithV + " anadida a " + $ChangelogPath + ".") -ForegroundColor Green

# --- RF-5: stage explicito solo de CHANGELOG.md y commit ---

$Staged = $false
& git add -- $ChangelogPath 2>$null
$AddExitCode = $LASTEXITCODE
if ($AddExitCode -ne 0) {
    Write-Host ("ERROR: No se pudo preparar '" + $ChangelogPath + "' para el commit (git add).") -ForegroundColor Red
    $RollbackOk = Restore-Changelog -Ruta $ChangelogPath
    Write-RollbackStatus -Ruta $ChangelogPath -Ok $RollbackOk
    Write-Host "No se creo ningun commit ni etiqueta." -ForegroundColor Red
    exit 1
}
$Staged = $true

$CommitOutput = (& git commit -m "$MensajeCommit" 2>&1 | Out-String).Trim()
$CommitExitCode = $LASTEXITCODE
if ($CommitExitCode -ne 0) {
    Write-Host "ERROR: No se pudo crear el commit de publicacion." -ForegroundColor Red
    if ($CommitOutput.Length -gt 0) {
        Write-Host $CommitOutput -ForegroundColor Red
    }
    $RollbackOk = Restore-Changelog -Ruta $ChangelogPath -Staged $Staged
    Write-RollbackStatus -Ruta $ChangelogPath -Ok $RollbackOk
    Write-Host "No se creo ningun commit ni etiqueta." -ForegroundColor Red
    exit 1
}

Write-Host ("INFO: Commit de publicacion creado con el mensaje: " + $MensajeCommit) -ForegroundColor Green

# --- RF-6: etiqueta anotada vX.Y.Z sobre el commit recien creado ---
# Si falla, el commit permanece (RF-7): se reportan los comandos exactos
# para reintentar solo la etiqueta o para deshacer commit y cambio.

$TagOutput = (& git tag -a $VersionWithV -m "$TagMessage" 2>&1 | Out-String).Trim()
$TagExitCode = $LASTEXITCODE
if ($TagExitCode -ne 0) {
    Write-Host ("ERROR: El commit de publicacion se creo, pero no se pudo crear la etiqueta anotada '" + $VersionWithV + "'.") -ForegroundColor Red
    if ($TagOutput.Length -gt 0) {
        Write-Host $TagOutput -ForegroundColor Red
    }
    Write-Host "El commit permanece; el arbol de trabajo sigue limpio." -ForegroundColor Yellow
    Write-Host "Para reintentar solo la etiqueta:" -ForegroundColor Yellow
    Write-Host ('git tag -a ' + $VersionWithV + ' -m "' + $TagMessage + '"')
    Write-Host "Para deshacer el commit y el cambio en CHANGELOG.md:" -ForegroundColor Yellow
    Write-Host "git reset --hard HEAD~1"
    exit 1
}

Write-Host ("INFO: Etiqueta anotada '" + $VersionWithV + "' creada sobre el commit de publicacion.") -ForegroundColor Green

# --- RF-8: comandos de push manuales (el script nunca pushea) ---

Write-Host ""
Write-Host "Publicacion local completada. Ejecuta manualmente:" -ForegroundColor Green
Write-Host "git push origin main"
Write-Host ("git push origin " + $VersionWithV)

exit 0
