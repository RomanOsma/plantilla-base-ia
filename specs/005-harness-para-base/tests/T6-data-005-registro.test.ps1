# T6 — Test: data-005 registro en memoria e índice
$failures = @()

# Check 1: data.md exists and contains "data-005"
$dataPath = 'D:\proyectos\Base\memory\areas\data.md'
if (-not (Test-Path $dataPath)) {
    $failures += [pscustomobject]@{ Kind = 'file-missing'; Detail = 'memory/areas/data.md no existe' }
} else {
    $content = Get-Content -LiteralPath $dataPath -Raw
    if ($content -notmatch 'data-005') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'data-005 no encontrado en data.md' }
    }
}

# Check 2: index.md has updated line for data area
$indexPath = 'D:\proyectos\Base\memory\index.md'
if (-not (Test-Path $indexPath)) {
    $failures += [pscustomobject]@{ Kind = 'file-missing'; Detail = 'memory/index.md no existe' }
} else {
    $lines = Get-Content -LiteralPath $indexPath -Raw
    $found = $false
    foreach ($line in $lines) {
        if ($line -match 'data \(memory/areas/data.md\)') {
            $found = $true
            break
        }
    }
    if (-not $found) {
        $failures += [pscustomobject]@{ Kind = 'line-missing'; Detail = 'línea actualizada no encontrada en index.md' }
    }
}

# Check 3: MEMORY.md contains reference to data-005 under Decisiones
$memoryPath = 'D:\proyectos\Base\MEMORY.md'
if (-not (Test-Path $memoryPath)) {
    $failures += [pscustomobject]@{ Kind = 'file-missing'; Detail = 'MEMORY.md no existe' }
} else {
    $content = Get-Content -LiteralPath $memoryPath -Raw
    if ($content -notmatch 'data-005') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'referencia data-005 no encontrada en MEMORY.md' }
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