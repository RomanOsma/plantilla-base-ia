# T4 — Test: technical-005 exists in memory/areas/technical.md
$failures = @()

# Check 1: technical.md exists and contains "technical-005"
$techPath = 'D:\proyectos\Base\memory\areas\technical.md'
if (-not (Test-Path $techPath)) {
    $failures += [pscustomobject]@{ Kind = 'file-missing'; Detail = 'memory/areas/technical.md no existe' }
} else {
    $content = Get-Content -LiteralPath $techPath -Raw
    if ($content -notmatch 'technical-005') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'technical-005 no encontrado en technical.md' }
    }
}

# Check 2: index.md has updated line for technical area
$indexPath = 'D:\proyectos\Base\memory\index.md'
if (-not (Test-Path $indexPath)) {
    $failures += [pscustomobject]@{ Kind = 'file-missing'; Detail = 'memory/index.md no existe' }
} else {
    $lines = Get-Content -LiteralPath $indexPath -Raw
    $found = $false
    foreach ($line in $lines) {
        if ($line -match 'technical.*4 apuntes vigentes de 4.') {
            $found = $true
            break
        }
    }
    if (-not $found) {
        $failures += [pscustomobject]@{ Kind = 'line-missing'; Detail = 'línea actualizada no encontrada en index.md' }
    }
}

# Check 3: MEMORY.md contains reference to technical-005 under Decisiones
$memoryPath = 'D:\proyectos\Base\MEMORY.md'
if (-not (Test-Path $memoryPath)) {
    $failures += [pscustomobject]@{ Kind = 'file-missing'; Detail = 'MEMORY.md no existe' }
} else {
    $content = Get-Content -LiteralPath $memoryPath -Raw
    if ($content -notmatch 'technical-005') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'referencia technical-005 no encontrada en MEMORY.md' }
    }
}

if ($failures.Count -gt 0) {
    Write-Host "FALLOS: $($failures.Count)" -ForegroundColor Red
    foreach ($f in $failures) {
        Write-Host "- [$($f.Kind)] $($f.Detail)"
    }
    exit 1
} else {
    Write-Host "TODOS LOS TESTS PASARON" -ForegroundColor Green
    exit 0
}
