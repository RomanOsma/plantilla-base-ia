# Resumen de la v1.2.6 — Auditoría de la plantilla Base

Resumen legible (2026-12-14) de las mejoras que entraron en la **v1.2.6**. Para el detalle por versión, mira [`../CHANGELOG.md`](../CHANGELOG.md); para la auditoría completa (qué se pidió, cómo se hizo y qué se verificó), mira [`../specs/001-auditoria-plantilla/spec.md`](../specs/001-auditoria-plantilla/spec.md) y sus `plan.md` y `tasks.md` en la misma carpeta.

## 🔴 Prioridad alta

- **Token de GitHub explicado:** `GITHUB_PERSONAL_ACCESS_TOKEN` va en la variable del entorno del sistema/sesión desde el que lanzas OpenCode (o en `.env.local` solo si lo cargas antes en ese entorno: escribirlo solo ahí no basta). Nunca un valor real en el repo, en el chat ni en `.env.example`, que solo trae esa línea vacía.
- **`pedir-clave.ps1` ya no rompe acentos:** en PowerShell 5.1 lee y escribe UTF-8 sin BOM, conservando comentarios, orden, variables duplicadas y valores con signo igual o con espacios.
- **Tests sin comando fijo:** ya no hay `node --test` impuesto en agentes, comandos ni skill SDD. Cada proyecto define su comando de tests en «Comandos útiles»; en Base ese comando es `.\scripts\verificar-plantilla.ps1`.

## 🟡 Prioridad media

- **Verificador de la plantilla:** `scripts/verificar-plantilla.ps1` comprueba la sintaxis de los `.ps1`, el JSON y el JSONC, el frontmatter de agentes y comandos, que `.agents/skills` y `.claude/skills` coinciden, que ningún archivo de texto lleva BOM, que no hay secretos y que el README nombra todos los scripts. En verde sale con código 0.
- **`CHANGELOG.md`:** historial retrospectivo de v1.0.0 a v1.2.5 contrastado con git (etiquetas y fechas locales reales); la v1.2.6 ya tiene su entrada al encabezar el histórico.
- **Permisos del implementador acotados:** el shell pregunta por defecto (`ask`) y solo permite sin preguntar 14 patrones cerrados (los tests de ejemplo, `git diff/status/log/add` y ocho comprobaciones `--version` concretas), en vez del antiguo `shell "*": allow`.
- **MCP en Windows:** todos los MCP locales se lanzan con `cmd /c npx`, también en `opencode.json` (comprobado con `opencode mcp list` en OK). Reparto por editor: OpenCode declara los seis; Claude Code y VS Code declaran `google-cloud`, `chrome-devtools` y `context7`, y `github`/`figma`/`supabase` quedan solo documentados, porque su token u OAuth son propios de cada editor.

## 🟢 Prioridad baja

- **Manual más claro:** `LEEME-PRIMERO.txt` declara al inicio que la plantilla es de Windows con PowerShell, trae un índice de sus 9 secciones, avisa de que unos acentos rotos en consola suelen deberse a la página de códigos de la consola (no al archivo, en UTF-8 sin BOM) y explica en su sección 4 las dos rutas SDD: los comandos `/sdd-*` con sus agentes integrados `plan`/`build`, frente a `coordinator` delegando en `planner`/`implementer`/`reviewer`.
- **Memoria bien separada:** la `MEMORY.md` de Base es ahora una memoria real de mantenimiento (48 líneas), y en cada proyecto nuevo `nuevo-proyecto.ps1` deja automáticamente la plantilla vacía de `scripts/memoria-vacia.md`, sin heredar la memoria de Base.
- **Avisos de plantilla:** `.gitignore` avisa, junto a las entradas de builds y de `data/`, de que son genéricas de la plantilla (ojo con `data/` si tu proyecto necesita versionar datos: quita o ajusta esa entrada en tu copia).
- **Molde alineado:** `specs/000-plantilla/` (spec, plan y tasks) sigue, apartado a apartado y contenido a contenido, lo que pide la skill SDD, con ejemplos utilizables en los tres archivos.

## Cierre

La auditoría se validó con veredicto **APROBADO (RF-1 a RF-17)** y la v1.2.6 quedó publicada en GitHub con su etiqueta.
