# Tareas 004 — Memoria escalable en capas

Spec aprobada: `specs/004-memoria-escalable/spec.md`.
El reviewer nunca escribe: puntúa y dicta; el implementer transcribe literal en el acta.
Orden fijo: la medida (T2-T7) va antes que la
adopción (T8). `main` no se toca. Una tarea por vez:
tests primero en rojo donde aplica, luego verde, y
al final `.\scripts\verificar-plantilla.ps1` en verde.

- [x] **T1. Comprobador de capas en PowerShell puro.**
  RF-1, RF-2, RF-5, RF-6, RF-12, RNF-6
  - Crea solo `medida/tools/check-layered-memory.ps1`
    (sin Pester ni `*.Tests.ps1`): sale con código 0
    si todo pasa y != 0 si algo falla, imprimiendo
    cada fallo con su motivo. Cubre conteo 30/20/50,
    campos/fecha con «hoy» como parámetro,
    índice↔detalle, sustitución/copia/duplicado/
    conflicto, totales 8/2 y secreto solo por tipo.
  - Rojo primero: se ejecuta contra una memoria de
    ejemplo incorrecta y debe fallar con exit != 0
    y mensajes claros; ese rojo viene del ejemplo
    mal formado, no de que falte el script. Después
    se corrige el ejemplo y debe pasar con exit 0.
  - Hecho cuando: contra el ejemplo incorrecto el
    exit es != 0 con motivos; contra el corregido
    es 0, y `verificar-plantilla.ps1` sigue en verde.

- [x] **T2. Corpus ficticio congelado (planner).**
  RF-9, RF-10, RF-11
  - El planner crea en
    `specs/004-memoria-escalable/medida/corpus/`:
    `areas/*.md` (4 áreas, ≥60 apuntes, ≥15 por área,
    ≥5 sustituidas, tipos decisión/hecho/error), el
    archivo separado de respuestas esperadas y apunte
    objetivo, y `MANIFEST.txt` con SHA256 por archivo.
    El corpus debe ser NEUTRO: incluye tanto
    información compacta y localizable como
    información repartida entre áreas, para no
    favorecer a ninguna condición. La congelación se
    acredita con el commit que introduce el corpus y
    el `MANIFEST.txt`. Nadie que responda lo ve.
  - Hecho cuando: el manifiesto cubre todo el corpus
    y el comprobador lo valida sin errores; tras
    congelar no se cambia nada del corpus.

- [x] **T3. Resúmenes construidos por el agente curador y congelados antes que preguntas.**
  RF-9, RF-11, RNF-6
  - Ejecuta T3 un **agente curador en sesión nueva**
    (contexto limpio; no el planner, que creó el
    corpus, ni el reviewer que puntúa; sesión
    distinta de las que responderán en T5). Solo
    puede leer `specs/004-memoria-escalable/medida/corpus/areas/*.md`
    y su `MANIFEST.txt`; **nunca** `corpus-esperado/`
    ni `preguntas.md`. Aplica la regla fija del
    plan. Produce en
    `specs/004-memoria-escalable/medida/resumenes/`:
    `curada-50.md` (≤50 líneas visibles, una por
    apunte), `resumen-30.md` (≤30) y `indice-20.md`
    (≤20, una línea por área), más su `MANIFEST.txt`
    con SHA256. La **persona mantenedora revisa los
    tres archivos y da el visto bueno ANTES de
    congelar** con commit.
  - Hecho cuando: los tres archivos existen,
    cumplen los límites ≤50 / ≤30 / ≤20, el SHA256
    del `MANIFEST.txt` cuadra, la persona
    mantenedora dio el visto bueno, y `preguntas.md`
    aún no existe.

- [ ] **T4. Preguntas P1-P10 y enunciado único.**
  RF-9, RF-11
  - El reviewer formula P1-P10 en su respuesta de
    texto sobre los objetivos ya marcados en T2,
    **solo después de T3** (los resúmenes ya están
    congelados; el curador no formuló ni vio
    pregunta alguna, porque aún no existían); el
    implementer lo transcribe literal. Mantenedora y
    reviewer fijan el enunciado (30 min por condición
    y máx. 3 pasos por pregunta); el implementer lo
    transcribe literal antes de responder.
  - Hecho cuando: `preguntas.md` y
    `sesiones/enunciado.md` existen con hashes de
    T2-T3 anteriores a su creación, anotados en acta.

- [ ] **T5. Dos sesiones nuevas, una por condición (implementer).**
  RF-1, RF-3, RF-4, RF-9, RF-11, RNF-6
  - Responde el implementer (no el planner, que creó
    el corpus, ni el agente curador de T3, en sesión
    distinta de la suya) en dos sesiones nuevas, una
    por condición, con el mismo modelo y enunciado. Cada
    sesión solo puede leer su carpeta `input/`:
    curada (su resumen) o capas (resumen+índice+áreas
    bajo demanda); no ve las respuestas esperadas.
    Anota por pregunta: respuesta tal cual, pasos
    usados y traza (id o línea).
  - Hecho cuando: hay 10 respuestas por condición,
    sin fuentes externas ni respuesta esperada, y
    el acta muestra que no se vieron entre sí.

- [ ] **T6. Anonimizar A/B y puntuar a ciegas.**
  RF-9, RF-10, RF-11
  - La mantenedora anonimiza como A y B (orden al
    azar), normaliza trazas y sella la
    correspondencia antes de puntuar; su hash queda
    en el acta. El reviewer puntúa 1 / 0,5 / 0 con la
    rúbrica y marca fallos graves P7-P8 en su
    respuesta de texto, sin escribir ningún archivo.
    El implementer transcribe literalmente esa
    puntuación en `acta-medida.md`, con un hash del
    texto del reviewer y la fecha local.
  - Hecho cuando: la puntuación transcrita en el
    acta (con hash del texto del reviewer y fecha
    local) es anterior a abrir la correspondencia y
    ambos hashes coinciden.

- [ ] **T7. Desellar, clasificar fallos y veredicto.**
  RF-10, RF-11
  - Se abre la correspondencia (hash comprobado).
    El reviewer dicta en su respuesta de texto la
    clasificación de cada fallo de capas; solo con
    ≥3 «no encontrar pese a existir» recomienda
    evaluar búsqueda semántica en spec futura. El
    implementer transcribe literal esa clasificación
    en `acta-medida.md`. El veredicto lo calcula el
    script de la medida (`Get-MeasureVerdict`: capas
    ≥8, neta ≥2, sin graves y RNF-1/2/6). La persona
    mantenedora revisa el acta y da el visto bueno.
  - Hecho cuando: `acta-medida.md` trae ambos
    totales, la diferencia neta, la clasificación
    transcrita, el veredicto calculado por el script
    y el visto bueno de la mantenedora.

- [ ] **T8. Migración de la memoria real (condicional).**
  RF-2, RF-5, RF-6, RF-8, RNF-4, RNF-6
  - Solo si T7 dice «adoptar»: inventario numerado
    apunte a apunte de `MEMORY.md`; la mantenedora
    clasifica vigente/obsoleto/dudoso; el reviewer
    comprueba uno a uno. Con su visto bueno se
    archiva el antiguo y nacen `memory/index.md`
    y `memory/areas/*.md` (`MEMORY.md` ≤30).
  - Hecho cuando: nada vigente se pierde, lo
    obsoleto queda marcado, el comprobador pasa y
    el resumen antiguo solo se archiva tras el
    visto bueno. Si no adoptar: anotado «no aplica».

- [ ] **T9. Prueba de secreto ficticio y de arranque vacío.**
  RF-7, RF-12, RNF-3, RNF-5
  - Se introduce una frase de prueba inventada
    (sin valor real) en una entrada temporal fuera
    del repo: aviso solo por tipo, sin repetir el
    valor, y nada queda en memoria, resumen ni acta.
    Además, una carpeta vacía con solo la memoria
    breve funciona sin exigir capas ni búsqueda.
  - Hecho cuando: el acta registra tipo y resultado
    sin el valor, `git status` no muestra la frase
    y la memoria breve basta para trabajar (RF-7).

- [ ] **T10. Verificación final y cierre.**
  RF-1 a RF-12, RNF-1 a RNF-7
  - Sesión nueva: contar inicial (≤30+≤20, sin
    detalle). Lista de coste/servicios: cero.
    Tres arranques en frío con mediana ≤3 min
    (SO y memoria anotados). Prueba principiante
    RNF-7 observada por el reviewer. Revisión de
    textos sin datos reales. Actualizar `MEMORY.md`.
  - Hecho cuando: RF/RNF verificados según la spec,
    `.\scripts\verificar-plantilla.ps1` en verde y
    `main` intacta (todo en la rama experimental).

## Trazabilidad RF/RNF → tarea

| Req. | Tarea(s) | Req. | Tarea(s) |
|---|---|---|---|
| RF-1 | T1, T5, T10 | RF-7 | T9 |
| RF-2 | T1, T8 | RF-8 | T8 |
| RF-3 | T5 | RF-9 | T2-T6 |
| RF-4 | T5, T9 | RF-10 | T6, T7 |
| RF-5 | T1, T8 | RF-11 | T2-T7 |
| RF-6 | T1, T8 | RF-12 | T1, T9 |
| RNF-1 | T7, T10 | RNF-5 | T9, T10 |
| RNF-2 | T10 | RNF-6 | T1, T3, T5, T10 |
| RNF-3 | T9 | RNF-7 | T10 |
| RNF-4 | T8, T10 | | |
