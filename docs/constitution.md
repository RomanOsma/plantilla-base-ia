# Constitución — [NOMBRE DEL PROYECTO]

Principios de trabajo de este proyecto. Toda spec, plan y tarea debe cumplirlos. (Plantilla: al copiar la carpeta, cambia el título y ajusta cada principio a tu proyecto.)

1. **Simplicidad primero**: la solución más sencilla que funcione. Sin dependencias ni complejidad extra salvo que una spec activa la pida expresamente.
2. **La spec manda**: nada se implementa si no está en la spec activa. Si falta una decisión, se para y se pregunta.
3. **Lógica separada de interfaz**: los cálculos y funciones puras, separados del DOM y del almacenamiento; reciben los datos (p. ej. «hoy») como parámetro. Así se pueden probar sin navegador ni servidor.
4. **Tests como puerta**: la lógica se prueba con tests automáticos (`node --test` en proyectos JS puros, o el runner propio del stack). Prohibido avanzar con tests en rojo.
5. **Los datos del usuario son sagrados**: nada de lo guardado se rompe al actualizar; compatibilidad hacia atrás siempre. Las fechas, en hora local, nunca en UTC.
6. **Idioma**: código en inglés; interfaz y documentación en español.

> Origen: estos principios vienen del curso «El nuevo programador» de MoureDev, donde regían el Diario de Estudio (`index.html` + `localStorage`). Al usar la plantilla, reescribe cada principio con las reglas de TU proyecto.
