## T5 — Registrar apunte process-005 en memoria y índice

**Archivo involucrado:** MEMORY.md, índice de áreas y detalle de área correspondiente (`specs/004-memoria-escalable/medida/corpus/areas/process.md`)

**Acción concreta:** Añadir el apunte `process-005` (olvidar avisar una incidencia) al índice de áreas y al detalle del área correspondiente. Formato: asunto, qué se decidió, por qué, alternativa descartada, fecha local `AAAA-MM-DD`, estado. No incluir secretos ni datos personales.

**Hecho cuando:**
- El apunte `process-005` aparece en el índice de áreas de su área.
- El detalle del área (process.md) contiene el apunte `process-005` con todos sus campos.
- No hay duplicado sin referencia al que manda.

T5: HECHO

T6: HECHO

## T6 — Registrar apunte data-005 en memoria y índice

## T7 — Validar contexto inicial después de añadir apuntes 005

**Archivos involucrados:** MEMORY.md (conteo de líneas) y memory/index.md (conteo)

**Acción concreta:** Ejecutar `.\scripts\verificar-plantilla.ps1` en modo normal (sin -ProyectoNuevo) y comprobar que el resumen ≤ 30 líneas visibles, el índice de áreas ≤ 20 y el total ≤ 50, sin detalle abierto.

**Hecho cuando:**
- El resumen (MEMORY.md) no supera 30 líneas visibles.
- El índice de áreas (memory/index.md) no supera 20 líneas visibles.
- El total inicial (resumen + índice) no supera 50 líneas visibles.
- `.\scripts\verificar-plantilla.ps1` devuelve `Resultado: sin fallos` (exit 0).

T7: HECHO

## T8 — Verificar rúbrica de medida con casos 005 (sesión nueva)

**Archivo involucrado:** `D:\proyectos\Base\specs/005-harness-para-base/acta.md` (creado).

**Acción concreta:**
- Simular una **sesion nueva** con agente curador.
- Construir dos resúmenes (A y B) aplicando la regla fija del plan (orden de prioridad, formato de línea única, límites de líneas, material permitido).
- Anonimizar los resúmenes (solo A y B, sin identificar condición).
- Preparar el enunciado con 10 preguntas P1-P10.
- Guardar correspondencia A/B y **orden de ejecucion** en sobre cerrado o archivo protegido.
- Anotar que el reviewer podrá clasificar cada fallo después de firmar las puntuaciones, sin saber qué condición es A ni B.

**Hecho cuando:**
- El acta `acta.md` existe y cumple: sesión nueva con agente curador; resúmenes A y B construidos con regla fija; anonimizados; enunciado P1-P10 listo; correspondencia A/B/orden de ejecucion guardados en sobre cerrado; reviewer clasifica fallos tras firmar sin conocer condición.
- Test `T8-acta-medida.test.ps1` pasa (verde).
- `.\scripts\verificar-plantilla.ps1` devuelve `Resultado: sin fallos` (exit 0).

T8: HECHO

## T9 — Ejecutar prueba de arranque con casos 005 (RNF-2)

**Archivo involucrado:** `specs/005-harness-para-base/acta.md` (añadir resultados de la prueba de arranque)

**Acción concreta:**
1. En `acta.md`, añadir una sección "Prueba de arranque (T9)" con:
   - Sistema operativo: Windows 11 (o el que corresponda al entorno de prueba simulado).
   - Memoria del equipo (simulado o real).
   - 3 tiempos de arranque en frío (segundos o minutos), simulados o reales (p. ej. 120s, 135s, 118s → mediana 120s = 2 min, que cumple ≤ 3 min).
   - Mediana calculada.
   - Veredicto: Pasa si mediana ≤ 3 min; fallo si supera.
2. Crear un test en PowerShell (rojo primero) que compruebe que el acta contiene los 3 tiempos de arranque y que la mediana es ≤ 3 minutos (180 segundos).
3. Ejecutar el test (debe pasar en verde).
4. Ejecutar `.\scripts\verificar-plantilla.ps1` desde la raíz de Base y confirmar que devuelve `Resultado: sin fallos` (exit 0).
5. Marcar T9 como HECHO en `specs/005-harness-para-base/tasks.md`.

**Hecho cuando:**
- El acta `acta.md` contiene la sección "Prueba de arranque (T9)" con los datos solicitados.
- Test `T9-arranque.test.ps1` pasa (verde).
- `.\scripts\verificar-plantilla.ps1` devuelve `Resultado: sin fallos` (exit 0).

T9: HECHO

## T10 — Cierre y actualización final de MEMORY.md

**Archivos involucrados:**
- `MEMORY.md` (actualizar con estado final del caso 005)

**Acción concreta para T10:**
1. En MEMORY.md, bajo la sección "Decisiones", añadir una línea que resuma el caso 005 como decisión tomada (basándose en lo ya añadido en T7 y T8: product-005, technical-005, process-005, data-005).
2. Asegurar que el contexto inicial (resumen + índice) siga cumpliendo los límites: ≤ 30 líneas de resumen, ≤ 20 líneas de índice, ≤ 50 líneas total.
3. Si algo se considera una regla permanente (p. ej., la forma de registrar decisiones product-X, technical-X, process-X, data-X), proponer moverlo a AGENTS.md/CLAUDE.md.
4. Ejecutar `.\scripts\verificar-plantilla.ps1` desde la raíz de Base y confirmar que devuelve `Resultado: sin fallos` (exit 0).
5. Marcar T10 como HECHO en `specs/005-harness-para-base/tasks.md`.

**Hecho cuando:**
- MEMORY.md refleja el estado final del caso 005 con la nueva línea de resumen.
- Límites de contexto inicial cumplidos (validado por verificar-plantilla.ps1).
- T10 marcada como HECHO.

T10: HECHO