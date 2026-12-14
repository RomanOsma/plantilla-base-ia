---
description: Cierra la sesión — relevo y MEMORY.md actualizada
agent: build
---
Usa la skill `handoff` para preparar el relevo de esta sesión, enfocado en lo que hará la siguiente: $ARGUMENTS
1. Actualiza @MEMORY.md con el estado actual, las decisiones importantes (con su porqué), los errores a evitar y los próximos pasos. Breve (máximo ~50 líneas): resume o elimina lo que ya no aporte, y nunca guardes datos sensibles.
2. Deja el documento de relevo de la skill `handoff` en la carpeta temporal del sistema (no en el proyecto). Sin duplicar lo que ya está en specs, planes o commits: refiérelo por ruta.
3. Termina con un resumen corto: qué quedó hecho, qué queda pendiente y el siguiente paso exacto.
Si algún test está en rojo o una tarea quedó a medias, dilo claramente en el relevo en vez de darla por terminada.
