# doctor.ps1 - Radiografia de solo lectura (workspace o proyecto suelto)
# No toca nada: solo lee git, tests, puertos, Tailscale, disco y herramientas.
# Compatible con PowerShell 5.1 (solo ASCII, sin BOM).
# Uso: powershell -ExecutionPolicy Bypass -File .\scripts\doctor.ps1 [-Raiz <ruta>]
param([string]$Raiz = '')
$ErrorActionPreference = 'SilentlyContinue'
if (-not $Raiz) { $Raiz = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path }
# Consola en UTF-8: si no, PS 5.1 rompe las tildes de git/netsh.
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

function Titulo($t) { Write-Host ''; Write-Host ("== " + $t + " ==") -ForegroundColor Cyan }

function SinTildes($s) {
    # Quita tildes (anadir, movil, Si) y todo resto no-ASCII a '?'.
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

function BuscarTests($dir, $profundidad) {
    $hallados = @()
    if ($profundidad -le 0) { return $hallados }
    foreach ($item in (Get-ChildItem -LiteralPath $dir -Force)) {
        if ($item.PSIsContainer) {
            if ($item.Name -in @('node_modules', '.git', 'modelos', '__pycache__', '.next', 'dist', 'build', 'out')) { continue }
            $hallados += BuscarTests $item.FullName ($profundidad - 1)
        } elseif ($item.Name -like '*.test.js' -or $item.Name -like '*.test.ts' -or $item.Name -like '*.test.tsx' -or $item.Name -like '*_test.py' -or $item.Name -like 'test_*.py') {
            $hallados += $item.FullName
        }
    }
    return $hallados
}

function TamGB($ruta) {
    if (-not (Test-Path -LiteralPath $ruta)) { return 'no existe' }
    $suma = (Get-ChildItem -LiteralPath $ruta -Recurse -File | Measure-Object -Property Length -Sum).Sum
    if (-not $suma) { $suma = 0 }
    return ("{0:N1} GB" -f ($suma / 1GB))
}

function ProbarUrl($nombre, $url) {
    try {
        $null = Invoke-RestMethod -Uri $url -TimeoutSec 2
        Write-Host ("  [OK]  " + $nombre + "  " + $url)
        return $true
    } catch {
        Write-Host ("  [---] " + $nombre + "  sin respuesta (" + $url + ")")
        return $false
    }
}

Write-Host ("DOCTOR del taller - " + (Get-Date -Format 'yyyy-MM-dd HH:mm') + " (hora local)")
Write-Host ("Raiz: " + $Raiz)

Titulo 'Proyectos (git)'
$proyectos = Get-ChildItem -LiteralPath $Raiz -Directory |
    Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName '.git') } |
    Sort-Object Name
$todos = @([PSCustomObject]@{ Name = '(raiz)'; FullName = $Raiz }) + @($proyectos)
foreach ($p in $todos) {
    $rama = git -C $p.FullName rev-parse --abbrev-ref HEAD 2>$null
    $sucios = (git -C $p.FullName status --porcelain 2>$null | Measure-Object -Line).Lines
    $ultimo = git -C $p.FullName log -1 --format='%h %cs %s' 2>$null
    $ultimo = SinTildes $ultimo
    if ($ultimo -and $ultimo.Length -gt 70) { $ultimo = $ultimo.Substring(0, 70) }
    if ($p.Name -eq '(raiz)') {
        $marcaTests = 'tests: (raiz, ver proyectos)'
    } else {
        $tests = (BuscarTests $p.FullName 5 | Measure-Object).Count
        $marcaTests = if ($tests -gt 0) { "tests: $tests" } else { 'tests: --' }
    }
    $marcaSucio = if ($sucios -gt 0) { "SIN COMMITEAR: $sucios" } else { 'limpio' }
    Write-Host ("  {0,-22} rama={1} | {2} | {3} | ultimo: {4}" -f $p.Name, $rama, $marcaSucio, $marcaTests, $ultimo)
}
Write-Host ("  Total proyectos git: " + $proyectos.Count + " (+ raiz)")

Titulo 'Servicios locales (http)'
ProbarUrl 'Voz       ' 'http://127.0.0.1:17890/salud'    | Out-Null
ProbarUrl 'Strata    ' 'http://127.0.0.1:8080/v1/models' | Out-Null
ProbarUrl 'ComfyUI   ' 'http://127.0.0.1:8188/system_stats' | Out-Null
$reglaFw = netsh advfirewall firewall show rule name="Voz-17890" 2>$null | Select-String -Pattern 'Habilitada'
if ($reglaFw) { Write-Host ("  [OK]  Regla firewall Voz-17890: " + (SinTildes ($reglaFw.Line.Trim()))) }
else { Write-Host '  [--]  Regla firewall Voz-17890: no encontrada' }

Titulo 'Tailscale'
$ts = Get-Command tailscale -ErrorAction SilentlyContinue
if ($ts) {
    $estadoTs = tailscale status 2>$null
    if (($estadoTs | Out-String) -match 'stopped') {
        Write-Host '  [--] Tailscale parado (arranca con: tailscale up)'
    } else {
        Write-Host ("  IP tailnet: " + (tailscale ip -4 2>$null))
        $serve = tailscale serve status 2>$null
        if ($serve) { $serve | ForEach-Object { Write-Host ("  serve: " + $_) } }
        else { Write-Host '  serve: sin configuracion' }
        $comp = ($estadoTs | Measure-Object -Line).Lines
        Write-Host ("  Nodos en el tailnet: " + $comp)
    }
} else {
    Write-Host '  tailscale no encontrado en PATH'
}

Titulo 'Configuracion global de OpenCode'
$globalCfg = Join-Path $env:USERPROFILE '.config\opencode\opencode.json'
if (Test-Path -LiteralPath $globalCfg) {
    Write-Host '  opencode.json global: existe'
    if (Select-String -LiteralPath $globalCfg -Pattern 'Voz/plugin/server.js' -Quiet) { Write-Host '  [OK]  Plugin de voz registrado' }
    else { Write-Host '  [--]  Plugin de voz NO registrado' }
    if (Select-String -LiteralPath $globalCfg -Pattern '"voz"' -Quiet) { Write-Host '  [OK]  Comando /voz registrado' }
    else { Write-Host '  [--]  Comando /voz NO registrado' }
} else {
    Write-Host '  opencode.json global: NO existe'
}
# Pines de modelo ACTIVOS en el config global (lineas no comentadas).
foreach ($lineaCfg in (Get-Content -LiteralPath $globalCfg)) {
    $t = $lineaCfg.TrimStart()
    if ($t.StartsWith('//')) { continue }
    if ($t -match '^"model"\s*:\s*"([^"]+)"') { Write-Host ("  Modelo por defecto: " + $Matches[1]) }
    if ($t -match '^"(teamleader|coordinator|planner|implementer|reviewer|title)"\s*:\s*\{\s*"model":\s*"([^"]+)"') {
        Write-Host ("  Pin " + $Matches[1] + ": " + $Matches[2])
    }
}
$politica = Join-Path $Raiz 'docs\politica-modelos.md'
if (Test-Path -LiteralPath $politica) { Write-Host '  Politica de modelos (docs/politica-modelos.md): existe' }
$localCfg = Join-Path $Raiz 'opencode.jsonc'
if (Test-Path -LiteralPath $localCfg) { Write-Host '  opencode.jsonc (raiz): existe' }
$dirAgentes = Join-Path $Raiz '.opencode\agents'
if (Test-Path -LiteralPath $dirAgentes) {
    $nombres = (Get-ChildItem -LiteralPath $dirAgentes -Filter '*.md' | Sort-Object Name | ForEach-Object { $_.BaseName }) -join ', '
    Write-Host ("  Agentes en .opencode/agents: " + $nombres)
} else {
    Write-Host '  Agentes en .opencode/agents: NO existe la carpeta'
}
$dirSkills = Join-Path $Raiz '.agents\skills'
if (Test-Path -LiteralPath $dirSkills) {
    $nombresSkills = (Get-ChildItem -LiteralPath $dirSkills -Directory | Sort-Object Name | ForEach-Object { $_.Name }) -join ', '
    Write-Host ("  Skills en .agents/skills: " + $nombresSkills)
}

Titulo 'Herramientas'
foreach ($h in @('git', 'node', 'python', 'opencode')) {
    # En python preferimos el interprete real al stub de WindowsApps.
    $rutaPython = Join-Path $env:LOCALAPPDATA 'Programs\Python\Python312\python.exe'
    if ($h -eq 'python' -and (Test-Path -LiteralPath $rutaPython)) {
        $ver = (& $rutaPython --version 2>$null | Select-Object -First 1)
        Write-Host ("  {0,-10} {1}  ({2})" -f $h, $ver, $rutaPython)
        continue
    }
    $cmd = Get-Command $h -ErrorAction SilentlyContinue
    if ($cmd) {
        $ver = (& $h --version 2>$null | Select-Object -First 1)
        Write-Host ("  {0,-10} {1}  ({2})" -f $h, $ver, $cmd.Source)
    } else {
        Write-Host ("  {0,-10} NO encontrado" -f $h)
    }
}

Titulo 'Disco y modelos'
$disco = Get-PSDrive -Name D -ErrorAction SilentlyContinue
if ($disco) { Write-Host ("  D: libre {0:N1} GB de {1:N1} GB" -f ($disco.Free/1GB), (($disco.Free + $disco.Used)/1GB)) }
Write-Host ("  Voz/modelos: " + (TamGB (Join-Path $Raiz 'Voz\modelos')))
$rutaStrata = Join-Path $env:LOCALAPPDATA 'Strata\Strata-data\models'
Write-Host ("  Strata packs/modelos: " + (TamGB $rutaStrata))

Write-Host ''
Write-Host 'Fin del diagnostico. Este script no ha tocado nada.'
