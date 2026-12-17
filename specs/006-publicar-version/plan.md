---\
id: 006-publicar-version
name: Publicar versión
---

# Plan: Publicar versión (`publicar-version.ps1`)

## 1. Piezas a crear/modificar

| Pieza                       | Ruta                                      | Descripción                                                                                                 |
| :-------------------------- | :---------------------------------------- | :---------------------------------------------------------------------------------------------------------- |
| Script de PowerShell        | `scripts/publicar-version.ps1`            | Script principal que implementa la lógica de publicación de versiones.                                      |
| Spec de la funcionalidad    | `specs/006-publicar-version/spec.md`      | Especificación aprobada para el script de publicación de versiones.                                         |
| Plan de implementación      | `specs/006-publicar-version/plan.md`      | Este documento. Define la estrategia de implementación y pruebas.                                           |
| Tareas de implementación    | `specs/006-publicar-version/tasks.md`     | Lista de tareas detalladas para implementar el script.                                                      |

*Nota: No se requiere documentación pública adicional para el verificador en este momento, según la spec.*

## 2. Diseño por pasos

El script `publicar-version.ps1` se desarrollará siguiendo el orden definido en la `spec.md`, asegurando la correcta ejecución y manejo de errores en cada etapa.

### Etapas de ejecución:

1.  **Validaciones iniciales (RF-1, RF-2):**
    *   Comprobar rama actual: Debe ser `main` exacta.
    *   Verificar árbol de trabajo limpio (`git status --porcelain` vacío).
    *   Validar formato de `-Version` con regex `^(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)$`.
    *   Detectar duplicados exactos en `CHANGELOG.md` (línea `## vX.Y.Z`) y etiquetas Git (`vX.Y.Z`).
    *   Realizar búsqueda de referencias de versión en otros archivos de texto (excluyendo `.git/`, `node_modules/`, `specs/004-memoria-escalable/medida/corpus/`). Solo se avisará de coincidencias.
    *   Si alguna validación falla, abortar sin cambios y reportar en español.

2.  **Confirmación del Usuario (RF-3):**
    *   Si no es `-DryRun`, solicitar confirmación explícita tras validaciones exitosas.
    *   Abortar sin cambios si la respuesta no es afirmativa.

3.  **Actualización de CHANGELOG (RF-4):**
    *   Insertar la entrada literal (`## vX.Y.Z — YYYY-MM-DD`

    `- <MensajeChangelog>`) justo antes del primer encabezado `## v...` o `## `.
    *   Si `CHANGELOG.md` no existe o no tiene encabezados, abortar sin cambios.

4.  **Stage y Commit (RF-5):**
    *   Stagear explícitamente solo `CHANGELOG.md` (`git add -- CHANGELOG.md`).
    *   Crear un commit con mensaje en español proporcionado por `-MensajeCommit`.

5.  **Creación de Etiqueta Git (RF-6):**
    *   Crear una etiqueta anotada (`git tag -a vX.Y.Z`) sobre el commit recién creado.
    *   El mensaje de la etiqueta será `Versión X.Y.Z — <MensajeChangelog>`.

6.  **Manejo de Fallos por Etapas (RF-7):**
    *   Validación/confirmación fallida: sin cambios.
    *   Fallo al escribir CHANGELOG o commitear: revertir `CHANGELOG.md` (`git restore --staged -- CHANGELOG.md` y `git restore -- CHANGELOG.md`) y reportar.
    *   Fallo al crear etiqueta: commit queda; reportar comandos para reintentar etiqueta o deshacer commit+etiqueta.

7.  **Salida Final y Comandos de Push (RF-8):**
    *   Mostrar mensajes de éxito y advertencias en español. Si todo es correcto, imprimir comandos exactos para push manual: `git push origin main` y `git push origin vX.Y.Z`. El script nunca pushea.

8.  **Parámetros del Script (RF-9):**
    *   Firma: `.\\scripts\\publicar-version.ps1 -Version <string> -MensajeCommit <string> -MensajeChangelog <string> [-DryRun]`.
    *   Obligatorios: `-Version`, `-MensajeCommit`, `-MensajeChangelog`. Opcional: `-DryRun`.

9.  **Modo `-DryRun` (RF-10):**
    *   Realiza las mismas validaciones de RF-1 y RF-2. Simula inserción, stage, commit y etiqueta mostrando textos y comandos. No modifica archivos, no stagea/commitea/etiqueta, no pide confirmación. Aborta igual si las validaciones fallan.

### Decisiones técnicas a definir en la implementación:

| Decisión Técnica                                  | Descripción                                                                                                                                                           |
| :------------------------------------------------ | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Gestión de Stage/Revert**                       | Usar `git restore --staged -- CHANGELOG.md` y `git restore -- CHANGELOG.md` para revertir cambios en `CHANGELOG.md` en caso de fallo.                                  |
| **Detección de Archivos Binarios**                | Implementar heurística simple (ej. caracteres NUL, umbral de tamaño) para identificar archivos binarios en la búsqueda de referencias.                                 |
| **Inserción en CHANGELOG (PowerShell 5.1)**       | Usar métodos de lectura/escritura de archivos de PowerShell 5.1 que preserven finales de línea (CRLF/LF) y encoding ASCII sin BOM. Buscar punto de inserción exacto. |
| **Pruebas en Entorno Temporal**                   | Crear repo Git temporal (`git init`, `CHANGELOG.md`, otros archivos de prueba) para simular escenarios (fallos, éxito, dry-run) sin afectar el repo real.             |

## 3. Trazabilidad y Riesgos

| RF/RNF                   | Pieza(s)                                          | Tarea(s)             | Riesgos Principales                                                                                                |
| :----------------------- | :------------------------------------------------ | :------------------- | :----------------------------------------------------------------------------------------------------------------- |
| RF-1, RF-2, RF-3, RF-10 | `scripts/publicar-version.ps1`                    | T1, T2, T3, T4, T5   | Validación de rama/árbol incorrecta; fallos en regex/detección de duplicados; confirmación omitida/mal gestionada. |
| RF-4                     | `scripts/publicar-version.ps1`, `CHANGELOG.md`    | T4, T6               | Inserción incorrecta en `CHANGELOG.md` (formato, punto, finales de línea); corrupción del archivo.                  |
| RF-5                     | `scripts/publicar-version.ps1`, `CHANGELOG.md`    | T5, T6               | Stage/commit de archivos incorrectos; mensaje de commit mal formado; commit sobre estado erróneo.                |
| RF-6                     | `scripts/publicar-version.ps1`, Git               | T7                   | Etiqueta incorrecta (formato, mensaje, commit); fallo al crear etiqueta.                                            |
| RF-7                     | `scripts/publicar-version.ps1`                    | T6, T7, T9           | Rollback incompleto o incorrecto; reporte de errores/comandos de push impreciso.                                 |
| RF-8                     | `scripts/publicar-version.ps1`                    | T9                   | Comandos de push incorrectos o inexistentes; mensajes de estado confusos.                                          |
| RF-9                     | `scripts/publicar-version.ps1`                    | T1                   | Firma de parámetros incorrecta o ambigua.                                                                          |
| RNF (Coste, Seguridad)   | `scripts/publicar-version.ps1`                    | T1, T10              | Dependencias externas no declaradas; secretos expuestos (evitado por diseño).                                       |
| RNF (Mantenibilidad)     | `scripts/publicar-version.ps1`                    | T1-T10               | Código complejo, poco legible, o que no sigue buenas prácticas de PowerShell 5.1.                                  |
| **General**              | `scripts/publicar-version.ps1`, `specs/`          | T9                   | Fallo en la verificación de plantilla base `.\scripts\verificar-plantilla.ps1`.                                    |

*Riesgo corregido: Tag antes que commit (RF-6), limpieza de árbol (RF-1), mensajes con comillas en parámetros (RF-9), PowerShell 5.1 sin funciones modernas (RNF).*