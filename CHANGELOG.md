# Registro de cambios — Plantilla Base

Registro de cambios de las versiones etiquetadas de la
plantilla, en orden descendente.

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
