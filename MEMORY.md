# MEMORY.md — Plantilla Base

Memoria de mantenimiento de la plantilla entre sesiones. Máxima
~50 líneas: resume o elimina lo que ya no aporte. Léela al empezar
una sesión y actualízala al terminar cada tarea: la memoria entre
sesiones NO existe si no se escribe.

## Estado actual

- Base v1.2.6 publicada (spec 001): RF-17 cerrada en el punto
  de parada antes del push; T1-T10 y reviewer en verde.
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

- Para una posible spec 002: checklist «primeros 10 minutos» en proyecto nuevo (rellenar AGENTS.md —nombre, tecnologías, Comandos útiles— y borrar o excluir `docs/resumen-v1.2.6.md` al copiar).
- Script `publicar-version.ps1`: verificador + entrada de CHANGELOG + etiqueta coherentes en un solo paso.
- CI en GitHub (runner Windows) que ejecute `scripts/verificar-plantilla.ps1` en cada push.
- Ejemplo mini completo relleno (web estática con un test en verde), además de los moldes vacíos.
- Verificador: sincronía `AGENTS.md` ↔ `CLAUDE.md` y que las skills de `.claude` lleguen como archivos reales en un clon fresco (no depender de junctions de esta máquina).
