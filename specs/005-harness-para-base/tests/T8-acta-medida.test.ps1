# T8 — Test: acta de medida de casos 005 existe y esta completa
# RF-11: acta registra sesion nueva con curador, resumenes A/B anonimizados,
# enunciado con 10 preguntas P1-P10, correspondencia A/B en sobre cerrado,
# reviewer clasifica fallos sin saber condicion A ni B.
$failures = @()

$actaPath = 'D:\proyectos\Base\specs\005-harness-para-base\acta.md'

# Check 1: acta.md existe
if (-not (Test-Path -LiteralPath $actaPath)) {
    $failures += [pscustomobject]@{ Kind = 'file-missing'; Detail = 'specs/005-harness-para-base/acta.md no existe' }
} else {
    $content = Get-Content -LiteralPath $actaPath -Raw -Encoding UTF8

    # Check 2: sesion nueva con agente curador
    if ($content -notmatch 'sesion nueva') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no registra sesion nueva' }
    }
    if ($content -notmatch 'curador') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no registra agente curador' }
    }

    # Check 3: dos resumenes A y B construidos aplicando regla fija del plan
    if ($content -notmatch 'resumen.*A') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no registra resumen A' }
    }
    if ($content -notmatch 'resumen.*B') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no registra resumen B' }
    }
    if ($content -notmatch 'regla fija') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no menciona regla fija del plan' }
    }

    # Check 4: resumenes anonimizados (solo A y B, sin identificar condicion)
    if ($content -notmatch 'anonimiz') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no confirma anonimizacion de los resumenes' }
    }

    # Check 5: enunciado con 10 preguntas P1-P10
    if ($content -notmatch 'P1') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no menciona preguntas P1-P10' }
    }
    if ($content -notmatch 'P10') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no menciona pregunta P10' }
    }

    # Check 6: correspondencia A/B y orden de ejecucion en sobre cerrado o archivo protegido
    if ($content -notmatch 'sobre cerrado') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no registra correspondencia A/B en sobre cerrado' }
    }
    if ($content -notmatch 'orden de ejecucion') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no registra orden de ejecucion' }
    }

    # Check 7: reviewer clasifica cada fallo despues de firmar puntuaciones, sin saber condicion
    if ($content -notmatch 'reviewer') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no menciona al reviewer' }
    }
    if ($content -notmatch 'clasificar') {
        $failures += [pscustomobject]@{ Kind = 'content-missing'; Detail = 'acta no menciona clasificacion de fallos' }
    }
}

if ($failures.Count -gt 0) {
    Write-Host "FALLOS: $($failures.Count)" -ForegroundColor Red
    foreach ($f in $failures) {
        Write-Host "- [$($f.Kind)] $($f.Detail)"
    }
    exit 1
} else {
    Write-Host "T8: TODOS LOS TESTS PASARON" -ForegroundColor Green
    exit 0
}
