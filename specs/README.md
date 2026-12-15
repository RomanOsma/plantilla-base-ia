# specs/ — Flujo SDD (primero escribir qué, después programar)

Cada funcionalidad nueva nace aquí ANTES de tocar código.
La idea del curso (MoureDev, capa 4 · SDD): primero un
contrato escrito de qué debe hacer el programa, luego el plan
de cómo hacerlo, luego los pasos pequeños, y solo entonces
programar — tarea a tarea y con tests.

## El flujo, en palabras sencillas

1. **spec.md** — Qué se quiere y por qué. Requisitos numerados
   (RF-1, RF-2...) y cómo sabrás que funciona al final.
2. **plan.md** — Cómo se va a hacer: piezas a tocar, riesgos
   y cómo se va a verificar (tests y pruebas).
3. **tasks.md** — Pasitos comprobables (T1, T2...). Cada tarea:
   primero el test en rojo, luego el código mínimo, test en
   verde, y a por la siguiente. Una tarea cada vez.

## Cómo crear una funcionalidad nueva

1. Empieza por el siguiente número libre: mira las
   carpetas que ya hay en `specs/` y no reutilices ninguna (como foto de la Base
   actual, las historias heredadas ocupan la `001` y la
   `002`, y esta misma spec ocupa la `003` al publicarse;
   la `000` es el molde). Copia `000-plantilla` a ese
   número libre con tu nombre.
2. Rellena `spec.md`. En OpenCode, con el agente `planner`
   o tecleando `/sdd-spec`; en Claude/VS Code, con la
   petición de fase spec de la sección 4 del manual. Si
   falta información, pide aclaraciones (en OpenCode,
   `/sdd-clarify`; en Claude/VS Code, la petición
   clarification de esa misma sección).
3. Rellena `plan.md` y `tasks.md`. En OpenCode, `/sdd-plan`
   y `/sdd-tasks`; en Claude/VS Code, las peticiones de
   fase plan y tasks de la sección 4 del manual.
4. Implementa tarea a tarea. En OpenCode, `/sdd-implement`
   y `/sdd-validate`, y consulta el estado con
   `/sdd-status`; en Claude/VS Code, las peticiones
   implement, validate y estado de la sección 4 del manual.

## Reglas que rigen este flujo

- `docs/constitution.md`: tus principios de calidad. Léela
  antes de escribir una spec: manda sobre el resto.
- `MEMORY.md` (raíz del proyecto): al terminar cada tarea,
  actualiza estado, decisiones y errores a evitar.
- Si una decisión se vuelve regla permanente, propón moverla
  a `AGENTS.md` (o `CLAUDE.md`) en lugar de dejarla en la memoria.
