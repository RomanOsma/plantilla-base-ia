# Test T5 — Registrar apunte process-005 en memoria e índice
# Estado esperado: rojo (falla) antes de agregar process-005, verde (aprueba) después

$ok = $true

# 1. memory/areas/process.md debe contener process-005
$processContent = Get-Content -Path "memory/areas/process.md" -Raw
if (-not $processContent.Contains("process-005")) {
    Write-Host "FALLO: memory/areas/process.md no contiene 'process-005'"
    $ok = $false
} else {
    Write-Host "OK: memory/areas/process.md contiene 'process-005'"
}

# 2. memory/index.md debe contener "3 apuntes vigentes de 3." (para process)
$indexContent = Get-Content -Path "memory/index.md" -Raw
if (-not $indexContent.Contains("3 apuntes vigentes de 3.")) {
    Write-Host "FALLO: memory/index.md no contiene '3 apuntes vigentes de 3.'"
    $ok = $false
} else {
    Write-Host "OK: memory/index.md contiene '3 apuntes vigentes de 3.'"
}

# 3. MEMORY.md debe contener referencia a process-005
$memoryContent = Get-Content -Path "MEMORY.md" -Raw
if (-not $memoryContent.Contains("process-005")) {
    Write-Host "FALLO: MEMORY.md no contiene 'process-005'"
    $ok = $false
} else {
    Write-Host "OK: MEMORY.md contiene 'process-005'"
}

if (-not $ok) { exit 1 } else { exit 0 }
