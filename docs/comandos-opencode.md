# Comandos de OpenCode — chuleta rápida

Los comandos que más vas a usar dentro de OpenCode, explicados en una línea. Fuente: apuntes del curso «El nuevo programador» de MoureDev (capas 2 y 3).

## Comandos de OpenCode

| Comando | Qué hace |
|---|---|
| `/help` | Muestra la ayuda con todos los comandos disponibles. |
| `/connect` | Conecta proveedores (OpenRouter, Google…) — una sola vez, a nivel global. |
| `/models` | Cambia de modelo en caliente: OpenRouter, Google o los gratuitos de OpenCode. |
| `/mcps` | Lista los servidores MCP (los de `opencode.json`) y los conecta la primera vez. |
| `/init` | Genera un `AGENTS.md` analizando el proyecto (punto de partida: luego se edita a mano). |
| `/agents` o `Shift+TAB` | Cambia de agente: entre Build (programa) y Plan (solo planifica). Con `Ctrl+X` y luego `A` abres el selector de agentes. |
| `/new` | Empieza una conversación nueva. |
| `/sessions` | Gestiona sesiones: retoma una conversación anterior. |
| `/status` | Estado de la sesión actual (modelo activo, etc.). |
| `/compact` | Resume/compacta una conversación muy larga para seguir sin perder el hilo. |
| `/undo` / `/redo` | Deshace / rehace el último cambio del agente. |
| `/diff` | Muestra qué cambió el agente en los archivos (revísalo antes de aceptar). |
| `Ctrl+P` / `Ctrl+T` | Atajos rápidos de la interfaz (paleta de comandos y acciones). |
| `@` | Menciona un archivo o una skill en tu mensaje: el agente lo lee en contexto. |
| `!` | Modo shell: ejecuta un comando de terminal directamente desde el chat. |

## Tus comandos propios (vienen en esta plantilla)

Definidos en `.opencode/commands/` — funcionan en cualquier proyecto copiado desde la plantilla:

- `/feature <idea>` — El flujo rápido para una idea pequeña, en modo plan.
- `/sdd-spec`, `/sdd-clarify`, `/sdd-plan`, `/sdd-tasks`, `/sdd-implement`, `/sdd-validate`, `/sdd-status`, `/sdd-change`, `/sdd-constitution` — El flujo SDD completo, paso a paso (ver `specs/README.md`).
- `/handoff <siguiente sesión>` — Cierra la sesión: actualiza `MEMORY.md` y deja un documento de relevo (skill `handoff`) para retomar sin perder el hilo.
- `/review [cambios]` — Pasa los cambios actuales por el agente `reviewer` (revisa sin tocar código). Sin argumento, revisa lo que haya en `git diff`.

## Truco rápido

Si un modelo te corta por límite (p. ej. la capa gratuita de Google), no cierres nada: escribe `/models`, cambia a otro proveedor y sigue trabajando.

Para cambiar de agente: `Ctrl+X` y luego `A`, o `/agents`; `Shift+Tab` rota al siguiente. La plantilla abre con `coordinator` (solo lectura) y, para tocar archivos a mano, se cambia a `build`.
