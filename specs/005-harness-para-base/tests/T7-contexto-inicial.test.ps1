# T7 — Test: contexto inicial después de añadir apuntes 005
# RF-1 / RNF-6: resumen (MEMORY.md) <= 30 líneas visibles, índice de áreas (memory/index.md) <= 20,
# y total inicial (resumen + índice) <= 50 líneas visibles (no vacías).
$failures = @()

$memoryPath = 'D:\proyectos\Base\MEMORY.md'
$indexPath = 'D:\proyectos\Base\memory\index.md'

if (-not (Test-Path $memoryPath)) {
    $failures += [pscustomobject]@{ Kind = 'file-missing'; Detail = 'MEMORY.md no existe' }
}
if (-not (Test-Path $indexPath)) {
    $failures += [pscustomobject]@{ Kind = 'file-missing'; Detail = 'memory/index.md no existe' }
}
if ($failures.Count -gt 0) {
    Write-Host "FALLOS: $($failures.Count)" -ForegroundColor Red
    foreach ($f in $failures) { Write-Host "- [$($f.Kind)] $($f.Detail)" }
    exit 1
}

$memVis = @(Get-Content -LiteralPath $memoryPath -Encoding UTF8 | Where-Object { $_.Trim() -ne '' }).Count
$idxVis = @(Get-Content -LiteralPath $indexPath -Encoding UTF8 | Where-Object { $_.Trim() -ne '' }).Count
$total  = $memVis + $idxVis

Write-Host "MEMORY.md líneas visibles: $memVis (límite 30)"
Write-Host "memory/index.md líneas visibles: $idxVis (límite 20)"
Write-Host "Total líneas iniciales visibles: $total (límite 50)"

if ($memVis -gt 30) {
    $failures += [pscustomobject]@{ Kind = 'limite-resumen'; Detail = "MEMORY.md tiene $memVis líneas visibles (límite 30)" }
}
if ($idxVis -gt 20) {
    $failures += [pscustomobject]@{ Kind = 'limite-indice'; Detail = "memory/index.md tiene $idxVis líneas visibles (límite 20)" }
}
if ($total -gt 50) {
    $failures += [pscustomobject]@{ Kind = 'limite-total'; Detail = "contexto inicial tiene $total líneas visibles (límite 50)" }
}

if ($failures.Count -gt 0) {
    Write-Host "FALLOS: $($failures.Count)" -ForegroundColor Red
    foreach ($f in $failures) { Write-Host "- [$($f.Kind)] $($f.Detail)" }
    exit 1
} else {
    Write-Host "T7: TODOS LOS TESTS PASARON" -ForegroundColor Green
    exit 0
}
