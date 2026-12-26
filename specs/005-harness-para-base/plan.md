# Plan 005 — Harness para Base: doble revisión en zona fría, lector de códigos y control de incidencias

Spec: `specs/005-harness-para-base/spec.md` (pendiente de redacción si existe).

Este plan despliega el harness del caso 005 para la plantilla Base: los apuntes product-005 (doble revisión en zona fría), technical-005 (lector confirma en zona fría), process-005 (no avisar una incidencia) y data-005 (cajas frágiles contadas aparte), definidos como ejemplo de cómo se aplican las reglas de la spec 004 (memoria escalable en capas) a un caso concreto de proyecto pequeño.

## Archivos y responsabilidades

| Archivo | Cambio / responsabilidad | RF |
|---|---|---|
| `specs/005-harness-para-base/spec.md` | Redacción de la spec del caso 005 con los RF y casos límite (doble revisión, lector, incidente, cajas frágiles). | RF-1–RF-12, RNF-1–RNF-6 |
| `specs/005-harness-para-base/plan.md` | Este plan: pasos generales, decisiones, riesgos, cobertura RF. | cierra plan |
| `specs/005-harness-para-base/tasks.md` | Tareas T1–Tn, cada una con acción, archivos y criterios de éxito. | cierra tareas |
| `MEMORY.md` | Al cerrar: estado del caso 005 y decisiones tomadas. | cierre |

No se tocan: `docs/constitution.md`, `AGENTS.md`, `CLAUDE.md` ni las specs ya cerradas (001–006).

## Pasos generales

1. **T1 — Redacción de la spec 005.** Se definen los requisitos funcionales del caso 005 (doble revisión en zona fría con lector de códigos, control de incidencias y cajas frágiles) y sus casos límite, con formato EARS y plantilla de la spec.
2. **T2 — Aprobación de la spec.** La persona mantenedora revisa y aprueba o pide cambios. Si hay algo ambiguo, se detiene y se pregunta.
3. **T3 — Implementación de cada tarea.** El implementer ejecuta solo la tarea marcada en `tasks.md`, con su plan delante: primero el test o comprobación en rojo, luego el código o documento, y termina al marcar la tarea y parar.
4. **T4 — Validación de cada tarea.** Se ejecuta el comando de «Comandos útiles» de `AGENTS.md` (`node --test` o `.\scripts\verificar-plantilla.ps1`) y se confirma que cada RF cubre su parte.
5. **T5 — Cierre del caso.** Se actualiza `MEMORY.md` con estado y decisiones, y se cierra con veredicto claro.

## Funciones puras y pseudocódigo (verificador)

El caso 005 no añade código nuevo al repositorio; es un conjunto de apuntes y reglas sobre memoria en capas. Por tanto, el verificador es el script `.\scripts\verificar-plantilla.ps1` en su modo por defecto (EXIT=0) y cualquier test definido en `tasks.md`.

Pseudocódigo de la validación del caso 005:

```
para cada apunte 005 en su área:
    verificar que tiene: asunto, qué se decidió, por qué, alternativa descartada, fecha local AAAA-MM-DD, estado (vigente/sustituida)
    verificar que no contiene secretos ni datos personales
    verificar que el índice de su área apunta a su detalle
    verificar que no hay duplicado sin referencia al que manda
verificar contexto inicial <= 50 líneas (resumen <= 30, índice <= 20)
```

## Decisiones (con su alternativa descartada)

- **D1. Caso 005 como ejemplo aplicado, no como nueva capa de infraestructura.** Los apuntes product-005 y technical-005 se registran como decisiones y hechos en la memoria de Base bajo `MEMORY.md` y el índice de áreas de la 004. Descartado: crear una spec 005 numerada aparte que duplique la 004 —la numeración 005 es un identificador de caso dentro del corpus de ejemplo de la 004, no una nueva especificación—.
- **D2. Una tarea cada vez, tests en rojo primero.** Si el caso 005 incluye un script de comprobación, se ejecuta antes del código y se observa el fallo esperado. Descartado: escribir código y test a la vez —rompe la regla SDD de este proyecto—.
- **D3. Formato local de fecha AAAA-MM-DD.** Nunca se convierte desde UTC para obtener el día local. Descartado: usar hora local del sistema sin formato fijo —pierde trazabilidad entre sesiones—.

## Regla fija de construcción (para el curador en sesión nueva)

Antes de construir los resúmenes, el agente curador debe aplicar la siguiente regla fijada en este plan. Define el orden, el formato y las condiciones para emitir las líneas visibles que conforman los resúmenes y el índice.

### Orden exacto de los apuntes (sin saltos ni reordenar por tema)

1.º **decisiones vigentes**; 2.º **errores vigentes**; 3.º **hechos vigentes**; 4.º **sustituidas**, solo como referencia breve al final. Dentro de cada grupo, manda el orden del corpus: primero el orden de archivos de `MEMORY.md`/índice de áreas (ordenado por ruta) y, dentro de cada archivo, el orden de aparición de los encabezados. No se salta a un apunte posterior para rellenar huecos.

### Formato de línea único por apunte incluido (texto literal del corpus; prohibido resumir con palabras nuevas, completar huecos ni añadir apuntes)

- **Decisión vigente:** `- <id> — <Qué exacto>; por qué: <Por qué exacto>`
- **Hecho vigente:** `- <id> — <Qué exacto>`
- **Error vigente:** `- <id> — <Qué exacto>; evitar: <Por qué exacto>` (en ese campo va el «cómo evitar» del apunte).
- **Sustituida (referencia breve, sin repetir su contenido):** `- <id> (sustituida) — <título exacto>; manda: <id exacto de «Sustituida por»>`

### Límites de línea y parada

- Se emiten hasta agotar el límite (50 líneas en `curada-50.md`, 30 en `resumen-30.md`) y **ahí se para**: no se parte un apunte en dos líneas ni se juntan dos en una. Si un apunte no caben, se omite y se pasa al siguiente del grupo, sin reordenar.

### Formato del `indice-20.md`: una línea por área

`- <área> — specs/005-harness-para-base/areas/<archivo>.md` (la ruta exacta de su área, tal como consta en el índice). Máximo 20 áreas; si hay más, se agrupan sin borrar detalle.

### Conteo de línea visible

Línea física con texto no blanco; las blancas no cuentan. Los archivos no llevan títulos ni líneas en blanco: cada línea es un apunte (`curada-50.md`, `resumen-30.md`) o un área (`indice-20.md`), así que **líneas visibles = líneas del archivo**.

### Material permitido para el curador

Sólo puede leer y transcribir textualmente lo que aparece en los apuntes del corpus congelado (`MEMORY.md` y áreas del índice). Está **prohibido**:
- Resumir con palabras propias
- Completar huecos no presentes en el corpus
- Añadir nuevos apuntes
- Leer `corpus-esperado/` o `preguntas.md` (prohibidos mientras construye los resúmenes)

### Enunciado que se da al curador (contexto inicial)

«Soy el agente curador en sesión nueva, con contexto limpio. Sólo puedo leer `MEMORY.md`, el índice de áreas y los archivos `*.md` de cada área. No soy el planner que creó el corpus, no soy el reviewer que puntúa y no responderé en T5. Estoy prohibido de leer `corpus-esperado/` y `preguntas.md` (o sus equivalentes para 005). Aplico sin criterio propio la regla fija del plan y produzco en la zona de resúmenes: `curada-50.md`, `resumen-30.md`, `indice-20.md` y su `MANIFEST.txt` con SHA256. No añado nada que no esté en el corpus.»

### Punto de control

La persona mantenedora revisa los tres archivos y su `MANIFEST.txt` y da el visto bueno **antes** de congelarlos con hash. Sin ese visto bueno no hay congelación y no se pasa a la generación de preguntas.

## Estrategia de verificación

- **RF-2 / RF-5:** cada decisión registrada del caso 005 tiene sus campos completos (qué, por qué, alternativa, fecha local, estado) y no incluye secretos.
- **RF-6:** el índice de área apunta a cada detalle vigente, sin apuntes huérfanos; deduplicación aplicada si hay repetidos.
- **RF-9 / RF-11:** si el caso 005 entra en la medida de la 004, se responde en sesión nueva con el mismo modelo y enunciado, máx. 3 pasos por pregunta, y se puntúa con rúbrica.
- **RNF-1 / RNF-2:** cero servicios ni infraestructura; arranque sin inflar el contexto inicial.
- **RNF-4:** `verificar-plantilla.ps1` pasa sin regresiones.
- **RNF-5:** textos en español sencillo, sin datos reales ni secretos.

## Riesgos

- **Confundir el caso 005 con una nueva spec numerada.** Mitigación: la numeración 005 es un identificador de caso dentro del corpus de ejemplo de la 004; el plan se ocupa del harness de aplicación de esos apuntes, no de una especificación nueva separada.
- **Deduplicación silenciosa.** Si dos apuntes del caso 005 se repiten, uno debe marcarse como copia con referencia al que manda, no borrarse. Mitigación: cada tarea revisa duplicados antes de cerrar.
- **Fecha convertida desde UTC.** Mitigación: usar siempre formato local `AAAA-MM-DD` y nunca convertir desde UTC (regla de la spec 004).
- **Índice desactualizado tras añadir un apunte.** Mitigación: actualizar el índice en el mismo cambio, antes de cerrar la sesión (RF-6).
- **Secreto o dato personal en un apunte del caso 005.** Mitigación: no guardar, avisar sin repetir el valor (RF-12); revisar en cada tarea antes de cerrar.

## Cobertura RF → tareas

| RF | Tareas | Verificación principal |
|---|---|---|
| RF-2 | T1–T3 | Campos de decisión completos, sin secretos |
| RF-5 | T1–T3 | Estado vigente/sustituida, conflicto si aplica |
| RF-6 | T3–T4 | Índice al día, deduplicación, sin huérfanos |
| RF-9 | T4 | Sesión nueva, máximo 3 pasos por pregunta |
| RF-11 | T4–T5 | Separación de papeles, acta revisada |
| RF-12 | T3 | Sin secretos guardados, aviso sin repetir valor |
| RNF-6 | T4 | Contexto inicial ≤ 50 líneas |
