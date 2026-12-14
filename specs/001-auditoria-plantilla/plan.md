# Plan 001 — Auditoría y mejora de la plantilla Base

Spec: `specs/001-auditoria-plantilla/spec.md` (aprobada).
Este plan no cambia ningún conjunto ni reparto de la spec; solo
cierra los residuales que la spec dejaba para el plan.

## Archivos y responsabilidades

| Archivo | Cambio / responsabilidad | RF |
|---|---|---|
| `scripts/verificar-plantilla.ps1` (nuevo) | Verificador local en PowerShell 5.1: sintaxis `.ps1`, JSON estricto/JSONC, frontmatter, sincronía de skills, BOM, secretos y scripts documentados; acumula fallos y sale con código. | RF-5, RF-6 |
| `.vscode/settings.json` | Retirar el comentario de la línea 2: el archivo pasa a JSON estricto, como exige su clasificación en RF-6 (residual QA-1 del plan). | RF-6 |
| `scripts/pedir-clave.ps1` | Lectura UTF-8 explícita y escritura UTF-8 sin BOM en PS 5.1, conservando el resto de líneas. | RF-2 |
| `scripts/memoria-vacia.md` (nuevo) | Contenido exacto de la plantilla vacía de memoria (RF-4). Vive en `scripts/` como fuente de Base; no viaja al proyecto creado (ver decisión D6). | RF-4 |
| `scripts/nuevo-proyecto.ps1` | Tras copiar, excluye `memoria-vacia.md` del destino y copia ese archivo como `MEMORY.md` del proyecto nuevo antes de `git init`. | RF-4 |
| `.env.example` | Línea exacta vacía `GITHUB_PERSONAL_ACCESS_TOKEN=` con comentario de la vía sistema/sesión. | RF-1, RF-6 |
| `opencode.json` | Locales con `cmd /c npx`; comentario del token alineado a sistema/sesión (no «basta `.env.local`»). | RF-1, RF-9, RF-10 |
| `.mcp.json` | Declara `google-cloud`, `chrome-devtools` (ambos `cmd /c npx`) y `context7` HTTP. | RF-9, RF-10 |
| `.vscode/mcp.json` | Declara `google-cloud`, `chrome-devtools` (ambos `cmd /c npx`) y `context7` HTTP. | RF-9, RF-10 |
| `.opencode/agents/coordinator.md` | Prosa: comprobar el comando de tests de «Comandos útiles», no uno fijo. | RF-3, RNF-6 |
| `.opencode/agents/planner.md` | Prosa: estrategia de tests = comando de «Comandos útiles». | RF-3 |
| `.opencode/agents/implementer.md` | Prosa generalizada + frontmatter de permisos con la lista cerrada. | RF-3, RF-8 |
| `.opencode/agents/reviewer.md` | Prosa generalizada; el permiso `node --test*` se queda (es permiso, no instrucción). | RF-3 |
| `.opencode/commands/sdd-plan.md`, `sdd-implement.md`, `sdd-validate.md` | Prosa generalizada donde hoy fijan el comando. | RF-3 |
| `.opencode/commands/sdd-spec.md`, `sdd-clarify.md`, `sdd-tasks.md`, `sdd-status.md`, `sdd-change.md`, `sdd-constitution.md` | Revisar y generalizar solo si su prosa fija un comando; no tocar lo demás. | RF-3 |
| `.agents/skills/sdd/SKILL.md` y `.claude/skills/sdd/SKILL.md` | Misma generalización en ambas copias, editadas a la vez para no romper la sincronía. | RF-3, RF-5 |
| `AGENTS.md` y `CLAUDE.md` | «Comandos útiles» con el verificador de Base, `comprobar-entorno.ps1` y el ejemplo JS etiquetado. | RF-3, RNF-6 |
| `.gitignore` | Comentarios junto a builds y `data/`: genéricos de plantilla. | RF-14 |
| `LEEME-PRIMERO.txt` | Cabecera Windows + índice (RF-16/RF-12); §4 rutas SDD (RF-11) y tabla MCP con el mínimo de cada editor, incluido VS Code (RF-10, residual QA-3); §7 fuera `npx.cmd` (RF-9) y aviso de acentos (RF-13); §9 lista de scripts completa con `pedir-clave.ps1` y el verificador (RF-6). | RF-6, RF-9–RF-13, RF-16 |
| `README.md` | Fila del verificador en la tabla de scripts, línea de scripts de la estructura, conjuntos MCP por editor y rutas SDD en resumen; token por sistema/sesión. | RF-1, RF-6, RF-10, RF-11 |
| `MEMORY.md` | Memoria real de mantenimiento de Base (RF-4): estado al día, decisiones con porqué, aprendizaje BOM y próximos pasos. | RF-4 |
| `CHANGELOG.md` (nuevo) | Retrospectivo v1.0.0–v1.2.5 según D8. | RF-7 |
| `specs/000-plantilla/spec.md` | Molde con los apartados de la plantilla de spec de la skill y un ejemplo por apartado. | RF-15 |
| `specs/000-plantilla/plan.md` | Molde con los contenidos de plan que exige la skill. | RF-15 |
| `specs/000-plantilla/tasks.md` | Molde con formato por tarea de la skill y una tarea de ejemplo completa. | RF-15 |
| `specs/001-auditoria-plantilla/tasks.md` | El implementador marca cada tarea al completarla y para. | — (seguimiento) |

No se tocan: `docs/constitution.md` (RF-3 la excluye con
justificación), `scripts/comprobar-entorno.ps1` ni
`scripts/instalar-opencode.ps1` (solo se ejecutan y se nombran),
ni ninguna skill distinta de `sdd`.

## Funciones puras y pseudocódigo

Regla de la plantilla: lógica separada y funciones que reciben
los datos por parámetro. Aquí no hay lógica de fechas de app ni
«hoy» que inyectar: la única fecha (changelog) entra como texto
ya obtenido de git. Las funciones del verificador reciben rutas
o contenidos y devuelven listas de fallos; solo el programa
principal lee el disco y fija el código de salida.

Funciones del verificador (`scripts/verificar-plantilla.ps1`):

- `Test-Bom(bytes)`: recibe los primeros bytes de un archivo y
  devuelve si empiezan con `EF BB BF`. Pura.
- `Test-Frontmatter(lines)`: recibe las líneas de un `.md` y
  devuelve el fallo o `$null` (RF-6: primera línea `---`,
  cierre posterior `---`, `description:` no vacío entre ambos).
  Pura.
- `Convert-JsoncToJson(text)`: máquina de estados sobre el
  texto que respeta literales de cadena y escapes, retira
  comentarios `//` y `/* */` y comas finales ante `]` o `}`.
  La salida se valida con `ConvertFrom-Json`. Pura (texto
  entra, texto sale).
- `Test-SecretLine(line)`: recibe una línea y la lista cerrada
  de placeholders; devuelve si es secreto real según D4.
  Pura.
- `Get-SkillDivergences(root)`: compara los conjuntos de rutas
  relativas y el hash de `.agents/skills/` y `.claude/skills/`;
  devuelve las rutas divergentes (único sitio con hashes).
- `Add-Failure(kind, detail)`: acumula en la lista global de
  fallos (sin parar en el primero).

Pseudocódigo del verificador:

```
fallos = []
para cada .ps1 en scripts/ (incluido este):
    si Parser.ParseFile da errores: fallos += sintaxis(ruta)
para cada .json de la plantilla excepto opencode.json:
    si ConvertFrom-Json falla: fallos += json-estricto(ruta)
para opencode.json y cada .jsonc:
    si ConvertFrom-Json(Convert-JsoncToJson(texto)) falla:
        fallos += jsonc(ruta)
para cada .opencode/agents/*.md y .opencode/commands/*.md:
    si Test-Frontmatter(leer lineas) != null: fallos += ese fallo
fallos += Get-SkillDivergences(raiz)          # RF-5
para cada archivo de texto del conjunto RF-6 (sin .git,
     node_modules ni .env.local):
    si Test-Bom(primeros bytes): fallos += bom(ruta)
    para cada linea: si Test-SecretLine(linea): fallos += secreto(ruta)
para cada scripts/*.ps1:
    si su basename no esta en la tabla de README.md
       o en la lista de LEEME §9: fallos += script-sin-documentar
imprimir [OK]/[FALLO] por chequeo y el detalle acumulado
salir 0 si fallos vacia; salir 1 si no
```

Pseudocódigo de `pedir-clave.ps1` (solo cambian lectura y
escritura; el resto de la lógica actual se conserva):

```
lineasPrevias = Get-Content .env.local -Encoding UTF8   # PS 5.1: sin esto asume ANSI
descartar las lineas de las variables a guardar (incluye duplicadas)
lineas = previasQueQuedan + "NOMBRE=valor" [+ extra]
[IO.File]::WriteAllLines(.env.local, lineas,
                         New-Object Text.UTF8Encoding($false))  # UTF-8 sin BOM
```

Pseudocódigo de memoria en `nuevo-proyecto.ps1`:

```
robocopy plantilla -> destino /XD .git node_modules /XF memoria-vacia.md
Copy scripts/memoria-vacia.md -> destino/MEMORY.md   (bytes exactos, $ErrorActionPreference Stop)
git init / add / primer commit (como hoy)
```

## Interfaz

No hay interfaz web ni DOM en esta spec: no aplica la
verificación con Chrome DevTools. La única salida visible es la
de consola del verificador: una línea `[OK]`/`[FALLO]` por
chequeo, el detalle de cada fallo acumulado y el código de
salida. Los textos de esa salida van en español; los
identificadores del script, en inglés.

## Decisiones (con su alternativa descartada)

### D1. Verificador en PowerShell 5.1, sin dependencias nuevas — RF-5, RF-6, RNF-4
Se escribe en PowerShell 5.1 (la edición de Windows que trae la
plantilla) usando solo cmdlets y .NET ya presentes: parser de
PowerShell para sintaxis, `ConvertFrom-Json` para JSON y
`Get-FileHash` para skills.
Descartado: un script Node (`node --test` y compañía) —impone Node
a quien solo mantiene la plantilla— y exigir PowerShell 7.

### D2. JSON estricto frente a JSONC — RF-6, residual QA-1
`opencode.json` es el único JSONC: se valida limpiando
comentarios y comas finales con la máquina de estados
`Convert-JsoncToJson` (respeta cadenas, así que una URL con
`//` dentro de un literal no se toca) y pasando el resultado a
`ConvertFrom-Json`. Todo lo demás `.json` (incluido
`.vscode/settings.json`) debe parsear tal cual, sin comentarios
ni comas finales.
Para alinear el archivo con su chequeo, el comentario de
`.vscode/settings.json:2` se retira en la misma tarea que crea
el verificador (T1), en vez de reclasificarlo como JSONC.
Descartado: quitar comentarios con una regex simple —rompe
URLs y cadenas con `//`— y reclasificar `settings.json` como
JSONC —la spec ya fijó su conjunto estricto—.

### D3. Frontmatter mínimo comprobable — RF-6
Basta, como fija la spec: primera línea `---`, una línea `---`
de cierre posterior y un `description:` no vacío entre ambas,
en `.opencode/agents/*.md` y `.opencode/commands/*.md`.
Descartado: validar el YAML completo (tipos, claves extra):
excede lo que OpenCode exige para reconocer el archivo y
metería un parser YAML en PS 5.1 sin librerías.

### D4. Lista cerrada de patrones de secreto y placeholders — RF-6, residual QA-2
Categoría (b) de RF-6 queda enumerada así en el verificador
(prefijos de token de uso común, con longitud mínima para no
marcar palabras sueltas):
- `ghp_[A-Za-z0-9_]{20,}`, `github_pat_[A-Za-z0-9_]{20,}` y los
  otros prefijos de token de GitHub `gho_`, `ghu_`, `ghs_`,
  `ghr_` con la misma longitud mínima.
- `sk-ant-[A-Za-z0-9_-]{20,}`, `sk-proj-[A-Za-z0-9_-]{20,}` y
  `sk-[A-Za-z0-9_-]{24,}`.
- `AIza[0-9A-Za-z_-]{20,}` (clave de API de Google).
- `xox[baprs]-[A-Za-z0-9-]{10,}` (tokens de Slack).
- Bloques de clave privada: `BEGIN` seguido de un marcador de
  clave privada.
Categoría (a): asignación con nombre sensible y valor no vacío,
salvo la lista cerrada de placeholders, que queda así:
- cualquier valor vacío tras `=` (en especial la línea exacta
  `GITHUB_PERSONAL_ACCESS_TOKEN=` de `.env.example`, que el
  verificador distingue de un secreto justo por estar vacía);
- la línea exacta `ADMIN_TOKEN=cambia-esto-por-un-secreto`;
- la referencia `{env:GITHUB_PERSONAL_ACCESS_TOKEN}` como
  valor, que no es un literal sino una sustitución.
Las líneas de comentario no se chequean en la categoría (a);
sí se escanean todas las líneas en la (b). El conjunto de
archivos escaneado excluye siempre `.env.local`.
Descartado: detección por entropía —falsa-positiva sobre hashes
y textos legítimos— y listas abiertas «de ejemplos» que crecen
sin criterio.

### D5. Codificación en `pedir-clave.ps1` — RF-2
Lectura con `Get-Content -Encoding UTF8` (en PS 5.1, sin BOM en
el archivo, lo preexistente se leería como ANSI) y escritura con
`[IO.File]::WriteAllLines` y `UTF8Encoding($false)`.
Descartado: `Set-Content -Encoding UTF8` (en PS 5.1 añade BOM,
que rompe el frontmatter según `MEMORY.md`) y el estado actual
`-Encoding Ascii` (corrompe acentos).

### D6. Plantilla vacía de memoria como archivo fuente excluido al copiar — RF-4
El contenido exacto de RF-4 vive en `scripts/memoria-vacia.md`.
`nuevo-proyecto.ps1` añade `/XF memoria-vacia.md` al robocopy
(para que el archivo fuente no viaje al proyecto nuevo) y justo
después copia ese archivo como `MEMORY.md` del destino, byte a
byte, antes de `git init`; si la copia falla, el script se
detiene (Stop) en vez de entregar la memoria de Base.
Descartado: incrustar el texto en el `.ps1` como here-string —
PowerShell 5.1 lee los `.ps1` sin BOM como ANSI y los acentos de
la plantilla («Decisiones», «Próximos») se corromperían al
interpretar el script—; y derivarla recortando la `MEMORY.md`
actual de Base en plena copia —frágil si Base cambia de
estructura un día—.

### D7. Sintaxis MCP por editor — RF-9, RF-10
- OpenCode (`opencode.json`): locales como array
  `["cmd", "/c", "npx", "-y", "<paquete>", …]` (Google Cloud y
  Chrome DevTools con sus paquetes y flags actuales).
- Claude (`.mcp.json`) y VS Code (`.vscode/mcp.json`):
  `google-cloud` y `chrome-devtools` como stdio con
  `command: "cmd"` y `args: ["/c", "npx", "-y", …]` (Claude:
  igual que el `google-cloud` ya presente; VS Code: igual,
  sustituyendo el `npx` directo actual), y `context7` como
  `{"type": "http", "url": "https://mcp.context7.com/mcp"}`.
Descartado: declarar los seis en los tres editores —la spec ya
fijó que `github` (token por editor) y `figma`/`supabase`
(OAuth por editor) son solo documentados fuera de OpenCode—;
y quitar Chrome DevTools de OpenCode si `cmd /c` diera
problemas: RF-9 lo prohíbe como escape; si `opencode mcp list`
fallara se corrige la declaración, no se revierte.

### D8. Changelog retrospectivo — RF-7
Orden descendente (v1.2.5 arriba). Una sección
`## vX.Y.Z — AAAA-MM-DD` por etiqueta existente entre v1.0.0 y
v1.2.5 (sin inventar versiones), con la fecha obtenida por
etiqueta con `git log -1 --format=%ad --date=format:%Y-%m-%d <tag>`
(fecha del commit etiquetado en su propia zona, nunca UTC).
Dentro, entradas en viñetas agrupadas solo si hay contenido en
«Añadido», «Cambiado» y «Corregido», una viñeta por cambio
destacado derivado de `git log` del intervalo (etiqueta
anterior..etiqueta; para v1.0.0, desde el primer commit),
resumiendo el ruido (bumps de versión, ajustes menores) en una
viñeta si hace falta. Cada sección lleva al menos una viñeta
trazable a un commit de su intervalo.
Descartado: cronológico ascendente con una viñeta por commit
sin resumir —la historia de la plantilla tiene mucho commit
menor— y un párrafo resumen por versión —no es trazable—.

### D9. Generalización del comando de tests — RF-3, RNF-6
Cada prosa afectada pasa a decir «el comando de tests definido
en «Comandos útiles»» (en Base, el verificador; en un proyecto
JS, su ejemplo declarado). Los permisos que citen
`node --test*` no se tocan en RF-3 (son RF-8). «Comandos
útiles» de `AGENTS.md` y `CLAUDE.md` queda idéntico en ambos:

```
- Comprobar la plantilla Base: `.\scripts\verificar-plantilla.ps1`
- Mirar el entorno: `.\scripts\comprobar-entorno.ps1`
- Tests de un proyecto JavaScript (ejemplo, si aplica): `node --test`
```

Descartado: dejar el ejemplo de JavaScript como único comando
en Base —la Base no es una app JS; su comando de mantenimiento
es el verificador— y tocar `docs/constitution.md` —su línea ya
es condicional y la spec la excluye—.

### D10. Permisos del implementador — RF-8
Frontmatter: primero `shell/*` en «preguntar» y después la
lista cerrada de «permitir» de la spec, patrón a patrón
(`node --test*`, `npm test*`, `git diff*`, `git status*`,
`git log*`, `git add*`, y los ocho `--version` concretos). Es el
mismo orden que ya usa `reviewer.md` (preguntones por defecto,
permitidos concretos después). `git commit` no se permite: se
pregunta, y si se aprueba el implementador ejecuta ese commit
local exacto.
Descartado: permitir `* --version*` como patrón único —la spec
exige patrones concretos— y permitir `powershell *` para saltar
la confirmación del verificador —RF-8 quiere que se pida—.

### D11. Ubicaciones exactas en el manual — RF-11, RF-12, RF-13, RF-16, RF-10
- Cabecera: título/intro actuales → declaración Windows →
  índice de las 9 secciones → sección 1.
- §4: subapartado de rutas justo tras los puntos de
  `.opencode/agents/` y `.opencode/commands/`, antes del de
  `.agents/skills/`; la tabla MCP sustituye al párrafo actual
  «En opencode.json ya vienen declarados…» en ese mismo sitio.
- §7: la nota de `npx.cmd` se sustituye por la forma `cmd /c`
  unificada y el aviso de acentos entra como viñeta de notas
  de Windows junto a las de MCP.
Descartado: repartir las rutas entre §4 y un documento nuevo —
la spec exige un único sitio— y el índice con números de
línea —caducan en cuanto se edita el manual—.

### D12. Orden de bloques y commits — RNF-3, RF-17
Orden de implementación: (1) verificador y su alineación,
(2) codificación y token, (3) generalización y permisos,
(4) MCP, (5) manual, (6) memoria y `.gitignore`,
(7) changelog y molde 000, (8) punto de parada.
Cada bloque termina en verde antes de su commit local; cada
commit lo ejecuta el implementador tras la confirmación de
RF-8 (el `git add*` está permitido; el `git commit` se pide).
Mensajes cortos y limpios, sin trailers. Sin push ni etiqueta
en ningún bloque.
Descartado: un único commit final —mezcla alta, media y baja y
rompe el «bloques pequeños» de RNF-3—, y commitear el
verificador en rojo en T1 —el bloque 1 se commitea ya en verde,
con la salida en rojo de T1 solo como evidencia en la sesión—.

## Estrategia de verificación

El comando de tests de Base es el verificador de RF-6 (hasta
que T4 lo declare en «Comandos útiles», se invoca directamente
con `powershell -ExecutionPolicy Bypass -File
.\scripts\verificar-plantilla.ps1`). Nunca se usa `node --test`
como puerta en Base: es solo el ejemplo etiquetado de RF-3.
Flujo por tarea: tests/verificación primero donde aplica (en
T1 el verificador nace y se ejecuta en rojo antes de los
arreglos que detecta), después el cambio mínimo, verificación
en verde, marcar la tarea en `tasks.md` y parar.

Verificación completa (criterios 1–9 de la spec), en orden:

1. Sintaxis: el parser de PS 5.1 sobre cada `scripts/*.ps1`
   (también cubierto por el chequeo de sintaxis del verificador).
2. `.\scripts\verificar-plantilla.ps1` en la raíz de Base:
   código 0, sin fallos, una línea por chequeo. Desde el
   implementador pedirá confirmación (RF-8); es lo esperado.
3. `.\scripts\comprobar-entorno.ps1`: éxito = termina con
   normalidad recorriendo todas las herramientas; las líneas
   «[FALTA]» son información, no fallo.
4. Codificación (RF-2): en temporal fuera de Base se copia
   `scripts/pedir-clave.ps1` a `<temp>/scripts/` y se crea
   `<temp>/.env.local` ficticio con comentario, línea en
   blanco, acentos previos, variable duplicada, un valor con
   `=` y otro con espacios; se ejecuta el script en sesión
   interactiva con un valor ficticio acentuado y se comprueba
   por bytes (sin BOM) y releyendo con
   `Get-Content -Encoding UTF8` que todo se conserva y la
   variable queda una sola vez. Nada real.
5. Creación (RF-4): `nuevo-proyecto.ps1` a una carpeta
   temporal fuera de Base; el `MEMORY.md` resultante debe ser
   byte a byte `scripts/memoria-vacia.md`, no debe existir
   `memoria-vacia.md` en el destino, y el verificador debe
   dar código 0 dentro del proyecto creado.
6. Barrido RF por RF con búsquedas: línea exacta del token y
   dos vías (RF-1); cero instrucciones prescriptivas con el
   comando fijado fuera del frontmatter y «Comandos útiles»
   completo en ambos archivos (RF-3); umbral de `MEMORY.md`
   (≤50 líneas, secciones no vacías) (RF-4); lista de permisos
   patrón a patrón (RF-8); cero `npx` como primer comando en
   las tres configuraciones MCP, cero recomendación `npx.cmd`
   y `opencode mcp list` con éxito enumerando los locales
   (RF-9); conjuntos MCP por editor contra la tabla de LEEME
   §4, con el mínimo de VS Code nombrado (RF-10); subapartado
   de rutas en §4 con su contenido mínimo (RF-11); índice de
   9 secciones tras la declaración Windows (RF-12/RF-16);
   aviso de acentos en §7 (RF-13); avisos en `.gitignore`
   (RF-14); molde 000 apartado a apartado y contenido a
   contenido frente a la skill (RF-15).
7. Changelog (RF-7): `git tag --list "v*" --sort=version:refname`
   contra las secciones presentes (exactamente v1.0.0–v1.2.5);
   cada fecha, con el comando de D8, y cada entrada trazable
   a `git log <anterior>..<tag>`.
8. Git en el punto de parada (RF-17): árbol limpio tras los
   commits locales por bloques; `git log` por encima de
   f2bcbbb solo local; `origin/main` sigue en f2bcbbb (el
   remoto no ha cambiado);
   `git tag --list v1.2.6` vacío en local y
   `git ls-remote --tags origin v1.2.6` sin resultados.
9. Informe y parada: resultado de la verificación y petición
   de aprobación para push + etiqueta v1.2.6. Sin aprobación
   no se publica (ni se crea la entrada v1.2.6 del changelog).

## Riesgos

- **`cmd /c npx` en `opencode.json`**: es el cambio con más
  incertidumbre (cómo lo lanza OpenCode en Windows). Mitigación:
  se prueba en T6 nada más cambiarlo con `opencode mcp list`;
  si falla, se ajustan argumentos o comillas de la declaración.
  Nunca se vuelve a `npx` directo (RF-9) ni se quita el MCP.
- **Deriva entre `.agents/skills/` y `.claude/skills/`**: la
  generalización de RF-3 toca la skill `sdd` en las dos copias.
  Mitigación: editar ambas en la misma tarea (T4) y dejar el
  chequeo de sincronía activo desde T1 (RF-5); cualquier
  divergencia en rojo bloquea el commit del bloque.
- **BOM y codificación en PS 5.1**: `-Encoding UTF8` añade BOM
  al escribir y la lectura por defecto asume ANSI. Mitigación:
  D5 (lectura explícita + `UTF8Encoding($false)`) y el chequeo
  de BOM del verificador sobre todo el conjunto de texto,
  incluida la propia `specs/001-…` y los moldes nuevos.
- **Falsos positivos del chequeo de secretos**: los patrones
  del propio verificador y las menciones en la spec/plan no
  deben marcarse a sí mismos. Mitigación: longitudes mínimas
  de D4, literales de patrón escritos sin valores que cumplan
  el mínimo, exclusión de `.env.local` y lista cerrada de
  placeholders; se comprueba ejecutando el verificador sobre
  la plantilla ya tocada (debe dar 0 en T1 y en el punto 2).
- **`context7` remoto en Claude/VS Code**: sintaxis de editor
  distinta en cada uno; si un editor no lo reconoce, el
  conjunto declarado no cambia (RF-10): se corrige la forma.
  La verificación de este plan es nombre/tipo/url declarados
  y JSON válido; no se exige conexión real de cada editor.
- **Ruido del changelog**: resumir de más perdería trazabilidad
  y resumir de menos lo haría ilegible. Mitigación: invariante
  de D8 (al menos una viñeta trazable por sección) y contraste
  con `git log` en el punto 7.

## Cobertura RF → tareas

| RF | Tareas | Verificación principal |
|---|---|---|
| RF-1 | T3 | Línea exacta vacía + dos vías documentadas; verificador sin secretos |
| RF-2 | T2 | Fixture temporal de codificación (punto 4) |
| RF-3 | T4 | Búsqueda en prosa (fuera de frontmatter) + «Comandos útiles» |
| RF-4 | T8, T10 | Proyecto temporal: memoria byte a byte y sin fuente; umbral en Base |
| RF-5 | T1, T10 | Chequeo de sincronía del verificador |
| RF-6 | T1 | Verificador en verde en Base y en proyecto temporal |
| RF-7 | T9 | Contraste con etiquetas/fechas/commits de git |
| RF-8 | T5 | Lista de permisos patrón a patrón en el frontmatter |
| RF-9 | T6 | Cero `npx` directo + `opencode mcp list` OK |
| RF-10 | T6 | Conjuntos por editor + tabla LEEME §4 (mínimo VS Code incluido) |
| RF-11 | T7 | Subapartado §4 con contenido mínimo de RF-11 |
| RF-12 | T7 | Índice de 9 secciones tras la declaración Windows |
| RF-13 | T7 | Aviso en §7 del manual |
| RF-14 | T8 | Comentarios junto a builds y `data/` en `.gitignore` |
| RF-15 | T9 | Comparación contenido a contenido con la skill SDD |
| RF-16 | T7 | Declaración Windows antes del índice |
| RF-17 | T10 | Punto de parada: commits locales, remoto intacto, sin etiqueta |

Commits locales previstos (uno por bloque, tras aprobación del
`git commit` según RF-8; el de T9 puede partirse en dos):

1. `feat: verificador local de la plantilla` (T1)
2. `fix: codificación UTF-8 sin BOM en pedir-clave` (T2)
3. `docs: token de GitHub por entorno del sistema` (T3)
4. `refactor: comando de tests desde Comandos útiles` (T4)
5. `fix: permisos acotados del implementador` (T5)
6. `fix: MCP locales con cmd /c y declaración por editor` (T6)
7. `docs: rutas SDD e índice del manual` (T7)
8. `docs: memoria vacía para proyectos nuevos` (T8)
9. `docs: changelog retrospectivo` y
   `docs: molde 000 alineado con la skill SDD` (T9)
10. `docs: memoria de mantenimiento al día` (T10, solo si la
    memoria final cambia al verificar)
