# Área de errores conocidos

- errors-001 — Los `.md` en UTF-8 sin BOM (frontmatter)
- errors-002 — Los `.ps1` en ASCII sin BOM; los `.md` con acentos
- errors-003 — `Get-ChildItem -Recurse` no sigue junctions de skills
- errors-004 — Permisos por agente: `deny` + `allow` concreto sí; `ask` no

## errors-001 — Los `.md` en UTF-8 sin BOM (frontmatter)

- Tipo: error
- Estado: vigente
- Fecha: 2026-12-15
- Qué: Guardar un `.md` con BOM en Windows (p. ej. con `Set-Content -Encoding UTF8` en PowerShell 5.1) hace que el frontmatter `---` deje de reconocerse y que `/feature` y `/sdd-*` no aparezcan en OpenCode.
- Por qué: (ninguna)
- Cómo evitar: Guardar los `.md` en UTF-8 sin BOM.
- Alternativa descartada: (ninguna)
- Sustituye a: (ninguna)
- Sustituida por: (ninguna)
- Copia de: (ninguna)

## errors-002 — Los `.ps1` en ASCII sin BOM; los `.md` con acentos

- Tipo: error
- Estado: vigente
- Fecha: 2026-12-15
- Qué: Los `.ps1` van en ASCII sin BOM por la lectura ANSI de PowerShell 5.1; los `.md` sí llevan acentos en UTF-8 sin BOM.
- Por qué: (ninguna)
- Cómo evitar: `.ps1` en ASCII sin BOM y `.md` en UTF-8 sin BOM con acentos.
- Alternativa descartada: (ninguna)
- Sustituye a: (ninguna)
- Sustituida por: (ninguna)
- Copia de: (ninguna)

## errors-003 — `Get-ChildItem -Recurse` no sigue junctions de skills

- Tipo: error
- Estado: vigente
- Fecha: 2026-12-15
- Qué: `Get-ChildItem -Recurse` no sigue las junctions de `.claude/skills` (handoff/prototype/to-spec apuntan a `.agents/skills`), así que no sirve para comparar skills.
- Por qué: (ninguna)
- Cómo evitar: Usar `[IO.Directory]::GetFiles`, como hace el verificador.
- Alternativa descartada: `Get-ChildItem -Recurse` para comparar skills, porque no sigue las junctions.
- Sustituye a: (ninguna)
- Sustituida por: (ninguna)
- Copia de: (ninguna)

## errors-004 — Permisos por agente: `deny` + `allow` concreto sí; `ask` no

- Tipo: error
- Estado: vigente
- Fecha: 2026-12-15
- Qué: `deny` general + `allow` con un recurso concreto sí funciona (el planner escribe en `specs/**` así); `ask` con un `deny` general no funciona (la herramienta no aparece); `automation.create` puede lanzar shell saltándose ese `deny` y se deja abierto a propósito.
- Por qué: (ninguna)
- Cómo evitar: Usar `deny` general + `allow` con recurso concreto; no usar `ask` con `deny` general.
- Alternativa descartada: `ask` con un `deny` general, porque la herramienta no aparece.
- Sustituye a: (ninguna)
- Sustituida por: (ninguna)
- Copia de: (ninguna)
