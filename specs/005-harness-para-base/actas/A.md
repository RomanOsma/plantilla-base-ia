# Resumen A — caso 005 (anonimizado; no se identifica la condición)

Construido aplicando la regla fija de construcción del plan 005 (orden: 1.º decisiones vigentes, 2.º errores vigentes, 3.º hechos vigentes, 4.º sustituidas como referencia; formato de línea única; hasta agotar el límite y parar; material permitido solo del corpus).

product-005 — Doble revisión en zona fría; por qué: El frío entumece las manos y aumenta los fallos al ir deprisa; la pareja técnica apoya con lector de códigos (ver technical-005)
technical-001 — Verificador local en PowerShell 5.1 como puerta; por qué: Comprobar la plantilla en Windows sin `node --test` ni dependencias nuevas.
technical-002 — Memoria vacía como archivo fuente excluido al copiar; por qué: PowerShell 5.1 lee los `.ps1` como ANSI, así que el texto (con acentos) dentro del `.ps1` se rompería y no se puede llevar ahí.
technical-003 — MCP locales con `cmd /c npx` y reparto por editor; por qué: `npx` directo falla según el editor, y token/OAuth no son portables como credencial de plantilla.
technical-005 — Lector confirma en zona fría; por qué: Apoya la doble revisión de product-005: cada caja queda confirmada al pasar.
errors-001 — Guardar un `.md` con BOM hace que el frontmatter `---` deje de reconocerse; evitar: Guardar los `.md` en UTF-8 sin BOM.
errors-002 — Los `.ps1` van en ASCII sin BOM por la lectura ANSI de PowerShell 5.1; evitar: `.ps1` en ASCII sin BOM y `.md` en UTF-8 sin BOM con acentos.
errors-003 — `Get-ChildItem -Recurse` no sigue las junctions de `.claude/skills`; evitar: Usar `[IO.Directory]::GetFiles`, como hace el verificador.
errors-004 — `deny` general + `allow` con un recurso concreto sí funciona; `ask` con `deny` general no; evitar: Usar `deny` general + `allow` con recurso concreto; no usar `ask` con `deny` general.
process-005 — No avisar una incidencia obliga al turno siguiente a descubrirla tarde.; evitar: Anotar la incidencia en el momento y repetirla en voz alta al cerrar.
process-001 — Base v1.2.8 publicada (spec 003); T1-T5 verificados (RF-1-RF-5) y validados; verificación cerrada en el punto de parada antes del push y repo publicado.
process-002 — Memoria vacía activa desde T8; el proyecto nuevo recibe `scripts/memoria-vacia.md` como su `MEMORY.md`, no esta.
data-005 — Las cajas frágiles ficticias se cuentan en una lista aparte cada viernes.

Líneas visibles: 13 (límite 50). Sin títulos ni líneas en blanco.
