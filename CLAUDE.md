# Instrucciones para Claude Code — [NOMBRE DEL PROYECTO]

> Plantilla base copiada desde `D:\proyectos\Base`. Al empezar un
> proyecto nuevo: cambia el título, rellena «De qué va este
> proyecto» y deja el resto de reglas tal cual (si cambias una
> regla, cámbiala también en AGENTS.md).

## De qué va este proyecto

<!-- Escribe aquí 2-6 líneas: qué hace la app, para quién es y
     qué tecnologías usas. Ej.: "Web en Next.js donde ...". -->
- Qué es:
- Para quién es:
- Tecnologías:

## Cómo trabajo yo (reglas)

- Responde siempre en **español**, sencillo y paso a paso: soy
  principiante y quiero entender el porqué de cada cosa.
- **Explícame antes de hacer:** si hay que crear o cambiar
  archivos, primero presenta los pasos y espera mi confirmación
  («sí, hazlo»). Para leer y explicar, no hace falta permiso.
- **Secretos:** ninguna clave en el código ni en archivos del
  repo. Las claves viven en `.env.local` (fuera de git) o en el
  gestor de secretos de la nube. Tampoco las pegues en el chat.
- **Git:** mensajes de commit limpios y cortos, **sin** trailers
  de atribución (nada de `Co-Authored-By`): el historial va solo
  a mi nombre.
- Si una guía o un vídeo menciona **Antigravity**, adapta el paso
  a mi setup (VS Code + Claude Code) en vez de pedirme cambiar
  de editor.

## Antes de trabajar en este proyecto

- Lee `docs/constitution.md` (principios de este proyecto:
  manda sobre el resto), la spec activa en `specs/NNN-*/`
  si existe, y `MEMORY.md` (ver sección Memoria).
- Si hay una spec activa, no implementes nada que no esté
  en ella («la spec manda»). Si falta una decisión, para
  y pregunta.

## Memoria

- Al empezar, lee `MEMORY.md` para conocer el estado del
  proyecto y las decisiones tomadas.
- Al terminar una tarea, actualízalo: estado actual,
  decisiones importantes (con su porqué) y errores a evitar.
- Mantenlo breve (máximo ~50 líneas): resume o elimina lo
  que ya no aporte.
- Si algo se convierte en una regla permanente, propón
  moverlo a `AGENTS.md`/`CLAUDE.md` (los dos, igual) en
  lugar de dejarlo solo en la memoria.
- No guardes nunca datos sensibles (claves, tokens, datos
  personales).

## SDD y harness (rutas de este proyecto)

- Flujo SDD sin comandos: en Claude Code no existen
  comandos `/sdd-*` ni el agente `coordinator` (viven en
  `.opencode/`, solo OpenCode). Pide cada fase en texto
  cargando la skill `sdd` según las peticiones de la sección 4
  del manual (spec → clarify → plan → tasks → implement →
  validate; estado y cambio en la misma forma) y para en cada
  aprobación. Una tarea cada vez: tests primero y en rojo,
  después código, tests en verde, marcar la tarea y parar.
  `/feature` tampoco existe aquí: para una idea pequeña, pide
  en texto solo el plan.
- Agentes `.opencode/` (`coordinator`, `planner`,
  `implementer`, `reviewer`): solo existen en OpenCode; en
  Claude no los llames, usa las fases en texto de la sección
  4 del manual.
- Skills en `.claude/skills/`: cárgalas cuando la tarea
  encaje con su `description` (p. ej. `sdd` para el flujo
  y `local-dates` para fechas en hora local).
- MCPs en `.mcp.json` (Claude Code): `google-cloud` y
  `chrome-devtools` en local con `cmd /c npx`, y `context7`
  remoto, declarados; `github`, `figma` y `supabase` quedan
  solo documentados en la sección 4 del manual (`github` con
  el token en la variable de usuario de Windows, según su
  guía; `figma` y `supabase` al conectarlos en este editor
  cuando toque). Sin claves en los archivos: siempre
  variables de entorno o conexión del editor.

## Límites y verificación

- ✅ Siempre: leer la constitution, la spec activa y
  `MEMORY.md`; textos e interfaz en español (código en
  inglés); actualizar `MEMORY.md` al terminar cada tarea.
- ⚠️ Pregunta antes: crear archivos nuevos, cambiar el
  formato de los datos guardados o tocar secretos.
- 🚫 Nunca: claves en archivos del repo ni en el chat;
  implementar fuera de la spec activa.
- Antes de dar una tarea por terminada: tests en verde
  con el comando de «Comandos útiles» de este proyecto.
  Si hay interfaz web, verifícala además en un navegador
  real (MCP `chrome-devtools`): funcionalidad, consola
  sin errores y vista móvil.

## Comandos útiles

- Comprobar la plantilla Base: `.\scripts\verificar-plantilla.ps1`
- Mirar el entorno: `.\scripts\comprobar-entorno.ps1`
- Radiografia de solo lectura (git, tests, servicios, disco): `.\scripts\doctor.ps1`
- Cierre semanal (tests + foto git + copia en backups/): `.\scripts\cierre.ps1`
- Tests de un proyecto JavaScript (ejemplo, si aplica): `node --test`

## Notas del proyecto

<!-- Decisiones importantes, enlaces y cosas a medias. -->
-
