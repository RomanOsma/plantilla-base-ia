# Tasks 001 — ToDo List con Tkinter

El siguiente listado de tareas sigue el flujo SDD, priorizando primero la lógica funcional pura (el *qué*) y luego su implementación en la interfaz gráfica (el *cómo*). Máximo 20-30 minutos por tarea.

---

### Módulo Lógico Puro: `task_manager.py`
- [ ] **T01. Implementar el gestor de tareas básico.** RF-2, CL-1
  - Hecho cuando: Se define la estructura de datos (lista de diccionarios) y se implementa la función `add_task(tasks, description)` que valida la entrada vacía (`CL-1`) y agrega una tarea con estado 'Pendiente'.

- [ ] **T02. Implementar el toggle de estado.** RF-3
  - Hecho cuando: Se implementa la función pura `toggle_task_status(tasks, task_id)` que recibe un ID de tarea y modifica su estado entre Pendiente/Completada dentro del conjunto de tareas, retornando el nuevo estado.

- [ ] **T03. Implementar la eliminación de tareas.** RF-4, CL-2
  - Hecho cuando: Se implementa la función pura `delete_task(tasks, task_id)` que remueve una tarea específica de la lista y maneja el caso límite de intentar eliminar la última tarea (`CL-2`) sin fallar.

### Módulo GUI e Integración: `main_app.py`
- [ ] **T04. Configurar la ventana base y entrada.** RF-1, RNF-1
  - Hecho cuando: El archivo `main_app.py` inicializa una ventana Tkinter básica, incluye el campo de entrada (`Entry`) para nuevas tareas y un botón de 'Agregar' funcional que llama a T01.

- [ ] **T05. Renderizar la lista de tareas.** RF-2
  - Hecho cuando: Se implementa una función de renderizado (`render_tasks`) en Tkinter que consume el estado actual de las tareas y muestra cada tarea en un elemento seleccionable (e.g., `Listbox`), indicando su descripción y estado visualmente.

- [ ] **T06. Conectar la funcionalidad de Toggle a la GUI.** RF-3
  - Hecho cuando: Al hacer clic en cualquier ítem de la lista renderizada, se llama correctamente a T02 (`toggle_task_status`), el estado del objeto es actualizado y la función `render_tasks` se vuelve a llamar para refrescar la interfaz.

- [ ] **T07. Implementar la eliminación desde la GUI.** RF-4
  - Hecho cuando: Un botón de 'Eliminar' visible en la interfaz, al ser presionado, obtiene el ID de la tarea seleccionada y llama correctamente a T03 (`delete_task`), seguido por una actualización completa del renderizado.

### Validación e Integración Final
- [ ] **T08. Ejecutar pruebas unitarias completas.** Todos los RFs / CLs
  - Hecho cuando: Se ejecutan con éxito todos los tests definidos en el Plan (`node --test`), cubriendo la lógica de `add_task`, `toggle_task_status` y `delete_task` bajo condiciones normales y límites.

---
*Nota: Tras completar T08, se considera que el requerimiento funcional está cumplido y se procede a validar la interfaz con Chrome DevTools.*