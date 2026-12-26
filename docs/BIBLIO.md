# Documentación Completa del Proyecto BASE (versión 1.0)

## 1. Visión general del proyecto

BASE es una plantilla reutilizable para proyectos de desarrollo web que implementa el flujo de **Spec-Driven Development (SDD)**. Proporciona una estructura modular, herramientas de verificación automatizada y un sistema de memoria escalable para facilitar la creación, pruebas y despliegue de aplicaciones web.

### Qué es
Un esqueleto completo y copiable para empezar cualquier proyecto programando con ayuda de IA, tanto en **VS Code + Claude Code** como en **OpenCode**. Ya trae puestos las reglas para la IA, el harness de trabajo (agentes, comandos, skills, flujo SDD con specs y memoria entre sesiones), la configuración de editores y herramientas, y scripts de primera configuración.

Está pensada para principiantes, con un PC básico (Windows) y nivel básico de programación. Se puede empezar sin gastar nada.

### Principios clave (Constitución)
Los principios están definidos en `docs/constitution.md` y se resumen en la sección 7.1 de este documento.

### Flujo SDD
1. **Especificación**: definir la especificación formal del proyecto.
2. **Planificación**: crear un plan basado en la especificación.
3. **Tareas**: desglosar en tareas concretas y ejecutar.
4. **Implementación**: desarrollar el código siguiendo las tareas.
5. **Validación**: ejecutar pruebas y verificadores.
6. **Cierre**: marcar la tarea como completada y actualizar la memoria.

---

## 2. Estructura del proyecto

```
D:\proyectos\Base\
├── .agents/              # Agentes de IA para coordinación y tareas específicas
├── .claude/              # Agentes y configuraciones específicas de Claude Code
├── .opencode/            # Configuración y sesiones de OpenCode
├── .vscode/              # Configuraciones de Visual Studio Code
├── docs/                 # Documentación del proyecto
│   ├── constitution.md   # Principios y reglas del proyecto
│   ├── resumen-v1.2.6.md # Resumen de la versión actual
│   └── BIBLIO.md         # Documentación completa (este archivo)
├── ejemplo-mini/         # Ejemplo mínimo didáctico de la plantilla (solo-Base)
├── memory/               # Memoria del proyecto entre sesiones
│   ├── index.md          # Índice de áreas
│   ├── areas/            # Apuntes por área (process, technical, errors, product, data)
│   └── archive/          # Apuntes archivados
├── scripts/              # Scripts PowerShell para tareas comunes
│   ├── comprobar-entorno.ps1
│   ├── instalar-opencode.ps1
│   ├── memoria-vacia.md
│   ├── nuevo-proyecto.ps1
│   ├── pedir-clave.ps1
│   ├── publicar-version.ps1
│   └── verificar-plantilla.ps1
├── specs/                # Especificaciones formales (SDD)
│   ├── 000-plantilla\
│   ├── 001-auditoria-plantilla\
│   ├── 001-todo-list\
│   ├── 002-arranque-novato\
│   ├── 003-arranque-amable\
│   ├── 004-memoria-escalable\
│   ├── 005-harness-para-base\
│   └── 006-publicar-version\
├── tests/                # Pruebas automatizadas
│   └── T5-proces-005.ps1
├── .editorconfig         # Configuración de formato de código
├── .env.example          # Ejemplo de variables de entorno (sin claves reales)
├── .gitattributes        # Atributos de Git (saltos de línea LF)
├── .gitignore            # Archivos ignorados por Git
├── LICENSE               # Licencia del proyecto
├── README.md             # README principal
├── LEEME-PRIMERO.txt     # Manual completo del proyecto
├── opencode.json         # Configuración de OpenCode
└── skills-lock.json      # Bloqueo de versiones de habilidades
```

### Descripción de carpetas clave

| Carpeta | Contenido |
|---------|-----------|
| `docs/` | Documentación del proyecto (constitución, resúmenes y guías). |
| `scripts/` | Scripts PowerShell para tareas comunes: comprobar entorno, instalar OpenCode, crear proyecto nuevo, publicar versión, verificar plantilla. |
| `specs/` | Especificaciones formales que guían el desarrollo siguiendo el flujo SDD. |
| `tests/` | Pruebas automatizadas que validan el cumplimiento de las especificaciones. |
| `memory/` | Memoria del proyecto entre sesiones (resumen, índice de áreas, apuntes por área, archivo). |
| `ejemplo-mini/` | Ejemplo mínimo didáctico de la plantilla; no se copia a proyectos nuevos (solo-Base). |

---

## 3. Prerrequisitos

### Sistema operativo
- Windows 10 o Windows 11 (64-bit).

### Herramientas requeridas
- **PowerShell 5.1** (incluido en Windows).
- **Git** (versión 2.x o superior; se descarga de https://git-scm.com).
- **Acceso de escritura** al directorio del proyecto.
- Conexión a Internet para descargar dependencias (por ejemplo, Pandoc mediante winget o .msi).

### Requisitos específicos para archivos
- Todos los archivos `.md` deben estar en **UTF-8 sin BOM** (sin Byte Order Mark).
- Los archivos `.ps1` deben estar en **ASCII** (sin BOM ni caracteres especiales que puedan causar problemas en PowerShell 5.1).
- Los archivos de texto del repositorio no deben contener secretos ni datos personales.

---

## 4. Instalación de Pandoc

Pandoc se usa para generar documentación en PDF a partir de Markdown (por ejemplo, esta biblia).

### Opción 1: winget (recomendada)
Abrir PowerShell como administrador y ejecutar:

```powershell
winget install Pandoc.Pandoc
```

El identificador correcto en winget es `Pandoc.Pandoc`.

### Opción 2: instalador .msi
Descargar el instalador .msi desde: https://github.com/jgm/pandoc/releases  
Ejecutar el instalador y seguir las instrucciones.

### Verificación de instalación
```powershell
pandoc --version
```
Debería mostrar algo como:

```
pandoc 3.1.6.1
```

---

## 5. Creación de un nuevo proyecto

### Pasos concretos
1. Abrir PowerShell en la raíz de la plantilla `D:\proyectos\Base`.
2. Ejecutar el script `nuevo-proyecto.ps1` indicando el destino:

   ```powershell
   .\scripts\nuevo-proyecto.ps1 -Destino D:\proyectos\mi-proyecto
   ```

   El parámetro opcional `-Nombre` permite fijar el nombre del proyecto; si se omite, se toma del nombre de la carpeta de destino.

3. El script hará lo siguiente:
   - Copiará la plantilla al destino **sin** la carpeta `.git`, `node_modules` ni el material solo-Base (`memoria-vacia.md`, `ejemplo-mini/`, `docs/resumen-v1.2.6.md`).
   - Dejará la memoria vacía (`scripts/memoria-vacia.md`) como `MEMORY.md` del proyecto nuevo.
   - Hará `git init` y el primer commit en el destino.
   - Si falta la identidad de Git (`user.name` / `user.email`), dejará el repo iniciado con todo añadido y avisará de configurarlo y hacer el commit a mano.

4. Abrir la nueva carpeta en VS Code o en OpenCode y rellenar `AGENTS.md` / `CLAUDE.md` de qué va el proyecto (2-4 líneas).
5. Crear las claves del proyecto con:

   ```powershell
   .\scripts\pedir-clave.ps1
   ```

6. Seguir la lista «Primeros 10 minutos» de la cabecera de `LEEME-PRIMERO.txt`.

> `ejemplo-mini/` es un ejemplo didáctico de la carpeta maestra y **no se copia** al proyecto nuevo.

---

## 6. Adaptación de un proyecto existente

1. Clonar o copiar el proyecto existente a la nueva ubicación deseada.
2. Si se copió desde un clon de la plantilla, borrar la carpeta `.git` de la copia antes del primer commit (trazaría el historial y remoto de la plantilla).
3. Ejecutar `.\scripts\verificar-plantilla.ps1` para comprobar que la estructura cumple con los requisitos.
4. Rellenar `AGENTS.md` y `CLAUDE.md` con la descripción del proyecto.
5. Ajustar `docs/constitution.md` si es necesario (reescribir cada principio con las reglas del propio proyecto).
6. Crear o actualizar `MEMORY.md` siguiendo la estructura descrita en la sección 8.
7. Ejecutar `.\scripts\instalar-opencode.ps1` si se necesitan dependencias adicionales de OpenCode.
8. Crear las claves con `.\scripts\pedir-clave.ps1` si la aplicación las usa.

---

## 7. Configuración y “biblia” del proyecto

### 7.1. Constitución (6 principios) y su contenido

El archivo `docs/constitution.md` contiene los 6 principios fundamentales del proyecto BASE. Toda spec, plan y tarea debe cumplirlos.

1. **Simplicidad primero**: la solución más sencilla que funcione. Sin dependencias ni complejidad extra salvo que una spec activa la pida expresamente.
2. **La spec manda**: nada se implementa si no está en la spec activa. Si falta una decisión, se para y se pregunta.
3. **Lógica separada de interfaz**: los cálculos y funciones puras, separados del DOM y del almacenamiento; reciben los datos (p. ej. «hoy») como parámetro. Así se pueden probar sin navegador ni servidor.
4. **Tests como puerta**: la lógica se prueba con tests automáticos (`node --test` en proyectos JS puros, o el runner propio del stack). Prohibido avanzar con tests en rojo.
5. **Los datos del usuario son sagrados**: nada de lo guardado se rompe al actualizar; compatibilidad hacia atrás siempre. Las fechas, en hora local, nunca en UTC.
6. **Idioma**: código en inglés; interfaz y documentación en español.

Origen: estos principios vienen del curso «El nuevo programador» de MoureDev, donde regían el Diario de Estudio. Al usar la plantilla, reescribir cada principio con las reglas de tu propio proyecto.

### 7.2. Memoria (estado actual, decisiones, errores a evitar, próximos pasos)

El archivo `MEMORY.md` en la raíz del proyecto contiene el estado actual, decisiones importantes, errores a evitar y próximos pasos. Debe actualizarse al terminar cada tarea relevante y mantenerse breve (máximo ~50 líneas).

Ejemplo de contenido de `MEMORY.md`:

- **Estado actual**: rama activa, specs implementadas, pruebas verificadas, pendientes.
- **Decisiones**: decisiones tomadas con su porqué (ej. verificador local en PowerShell, memoria vacía para proyectos nuevos).
- **Errores a evitar**: errores conocidos y cómo no repetirlos (ej. archivos .md con BOM, secretos en el repo).
- **Próximos pasos**: tareas pendientes tras la sesión actual.

### 7.3. Skills (sdd, local-dates, web-design-guidelines, frontend-design) y su uso

| Skill | Para qué sirve |
|-------|----------------|
| `sdd` | Flujo completo de Spec-Driven Development (especificación → plan → tareas → implementar → validar → cerrar). Se usa para ejecutar comandos `/sdd-*` y `/feature`. |
| `local-dates` | Manejo de fechas en hora local; evita `toISOString()` y `new Date("AAAA-MM-DD")` porque interpretan en UTC. |
| `web-design-guidelines` | Revisión de UI para cumplimiento con Web Interface Guidelines (accesibilidad, auditoría de diseño, UX). |
| `frontend-design` | Guía para diseño visual distintivo e intencional cuando se construye o remodela UI. |

**Cómo usarlas:** cargar la skill con la herramienta `skill` cuando la tarea encaje con su descripción, y seguir el flujo que indica cada skill antes de ejecutar acciones sobre el proyecto.

### 7.4. Comandos útiles (lista de scripts y ejemplos)

| Script | Qué hace | Ejemplo de uso |
|--------|----------|----------------|
| `comprobar-entorno.ps1` | Comprueba qué tienes instalado (Node, Git, VS Code, OpenCode…) y qué falta. No instala nada. | `.\scripts\comprobar-entorno.ps1` |
| `instalar-opencode.ps1` | Instala el comando `opencode` paso a paso. | `.\scripts\instalar-opencode.ps1` |
| `pedir-clave.ps1` | Guarda una clave de API en `.env.local` de forma segura (oculta al escribir). | `.\scripts\pedir-clave.ps1 -Nombre GEMINI_API_KEY` |
| `nuevo-proyecto.ps1` | Crea un proyecto nuevo desde la plantilla (copia sin `.git` ni `node_modules`, `git init` y primer commit). | `.\scripts\nuevo-proyecto.ps1 -Destino D:\proyectos\mi-proyecto` |
| `publicar-version.ps1` | Publica una versión: valida rama `main` y árbol limpio, añade entrada al `CHANGELOG.md`, crea commit y etiqueta anotada, muestra los `git push` manuales (nunca pushea). | `.\scripts\publicar-version.ps1 -Version 1.2.3 -MensajeCommit "feat: ..." -MensajeChangelog "..." -DryRun` |
| `verificar-plantilla.ps1` | Comprueba la plantilla Base (sintaxis de scripts, JSON, frontmatter, sincronía de skills, BOM, secretos y documentación pública de scripts) y termina con error si algo falla. | `powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1` |

### 7.5. Pruebas (tabla con T1‑T10, descripción y cómo ejecutar)

| T | Descripción | Cómo ejecutar |
|---|-------------|---------------|
| T1 | Verificar plantilla Base (sintaxis, JSON, frontmatter, skills, BOM, secretos, documentación) | `powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1` |
| T2 | Comprobar entorno | `.\scripts\comprobar-entorno.ps1` |
| T3 | Crear un proyecto nuevo | `.\scripts\nuevo-proyecto.ps1 -Destino D:\proyectos\mi-proyecto` |
| T4 | Verificar instalación de Pandoc | `pandoc --version` |
| T5 | Ejecutar tests de memoria (ejemplo `T5-proces-005`) | `powershell -ExecutionPolicy Bypass -File .\tests\T5-proces-005.ps1` |
| T6 | Validar flujo de publicación (sin cambios reales) | `.\scripts\publicar-version.ps1 -Version 1.2.3 -MensajeCommit "test" -MensajeChangelog "test" -DryRun` |
| T7 | Validar memoria escalable | Revisar `MEMORY.md`, `memory/index.md` y `memory/areas/` |
| T8 | Probar verificación de plantilla (BOM y secretos) | `powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1` |
| T9 | Generar documentación PDF | `pandoc docs\BIBLIO.md -o docs\BIBLIO.pdf` |
| T10 | Verificar en navegador real (si hay web) | Abrir el proyecto en Edge/Chrome, revisar consola sin errores y vista móvil |

### 7.6. Flujo SDD paso a paso

1. **Especificación**: escribir la especificación formal en `specs/NNN-nombre/`.
2. **Plan**: crear el `plan.md` de la spec.
3. **Tareas**: escribir las tareas en `specs/NNN-nombre/tasks.md`.
4. **Implementar**: ejecutar una tarea a la vez; primero los tests (en rojo) y después el código.
5. **Validar**: ejecutar el comando de tests del proyecto hasta que estén en verde; si hay interfaz web, verificar en navegador real.
6. **Cerrar**: marcar la tarea como hecha en `tasks.md` y parar. Si es la última tarea de la spec, actualizar `MEMORY.md`.

---

## 8. Memoria – gestión

### Estructura
- `MEMORY.md` (raíz): resumen inicial, estado actual, decisiones, errores a evitar, próximos pasos.
- `memory/index.md`: índice de áreas con conteos de apuntes vigentes.
- `memory/areas/*.md`: apuntes por área (ej. `process.md`, `technical.md`, `errors.md`, `product.md`, `data.md`).
- `memory/archive/`: apuntes archivados (ya no vigentes).

### Formato de decisiones
Cada apunte en un área lleva el siguiente formato:

```
## <id> — <título>

- Tipo: hecho / decisión / error
- Estado: vigente
- Fecha: AAAA-MM-DD
- Qué: descripción del hecho o decisión.
- Por qué: motivo (opcional).
- Alternativa descartada: descripción (opcional).
- Sustituye a: id o (ninguna).
- Sustituida por: id o (ninguna).
- Copia de: id o (ninguna).
- Cómo evitar: solo para errores (opcional).
```

### Índice de áreas
Ejemplo de `memory/index.md`:

```
- process (memory/areas/process.md): 3 apuntes vigentes de 3.
- technical (memory/areas/technical.md): 4 apuntes vigentes de 4.
- errors (memory/areas/errors.md): 4 apuntes vigentes de 4.
- product (memory/areas/product.md): 1 apunte vigente de 1.
- data (memory/areas/data.md): 1 apunte vigente de 1.
```

### Límites de líneas
- Resumen: máximo 30 líneas.
- Índice de áreas: máximo 20 líneas.
- Total: máximo 50 líneas.
- Si el resumen y el detalle vigente difieren, manda el detalle: avisa y corrige el resumen en ese cambio.

### Validación con `verificar-plantilla.ps1`
El verificador de la plantilla no revisa el contenido semántico de `MEMORY.md`, pero es la puerta de Base: comprueba ausencia de BOM, ausencia de secretos reales, frontmatter de agentes, sincronía de skills y documentación pública de scripts. Ejecutarlo antes de cerrar cambios:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1
```

### Cómo actualizar `MEMORY.md`
Al terminar cada tarea relevante, actualizar `MEMORY.md` en el mismo cambio: resumir o eliminar lo que ya no aporte (máx. ~50 líneas). Guardar siempre en UTF-8 sin BOM.

---

## 9. PDF de la biblia

Para generar el PDF de la biblia con Pandoc:

```powershell
pandoc docs\BIBLIO.md -o docs\BIBLIO.pdf
```

Luego abrir el archivo `docs\BIBLIO.pdf` con **Microsoft Edge** para revisión final: comprobar que encabezados, listas y tablas se renderizan correctamente, que no hay caracteres rotos y que el contenido es legible.

---

## 10. Checklist de finalización

- [ ] Especificaciones aprobadas.
- [ ] Pruebas verdes (T1-T10).
- [ ] PDF de la biblia generado correctamente con Pandoc y revisado en Edge.
- [ ] Commit final realizado (mensaje corto, sin trailers de atribución como `Co-Authored-By`).
- [ ] Verificación con `verificar-plantilla.ps1` sin fallos.

---

## 11. Checklist de tareas pendientes

- [ ] Validar RF por RF.
- [ ] Puntuación a ciegas.
- [ ] Visto bueno en navegador real.
- [ ] Actualizar `MEMORY.md`.
- [ ] Generar el PDF con Pandoc.
- [ ] Commit final y push (manual; el script `publicar-version.ps1` nunca pushea).

---