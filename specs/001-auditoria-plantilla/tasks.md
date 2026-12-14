# Tareas 001 — Auditoría y mejora de la plantilla Base

Una tarea cada vez, en orden: primero la verificación en rojo
donde aplica, después el cambio mínimo, verificación en verde,
marcar la tarea y parar. El comando de verificación de la Base
es el definido en el plan (`.\scripts\verificar-plantilla.ps1`
desde T1, y en «Comandos útiles» desde T4); los commits locales
los ejecuta el implementador tras la confirmación de RF-8, sin
push ni etiqueta en ninguna tarea.

- [x] **T1. Crear el verificador de plantilla en rojo y dejarlo en verde.** RF-5, RF-6
  - Archivos: `scripts/verificar-plantilla.ps1` (nuevo), `.vscode/settings.json`, `README.md`, `LEEME-PRIMERO.txt` (§9).
  - Hecho cuando: el verificador existe con los chequeos de RF-6/D1–D4 del plan (sintaxis PS 5.1, JSON estricto, JSONC solo en `opencode.json`, frontmatter, sincronía de skills, BOM, secretos con la lista cerrada de patrones/placeholders de D4 y scripts documentados); se ha ejecutado primero en rojo anotando los fallos esperados (el comentario de `.vscode/settings.json:2` y los scripts sin documentar); y tras retirar ese comentario y completar la tabla de `README.md` y la lista de §9 del manual (con `pedir-clave.ps1` y el verificador) el verificador termina en verde y se commitea el bloque.
  - Verificación: `powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1` con código de salida 0 y sin fallos (su propio chequeo de sintaxis cubre el parser de PS 5.1 sobre `scripts/*.ps1`).
- [x] **T2. Corregir la codificación de `pedir-clave.ps1`.** RF-2
  - Archivos: `scripts/pedir-clave.ps1`.
  - Hecho cuando: la lectura previa declara UTF-8 y la escritura es UTF-8 sin BOM (D5), conservando comentarios, blancos, acentos previos, valores con `=` o espacios y su orden, con la variable guardada una sola vez; probado con el fixture ficticio temporal del plan (punto 4) sin ningún secreto real, y bloque commiteado.
  - Verificación: el fixture temporal se relee con `Get-Content -Encoding UTF8` íntegro y sin BOM por bytes, y `.\scripts\verificar-plantilla.ps1` sigue en verde.
- [x] **T3. Documentar el token de GitHub y su línea vacía.** RF-1
  - Archivos: `.env.example`, `opencode.json` (comentario), `LEEME-PRIMERO.txt` (§4), `README.md`.
  - Hecho cuando: `.env.example` contiene la línea exacta `GITHUB_PERSONAL_ACCESS_TOKEN=` precedida del comentario de la vía sistema/sesión; el manual y el README explican las dos vías de RF-1 sin afirmar que basta `.env.local`; el comentario de `opencode.json` deja de remitir a `.env.local` como vía suficiente; y bloque commiteado.
  - Verificación: búsqueda de la línea exacta en `.env.example` y de las dos vías en el manual/README, y `.\scripts\verificar-plantilla.ps1` en verde (la línea vacía no cuenta como secreto, D4).
- [x] **T4. Generalizar el comando de tests desde «Comandos útiles».** RF-3, RNF-6
  - Archivos: `.opencode/agents/coordinator.md`, `planner.md`, `implementer.md`, `reviewer.md`; `.opencode/commands/sdd-*.md`; `.agents/skills/sdd/SKILL.md` y `.claude/skills/sdd/SKILL.md` (a la vez); `AGENTS.md`, `CLAUDE.md`.
  - Hecho cuando: ninguna prosa (fuera del frontmatter de permisos) ordena ejecutar un comando fijo; las dos copias de la skill quedan idénticas; «Comandos útiles» de ambos archivos contiene a la vez el verificador de Base, `comprobar-entorno.ps1` y el ejemplo JS etiquetado tal cual fija D9; y bloque commiteado.
  - Verificación: búsqueda en prosa de órdenes con el comando antes fijado en agentes, comandos y ambas skills con cero resultados (los permisos `node --test*` no cuentan), y `.\scripts\verificar-plantilla.ps1` en verde con la sincronía de skills en OK.
- [x] **T5. Acotar los permisos del implementador.** RF-8
  - Archivos: `.opencode/agents/implementer.md` (solo el frontmatter).
  - Hecho cuando: el shell general pasa a «preguntar» y la lista permitida coincide patrón a patrón con la cerrada de RF-8/D10 (tests de ejemplo, `git diff/status/log/add` y los ocho `--version` concretos), sin `git commit` ni push y sin comodín general en «permitir»; y bloque commiteado.
  - Verificación: lectura del frontmatter contra la lista de RF-8 y `.\scripts\verificar-plantilla.ps1` en verde (frontmatter válido); el propio verificador se ejecutará pidiendo confirmación desde este agente, como fija RF-8.
- [x] **T6. Declarar MCP en todos los editores con `cmd /c npx`.** RF-9, RF-10
  - Archivos: `opencode.json`, `.mcp.json`, `.vscode/mcp.json`, `LEEME-PRIMERO.txt` (§4 tabla MCP y §7 nota), `README.md` (línea de editores/MCP).
  - Hecho cuando: los locales de las tres configuraciones usan `cmd /c npx` (D7); `.mcp.json` y `.vscode/mcp.json` declaran `google-cloud`, `chrome-devtools` y `context7`; la tabla de §4 refleja ese reparto por editor nombrando expresamente el mínimo de VS Code (`google-cloud`) y el de Claude, con `github`/`figma`/`supabase` solo documentados fuera de OpenCode; §7 ya no recomienda `npx.cmd`; y bloque commiteado.
  - Verificación: `.\scripts\verificar-plantilla.ps1` en verde (JSON estricto y JSONC según reparto), cero `npx` como primer comando en las tres configuraciones, y `opencode mcp list` con éxito enumerando los MCP locales de OpenCode (si falla, se corrige la declaración sin volver a `npx` directo).
- [x] **T7. Ordenar el manual: Windows, índice, rutas SDD y acentos.** RF-11, RF-12, RF-13, RF-16
  - Archivos: `LEEME-PRIMERO.txt` (cabecera, §4, §7), `README.md` (resumen de rutas en «Qué trae la plantilla»).
  - Hecho cuando: la cabecera sigue el orden título → declaración Windows/PowerShell → índice de las 9 secciones de primer nivel → sección 1; el subapartado de rutas está en §4 tras agentes/comandos con el contenido mínimo de RF-11(a)–(d) y la regla de cambio solo entre tareas; §7 incluye el aviso de acentos por página de códigos; y bloque commiteado.
  - Verificación: índice con exactamente 9 entradas coincidentes con las cabeceras (sin pasos internos de §3), orden de cabecera comprobado por posición, presencia del subapartado y del aviso, y `.\scripts\verificar-plantilla.ps1` en verde.
- [x] **T8. Memoria vacía para proyectos nuevos y aviso en `.gitignore`.** RF-4, RF-14
  - Archivos: `scripts/memoria-vacia.md` (nuevo), `scripts/nuevo-proyecto.ps1`, `MEMORY.md`, `.gitignore`.
  - Hecho cuando: el proyecto creado recibe como `MEMORY.md` el contenido exacto de RF-4 (byte a byte desde `scripts/memoria-vacia.md`, que no queda en el destino, D6); la `MEMORY.md` de Base es memoria real según el umbral de RF-4; `.gitignore` avisa junto a builds y `data/` en ese único sitio; y bloque commiteado.
  - Verificación: creación en carpeta temporal con `.\scripts\nuevo-proyecto.ps1 -Destino <temp>` y comparación de hashes del `MEMORY.md` resultante contra `scripts/memoria-vacia.md`, ausencia del archivo fuente en el destino, y `.\scripts\verificar-plantilla.ps1` en verde en Base.
- [x] **T9. Changelog retrospectivo y molde 000 alineado.** RF-7, RF-15
  - Archivos: `CHANGELOG.md` (nuevo), `specs/000-plantilla/spec.md`, `specs/000-plantilla/plan.md`, `specs/000-plantilla/tasks.md`.
  - Hecho cuando: el changelog tiene una sección por etiqueta v1.0.0–v1.2.5 y ninguna más, en orden descendente, con fecha local del commit etiquetado AAAA-MM-DD (D8) y al menos una viñeta trazable por sección; los tres moldes contienen apartado a apartado y contenido a contenido lo que exige la skill SDD, con ejemplos (HU, RF en EARS, tarea completa con «Hecho cuando»); y bloques commiteados (changelog y molde por separado).
  - Verificación: contraste con `git tag --list "v*" --sort=version:refname` y con la fecha y los commits de cada etiqueta (`git log -1 --format=%ad --date=format:%Y-%m-%d <tag>`, `git log <anterior>..<tag>`), lista de contenidos de la skill frente a cada molde, y `.\scripts\verificar-plantilla.ps1` en verde.
- [x] **T10. Verificación completa RF por RF y punto de parada pre-publicación.** RF-1–RF-17 (RF-17 se cierra aquí)
  - Archivos: ninguno nuevo; solo `MEMORY.md` si el cierre exige ajustarla y las marcas de `tasks.md`.
  - Hecho cuando: están en verde los puntos 1–2 (sintaxis y verificador en Base), 3 (`comprobar-entorno.ps1` completa su informe), 4 (fixture de codificación repetido en temporal limpio), 5 (`nuevo-proyecto.ps1` a temporal con memoria exacta y verificador en verde dentro), 6 (barrido RF por RF incluyendo RF-15 y `opencode mcp list`), 7 (changelog contra git) y 8 (árbol limpio, commits locales por encima de f2bcbbb, `origin/main` intacto y v1.2.6 ausente en local y remoto); y se entrega el informe parando aquí, sin push, sin etiqueta y sin entrada v1.2.6 en el changelog, a la espera de la aprobación explícita del usuario. Si algo sale en rojo, esta tarea no se marca y se vuelve a la tarea del bloque que falla.
  - Verificación: `powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1` (código 0 en Base y en el proyecto temporal), `.\scripts\comprobar-entorno.ps1`, `opencode mcp list`, y las comprobaciones de git del punto 8 (`git status`, `git log`, `git tag --list v1.2.6` vacío, `git ls-remote --tags origin v1.2.6` sin resultados y `origin/main` en f2bcbbb).
