---
id: 006-publicar-version
name: Publicar versión
---

# Spec: Publicar versión (`publicar-version.ps1`)

## 1. Contexto y objetivo

El proyecto necesita un script de PowerShell (`publicar-version.ps1`) para automatizar el proceso de publicación de nuevas versiones. Actualmente, este proceso es manual, involucrando verificaciones, actualización del `CHANGELOG.md`, creación de etiquetas Git y commits. Dada la criticidad de mantener la coherencia entre estos pasos, un error puede dejar el repositorio en un estado inconsistente.

El objetivo es crear un script que centralice estas acciones en un único comando, garantizando la atomicidad por etapas: o todo se realiza correctamente, o se proporcionan instrucciones claras para la reversión/corrección en caso de fallo intermedio.

## 2. Usuarios

-   **Principal:** Mantenedor del proyecto (con conocimientos básicos de PowerShell y Git).
-   **Asistido por:** Agentes de IA (como este planificador), que redactan las especificaciones y pueden ayudar en la implementación y validación.

## 3. Historias de Usuario

-   Como mantenedor, quiero ejecutar un único comando que publique una nueva versión, asegurándome de que todos los pasos (verificación, CHANGELOG, etiqueta, commit) se realicen correctamente o se reviertan completamente si algo falla.
-   Como mantenedor, quiero que el script solo funcione en la rama `main` y con un árbol de trabajo limpio para evitar conflictos o publicaciones accidentales desde ramas de desarrollo.
-   Como mantenedor, quiero que el script inserte automáticamente la información de la nueva versión en el `CHANGELOG.md` con la fecha actual y cree una etiqueta Git coherente.

## 4. Alcance

### 4.1. Dentro del alcance

-   Creación de un script de PowerShell (`publicar-version.ps1`) ubicado en `scripts/`.
-   Ejecución en la rama `main` exclusivamente.
-   Verificación de un árbol de trabajo limpio antes de cualquier operación.
-   Validación del formato de la versión proporcionada como parámetro (ej. `X.Y.Z`).
-   Inserción de una nueva entrada en `CHANGELOG.md` (formato descendente, con fecha local actual y mensaje libre).
-   Creación de una etiqueta Git anotada (`git tag -a vX.Y.Z`) con el mensaje de la versión.
-   Creación de un commit que incluya los cambios en `CHANGELOG.md`.
-   Manejo de errores por etapas:
    -   Fallo antes de tocar nada: Sin cambios.
    -   Fallo al commitear tras insertar `CHANGELOG.md`: Revertir `CHANGELOG.md` y reportar.
    -   Fallo al etiquetar tras el commit: El commit permanece. reportar instrucciones para reintentar etiqueta o deshacer.
-   Soporte para PowerShell 5.1 sin dependencias externas.
-   Soporte para idioma español en mensajes y salidas del script.
-   Modo de simulación (`-DryRun`): valida todo lo posible y muestra qué haría sin aplicar cambios ni pedir confirmación.
-   Búsqueda adicional de referencias de versión en archivos de texto del repo (excluyendo `.git`, `node_modules`, corpus spec 004). Solo avisa de coincidencias; no modifica.

### 4.2. Fuera del alcance

En tiempo de ejecución, el script solo modifica `CHANGELOG.md` y crea commit/etiqueta en Git. No toca ningún otro archivo del repo.

## 5. Requisitos Funcionales (RF)

1. **Verificación de Estado Inicial:** El script debe comprobar, como primer paso, que la rama actual es exactamente `main` (`git branch --show-current`; en detached HEAD también aborta) y que el árbol está limpio: `git status --porcelain` vacío, incluidos cambios staged, sin stagear y sin trackear. Si no se cumple, aborta sin tocar nada y explica el motivo en español.
2. **Validación de Versión y Referencias:**
   * `-Version` debe cumplir la regex `^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$` (sin prefijo `v` y sin ceros a la izquierda salvo el propio 0). Si no, aborta sin cambios.
   * Hay duplicado si el CHANGELOG contiene una línea que empiece por `## v<Version>` seguida de espacio, `—` o fin de línea, o si ya existe la etiqueta Git exacta `v<Version>`. En ese caso aborta sin cambios.
   * Buscará además la versión en archivos de texto del repo, excluyendo `.git/`, `node_modules/` y `specs/004-memoria-escalable/medida/corpus/`, y saltando archivos binarios. Solo avisará con archivo:línea; nunca modificará esos archivos ni bloqueará por coincidencia, salvo los duplicados canónicos anteriores.
3. **Confirmación de Publicación (Solo si no es DryRun):** Una única confirmación, tras las validaciones y antes del primer cambio real, del tipo «Vas a publicar la vX.Y.Z en main. ¿Seguro?». Solo una respuesta afirmativa explícita continúa; cualquier otra respuesta aborta sin cambios. En `-DryRun` no se pide.
4. **Actualización de CHANGELOG:** Insertará exactamente esta entrada:
   `## vX.Y.Z — YYYY-MM-DD`
   
   `- <MensajeChangelog>`
   (encabezado, línea en blanco y una única viñeta con el valor de `-MensajeChangelog`)
   justo antes del primer encabezado existente que empiece por `## v`; si no hubiera ninguno, antes del primer encabezado `## ` cualquiera. Si `CHANGELOG.md` no existe, está vacío o no contiene ningún encabezado `## `, aborta sin cambios. El resto del archivo queda intacto y se mantiene el orden descendente.
5. **Creación de Commit:** Stageará explícitamente solo `CHANGELOG.md` (`git add -- CHANGELOG.md`, nunca `git add -A` ni stagear otras rutas) y creará un commit cuyo mensaje completo en español es el valor de `-MensajeCommit`.
6. **Creación de Etiqueta Git:** Tras el commit, creará la etiqueta anotada `vX.Y.Z` sobre ese commit con mensaje exacto `Versión X.Y.Z — <MensajeChangelog>`.
7. **Manejo de Fallos por Etapas:**
   * Fallo de validación o respuesta no afirmativa: sin cambios.
   * Fallo al escribir el CHANGELOG o al commitear: revertir solo ese archivo (`git restore --staged -- CHANGELOG.md` si llegó a stagear y `git restore -- CHANGELOG.md`, válido porque el árbol partía limpio) y reportar el error.
   * Fallo al crear la etiqueta tras el commit: el commit permanece; se reportan los comandos exactos para reintentar solo la etiqueta o para deshacer commit y cambio.
   * Tras crear la etiqueta, el estado local ya es válido: se imprimen inmediatamente los comandos de push manuales como paso final; si esa impresión fallara, el usuario puede ejecutar igualmente `git push origin main` y `git push origin vX.Y.Z`.
8. **Salida y Comandos de Push:** Todos los mensajes en español. Al terminar bien imprimirá exactamente `git push origin main` y `git push origin vX.Y.Z` como instrucciones; el script nunca pushea.
9. **Parámetros del Script:** La firma final es `.\scripts\publicar-version.ps1 -Version <string> -MensajeCommit <string> -MensajeChangelog <string> [-DryRun]`. Los tres primeros son obligatorios; `-DryRun` es opcional.
10. **Modo `-DryRun`:** Ejecuta las mismas validaciones de RF-1 y RF-2 (incluidos duplicados y búsqueda de referencias con sus avisos) y simula la inserción, el stage, el commit y la etiqueta mostrando los textos y comandos que crearía. No pide confirmación, no escribe archivos, no stagea, no commitea, no etiqueta y no deja artefactos. Si una validación falla, aborta igual que en modo real.

## 6. Requisitos No Funcionales (RNF)

- **Coste:** La ejecución del script es local y gratuita, sin llamadas a APIs de pago. El push final es manual.
- **Seguridad:** No se almacenan secretos en el repositorio ni se pasan como parámetros. PowerShell 5.1, archivo `.ps1` en ASCII sin BOM.
- **Idioma:** Interfaz, mensajes y ayuda en español.
- **Mantenibilidad:** Script legible para una persona con conocimientos básicos de PowerShell, sin dependencias externas.

## 7. Decisiones cerradas

1. **Etiqueta:** anotada sobre el commit de publicación, con mensaje `Versión X.Y.Z — <MensajeChangelog>`.
2. **CHANGELOG:** `-MensajeChangelog` obligatorio; texto libre como única viñeta bajo `## vX.Y.Z — YYYY-MM-DD`, sin secciones.
3. **Commit:** lo crea el script, solo con `CHANGELOG.md`, mensaje exacto `-MensajeCommit` en español.
4. **Push:** manual; el script solo lo imprime.
5. **Otras referencias:** búsqueda que solo avisa, con las exclusiones de RF-2; nunca modifica ni bloquea salvo duplicado canónico.
6. **Parámetros:** firma de RF-9, con `-DryRun` opcional y sin confirmación en ese modo.
7. **Confirmación:** una única confirmación expresa tras validar y antes del primer cambio real.

## 8. Verificación mínima

En un repo temporal o clon desechable (nunca publicando en este repo): rama distinta de `main` aborta; árbol sucio aborta; versión con prefijo `v`, ceros a la izquierda o formato inválido aborta; duplicado en CHANGELOG aborta; duplicado de etiqueta aborta; `-DryRun` deja `git status` y hashes sin cambios y no crea commit ni etiqueta; camino feliz deja un commit que solo contiene `CHANGELOG.md`, una etiqueta anotada sobre ese commit con el mensaje definido, los comandos de push impresos y nada pusheado; una referencia externa a la versión solo genera aviso y no bloquea.
---