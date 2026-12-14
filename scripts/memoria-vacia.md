# MEMORY.md — [NOMBRE DEL PROYECTO]

Memoria del proyecto entre sesiones. Máxima ~50 líneas: resume o elimina lo que ya no aporte. Lee este archivo al empezar una sesión y actualízalo al terminar cada tarea: la memoria entre sesiones NO existe si no se escribe.

## Estado actual

<!-- Qué funciona hoy, en 2-4 líneas. -->
-

## Decisiones (y por qué)

<!-- Cada decisión importante con su porqué, en una línea. -->
-

## Aprendizajes y errores a evitar

<!-- Trampas ya conocidas, para no repetirlas. -->
- En Windows, guarda los `.md` en UTF-8 **sin BOM**: con BOM
  (p. ej. `Set-Content -Encoding UTF8` en PowerShell 5.1) el
  frontmatter `---` deja de reconocerse y los comandos
  `/feature` y `/sdd-*` no aparecen en OpenCode.

## Próximos pasos

-
