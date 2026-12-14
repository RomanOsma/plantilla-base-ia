# MEMORY.md — Plantilla Base

Memoria de mantenimiento de la plantilla entre sesiones. Máxima
~50 líneas: resume o elimina lo que ya no aporte. Léela al empezar
una sesión y actualízala al terminar cada tarea: la memoria entre
sesiones NO existe si no se escribe.

## Estado actual

- Base v1.2.5 (f2bcbbb) + spec 001 implementada en local:
  T1-T10 commiteados (ahead de origin/main, sin push ni
  etiqueta v1.2.6); verificador y barrido RF en verde.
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

- En Windows, guarda los `.md` en UTF-8 **sin BOM**: con BOM
  (p. ej. `Set-Content -Encoding UTF8` en PowerShell 5.1) el
  frontmatter `---` deja de reconocerse y los comandos
  `/feature` y `/sdd-*` no aparecen en OpenCode.
- Los `.ps1` van en ASCII sin BOM por la misma lectura
  ANSI de PS 5.1; los `.md` sí llevan acentos en UTF-8
  sin BOM.
- `Get-ChildItem -Recurse` no sigue las junctions de
  `.claude/skills` (handoff/prototype/to-spec apuntan a
  `.agents/skills`): para comparar skills usa
  `[IO.Directory]::GetFiles`, como hace el verificador.

## Próximos pasos

- Pendiente la validación formal posterior y, solo con
  aprobación explícita del usuario, publicar (push +
  etiqueta v1.2.6 y su entrada en el changelog).
