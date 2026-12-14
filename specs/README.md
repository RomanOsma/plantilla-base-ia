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

1. Copia la carpeta `000-plantilla` y renómbrala en orden:
   `001-nombre-corto`, `002-otra-cosa`...
2. Rellena `spec.md` (con el agente `planner` o `/sdd-spec`).
   Si falta información, pide aclaraciones (`/sdd-clarify`).
3. Rellena `plan.md` (`/sdd-plan`) y `tasks.md` (`/sdd-tasks`).
4. Implementa tarea a tarea (`/sdd-implement`) y valida
   al final (`/sdd-validate`). Consulta el estado con
   `/sdd-status` cuando lo necesites.

## Reglas que rigen este flujo

- `docs/constitution.md`: tus principios de calidad. Léela
  antes de escribir una spec: manda sobre el resto.
- `MEMORY.md` (raíz del proyecto): al terminar cada tarea,
  actualiza estado, decisiones y errores a evitar.
- Si una decisión se vuelve regla permanente, propón moverla
  a `AGENTS.md` (o `CLAUDE.md`) en lugar de dejarla en la memoria.
