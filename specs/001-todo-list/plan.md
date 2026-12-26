# Plan 001 — ToDo List con Tkinter

Este plan detalla la estrategia de desarrollo SDD para crear una aplicación básica de lista de tareas pendientes usando Python y Tkinter, basándose en la especificación aprobada (specs/001-todo-list/spec.md). El enfoque es modular y funcional.

## 📂 Archivos principales
*   `main_app.py`: Punto de entrada principal que inicializa la aplicación y el bucle de eventos de Tkinter. Encapsula la lógica GUI.
*   `task_manager.py`: Módulo de funciones puras responsable de toda la gestión del estado de las tareas (agregar, eliminar, cambiar estado). No tiene dependencias de la GUI ni de Tkinter.

## ⚙️ Funciones puras clave (`task_manager.py`)

**1. `add_task(tasks: list[dict], description: str) -> tuple[list[dict], bool]`**
*   Propósito: Agrega una nueva tarea al conjunto existente.
*   Parámetro Hoy: No aplica en esta etapa de diseño, pero si se necesitara alguna validación de fecha/hora en el futuro (ej. límite), usaría `local_dates`. Por ahora, es puro estado.
*   Lógica: Valida que la descripción no esté vacía (`CL-1`). Crea un diccionario con `id`, `description`, y `completed=False`. Retorna la lista actualizada y un booleano de éxito.

**2. `toggle_task_status(tasks: list[dict], task_id: int) -> tuple[list[dict], bool]`**
*   Propósito: Cambia el estado de una tarea específica usando su ID único.
*   Lógica: Itera sobre la lista, encuentra la tarea por `task_id`, invierte su valor de `completed`. Retorna la lista actualizada y éxito.

**3. `delete_task(tasks: list[dict], task_id: int) -> tuple[list[dict], bool]`**
*   Propósito: Elimina una tarea del conjunto por su ID.
*   Lógica: Filtra la lista, excluyendo la tarea con el `task_id` proporcionado. Retorna la nueva lista y éxito (incluso si no se encontró).

## 🧠 Algoritmo general / Flujo de aplicación

1.  **Inicialización (`main_app.py`)**: Cargar o inicializar el estado de tareas como una lista vacía en memoria. Configurar la ventana principal de Tkinter.
2.  **Interfaz (Tkinter)**: Crear widgets (Entry para entrada, Button 'Agregar', Listbox/Treeview para mostrar).
3.  **Conexión Lógica**: Enlazar el evento del botón 'Agregar' a la llamada `task_manager.add_task()`.
4.  **Actualización de Vista**: Después de cualquier cambio (Add, Toggle, Delete), llamar a una función de renderizado en Tkinter (`render_tasks(tasks)`) que itera sobre el estado y actualiza dinámicamente la GUI.
5.  **Eventos de Lista**: Enlazar el evento de clic del `Listbox` a `task_manager.toggle_task_status()`. El botón 'Eliminar' se enlaza a `task_manager.delete_task()`.

## ⚖️ Decisiones de implementación y alternativas descartadas

| Decisión | Implementación elegida | Alternativa descartada | Por qué |
| :--- | :--- | :--- | :--- |
| **Almacenamiento** | Memoria en sesión (Lista `[]`). | Persistencia con JSON/SQLite. | Cumple el requisito de "Memoria temporal solo session" definido por el usuario para la versión inicial, minimizando la complejidad del alcance (FUERA DE ALCANCE). |
| **Representación de Tarea** | Diccionario Python `{id: int, description: str, completed: bool}`. | Usar objetos `Task` de clase. | Simplifica la implementación inicial y reduce el *boilerplate* de código para esta versión básica, manteniendo la claridad funcional. |
| **Visualización GUI** | Utilizar un `Listbox` con etiquetas dinámicas en Tkinter. | Usar un `Treeview`. | El `Listbox` es más sencillo de implementar rápidamente para mostrar una lista simple y manejar eventos de selección/clic básicos, alineado con el objetivo "simple". |

## 🧪 Estrategia de tests (Comando: `node --test`)

Se diseñará un conjunto de pruebas unitarias (utilizando mocks si fuera necesario) enfocadas en la capa de negocio (`task_manager.py`), ya que esta es una función pura y completamente aislada de Tkinter.

1.  **Test RF-1 (Add)**: Verificar que `add_task` añade correctamente un ítem no vacío a la lista y retorna éxito.
2.  **Test CL-1 (Empty Add)**: Verificar que `add_task` rechaza una descripción vacía y retorna fallo sin modificar el estado.
3.  **Test RF-3 (Toggle)**: Verificar que `toggle_task_status` cambia exitosamente el valor de `completed` para un ID dado.
4.  **Test RF-4 (Delete)**: Verificar que `delete_task` elimina completamente la tarea por su ID y retorna éxito.
5.  **Test CL-2 (Last Item Delete)**: Verificar que se puede eliminar correctamente la última tarea sin generar errores de índice o estructura.

Cada test unitario cubrirá directamente un Requisito Funcional específico (RF).