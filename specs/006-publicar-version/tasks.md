---\
id: 006-publicar-version
name: Publicar versión
---\

# Tareas: Publicar versión (`publicar-version.ps1`)

## Tareas

<!-- Tarea por cada paso verificable, tests primero. -->

**T1: Tests de Aborto y DryRun (en rojo)** *(hecha)*
- **RF/RNF:** RF-1, RF-2, RF-3, RF-10, RNF (Verificación)
- **Descripción:** Crear un script de test base (ej. en `specs/006-publicar-version/tests/publicar-version.test.ps1`) que ejecute `publicar-version.ps1` en un repo temporal simulando escenarios de fallo y `-DryRun`. Verificar que aborta sin cambios y reporta correctamente.
- **Hecho cuando:** Se observa el fallo esperado del harness de tests en rojo, ya que `scripts/publicar-version.ps1` aún no existe.
- **Verificación:**
    - Repo temporal: rama incorrecta, árbol sucio, versión inválida (formato, duplicada), CHANGELOG/etiqueta duplicada, búsqueda de referencia externa (solo aviso).
    - Ejecución con `-DryRun`: status de repo sin cambios, hashes sin cambios, script simula acciones y reporta comandos de push.

**T2: Implementar Validaciones Iniciales (RF-1, RF-2)** *(hecha)*
- **RF/RNF:** RF-1, RF-2, RNF (Mantenibilidad)
- **Descripción:** Desarrollar la lógica de validación de rama (`main`), árbol limpio (`git status --porcelain`), formato de versión (regex), y detección de duplicados en `CHANGELOG.md` y etiquetas Git. Implementar búsqueda de referencias externas con avisos.
- **Hecho cuando:** T1 completada (tests de aborto en rojo observados).
- **Verificación:** Ejecutar el script con casos que deberían abortar. Verificar que aborta sin cambios y el mensaje es correcto.

**T3: Implementar Confirmación (RF-3)** *(hecha)*
- **RF/RNF:** RF-3, RNF (Mantenibilidad)
- **Descripción:** Añadir la lógica de confirmación explícita del usuario antes del primer cambio real (si no es `-DryRun`).
- **Hecho cuando:** T2 completada.
- **Verificación:** Ejecutar en modo real con respuesta 'no' a la confirmación; verificar que no hay cambios. Ejecutar con respuesta 'sí'; verificar que continúa.

**T4: Implementar Actualización de CHANGELOG (RF-4)** *(hecha)*
- **RF/RNF:** RF-4, RNF (Mantenibilidad)
- **Descripción:** Desarrollar la lógica para insertar la entrada literal en `CHANGELOG.md` en el punto correcto, preservando formato y contenido.
- **Hecho cuando:** T3 completada (confirmación funciona).
- **Verificación:** Ejecutar en modo real (tras confirmación). Verificar que `CHANGELOG.md` se actualiza correctamente.

**T5: Implementar Stage y Commit (RF-5)** *(hecha)*
- **RF/RNF:** RF-5, RNF (Mantenibilidad)
- **Descripción:** Implementar el stage explícito solo de `CHANGELOG.md` y la creación del commit con el mensaje proporcionado.
- **Hecho cuando:** T4 completada.
- **Verificación:** Ejecutar en modo real. Verificar `git status` y el mensaje del commit.

**T6: Implementar Manejo de Fallos (RF-7)** *(hecha)*
- **RF/RNF:** RF-7, RNF (Mantenibilidad)
- **Descripción:** Implementar la lógica de rollback para `CHANGELOG.md` en caso de fallo al escribirlo o commitearlo.
- **Hecho cuando:** T4 y T5 completadas.
- **Verificación:** Simular fallos y verificar que el rollback se ejecuta y reporta correctamente.

**T7: Implementar Creación de Etiqueta (RF-6)** *(hecha)*
- **RF/RNF:** RF-6, RF-7, RNF (Mantenibilidad)
- **Descripción:** Desarrollar la creación de la etiqueta Git anotada sobre el commit recién creado, con manejo de fallos específico.
- **Hecho cuando:** T5 completada.
- **Verificación:** Ejecutar en modo real. Verificar etiqueta, commit, mensaje y reporte de comandos para reintentar/deshacer si falla.

**T8: Implementar Salida y Comandos de Push (RF-8)** *(hecha)*
- **RF/RNF:** RF-8, RNF (Mantenibilidad)
- **Descripción:** Asegurar mensajes en español y la impresión exacta de comandos `git push` al finalizar con éxito.
- **Hecho cuando:** T7 completada.
- **Verificación:** Ejecutar en modo real exitoso. Verificar mensajes y comandos `git push` impresos.

**T9: Finalizar Script y Verificación Completa (RF-9, RF-10, RNF Verificación)** *(hecha)*
- **RF/RNF:** RF-9, RF-10, RNF (Verificación, Mantenibilidad)
- **Descripción:** Integrar todas las partes, refinar código, y realizar verificación completa con `.\scripts\verificar-plantilla.ps1` en repo temporal.
- **Hecho cuando:** T1-T8 completadas.
- **Verificación:** Ejecutar script en modo real en repo temporal: verificar camino feliz, fallos y DryRun. Pasar `.\scripts\verificar-plantilla.ps1`.

*Nota: No se incluyen tareas para push, merge, publicación real de versión ni actualización manual del CHANGELOG.*