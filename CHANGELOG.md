# Registro de cambios — Plantilla Base

Retrospectivo de las versiones etiquetadas entre v1.0.0 y
v1.2.5, en orden descendente. La entrada de la próxima
versión se añadirá solo cuando esa versión se publique.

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
