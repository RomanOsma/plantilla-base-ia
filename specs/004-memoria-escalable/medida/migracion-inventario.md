# Inventario de migración — propuesta previa a T8

Origen: `MEMORY.md` de la raíz (50 líneas), leído el 2026-12-15
(fecha local de registro de esta propuesta).
Estado: **CLASIFICADO por la mantenedora el 2026-12-15**.
- M-01: vigente en detalle, fuera del Estado actual del resumen (entrada process-001 vigente en el detalle; el Estado actual del resumen refleja la rama 004).
- M-12: vigente, ambas pendientes (sincronía completa AGENTS↔CLAUDE y skills como archivos reales en clon fresco sin junctions), solo en el resumen.
- Área de errores renombrada de known-errors a errors el 2026-12-16 porque el comprobador exige ids <area>-NNN sin guion en el área.

Cómo leerlo: M-01 a M-13 siguen el orden de las 13 viñetas del
origen. M-00 es la cabecera de líneas 1-6, tratada aparte. Ningún
apunte de origen trae fecha, así que toda entrada de área lleva
`Fecha: 2026-12-15` (día local del registro de la migración, según
la definición de decisión registrada de la spec 004). Los campos
siguen el formato del plan y del ejemplo válido
(`medida/tools/ejemplos/correcto/`): id `<área>-NNN`, Tipo,
Estado, Fecha, Qué, Por qué, Alternativa descartada y
Sustituye a / Sustituida por / Copia de; los errores añaden
«Cómo evitar». «(ninguna)» = el origen no dice nada en ese campo;
no se inventa nada.

## M-00 — Cabecera e instrucción (líneas 1-6)

- Origen: título y párrafo inicial, líneas 1-6.
- Síntesis: memoria de mantenimiento entre sesiones; máxima
  ~50 líneas (resume o elimina lo que ya no aporte); se lee al
  empezar y se actualiza al terminar.
- Clasificación propuesta: **vigente** (con adaptación) — la
  instrucción sigue mandando, pero el límite pasa de ~50 a ≤30
  visibles en el nuevo resumen inicial.
- Destino propuesto: solo `MEMORY.md` (resumen inicial), sin
  entrada de área. Así quedaría esa instrucción:

  ```
  # MEMORY.md — resumen inicial
  - Al empezar, lee solo este resumen y memory/index.md; abre un área solo cuando la tarea lo pide.
  - Al terminar cada tarea, actualiza la memoria en el mismo cambio (resume o elimina lo que ya no aporte; ≤30): si no se escribe, entre sesiones no existe.
  - Si el resumen y el detalle vigente difieren, manda el detalle: avisa y corrige el resumen en ese cambio.
  ```

  Nota de fidelidad: leer resumen e índice y abrir un área solo
  bajo demanda son adaptación necesaria por la adopción de
  capas, no texto del origen. Del origen solo vienen leer al
  empezar, actualizar al terminar y «resume o elimina lo que
  ya no aporte», adaptado al límite nuevo de ≤30 líneas.

## Estado actual

### M-01 — Base v1.2.8 publicada (spec 003)

- Origen: «Estado actual», líneas 10-12.
- Síntesis: Base v1.2.8 publicada (spec 003), T1-T5 verificados
  (RF-1-RF-5) y validados; verificación cerrada en el punto de
  parada antes del push; repo publicado.
- Clasificación: **vigente (detalle, fuera del Estado actual)** —
  decisión de la mantenedora el 2026-12-15: el hecho sigue
  vigente en el detalle, pero fuera del Estado actual del
  resumen; el Estado actual del resumen refleja la rama 004.
- Destino: solo `memory/areas/process.md` como `process-001`
  (Estado: vigente, Sustituida por: (ninguna)); no va al resumen.
- Entrada (`process-001`): Tipo: hecho | Estado: vigente |
  Fecha: 2026-12-15 (registro de la migración) | Qué: Base
  v1.2.8 publicada (spec 003); T1-T5 verificados (RF-1-RF-5) y
  validados; verificación cerrada en el punto de parada antes
  del push y repo publicado | Por qué: (ninguna) | Alternativa
  descartada: (ninguna) | Sustituye a: (ninguna) | Sustituida
  por: (ninguna) | Copia de: (ninguna).

### M-02 — Memoria vacía activa para proyectos nuevos

- Origen: «Estado actual», líneas 13-14.
- Síntesis: la memoria vacía está activa desde T8: el proyecto
  nuevo recibe `scripts/memoria-vacia.md` como su `MEMORY.md`,
  no la memoria de la plantilla.
- Clasificación propuesta: **vigente** — es el estado declarado
  del reparto plantilla/proyecto nuevo y nada en el origen lo
  contradice.
- Destino propuesto: resumen inicial y `memory/areas/process.md`
  como `process-002`.
- Entrada si va a área (`process-002`): Tipo: hecho | Estado:
  vigente | Fecha: 2026-12-15 (registro de la migración) |
  Qué: Memoria vacía activa desde T8; el proyecto nuevo recibe
  `scripts/memoria-vacia.md` como su `MEMORY.md`, no esta | Por
  qué: (ninguna) | Alternativa descartada: (ninguna) |
  Sustituye a: (ninguna) | Sustituida por: (ninguna) | Copia
  de: (ninguna).

## Decisiones (y por qué)

### M-03 — Verificador local en PowerShell 5.1 como puerta

- Origen: «Decisiones», líneas 18-21.
- Síntesis: `scripts/verificar-plantilla.ps1` (PowerShell 5.1) es
  la puerta de Base: comprueba la plantilla en Windows sin
  `node --test` ni dependencias nuevas.
- Clasificación propuesta: **vigente** — es la puerta de
  verificación vigente de la plantilla y sigue citada como tal.
- Destino propuesto: resumen inicial y `memory/areas/technical.md`
  como `technical-001`.
- Entrada si va a área (`technical-001`): Tipo: decisión |
  Estado: vigente | Fecha: 2026-12-15 (registro de la migración) |
  Qué: Verificador local en PowerShell 5.1
  (`scripts/verificar-plantilla.ps1`) como puerta de Base; comprueba
  la plantilla en Windows sin `node --test` ni dependencias nuevas |
  Por qué: Comprobar la plantilla en Windows sin `node --test`
  ni dependencias nuevas | Alternativa descartada: (ninguna) |
  Sustituye a:
  (ninguna) | Sustituida por: (ninguna) | Copia de: (ninguna).

### M-04 — Memoria vacía como archivo fuente excluido al copiar

- Origen: «Decisiones», líneas 22-24.
- Síntesis: la memoria vacía vive como archivo fuente excluido al
  copiar, no como texto dentro del `.ps1`, porque PowerShell 5.1
  lee los `.ps1` como ANSI y el texto con acentos dentro del
  `.ps1` se rompería.
- Clasificación propuesta: **vigente** — el motivo (lectura ANSI
  de PowerShell 5.1) sigue explicando la forma elegida.
- Destino propuesto: resumen inicial y `memory/areas/technical.md`
  como `technical-002`.
- Entrada si va a área (`technical-002`): Tipo: decisión |
  Estado: vigente | Fecha: 2026-12-15 (registro de la migración) |
  Qué: Memoria vacía como archivo fuente excluido al copiar, no
  como texto dentro del `.ps1` | Por qué: PowerShell 5.1 lee
  los `.ps1` como ANSI, así que el texto (con acentos) dentro
  del `.ps1` se rompería y no se puede llevar ahí | Alternativa
  descartada: Texto dentro del `.ps1`, por esa misma lectura
  ANSI de PowerShell 5.1 |
  Sustituye a: (ninguna) | Sustituida por: (ninguna) | Copia de:
  (ninguna).

### M-05 — MCP locales con `cmd /c npx` y reparto por editor

- Origen: «Decisiones», líneas 25-28.
- Síntesis: MCP locales con `cmd /c npx` en los tres editores y
  reparto declarado/documentado por editor (RF-9/RF-10).
- Clasificación propuesta: **vigente** — sigue siendo la regla
  de arranque de MCP de la plantilla (RF-9/RF-10).
- Destino propuesto: resumen inicial y `memory/areas/technical.md`
  como `technical-003`.
- Entrada si va a área (`technical-003`): Tipo: decisión |
  Estado: vigente | Fecha: 2026-12-15 (registro de la migración) |
  Qué: MCP locales con `cmd /c npx` en los tres editores y reparto
  declarado/documentado por editor (RF-9/RF-10) | Por qué:
  `npx` directo falla según el editor, y token/OAuth no son
  portables como credencial de plantilla | Alternativa descartada:
  `npx` directo, porque falla según el editor | Sustituye a:
  (ninguna) | Sustituida por: (ninguna) | Copia de: (ninguna).

## Aprendizajes y errores a evitar

### M-06 — Los `.md` en UTF-8 sin BOM (frontmatter)

- Origen: «Aprendizajes», líneas 32-34.
- Síntesis: los `.md` en UTF-8 sin BOM; con BOM (p. ej.
  `Set-Content -Encoding UTF8` en PowerShell 5.1) el frontmatter
  `---` deja de reconocerse y `/feature` y `/sdd-*` no aparecen
  en OpenCode.
- Clasificación propuesta: **vigente** — error conocido con
  síntoma y causa claros; sigue aplicando en Windows.
- Destino propuesto: resumen inicial y
  `memory/areas/errors.md` como `errors-001`.
- Entrada si va a área (`errors-001`): Tipo: error |
  Estado: vigente | Fecha: 2026-12-15 (registro de la migración) |
  Qué: Guardar un `.md` con BOM en Windows (p. ej. con
  `Set-Content -Encoding UTF8` en PowerShell 5.1) hace que el
  frontmatter `---` deje de reconocerse y que `/feature` y
  `/sdd-*` no aparezcan en OpenCode | Por qué: (ninguna) | Cómo
  evitar: Guardar los `.md` en UTF-8 sin BOM | Alternativa
  descartada: (ninguna) |
  Sustituye a: (ninguna) | Sustituida por: (ninguna) | Copia de:
  (ninguna).

### M-07 — Los `.ps1` en ASCII sin BOM; los `.md` con acentos

- Origen: «Aprendizajes», líneas 35-36.
- Síntesis: los `.ps1` van en ASCII sin BOM por la lectura ANSI
  de PowerShell 5.1; los `.md` sí llevan acentos en UTF-8 sin BOM.
- Clasificación propuesta: **vigente** — es la otra cara de M-06
  y sigue mandando para cualquier script nuevo.
- Destino propuesto: resumen inicial y
  `memory/areas/errors.md` como `errors-002`.
- Entrada si va a área (`errors-002`): Tipo: error |
  Estado: vigente | Fecha: 2026-12-15 (registro de la migración) |
  Qué: Los `.ps1` van en ASCII sin BOM por la lectura ANSI de
  PowerShell 5.1; los `.md` sí llevan acentos en UTF-8 sin BOM |
  Por qué: (ninguna) | Cómo evitar:
  `.ps1` en ASCII sin BOM y `.md` en UTF-8 sin BOM con acentos |
  Alternativa descartada: (ninguna) | Sustituye a: (ninguna) |
  Sustituida por: (ninguna) | Copia de: (ninguna).

### M-08 — `Get-ChildItem -Recurse` no sigue junctions de skills

- Origen: «Aprendizajes», líneas 37-39.
- Síntesis: `Get-ChildItem -Recurse` no sigue las junctions de
  `.claude/skills`; para comparar skills se usa
  `[IO.Directory]::GetFiles`, como hace el verificador.
- Clasificación propuesta: **vigente** — el verificador sigue
  usando esa vía y el riesgo (junctions) sigue existiendo.
- Destino propuesto: resumen inicial y
  `memory/areas/errors.md` como `errors-003`.
- Entrada si va a área (`errors-003`): Tipo: error |
  Estado: vigente | Fecha: 2026-12-15 (registro de la migración) |
  Qué: `Get-ChildItem -Recurse` no sigue las junctions de
  `.claude/skills` (handoff/prototype/to-spec apuntan a
  `.agents/skills`), así que no sirve para comparar skills |
  Por qué: (ninguna) | Cómo evitar: Usar
  `[IO.Directory]::GetFiles`, como hace el verificador |
  Alternativa descartada: `Get-ChildItem -Recurse` para comparar
  skills, porque no sigue las junctions | Sustituye a: (ninguna) |
  Sustituida por: (ninguna) | Copia de: (ninguna).

### M-09 — Permisos por agente: `deny` + `allow` concreto sí; `ask` no

- Origen: «Aprendizajes», líneas 40-43.
- Síntesis: `deny` general + `allow` con recurso concreto sí
  funciona, pero `ask` con `deny` general no (la herramienta no
  aparece); `automation.create` puede lanzar shell saltándose
  ese `deny` y se deja abierto a propósito.
- Clasificación propuesta: **vigente** — describe el reparto de
  permisos actual de los agentes, incluida la excepción a
  propósito de `automation.create`.
- Destino propuesto: resumen inicial y
  `memory/areas/errors.md` como `errors-004`.
- Entrada si va a área (`errors-004`): Tipo: error |
  Estado: vigente | Fecha: 2026-12-15 (registro de la migración) |
  Qué: `deny` general + `allow` con un recurso concreto sí
  funciona (el planner escribe en `specs/**` así); `ask` con un
  `deny` general no funciona (la herramienta no aparece);
  `automation.create` puede lanzar shell saltándose ese `deny` y
  se deja abierto a propósito | Por qué: (ninguna) | Cómo evitar:
  Usar `deny` general + `allow` con recurso concreto; no usar
  `ask` con `deny` general | Alternativa descartada: `ask` con
  un `deny` general, porque la herramienta no aparece |
  Sustituye a: (ninguna) | Sustituida por: (ninguna) | Copia de:
  (ninguna).

## Próximos pasos

Los cuatro de esta sección son intenciones futuras, no
decisiones ya tomadas: van solo al resumen inicial, sin entrada
de área, hasta que una spec los convierta en trabajo real.

### M-10 — Futura spec: `publicar-version.ps1`

- Origen: «Próximos pasos», línea 47.
- Síntesis: script `publicar-version.ps1` que deje coherentes
  verificador, entrada de CHANGELOG y etiqueta en un solo paso.
- Clasificación propuesta: **vigente** — sigue planteado como
  futura spec y no consta hecho en el repo.
- Destino propuesto: solo resumen inicial (sección «Próximos
  pasos»), sin entrada de área.

### M-11 — CI en GitHub con runner Windows

- Origen: «Próximos pasos», línea 48.
- Síntesis: CI en GitHub (runner Windows) que ejecute
  `scripts/verificar-plantilla.ps1` en cada push.
- Clasificación propuesta: **vigente** — sigue planteado como
  próximo paso y no consta hecho en el repo.
- Destino propuesto: solo resumen inicial (sección «Próximos
  pasos»), sin entrada de área.

### M-12 — Verificador: sincronía AGENTS↔CLAUDE y skills sin junctions

- Origen: «Próximos pasos», línea 49.
- Síntesis: que el verificador compruebe la sincronía
  `AGENTS.md` ↔ `CLAUDE.md` y que las skills de `.claude` lleguen
  como archivos reales en un clon fresco, sin depender de junctions.
- Clasificación: **vigente (ambas pendientes)** — decisión de
  la mantenedora el 2026-12-15: quedan pendientes la sincronía
  completa `AGENTS.md` ↔ `CLAUDE.md` (hoy el verificador solo
  comprueba «Comandos útiles») y que las skills de `.claude`
  lleguen como archivos reales en un clon fresco, sin junctions.
- Destino: solo resumen inicial (sección «Próximos pasos»),
  sin entrada de área.

### M-13 — Recetas de arranque por stack junto a la checklist

- Origen: «Próximos pasos», línea 50.
- Síntesis: recetas de arranque por stack (Python y proyectos
  sin código) como guía breve junto a la checklist.
- Clasificación propuesta: **vigente** — sigue planteado como
  próximo paso y no consta hecho en el repo.
- Destino propuesto: solo resumen inicial (sección «Próximos
  pasos»), sin entrada de área.

## Tabla final de reparto

| Clase propuesta | Cantidad | Apuntes |
|---|---|---|
| Vigente | 13 | M-01, M-02, M-03, M-04, M-05, M-06, M-07, M-08, M-09, M-10, M-11, M-12, M-13 |
| Obsoleto | 0 | ninguno |
| Dudoso | 0 | ninguno (M-01 y M-12 resueltos por la mantenedora el 2026-12-15) |
| Total | 13 | M-01 a M-13 (M-00, la cabecera, va aparte y no cuenta en los 13) |

Destino por apunte: 8 con resumen + detalle (M-02 a M-09),
1 solo detalle (M-01) y 4 solo en resumen (M-10 a M-13).

Entradas por área propuestas (solo si el contenido lo justifica):

| Área | Archivo | Entradas |
|---|---|---|
| process | `memory/areas/process.md` | 2 (`process-001`, `process-002`) |
| technical | `memory/areas/technical.md` | 3 (`technical-001` a `technical-003`) |
| errors | `memory/areas/errors.md` | 4 (`errors-001` a `errors-004`) |
| product | — | 0: ningún apunte trata de producto; no se crea el área |

Estimación de líneas visibles del futuro contexto inicial:

- Resumen inicial (`MEMORY.md`): ~21 líneas (1 título + 3 de
  instrucción de M-00 + 1 encabezado «Estado actual» + 2 de
  estado (rama experimental 004 y M-02; M-01 va solo al detalle)
  + 1 encabezado «Decisiones» + 3 decisiones + 1 encabezado
  «Errores» + 4 errores + 1 encabezado «Próximos pasos» + 4
  pasos) ≤ 30.
- Índice de áreas (`memory/index.md`): 4 líneas (1 título + 1
  por área: process, technical, errors) ≤ 20.
- Total inicial estimado: ~25 líneas ≤ 50. Recuento a rehacer
  con el comprobador en T8, sobre los archivos ya migrados.

## Dudosos resueltos

- M-01 (2026-12-15): vigente en detalle, fuera del Estado actual del resumen (entrada process-001 vigente en el detalle; el Estado actual del resumen refleja la rama 004).
- M-12 (2026-12-15): vigente, ambas pendientes (sincronía completa AGENTS↔CLAUDE —hoy el verificador solo comprueba «Comandos útiles»— y skills como archivos reales en clon fresco sin junctions), solo en el resumen.

