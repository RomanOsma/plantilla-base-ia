# Plantilla Base — Programa con IA desde el primer día

Esqueleto completo y copiable para empezar cualquier proyecto programando con ayuda de IA, tanto en **VS Code + Claude Code** como en **OpenCode**. Ya trae puestos tus reglas para la IA, el harness de trabajo (agentes, comandos, skills, flujo SDD con specs y memoria entre sesiones), la configuración de editores y herramientas, y scripts de primera configuración.

> Pensada para principiantes, con un PC básico (Windows) y nivel básico de programación. Se puede empezar **sin gastar nada**.

## Empieza en 3 minutos

**Primer paso:** cuando ya tengas tu carpeta creada y abierta, sigue en orden la lista «Primeros 10 minutos» de la cabecera de [`LEEME-PRIMERO.txt`](LEEME-PRIMERO.txt).

1. Crea tu proyecto con `scripts/nuevo-proyecto.ps1 -Destino D:\proyectos\mi-proyecto` (copia la plantilla sin `.git` ni `node_modules`, hace `git init` y el primer commit), o copia esta carpeta entera y renómbrala. **Importante si copiaste desde un clon:** borra la carpeta `.git` de la copia antes de tu primer commit (trae el historial y el remoto de la plantilla; si descargaste el ZIP no existe); el manual (sección 3) lo explica.
2. Ábrela en VS Code (o en OpenCode) y rellena en `CLAUDE.md` / `AGENTS.md` de qué va tu proyecto (2-4 líneas).
3. Crea las claves de tu proyecto: copia `.env.example` como `.env.local` o usa `scripts/pedir-clave.ps1`.

El manual completo, paso a paso y con el porqué de cada archivo, está en [`LEEME-PRIMERO.txt`](LEEME-PRIMERO.txt).
Material solo-Base: `ejemplo-mini/` es un ejemplo didáctico de la carpeta maestra y no se copia a tu proyecto.

## Sin gastar un euro (rutas gratuitas)

La plantilla ya trae activo el modelo gratuito de OpenCode (`opencode/big-pickle`): copias, abres OpenCode y a trabajar, **sin ninguna clave**. Si quieres más opciones, todas gratuitas:

- **OpenRouter**: cuenta gratuita + tu clave + modelos `:free` (busca «free» en https://openrouter.ai/models).
- **Google AI Studio**: clave gratuita en https://aistudio.google.com/apikey (te pedirá un proyecto de Google Cloud: crea uno nuevo). Tiene límites diarios; si te pasas, cambias de modelo con `/models`.

Cada persona usa **sus** claves: se conectan una sola vez a nivel global (`opencode auth login`) y nunca se suben a git.

## Scripts de primera configuración (PowerShell, carpeta `scripts/`)

| Script | Qué hace |
|---|---|
| `comprobar-entorno.ps1` | Mira qué tienes instalado (Node, Git, VS Code, OpenCode…) y qué falta. No instala nada. |
| `doctor.ps1` | Radiografía de solo lectura: git, tests detectados, servicios locales, Tailscale, herramientas y disco/modelos. En el workspace lista todos los proyectos; en un proyecto suelto, solo ese. |
| `cierre.ps1` | Ritual de cierre semanal: corre los tests conocidos, hace foto git y guarda un zip de configs/memoria (sin modelos ni secretos) en `backups/`. Nunca commitea. |
| `instalar-opencode.ps1` | Instala el comando `opencode` paso a paso, incluido el aviso de la terminal nueva. |
| `pedir-clave.ps1` | Guarda una clave de tu proyecto en `.env.local` (oculta, sin borrar el resto). |
| `nuevo-proyecto.ps1` | Crea un proyecto nuevo desde la plantilla (copia sin `.git` ni `node_modules`, `git init` y primer commit). |
| `publicar-version.ps1` | Publica una versión: valida rama `main` y árbol limpio, añade la entrada al `CHANGELOG.md`, crea el commit y la etiqueta anotada, y muestra los `git push` manuales (nunca pushea). |
| `verificar-plantilla.ps1` | Comprueba la plantilla Base (sintaxis de scripts, JSON, frontmatter, sincronía de skills, BOM, secretos y scripts documentados) y termina con error si algo falla. |

## Qué trae la plantilla

- **Reglas para la IA**: `CLAUDE.md` (Claude Code) y `AGENTS.md` (OpenCode y otros) — español, explicar antes de hacer, secretos solo fuera de git, leer la constitution/la spec activa/`MEMORY.md`, flujo SDD y harness multiagente, y verificación (tests en verde + navegador real si hay web).
- **Harness de OpenCode** (del curso «El nuevo programador» de MoureDev): equipo multiagente en `.opencode/agents/` (coordinator, planner, implementer, reviewer), comandos propios en `.opencode/commands/` (`/feature`, `/sdd-*`, `/handoff`, `/review`; chuleta de comandos integrados en `docs/comandos-opencode.md`), skills en `.agents/skills/` (sdd, local-dates y un starter pack de terceros con sus licencias: frontend-design, find-skills, web-design-guidelines, grill-me, systematic-debugging, to-spec, handoff y prototype). Ojo: en esta plantilla manda el SDD local de `specs/`; `to-spec` queda como borrador rápido opcional (ver el manual).
- **Flujo SDD**: `docs/constitution.md` (tus principios) y `specs/` con su README y la plantilla `000-plantilla/` (spec → plan → tasks, test primero).
- **Dos rutas SDD**: con comandos (`/sdd-*` tecleados por ti, con los agentes integrados `plan`/`build`) o con `coordinator` (que delega por fases en `planner`, `implementer` y `reviewer` pasándoles el contexto completo); elige una por tarea y no las mezcles dentro de la misma tarea (entre tareas sí puedes cambiar, con la anterior marcada). Ambas escriben las mismas `specs/NNN-*/`.
- **Memoria entre sesiones**: `MEMORY.md` con la estructura ya puesta.
- **Editores y herramientas**: `.vscode/` (ajustes, extensiones recomendadas y MCP declarados para VS Code: google-cloud y chrome-devtools en local con `cmd /c npx`, y context7 remoto), `.mcp.json` (los mismos tres MCP declarados para Claude Code), `opencode.json` (modelo por defecto gratis + los seis MCP declarados: google-cloud y chrome-devtools en local con `cmd /c npx`, y context7, github, figma y supabase remotos; GitHub usa tu token por variable de entorno del sistema/sesión y Figma/Supabase se conectan la primera vez con `/mcps`; en Claude Code y VS Code, github, figma y supabase quedan solo documentados en el manual).
- **Seguridad**: `.env.example` sin claves reales y `.gitignore` protegiendo secretos y configuración personal. El token de GitHub tiene dos vías: la que alimenta el MCP de OpenCode es la variable `GITHUB_PERSONAL_ACCESS_TOKEN` del entorno del sistema/sesión desde el que se lanza OpenCode, y `.env.local` (donde lo guarda `scripts/pedir-clave.ps1`, nunca versionado) solo llegaría si se carga antes en ese entorno: escribirlo solo en `.env.local` no basta.
- **Permisos por agente**: el `coordinator` es de solo lectura a propósito (`edit` y `shell` denegados): no escribe ni ejecuta, delega en `implementer`. Un `deny` de `shell` oculta la herramienta aunque haya un `ask` más específico antes, y **no protege la máquina**: `build` e `implementer` sí ejecutan. Los temporales los borra el subagente que los crea. Las sesiones nuevas abren con `coordinator` (`default_agent`); para editar a mano, cambia de agente con `Ctrl+X` `A` o `/agents`.

## Estructura

```text
Base/
├── LEEME-PRIMERO.txt       Manual completo (léelo primero)
├── README.md               Este archivo
├── CLAUDE.md / AGENTS.md   Reglas para la IA
├── MEMORY.md               Memoria del proyecto entre sesiones
├── opencode.json           Modelos y MCP para OpenCode
├── .mcp.json               MCP para Claude Code (ejemplo)
├── .claude/ .vscode/       Configuración de Claude Code y VS Code
├── .agents/skills/         Skills reutilizables (copia en .claude/skills/)
├── .opencode/              Agentes y comandos propios
├── .gitattributes          Saltos de línea LF siempre (al clonar)
├── .editorconfig           UTF-8 sin BOM en cualquier editor
├── docs/constitution.md    Principios del proyecto
├── docs/comandos-opencode.md  Chuleta de comandos de OpenCode
├── specs/                  Flujo SDD (README + 000-plantilla/)
├── scripts/                comprobar-entorno, doctor, instalar-opencode, pedir-clave, nuevo-proyecto, publicar-version, verificar-plantilla
└── .env.example            Claves de tu proyecto (copiar a .env.local)
```

## Licencia

MIT para lo propio de esta plantilla (ver [`LICENSE`](LICENSE)). Las skills de terceros conservan sus licencias: la mayoría la incluye en su carpeta (`LICENSE.txt`); la procedencia y el commit exacto de cada una están en `skills-lock.json` (salvo `web-design-guidelines`, cuyo repo de origen no trae archivo de licencia detectado).
