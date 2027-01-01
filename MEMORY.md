# MEMORY.md — resumen inicial

- Al empezar, lee solo este resumen y memory/index.md; abre un área solo cuando la tarea lo pide.
- Al terminar cada tarea, actualiza la memoria en el mismo cambio (resume o elimina lo que ya no aporte; ≤30): si no se escribe, entre sesiones no existe.
- Si el resumen y el detalle vigente difieren, manda el detalle: avisa y corrige el resumen en ese cambio.

## Estado actual

- Rama `experimental/memoria-escalable`: memoria en capas (004, capas 10,0; curada 6,0; T10 cerrado) y spec 006 `publicar-version.ps1` implementada y verificada (T1-T9 hechas; harness 15/15 y `verificar-plantilla.ps1` sin fallos), sin commit ni push pendiente de revisión. `main` sigue en v1.2.8 publicada.
- Memoria vacía activa desde T8: el proyecto nuevo recibe `scripts/memoria-vacia.md` como su `MEMORY.md`, no esta.
- `nuevaexperimental` es la rama-taller: aqui aterriza toda mejora del workspace (raiz `D:\proyectos`) para que nazca en los proyectos nuevos. Incorporado 2027-01-01: `scripts/doctor.ps1` generalizado (por defecto la raiz es la carpeta padre de `scripts/`; en workspace lista subproyectos) y allowlists Python/PowerShell en implementer/reviewer de `.opencode` y `.claude`; Fase 3 skills `voz`, `imagen-video`, `strata-bench`, `tailscale-acceso` en `.agents/skills` + copia `.claude/skills`; Fase 4 politica de modelos/VRAM en `docs/politica-modelos.md` + seccion en coordinator (.opencode/.claude); Fase 5 cierre semanal `scripts/cierre.ps1` + skill `cierre-semanal`. Verificador sin fallos; sin commit.
- Spec 005 (caso 005): T7 validada; contexto inicial 35 líneas visibles (resumen 29 ≤ 30, índice 6 ≤ 20, total ≤ 50); verificador sin fallos. T8 hecha: `specs/005-harness-para-base/acta.md` (sesión nueva con agente curador, resúmenes A/B anonimizados, enunciado con 10 preguntas P1-P10, correspondencia en sobre cerrado, clasificación de fallos por reviewer a ciegas tras firmar puntuaciones; test T8 en verde; `verificar-plantilla.ps1` sin fallos).

## Decisiones

- Verificador local en PowerShell 5.1 (`scripts/verificar-plantilla.ps1`) como puerta de Base: comprueba la plantilla en Windows sin `node --test` ni dependencias nuevas.
- Memoria vacía como archivo fuente excluido al copiar, no como texto dentro del `.ps1`: PowerShell 5.1 lee los `.ps1` como ANSI y el texto con acentos se rompería.
- MCP locales con `cmd /c npx` en los tres editores y reparto declarado/documentado por editor (RF-9/RF-10): `npx` directo falla según el editor y token/OAuth no son portables como credencial de plantilla.
- `publicar-version.ps1` (spec 006) valida antes de confirmar, revierte solo `CHANGELOG.md` con `git restore` si falla el commit y solo imprime los `git push`; su harness vive en `specs/006-publicar-version/tests/` y usa repos en `%TEMP%\opencode`.
- Agents de `.claude/agents/` llevan `name: <nombre>` en el frontmatter para que Claude Code los detecte como subagentes (antes no aparecían al carecer de `name`).
- Coordinator convertido a `mode: subagent` (2026-12-19) **solo en VS Code + Claude**: en OpenCode soy el coordinator principal directamente. El flujo `usuario→Claude→coordinator→planner/implementer/reviewer` solo ocurre en Claude Code sobre el proyecto. Aquí el flujo es: **yo indico comandos → tú los ejecutas en PowerShell**planner/implementer/reviewer; git commit/push solo el principal.
- product-005 — Doble revisión en zona fría (caso 005): decisión vigente registrada en memory/areas/product.md.
- technical-005 — Lector confirma en zona fría (caso 005): decisión vigente registrada en memory/areas/technical.md.
- process-005 — Olvidar avisar una incidencia (caso 005): error vigente registrado en memory/areas/process.md.
- data-005 — Cajas frágiles contadas aparte (caso 005): hecho vigente registrado en memory/areas/data.md.
- caso-005 — Harness para Base: doble revisión en zona fría con lector, control de incidencias y cajas frágiles; por qué: Aplicar las reglas de memoria en capas (spec 004) a un caso concreto con apuntes product-005, technical-005, process-005 y data-005.

## Errores a evitar

- Los `.md` en UTF-8 sin BOM: con BOM (p. ej. `Set-Content -Encoding UTF8` en PowerShell 5.1) el frontmatter `---` deja de reconocerse y `/feature` y `/sdd-*` no aparecen en OpenCode.
- Los `.ps1` en ASCII sin BOM por la lectura ANSI de PowerShell 5.1; los `.md` sí llevan acentos en UTF-8 sin BOM.
- `Get-ChildItem -Recurse` no sigue las junctions de `.claude/skills`; para comparar skills se usa `[IO.Directory]::GetFiles`, como hace el verificador.
- Permisos por agente: `deny` general + `allow` con un recurso concreto sí funciona; `ask` con un `deny` general no (la herramienta no aparece); `automation.create` puede lanzar shell saltándose ese `deny` y se deja abierto a propósito.

## Próximos pasos

- Revisar/validar la spec 006 y, si procede, commit y push manuales (el script nunca pushea).
- CI en GitHub (runner Windows) que ejecute `scripts/verificar-plantilla.ps1` en cada push.
- Verificador: sincronía completa `AGENTS.md` ↔ `CLAUDE.md` (hoy el verificador solo comprueba «Comandos útiles») y skills de `.claude` como archivos reales en un clon fresco sin junctions: ambas pendientes.
- Recetas de arranque por stack (Python y proyectos sin código) como guía breve junto a la checklist.