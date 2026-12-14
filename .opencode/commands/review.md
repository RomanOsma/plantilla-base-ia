---
description: Revisa los cambios con el agente reviewer (sin tocar código)
agent: reviewer
subagent: true
---
Revisa, sin modificar ningún archivo, los cambios de: $ARGUMENTS
Si no indico nada arriba, revisa los cambios actuales sin commitear (mira `git status` y `git diff`).
Ten en cuenta @MEMORY.md y, si existe una spec activa en specs/, sus requisitos (RF).
Para cada cambio o RF indica:
1. Qué está bien y cumple la constitution del proyecto.
2. Qué falla, qué riesgo tiene y qué test lo cubriría o lo está cubriendo.
3. Si hay secretos, rutas absolutas o archivos generados que no deberían entrar en git.
Termina con un veredicto claro: ¿está listo para commitear, sí o no, y qué falta?
