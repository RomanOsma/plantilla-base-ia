# MEMORY.md — Plantilla Base

Memoria de mantenimiento de la plantilla entre sesiones. Máxima
~50 líneas: resume o elimina lo que ya no aporte. Léela al empezar
una sesión y actualízala al terminar cada tarea: la memoria entre
sesiones NO existe si no se escribe.

## Estado actual

- Base v1.2.8 publicada (spec 003): T1-T5 verificados
  (RF-1-RF-5) y validados; verificación cerrada en el
  punto de parada antes del push, repo publicado.
- Memoria vacía activa desde T8: el proyecto nuevo recibe
  `scripts/memoria-vacia.md` como su `MEMORY.md`, no esta.

## Decisiones (y por qué)

- Verificador local en PowerShell 5.1
  (`scripts/verificar-plantilla.ps1`) como puerta de
  Base: comprueba la plantilla en Windows sin
  `node --test` ni dependencias nuevas.
- Memoria vacía como archivo fuente excluido al copiar,
  no como texto dentro del `.ps1`: sin BOM, PS 5.1 lee
  el `.ps1` como ANSI y rompería los acentos.
- MCP locales con `cmd /c npx` en los tres editores y
  reparto declarado/documentado por editor (RF-9/RF-10):
  `npx` directo falla según el editor y token/OAuth no
  son portables como credencial de plantilla.

## Aprendizajes y errores a evitar

- En Windows, guarda los `.md` en UTF-8 **sin BOM**: con BOM (p. ej.
  `Set-Content -Encoding UTF8` en PowerShell 5.1) el frontmatter `---`
  deja de reconocerse y `/feature` y `/sdd-*` no aparecen en OpenCode.
- Los `.ps1` van en ASCII sin BOM por la misma lectura ANSI de PS 5.1;
  los `.md` sí llevan acentos en UTF-8 sin BOM.
- `Get-ChildItem -Recurse` no sigue las junctions de
  `.claude/skills` (handoff/prototype/to-spec apuntan a
  `.agents/skills`): para comparar skills usa
  `[IO.Directory]::GetFiles`, como hace el verificador.
- Permisos por agente: un `deny` de `shell` oculta la herramienta aunque haya un `ask` más específico antes
  (comprobado en sesión nueva): que el coordinator ejecute algo exige quitar el `deny`; reordenar no sirve.
  `automation.create` sí puede lanzar comandos de shell saltándose ese `deny`; se deja abierto a propósito.

## Próximos pasos

- Para una futura spec: script `publicar-version.ps1` (verificador + entrada de CHANGELOG + etiqueta coherentes en un solo paso).
- CI en GitHub (runner Windows) que ejecute `scripts/verificar-plantilla.ps1` en cada push.
- Verificador: sincronía `AGENTS.md` ↔ `CLAUDE.md` y que las skills de `.claude` lleguen como archivos reales en un clon fresco (no depender de junctions).
- Recetas de arranque por stack (Python y proyectos sin código) como guía breve junto a la checklist.
