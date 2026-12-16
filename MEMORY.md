# MEMORY.md — resumen inicial

- Al empezar, lee solo este resumen y memory/index.md; abre un área solo cuando la tarea lo pide.
- Al terminar cada tarea, actualiza la memoria en el mismo cambio (resume o elimina lo que ya no aporte; ≤30): si no se escribe, entre sesiones no existe.
- Si el resumen y el detalle vigente difieren, manda el detalle: avisa y corrige el resumen en ese cambio.

## Estado actual

- Rama experimental 004: memoria en capas adoptada según la medida (capas 10,0; curada 6,0); T10 cerrado (mediana 7 s; RNF-7 apto según reviewer). `main` sigue en v1.2.8 publicada.
- Memoria vacía activa desde T8: el proyecto nuevo recibe `scripts/memoria-vacia.md` como su `MEMORY.md`, no esta.

## Decisiones

- Verificador local en PowerShell 5.1 (`scripts/verificar-plantilla.ps1`) como puerta de Base: comprueba la plantilla en Windows sin `node --test` ni dependencias nuevas.
- Memoria vacía como archivo fuente excluido al copiar, no como texto dentro del `.ps1`: PowerShell 5.1 lee los `.ps1` como ANSI y el texto con acentos se rompería.
- MCP locales con `cmd /c npx` en los tres editores y reparto declarado/documentado por editor (RF-9/RF-10): `npx` directo falla según el editor y token/OAuth no son portables como credencial de plantilla.

## Errores a evitar

- Los `.md` en UTF-8 sin BOM: con BOM (p. ej. `Set-Content -Encoding UTF8` en PowerShell 5.1) el frontmatter `---` deja de reconocerse y `/feature` y `/sdd-*` no aparecen en OpenCode.
- Los `.ps1` en ASCII sin BOM por la lectura ANSI de PowerShell 5.1; los `.md` sí llevan acentos en UTF-8 sin BOM.
- `Get-ChildItem -Recurse` no sigue las junctions de `.claude/skills`; para comparar skills se usa `[IO.Directory]::GetFiles`, como hace el verificador.
- Permisos por agente: `deny` general + `allow` con un recurso concreto sí funciona; `ask` con un `deny` general no (la herramienta no aparece); `automation.create` puede lanzar shell saltándose ese `deny` y se deja abierto a propósito.

## Próximos pasos

- Para una futura spec: script `publicar-version.ps1` (verificador + entrada de CHANGELOG + etiqueta coherentes en un solo paso).
- CI en GitHub (runner Windows) que ejecute `scripts/verificar-plantilla.ps1` en cada push.
- Verificador: sincronía completa `AGENTS.md` ↔ `CLAUDE.md` (hoy el verificador solo comprueba «Comandos útiles») y skills de `.claude` como archivos reales en un clon fresco sin junctions: ambas pendientes.
- Recetas de arranque por stack (Python y proyectos sin código) como guía breve junto a la checklist.
