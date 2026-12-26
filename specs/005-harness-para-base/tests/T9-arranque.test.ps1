# T9 — Test: acta de medida incluye prueba de arranque (RNF-2)
# RNF-2: el arranque desde cero cuesta como máximo 3 minutos.
# Comprueba que el acta contiene 3 tiempos de arranque en frío y que su
# mediana es ≤ 3 minutos (180 segundos).
$failures = @()

$actaPath = 'D:\proyectos\Base\specs/005-harness-para-base/acta.md'

# Check 1: acta.md existe
if (-not (Test-Path -LiteralPath $actaPath)) {
    $failures += [pscustomobject]@{ Kind = 'file-missing'; Detail = 'specs/005-harness-para-base/acta.md no existe' }
}

# Check 2: acta registra la sección de prueba de arranque (T9)
if (-not (Get-Content -LiteralPath $actaPath -Raw -Encoding UTF8)) {
    $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no existe o está vacía' }
} else {
    $content = Get-Content -LiteralPath $actaPath -Raw -Encoding UTF8
    
    # Check 3: sección de prueba de arranque presente
    if ($content -notmatch 'Prueba de arranque.*T9') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no registra la sección Prueba de arranque (T9)' }
    }
    
    # Check 4: sistema operativo anotado
    if ($content -notmatch 'Sistema operativo.*Windows 11') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no anota el sistema operativo Windows 11' }
    }
    
    # Check 5: memoria del equipo anotada
    if ($content -notmatch 'Memoria del equipo') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no anota la memoria del equipo' }
    }
    
    # Check 6: acta contiene 3 tiempos de arranque (arranque 1/2/3 con segundos)
    $tiempos = @()
    foreach ($match in [regex]::Matches($content, 'Arranque [123]:\s*(\d+)\s*s')) {
        $tiempos += [int]$match.Groups[1].Value
    }
    if ($tiempos.Count -lt 3) {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no contiene los 3 tiempos de arranque en frío (segundos)' }
    } else {
        # Check 7: mediana de los 3 tiempos ≤ 3 minutos (180 segundos)
        $ordenados = @($tiempos | Sort-Object)
        $mediana = $ordenados[1]  # mediana de 3 valores es el del medio
        if ($mediana -gt 180) {
            $failures += [pscustomobject]@{ Kind = 'umbral-incumplido'; Detail = "mediana de arranque ($mediana s) supera los 3 minutos (180 s)" }
        }
    }
    
    # Check 8: veredicto de pasa registrado en el acta
    if ($content -notmatch 'Veredicto.*Pasa') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no registra el veredicto Pasa de la prueba de arranque' }
    }
}

if ($failures.Count -gt 0) {
    Write-Host "FALLOS: $($failures.Count)" -ForegroundColor Red
    foreach ($f in $failures) {
        Write-Host "- [$($f.Kind)] $($f.Detail)"
    }
    exit 1
} else {
    Write-Host "T9: TODOS LOS TESTS PASARON" -ForegroundColor Green
    exit 0
}