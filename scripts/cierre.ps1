# cierre.ps1 - Ritual de cierre semanal (solo lectura + copia de seguridad)
# 1) Tests conocidos del taller/proyecto. 2) Foto git. 3) Zip de configs y
#    memoria (sin modelos, sin .env, sin node_modules).
# Uso: powershell -ExecutionPolicy Bypass -File .\scripts\cierre.ps1 [-Raiz <ruta>]
# En workspace lista tests de los subproyectos conocidos; en proyecto suelto,
# el verificador de plantilla si existe. NUNCA hace commit ni push.
param([string]$Raiz = '')
$ErrorActionPreference = 'Continue'
if (-not $Raiz) { $Raiz = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path }
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$ts = Get-Date -Format 'yyyyMMdd-HHmm'
$destino = Join-Path $Raiz 'backups'
New-Item -ItemType Directory -Force -Path $destino | Out-Null
$log = Join-Path $destino ("cierre-" + $ts + ".log")
New-Item -ItemType File -Force -Path $log | Out-Null
$script:Fallos = 0

function Escribir($s) {
    Write-Host $s
    Add-Content -Path $log -Value $s -Encoding UTF8
}

function SinTildes($s) {
    if (-not $s) { return $s }
    $s = $s.Replace([string][char]0xE1, 'a').Replace([string][char]0xE9, 'e')
    $s = $s.Replace([string][char]0xED, 'i').Replace([string][char]0xF3, 'o')
    $s = $s.Replace([string][char]0xFA, 'u').Replace([string][char]0xFC, 'u')
    $s = $s.Replace([string][char]0xF1, 'n').Replace([string][char]0xC1, 'A')
    $s = $s.Replace([string][char]0xC9, 'E').Replace([string][char]0xCD, 'I')
    $s = $s.Replace([string][char]0xD3, 'O').Replace([string][char]0xDA, 'U')
    $s = $s.Replace([string][char]0xDC, 'U').Replace([string][char]0xD1, 'N')
    $s = $s.Replace([string][char]0xA1, '').Replace([string][char]0xBF, '')
    return ($s -replace '[^\x00-\x7F]', '?')
}

function Probar-Comando($nombre, $dir, $exe, $argumentos) {
    Escribir ""
    Escribir ("--- TEST " + $nombre + "  (en " + $dir + ")")
    Push-Location $dir
    try {
        $salida = & $exe @argumentos 2>&1 | Out-String
        $codigo = $LASTEXITCODE
    } finally {
        Pop-Location
    }
    if ($salida) { Escribir (($salida.Trim()) -split "`n" | Select-Object -Last 15 | Out-String).Trim() }
    if ($codigo -eq 0) {
        Escribir ("[OK] " + $nombre)
    } else {
        $script:Fallos++
        Escribir ("[FALLO] " + $nombre + " (codigo " + $codigo + ")")
    }
}

# --- 0. Contexto ---
$subGit = @(Get-ChildItem -LiteralPath $Raiz -Directory |
    Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName '.git') })
$esWorkspace = ($subGit.Count -ge 3)
Escribir ("CIERRE SEMANAL - " + (Get-Date -Format 'yyyy-MM-dd HH:mm') + " (hora local)")
Escribir ("Raiz: " + $Raiz + " | Modo: " + $(if ($esWorkspace) { 'workspace' } else { 'proyecto suelto' }))

# --- 1. Tests ---
Escribir ""
Escribir "== Tests =="
$pyExe = Join-Path $env:LOCALAPPDATA 'Programs\Python\Python312\python.exe'
if (-not (Test-Path -LiteralPath $pyExe)) { $pyExe = 'python' }
if ($esWorkspace) {
    $dirVoz = Join-Path $Raiz 'Voz'
    if (Test-Path -LiteralPath (Join-Path $dirVoz 'tests')) {
        Probar-Comando 'Voz unittest' $dirVoz $pyExe @('-m', 'unittest', 'discover', '-s', 'tests')
    } else { Escribir 'TEST Voz: omitido (sin carpeta tests)' }
    $dirUi = Join-Path $Raiz 'UILoadBat'
    if (Test-Path -LiteralPath (Join-Path $dirUi 'src\logic')) {
        Probar-Comando 'UILoadBat node' $dirUi 'node' @('--test', 'src/logic')
    } else { Escribir 'TEST UILoadBat: omitido (sin src/logic)' }
    $dirBase = Join-Path $Raiz 'Base'
    if (Test-Path -LiteralPath (Join-Path $dirBase 'scripts\verificar-plantilla.ps1')) {
        Probar-Comando 'Base verificador' $dirBase 'powershell' @('-ExecutionPolicy', 'Bypass', '-File', '.\scripts\verificar-plantilla.ps1')
    } else { Escribir 'TEST Base: omitido (sin verificador)' }
    $dirSolar = Join-Path $Raiz 'sistema-solar-ia\SistemaSolarBase'
    if (Test-Path -LiteralPath (Join-Path $dirSolar 'package.json')) {
        Probar-Comando 'SistemaSolarBase npm test' $dirSolar 'npm' @('test')
    } else { Escribir 'TEST SistemaSolarBase: omitido (sin package.json)' }
} else {
    $verificador = Join-Path $Raiz 'scripts\verificar-plantilla.ps1'
    if (Test-Path -LiteralPath $verificador) {
        Probar-Comando 'Verificador de plantilla' $Raiz 'powershell' @('-ExecutionPolicy', 'Bypass', '-File', '.\scripts\verificar-plantilla.ps1')
    } else {
        Escribir 'TEST: sin comando generico; usa el de "Comandos utiles" en AGENTS.md de este proyecto.'
    }
}

# --- 2. Foto git (solo lectura) ---
Escribir ""
Escribir "== Foto git (sin commitear) =="
$todos = @()
if (Test-Path -LiteralPath (Join-Path $Raiz '.git')) { $todos += [PSCustomObject]@{ Name = '(esta carpeta)'; FullName = $Raiz } }
$todos += $subGit
foreach ($p in $todos) {
    $sucios = (git -C $p.FullName status --porcelain 2>$null | Measure-Object -Line).Lines
    $marca = if ($sucios -gt 0) { "SIN COMMITEAR: $sucios" } else { 'limpio' }
    Escribir ("  {0,-24} {1}" -f $p.Name, $marca)
}

# --- 3. Copia de seguridad (configs + memoria, sin modelos ni secretos) ---
Escribir ""
Escribir "== Copia de seguridad =="
$staging = Join-Path $env:TEMP ("opencode\cierre-staging-" + $ts)
New-Item -ItemType Directory -Force -Path $staging | Out-Null
$copiados = New-Object System.Collections.ArrayList

function Copiar-SiExiste($origen, $relDestino) {
    if (-not (Test-Path -LiteralPath $origen)) { return }
    $destinoItem = Join-Path $staging $relDestino
    $padre = Split-Path $destinoItem -Parent
    New-Item -ItemType Directory -Force -Path $padre | Out-Null
    if ((Get-Item -LiteralPath $origen).PSIsContainer) {
        Get-ChildItem -LiteralPath $origen -Recurse -File |
            Where-Object { $_.Name -notlike '.env*' -and $_.FullName -notmatch 'node_modules' } |
            ForEach-Object {
                $rel = $_.FullName.Substring($origen.Length).TrimStart('\')
                $d = Join-Path $destinoItem $rel
                New-Item -ItemType Directory -Force -Path (Split-Path $d -Parent) | Out-Null
                Copy-Item -LiteralPath $_.FullName -Destination $d -Force
                [void]$copiados.Add($relDestino + '\' + $rel)
            }
    } else {
        Copy-Item -LiteralPath $origen -Destination $destinoItem -Force
        [void]$copiados.Add($relDestino)
    }
}

# Ficheros y carpetas propias de esta raiz (presentes o no segun el modo).
foreach ($f in @('MEMORY.md', 'AGENTS.md', 'CLAUDE.md', '.gitignore', 'opencode.jsonc', 'opencode.json',
                 'perfiles.json', 'estado.json', 'entrada.json', 'LEEME.md', 'README.md')) {
    Copiar-SiExiste (Join-Path $Raiz $f) ("workspace\" + $f)
}
foreach ($d in @('.opencode\agents', '.agents\skills', '.claude\agents', '.claude\skills', 'memory', 'docs', 'scripts', 'plugin', 'bats')) {
    Copiar-SiExiste (Join-Path $Raiz $d) ("workspace\" + $d)
}
# Config global de OpenCode (solo opencode.json: nada de service.json ni claves).
$cfgGlobal = Join-Path $env:USERPROFILE '.config\opencode\opencode.json'
Copiar-SiExiste $cfgGlobal 'global-opencode\opencode.json'
$agentsGlobal = Join-Path $env:USERPROFILE '.config\opencode\agents'
Copiar-SiExiste $agentsGlobal 'global-opencode\agents'
# Extras conocidos del workspace (configs de subproyectos clave).
if ($esWorkspace) {
    Copiar-SiExiste (Join-Path $Raiz 'Voz\perfiles.json') 'proyectos\Voz\perfiles.json'
    Copiar-SiExiste (Join-Path $Raiz 'Voz\estado.json') 'proyectos\Voz\estado.json'
    Copiar-SiExiste (Join-Path $Raiz 'Voz\plugin\server.js') 'proyectos\Voz\plugin\server.js'
    Copiar-SiExiste (Join-Path $Raiz 'UILoadBat\configs\config.json') 'proyectos\UILoadBat\configs\config.json'
    Copiar-SiExiste (Join-Path $Raiz 'UILoadBat\bats') 'proyectos\UILoadBat\bats'
    Copiar-SiExiste (Join-Path $Raiz 'Base\opencode.json') 'proyectos\Base\opencode.json'
    Copiar-SiExiste (Join-Path $Raiz 'Base\scripts') 'proyectos\Base\scripts'
    Copiar-SiExiste (Join-Path $Raiz 'ImagenVideo\AGENTS.md') 'proyectos\ImagenVideo\AGENTS.md'
    Copiar-SiExiste (Join-Path $Raiz 'ImagenVideo\opencode.json') 'proyectos\ImagenVideo\opencode.json'
}

# Manifiesto con hashes (el propio manifiesto no se hashea).
$manifiesto = Join-Path $staging 'MANIFIESTO.txt'
$lineasMan = @(
    "Cierre semanal " + (Get-Date -Format 'yyyy-MM-dd HH:mm') + " (hora local)",
    "Raiz: " + $Raiz,
    "Modo: " + $(if ($esWorkspace) { 'workspace' } else { 'proyecto suelto' }),
    "Sin modelos, sin .env, sin node_modules, sin secretos conocidos.",
    "Este manifiesto no se hashea a si mismo.",
    ""
)
foreach ($rel in ($copiados | Sort-Object)) {
    $rutaItem = Join-Path $staging $rel
    if (Test-Path -LiteralPath $rutaItem) {
        $h = (Get-FileHash -LiteralPath $rutaItem -Algorithm SHA256).Hash
        $tam = (Get-Item -LiteralPath $rutaItem).Length
        $lineasMan += ($rel + "  " + $tam + " bytes  sha256:" + $h)
    }
}
Set-Content -LiteralPath $manifiesto -Value $lineasMan -Encoding UTF8

$zip = Join-Path $destino ("cierre-" + $ts + ".zip")
Compress-Archive -Path (Join-Path $staging '*') -DestinationPath $zip -Force
$tamZip = [math]::Round((Get-Item -LiteralPath $zip).Length / 1MB, 2)
Escribir ("Zip creado: " + $zip + " (" + $tamZip + " MB, " + $copiados.Count + " archivos + manifiesto)")
Escribir ("Log: " + $log)

# Limpieza SOLO de nuestro staging temporal.
if ((Split-Path $staging -Leaf) -like 'cierre-staging-*') {
    Remove-Item -LiteralPath $staging -Recurse -Force
    Escribir 'Staging temporal borrado.'
}

Escribir ""
if ($script:Fallos -gt 0) {
    Escribir ("RESULTADO: HAY FALLOS en tests (" + $script:Fallos + "). La copia existe igualmente.")
    exit 1
}
Escribir 'RESULTADO: cierre completo sin fallos. Sin commits: el git queda como estaba.'
exit 0
