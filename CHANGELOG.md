# Registro de cambios — Plantilla Base

Registro de cambios de las versiones etiquetadas de la
plantilla, en orden descendente.

## v1.2.8 — 2026-12-15

### Añadido

- Numeración canónica «siguiente número libre» con la
  foto 001/002/003 marcada como foto (no como carpeta a
  crear) en checklist, §4 del manual, `specs/README.md`
  y los tres moldes de `specs/000-plantilla/`.
- Ocho peticiones de fase copiables para Claude Code y
  VS Code con Claude en la §4 del manual (spec, clarify,
  plan, tasks, implement, validate, estado y cambio,
  con la skill `sdd` y parada en aprobación; sin fase
  constitution).
- Nota única «MCP en rojo al empezar (puede no
  bloquear)» en la sección 7: comprobar-entorno → Node
  para `npx`/`npm` → rojos que no bloquean → seguir.
- Guía del token de GitHub en la sección 4: llave
  fine-grained de solo lectura (1 año, todos los
  repositorios), variable de usuario por la GUI de
  Windows, reapertura de terminal/OpenCode/VS Code y
  verificación con `opencode mcp list` sin mostrarlo.
- Modo `-ProyectoNuevo` ampliado: títulos heredados
  de `docs/constitution.md` y del `README.md` por
  línea exacta (13 placeholders sin rellenar) y aviso
  `data/` solo con archivos y la entrada activa.

### Cambiado

- Ruta única recomendada al empezar (OpenCode gratis
  con `coordinator`; el resto, referencia) al frente
  de la checklist y de las rutas en §4, y promesa de
  tiempo honesta en la introducción del manual.
- `specs/README.md` y `CLAUDE.md` honestos por editor:
  cada `/sdd-*` calificado «En OpenCode» o remitido a
  las fases en texto, skills de Claude en
  `.claude/skills/` y su MCP sobre `.mcp.json`.
- Memoria de cierre de la 003 en `MEMORY.md` (estado
  en local y backlog restante sin numerar).

## v1.2.7 — 2026-12-15

### Añadido

- Checklist «Primeros 10 minutos» en la cabecera del manual
  (única lista de arranque) y ejemplo mini completo en
  `ejemplo-mini/` (solo-Base; no viaja al proyecto nuevo).
- Modo `-ProyectoNuevo` del verificador: nombra cada
  placeholder de arranque que quede (títulos, campos y
  línea-ejemplo) con código 1; en verde con código 0 tras
  rellenar siguiendo la checklist.

### Cambiado

- §3 del manual subordinada a la checklist (solo remisión
  y advertencia git de la copia manual) y README enlazando
  la checklist primero, sin enlazar `docs/resumen-v1.2.6.md`
  (el archivo sigue en `docs/` de Base).
- `nuevo-proyecto.ps1` excluye además `ejemplo-mini/` y
  `docs/resumen-v1.2.6.md`, y su aviso final remite a la
  checklist con el comando literal `-ProyectoNuevo`.
- Verificador en modo por defecto con tres chequeos
  nuevos: «Comandos útiles» idénticos en ambos archivos,
  título de la checklist antes del índice y exclusiones
  en la línea activa de robocopy.
- Memoria de cierre de la 002 en `MEMORY.md` (estado y
  backlog restante para una posible 003).

## v1.2.6 — 2026-12-14

### Añadido

- Verificador local de la plantilla
  (`scripts/verificar-plantilla.ps1`, PowerShell 5.1):
  sintaxis, JSON/JSONC, frontmatter, sincronía de skills,
  BOM, secretos y scripts documentados; acumula los fallos
  y termina con código de salida.
- Memoria vacía para proyectos nuevos
  (`scripts/memoria-vacia.md`): `nuevo-proyecto.ps1` la
  deja como `MEMORY.md` del proyecto nuevo y la memoria
  real de Base ya no se hereda.
- Registro de cambios retrospectivo (este archivo, de
  v1.0.0 a v1.2.5) y molde `specs/000-plantilla/` alineado
  con la skill SDD, con ejemplos en sus tres archivos.
- Manual ordenado al principio: declaración de
  Windows/PowerShell e índice de sus nueve secciones en
  `LEEME-PRIMERO.txt`.

### Cambiado

- Token de GitHub documentado sin ningún valor real: la
  vía del entorno del sistema/sesión que lee OpenCode,
  distinta de guardar el valor solo en `.env.local`.
- Comando de tests generalizado desde «Comandos útiles»
  en agentes, comandos y skill SDD: en Base manda su
  verificador y el ejemplo de JavaScript queda solo
  etiquetado como ejemplo.
- MCP locales con `cmd /c npx` en los tres editores y
  declaración por editor: los seis en OpenCode, y
  `google-cloud`, `chrome-devtools` y `context7` en
  Claude Code y VS Code (tabla en el manual §4).
- Manual: explicación de las dos rutas SDD en §4 y aviso
  de acentos por página de códigos de la consola en §7.
- Memoria real de mantenimiento de Base, y aviso en
  `.gitignore` de que las entradas de builds y `data/`
  son genéricas de la plantilla.

### Corregido

- `pedir-clave.ps1` ya no corrompe los acentos: lectura
  UTF-8 explícita y escritura UTF-8 sin BOM en
  PowerShell 5.1.
- Permisos del implementador acotados: el shell pregunta
  por defecto y solo permite sin preguntar la lista
  cerrada de patrones fijada por la spec.

## v1.2.5 — 2026-12-14

### Cambiado

- Documentación: `nuevo-proyecto.ps1` incluido en el README.

## v1.2.4 — 2026-12-14

### Añadido

- Script `nuevo-proyecto.ps1` para crear un proyecto nuevo
  desde la plantilla (copia sin `.git` ni `node_modules`,
  `git init` y primer commit).

### Cambiado

- Manual: comandos copiables, abrir la terminal en la
  carpeta del proyecto y notas de errores conocidos.

### Corregido

- Pausa final en consola en los scripts de entorno.

## v1.2.3 — 2026-12-14

### Cambiado

- Versiones de los MCP locales fijadas (chrome-devtools
  1.16.0 y el paquete de Google Cloud 0.5.3) en las tres
  configuraciones.

## v1.2.2 — 2026-12-14

### Cambiado

- Limpieza: copia de skills sincronizada en
  `.claude/skills/` para Claude Code y licencias de las
  skills de terceros en ambas copias.
- Agentes genéricos, sin referencias a un proyecto
  concreto.
- Aviso al copiar la plantilla: borrar la carpeta `.git`
  de la copia (o quitar el remoto) y hacer `git init`
  limpio antes del primer commit.

## v1.2.1 — 2026-12-14

### Añadido

- Comandos propios `handoff` y `review` en OpenCode.
- Licencias de las skills `to-spec`, `handoff` y
  `prototype` en ambas copias.

### Cambiado

- Pulido de la plantilla: checklist de seguridad y ajustes
  en el manual, el README y la hoja de comandos.

## v1.2.0 — 2026-12-14

### Añadido

- Hoja de comandos de OpenCode (`docs/comandos-opencode.md`).
- `.gitattributes` (saltos de línea LF siempre) y
  `.editorconfig` (UTF-8 sin BOM).
- Skills `to-spec`, `handoff` y `prototype` en ambas
  copias (`.agents/skills/` y `.claude/skills/`), con sus
  entradas en `skills-lock.json`.

## v1.1.0 — 2026-12-14

### Añadido

- MCP remotos activados en `opencode.json` (context7,
  GitHub, Figma y Supabase, junto a los locales de Google
  Cloud y Chrome DevTools).

### Cambiado

- Reglas de la plantilla reforzadas en `AGENTS.md` y
  `CLAUDE.md`, con su reflejo en el manual y el README.

## v1.0.0 — 2026-12-14

### Añadido

- Plantilla base para programar con IA en VS Code +
  Claude Code y en OpenCode: reglas (`AGENTS.md`/`CLAUDE.md`),
  constitución, harness SDD (agentes, comandos y skills) y
  flujo con specs y memoria entre sesiones.
- Configuración de editores y herramientas: ajustes de
  VS Code y Claude Code, MCP locales de Google Cloud y
  Chrome DevTools, `.env.example`, `.gitignore`, manual
  (`LEEME-PRIMERO.txt`), README y licencia.
