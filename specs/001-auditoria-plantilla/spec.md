# Spec 001 — Auditoría y mejora de la plantilla Base

Estado: implementada

## Contexto y objetivo

Base es la plantilla maestra reutilizable de la que nacen proyectos
nuevos. Quedó publicada en v1.2.5 (commit f2bcbbb), con el árbol
limpio y sincronizado con el remoto. Una auditoría posterior,
sin tocar archivos, encontró mejoras de prioridad alta, media y
baja en seguridad, documentación, coherencia entre herramientas
y facilidad de uso para una persona principiante en Windows.

El objetivo de esta spec es cerrar esa auditoría completa: cada
hallazgo se convierte en un requisito verificable, la plantilla
queda comprobada localmente con una comprobación repetible, y
solo después de esa verificación —y con aprobación explícita del
usuario— se publicaría una nueva versión, presuntamente v1.2.6.

El usuario ya ordenó aplicar las tres prioridades (alta, media y
baja) y autorizó los trabajos locales sobre la plantilla. Esa
autorización **no** incluye publicar: push y etiqueta quedan
fuera de la implementación hasta la aprobación posterior (ver
«Fuera de alcance» y RF-17). En la clarificación, el usuario
también cerró que en MCP se documenta **y** se declara más
(RF-10) y que la forma `cmd /c npx` vale para todas las
configuraciones, incluida `opencode.json` (RF-9).

## Usuarios

- **Mantenedor de Base**: quien mantiene la plantilla maestra y
  publica sus versiones.
- **Persona principiante que usa la plantilla en Windows**:
  sigue el manual paso a paso y necesita saber qué clave va
  dónde, qué ruta SDD usar y qué hacer cuando algo se ve raro.
- **Proyecto nuevo creado desde Base**: hereda reglas, harness,
  manual y memoria; no debe heredar el historial de mantenimiento
  de su plantilla madre.
- **Agentes y comandos de la plantilla**: consumen las
  instrucciones generales (comando de tests, permisos) y deben
  comportarse igual en cualquier stack, no solo en JavaScript.

## Historias de usuario

- HU-1. Como mantenedor, quiero que la auditoría quede cerrada
  por prioridades y verificada localmente, para publicar una
  plantilla fiable sin sorpresas de última hora.
- HU-2. Como persona principiante, quiero saber dónde va la
  variable del token de GitHub y que nunca debe ir versionada ni
  en el chat, para trabajar con GitHub sin exponer secretos.
- HU-3. Como mantenedor, quiero una comprobación automática
  local de la plantilla, para detectar deriva entre copias,
  secretos, errores de formato y documentos desalineados antes
  de publicar.
- HU-4. Como proyecto nuevo de cualquier stack, quiero que las
  instrucciones me pidan ejecutar el comando de tests definido
  en «Comandos útiles» de mi proyecto, en vez de imponerme el de
  JavaScript, para que el flujo SDD sirva también fuera de Node.
- HU-5. Como proyecto nuevo, quiero recibir una memoria vacía
  de mi propio proyecto, para no heredar el estado, las
  decisiones ni los aprendizajes del mantenimiento de Base.
- HU-6. Como persona que usa Base, quiero un registro de cambios
  retrospectivo con las fechas reales de cada versión, para
  saber qué cambió entre v1.0.0 y v1.2.5 sin leer todo el
  historial.
- HU-7. Como persona en Windows, quiero que los MCP locales se
  lancen igual en todos los editores, para no encontrarme con
  errores distintos según abra OpenCode, Claude Code o VS Code.
- HU-8. Como mantenedor, quiero que el agente implementador
  pida confirmación antes de ejecutar comandos no previstos,
  para que «tests primero» no se convierta en permiso total.
- HU-9. Como persona principiante, quiero saber cuándo usar los
  comandos `/sdd-*` y cuándo el flujo con `coordinator`, para no
  mezclar las dos rutas a mitad de tarea.
- HU-10. Como persona principiante, quiero un manual que
  declare Windows al principio, tenga índice y avise de las
  trampas de consola y de `.gitignore`, para orientarme sin
  leerlo entero ni llevarme sorpresas al versionar datos.
- HU-11. Como mantenedor, quiero que el molde `000-plantilla`
  se parezca de verdad a la spec, el plan y las tareas que pide
  la skill SDD, para que copiarlo enseñe el formato correcto.

## Definiciones

- **Plantilla vacía de memoria**: el contenido exacto definido
  en RF-4 (título, introducción genérica, las cuatro secciones
  con sus comentarios instructivos, los guiones vacíos de
  estructura y el aprendizaje genérico de UTF-8 sin BOM), sin
  ningún contenido de mantenimiento de Base.
- **Comando de tests del proyecto**: el comando que cada
  proyecto declara en «Comandos útiles» para ejecutar sus tests.
  Los ejemplos que trae la plantilla son eso, ejemplos: no
  imponen el stack del proyecto. RF-3 distingue el comando
  propio de mantenimiento de Base (su verificador) del ejemplo
  de tests de un proyecto JavaScript.
- **MCP declarado**: servidor presente en el archivo de
  configuración del editor correspondiente. **MCP solo
  documentado**: servidor que la documentación explica pero que
  a propósito no se declara en ese editor (RF-10).
- **Secreto real**: un valor no vacío con forma de credencial
  según las categorías de RF-6, distinto de los placeholders
  exactos permitidos (inicialmente: valores vacíos y el ejemplo
  ficticio ya presente en `.env.example`).
- **Verificación local completa**: el conjunto de comprobaciones
  de la sección «Criterios de finalización» ejecutado en esta
  máquina, con resultado en verde, antes de pedir aprobación
  para publicar.
- **Aprobación de publicación**: mensaje explícito del usuario,
  posterior a ver el resultado de la verificación, que autoriza
  el push y la creación de la etiqueta v1.2.6. Autorizar los
  trabajos locales no cuenta como aprobación de publicación.

## Requisitos funcionales

### Prioridad alta

- RF-1: CUANDO una persona quiere usar el MCP de GitHub, EL
  SISTEMA (la plantilla y su documentación) DEBE decirle,
  distinguiendo los dos mecanismos, que: (a) la configuración
  de OpenCode sustituye `{env:GITHUB_PERSONAL_ACCESS_TOKEN}`
  con la variable presente en el entorno del sistema/sesión
  desde el que se lanza OpenCode, y esa es la vía que alimenta
  ese MCP; y (b) `.env.local` vive dentro de la carpeta del
  proyecto pero está excluido por git y nunca se versiona, y
  solo llega a OpenCode si alguien lo carga en su entorno antes
  de lanzarlo —escribir el valor en ese archivo no basta por sí
  solo para la sustitución anterior—, sin escribir jamás un
  valor real en el repo ni en el chat. El ejemplo de variables
  DEBE contener la línea exacta
  `GITHUB_PERSONAL_ACCESS_TOKEN=` (nombre y signo igual, sin
  espacios ni valor), precedida de un comentario que remita a
  la vía (a) de entorno del sistema/sesión. Comprobación: la
  línea exacta aparece, sin valor, en `.env.example`, y la
  documentación para principiantes (`LEEME-PRIMERO.txt` y
  `README.md`) explica ambas vías sin afirmar que basta
  `.env.local`; el verificador (RF-6) no encuentra secretos
  reales.
- RF-2: CUANDO se guarda una clave con caracteres acentuados
  (á, é, í, ó, ú, ñ, ü) usando la ayuda de primera configuración
  en PowerShell 5.1, EL SISTEMA DEBE leer el `.env.local`
  previo y escribir el resultado en UTF-8 sin BOM, conservando
  íntegros acentos y resto de líneas. La lectura previa DEBE
  declarar UTF-8 explícitamente (no el comportamiento por
  defecto de PowerShell 5.1), para no corromper al reescribir
  las variables anteriores con acentos. Se conservan tal cual
  las líneas no afectadas: comentarios, líneas en blanco y
  variables anteriores con acentos, con `=` en el valor o con
  espacios en el valor; se mantiene el orden relativo de las
  líneas no afectadas; y si la variable guardada ya existía,
  incluidas duplicadas, quedan fuera todas sus apariciones
  anteriores y se escribe una sola vez al final. Comprobación:
  con un `.env.local` ficticio temporal que contenga acentos,
  un comentario, una línea en blanco, una variable duplicada,
  un valor con `=` y otro con espacios, y un valor nuevo
  ficticio acentuado, el resultado se relee sin perder ningún
  carácter, no empieza con BOM, conserva lo no afectado y deja
  una sola aparición de la variable guardada. Sin introducir
  ningún secreto real.
- RF-3: MIENTRAS un proyecto no declare otra cosa, EL SISTEMA
  DEBE usar como comando de tests el definido en «Comandos
  útiles» de las instrucciones del proyecto, y ninguna
  instrucción en prosa de agentes, comandos ni skill SDD DEBE
  fijar un comando concreto como obligatorio. En la propia Base,
  «Comandos útiles» (en las dos instrucciones, OpenCode y
  Claude) DEBE traer a la vez: el comando propio de Base para
  comprobar la plantilla (`.\scripts\verificar-plantilla.ps1`,
  que es el comando de tests de mantenimiento de la plantilla,
  no el de una app) y, etiquetado como ejemplo «si tu proyecto
  es JavaScript», el ejemplo `node --test`. Que ese ejemplo
  exista no autoriza a ejecutarlo en proyectos de otros stacks
  ni en la Base sin un proyecto de app detrás. Se considera
  instrucción prescriptiva el texto que ordena ejecutar un
  comando concreto (p. ej. «Ejecuta …»); no lo son las líneas
  de permisos (recursos `…*` en el frontmatter), que se rigen
  por la lista cerrada de RF-8 y pueden citar esos ejemplos.
  Comprobación: en la prosa (fuera del frontmatter de permisos)
  de `.opencode/agents/*.md`, `.opencode/commands/*.md` y las
  dos copias de la skill SDD, la búsqueda de órdenes con el
  comando antes fijado da cero resultados; «Comandos útiles»
  de ambas instrucciones no está vacío y contiene el comando
  del verificador y el ejemplo etiquetado; los permisos que
  citen `node --test*` siguen siendo solo permisos (RF-8). La
  búsqueda excluye `docs/constitution.md` porque su línea de
  tests ya es condicional al stack («`node --test` en proyectos
  JS puros, o el runner propio del stack») y esta spec no
  cambia la constitución.
- RF-4: EL SISTEMA DEBE mantener en Base una memoria real de
  mantenimiento de la plantilla y, al crear un proyecto nuevo
  desde Base, DEBE entregar en su lugar la plantilla vacía de
  memoria. Contenido exacto de la plantilla vacía: el título
  con el marcador de nombre del proyecto, la introducción
  genérica (incluido el límite de ~50 líneas), las secciones
  «Estado actual», «Decisiones (y por qué)», «Aprendizajes y
  errores a evitar» y «Próximos pasos» con sus comentarios
  instructivos actuales, los guiones vacíos de estructura
  donde hoy los hay y el aprendizaje genérico ya presente
  sobre guardar los `.md` en UTF-8 sin BOM en Windows; nada
  más de Base. Umbral de «memoria real» en Base: máximo 50
  líneas y ninguna sección reducida solo a comentarios o al
  guion vacío (estado, al menos una decisión con su porqué,
  al menos un aprendizaje y al menos un próximo paso). La
  ubicación de la plantilla vacía fuente (archivo propio o
  dentro del script de creación) queda a cerrar en el plan; el
  resultado en el proyecto creado no. Comprobación: el proyecto
  creado en una carpeta temporal recibe exactamente ese
  contenido vacío (mismo texto que la definición anterior, sin
  entradas de mantenimiento de Base), y la memoria de Base
  cumple el umbral anterior tras la implementación.

### Prioridad media

- RF-5: SI una skill reutilizable existe en una sola de las dos
  copias (OpenCode y Claude) o su contenido difiere entre
  copias, ENTONCES el verificador de la plantilla DEBE fallar
  nombrando la ruta divergente. Comprobación: lista y contenido
  de ambas copias comparados dentro del verificador; hoy
  coinciden (10 skills idénticas), y una divergencia provocada
  en una copia temporal hace fallar la comprobación.
- RF-6: EL SISTEMA DEBE incluir una comprobación automática
  local y repetible de la plantilla
  (`scripts/verificar-plantilla.ps1`), ejecutable en Windows
  PowerShell 5.1 sin exigir una edición superior, que acumule
  y muestre todos los fallos en una sola pasada (no se detiene
  en el primero) y termine con código de salida 0 solo si no
  hay fallos y distinto de 0 si hay alguno. Alcance verificable
  de cada chequeo:
  - Sintaxis de scripts: todo `.ps1` presente en `scripts/`
    en el momento de ejecutar (incluido el propio verificador),
    sin errores de análisis.
  - JSON estricto, sin comentarios ni comas finales: todo
    `.json` de la plantilla excepto `opencode.json`; hoy
    `.mcp.json`, `.vscode/mcp.json`, `.vscode/settings.json`,
    `.vscode/extensions.json` y `skills-lock.json`.
  - JSONC, con comentarios `//` admitidos y comas finales
    admitidas solo en este formato: `opencode.json` y todo
    `.jsonc` futuro.
  - Frontmatter: todo `.opencode/agents/*.md` y
    `.opencode/commands/*.md` debe empezar en su primera línea
    con `---`, tener una línea de cierre `---` posterior y un
    `description:` no vacío entre ambas.
  - Sincronía de skills (RF-5).
  - Sin BOM: todo archivo de texto de la plantilla —extensiones
    `.md`, `.txt`, `.json`, `.jsonc`, `.ps1`, `.psm1`, `.yml`,
    `.yaml`, `.toml`, más los de extensión vacía `.gitignore`,
    `.gitattributes`, `.editorconfig`, `.env.example` y
    `LICENSE`— excluidos `.git/`, `node_modules/` y binarios.
  - Sin secretos reales: sobre el mismo conjunto de texto,
    excluido siempre `.env.local` (puede existir en local con
    valores legítimos y nunca se versiona). Es secreto real
    (a) toda asignación `NOMBRE=valor` no vacía cuyo nombre
    contenga `TOKEN`, `SECRET`, `PASSWORD`, `PASSWD` o acabe en
    `_KEY`, salvo la lista cerrada de placeholders exactos;
    (b) las formas conocidas de token personal y de clave
    privada (bloques `PRIVATE KEY` y prefijos de token de uso
    común); y (c) un `Authorization: Bearer` seguido de un
    literal que no sea la referencia `{env:…}` ni vacío. La
    lista cerrada inicial contiene solo los valores vacíos
    (p. ej. la línea exacta de RF-1) y el ejemplo ficticio
    `ADMIN_TOKEN=cambia-esto-por-un-secreto` ya presente.
  - Documentación pública alineada: la tabla de scripts de
    `README.md` y la lista de `LEEME-PRIMERO.txt` en su sección
    9 (bajo el título «Scripts de primera configuración»)
    deben nombrar por su basename exacto a todos los `.ps1`
    de `scripts/` (hoy esa lista del manual ni siquiera incluye
    `pedir-clave.ps1`; tras esta spec deben aparecer los
    actuales y el verificador).
  El método concreto (parser o conversión) y la lista final de
  placeholders admitidos quedan a cerrar en el plan, sin poder
  reducir los conjuntos anteriores, añadir placeholders con
  valores reales ni cambiar la acumulación ni los códigos de
  salida. Comprobación: se ejecuta en Base y en el proyecto
  temporal de RF-4 con código 0 y ningún fallo, y falla con
  código distinto de 0 —mostrando el defecto— ante cada defecto
  provocado por separado en una copia temporal (sintaxis, JSON,
  frontmatter, deriva de skills, BOM, secreto ficticio con
  forma real y script sin documentar).
- RF-7: EL SISTEMA DEBE incluir un registro de cambios
  (`CHANGELOG.md`) retrospectivo de v1.0.0 a v1.2.5, con una
  sección por cada etiqueta existente de ese intervalo, en
  formato `## vX.Y.Z — AAAA-MM-DD`. La fecha de cada sección
  DEBE ser la fecha del commit etiquetado en la hora local de
  ese commit (nunca convertida a UTC ni la fecha de firma de
  la etiqueta), y el contenido de cada sección DEBE basarse
  en los commits reales entre la etiqueta anterior y esa
  versión (desde el inicio para la primera), sin cambios
  inventados ni secciones para versiones sin etiqueta. La
  granularidad y agrupación de las entradas (una línea por
  cambio destacado frente a resumen por versión, y su orden)
  quedan a cerrar en el plan, con el invariante de que cada
  sección tenga al menos una entrada trazable a un commit del
  intervalo. La futura entrada de v1.2.6 se creará solo al
  publicar, no forma parte de este retrospectivo. Comprobación:
  hay una sección por etiqueta v1.0.0–v1.2.5, sin secciones de
  más, cada fecha coincide con la fecha local del commit
  etiquetado obtenida de git, y cada entrada corresponde a
  commits de su intervalo.
- RF-8: MIENTRAS el agente implementador actúa, EL SISTEMA DEBE
  pedir confirmación por defecto para ejecutar comandos
  (efecto «preguntar» sobre el comodín general), y solo DEBE
  permitir sin preguntar esta lista cerrada de patrones:
  `node --test*`, `npm test*`, `git diff*`, `git status*`,
  `git log*`, `git add*` y estas comprobaciones de versión
  concretas: `git --version*`, `node --version*`,
  `npm --version*`, `npx --version*`, `opencode --version*`,
  `code --version*`, `gcloud --version*`,
  `powershell --version*`. Nunca un permiso general de «todo
  permitido». Una confirmación vale solo para esa ejecución:
  no se memoriza como permiso permanente ni se añade patrón
  nuevo sin cambiar esta spec y el plan. `git commit` no está
  en la lista permitida: se pide; si la persona lo aprueba para
  un bloque, el implementador ejecuta exactamente ese commit
  local (sin push) y ese es el ejecutor previsto por RNF-3; si
  lo rechaza, el commit lo hace la persona a mano o queda para
  más tarde. Un comando de tests distinto de los enumerados, y
  también el propio verificador de RF-6, se pedirán siempre
  antes de ejecutarse. Comprobación: los permisos del agente
  no contienen ningún comodín general en «permitir», el efecto
  por defecto del shell es «preguntar», la lista permitida
  coincide patrón a patrón con la cerrada anterior (sin
  `git commit` ni push), y tras una ejecución con confirmación
  el frontmatter no ha ganado patrones nuevos.
- RF-9: CUANDO se inicia en Windows cualquier MCP local que usa
  `npx`, en cualquier editor, EL SISTEMA DEBE lanzarlo a través
  del intérprete de comandos de Windows (`cmd /c npx`): en
  `opencode.json` (Google Cloud y Chrome DevTools, hoy con
  `npx` directo), en `.mcp.json` (Google Cloud, ya correcto, y
  Chrome DevTools al declararlo por RF-10) y en
  `.vscode/mcp.json` (Google Cloud y Chrome DevTools). Ninguna
  configuración MCP de la plantilla lanza `npx` directo, y el
  manual DEBE dejar de recomendar `npx.cmd` para VS Code en su
  sección 7, sustituyéndolo por la forma `cmd /c npx` ya
  usada. Comprobación: la búsqueda de `npx` como comando en
  primer lugar en las tres configuraciones da cero resultados
  y la nota del manual ya no propone `npx.cmd`; además,
  `opencode mcp list` termina con éxito y enumera los MCP
  locales de `opencode.json`. Esa comprobación es criterio de
  aceptación: si falla, el RF no se da por cumplido y se
  corrige la forma declarada, sin volver a `npx` directo.
- RF-10: CUANDO una persona abre cada editor, EL SISTEMA DEBE
  cumplir a la vez las dos cosas decididas —documentar y
  declarar más—, con este reparto exacto y sin alternativa
  «o esto o aquello»:
  - OpenCode (`opencode.json`): declarados los seis actuales
    —`google-cloud` y `chrome-devtools` en local, y
    `context7`, `github`, `figma` y `supabase` remotos—; es el
    único editor donde los seis vienen declarados.
  - Claude Code (`.mcp.json`): declarados `google-cloud`
    (mínimo necesario para seguir el manual en este editor),
    `chrome-devtools` y `context7`. Solo documentados, no
    declarados: `github`, porque exige el token personal de
    cada persona en el entorno de ese editor y dejarlo
    declarado sin valor lo dejaría en rojo en cada sesión que
    no lo tenga; y `figma` y `supabase`, porque piden una
    conexión OAuth interactiva propia de cada editor, no
    portable como credencial declarativa de plantilla.
  - VS Code (`.vscode/mcp.json`): declarados los mismos tres
    que en Claude (`google-cloud`, `chrome-devtools`,
    `context7`) por las mismas razones, y solo documentados
    `github`, `figma` y `supabase` por las mismas razones.
  La explicación por editor DEBE vivir en un único sitio: el
  párrafo de MCP de la sección 4 del manual (el que hoy
  empieza «En opencode.json ya vienen declarados…»),
  convertido en tabla por editor con el estado de los seis MCP
  (declarado/solo documentado y por qué) y cuál es el mínimo
  para seguir el manual en cada editor. La sintaxis exacta con
  la que cada editor declara el remoto `context7` queda a
  cerrar en el plan; el conjunto declarado por archivo, no.
  Comprobación: los nombres declarados en cada configuración
  coinciden con el reparto anterior, la tabla del manual
  coincide con esos archivos y explica los tres no declarados
  fuera de OpenCode y el mínimo por editor.
- RF-11: EL SISTEMA DEBE explicar las dos rutas de trabajo SDD
  en un único sitio: la sección 4 del manual, en un subapartado
  propio inmediatamente después de los puntos que describen
  `.opencode/agents/` y `.opencode/commands/` y antes del punto
  de `.agents/skills/`. Contenido mínimo verificable del
  subapartado: (a) la ruta de comandos —la persona teclea cada
  `/sdd-*` en orden y para en cada aprobación, y cada comando
  corre con el agente integrado que le asigna su frontmatter
  (`plan` en spec/clarify/plan/tasks/status/change y `build`
  en implement/validate)—; (b) la ruta `coordinator` —la
  persona habla con el subagente primario, que delega por fases
  en `planner`, `implementer` y `reviewer` pasándoles el
  contexto completo en cada llamada—; (c) criterio de elección
  en forma de regla comprobable —comandos si se quiere dirigir
  fase a fase tecleando cada paso; `coordinator` si se quiere
  que reparta el flujo entero delegando— y que `/feature` no
  es una tercera ruta completa sino el modo plan para ideas
  pequeñas; y (d) ambas rutas escriben las mismas
  `specs/NNN-*/` (spec, plan, tasks) en los mismos estados de
  aprobación. La regla «sin mezclar» significa: no se cambia de
  ruta dentro de una misma tarea (de empezarla a marcarla);
  entre tareas de una misma spec sí se puede cambiar en esa
  frontera, dejando la tarea anterior marcada y el contexto al
  día. Comprobación: el subapartado está en ese sitio de la
  sección 4 y contiene las dos rutas con su punto de entrada,
  los agentes de cada una, el criterio de elección, el destino
  común de los artefactos y la regla de cambio solo entre
  tareas.

### Prioridad baja

- RF-12: EL SISTEMA DEBE abrir el manual para principiantes
  (después de la declaración de RF-16) con un índice que liste
  únicamente las nueve secciones numeradas de primer nivel
  (1 a 9, cada una con su título tal como aparece en su
  cabecera), sin incluir los pasos numerados internos de,
  por ejemplo, la sección 3 («ritual de 3 minutos», pasos 1 a
  5), para poder saltar a cada sección sin leer el manual
  entero. Comprobación: el índice tiene exactamente nueve
  entradas, una por sección de primer nivel con número y
  título coincidentes, y ninguna de las entradas es un paso
  interno de una sección.
- RF-13: SI en la consola de PowerShell los acentos se ven
  rotos, ENTONCES la documentación DEBE avisar de que la causa
  probable es la página de códigos de la consola y no el archivo
  (que está en UTF-8 sin BOM), e indicar qué revisar para
  distinguir ambos casos. Comprobación: el aviso existe en el
  manual, junto a las notas de Windows (sección 7).
- RF-14: EL SISTEMA DEBE dejar claro en un único sitio —los
  comentarios de `.gitignore`, junto a las entradas afectadas—
  que las entradas de builds (Next y similares) y la de `data/`
  son genéricas de la plantilla, y que `data/` puede sorprender
  si un proyecto necesita versionar datos (habrá que quitar o
  ajustar esa entrada en ese proyecto). Comprobación: el aviso
  está en `.gitignore` junto a esos dos bloques de entradas
  y en ningún otro sitio hace falta para cumplir este RF.
- RF-15: EL SISTEMA DEBE mantener la carpeta molde de specs
  (`specs/000-plantilla/`, con spec, plan y tasks) alineada con
  lo que la skill SDD pide para cada artefacto, no solo en
  títulos: en la spec molde, los mismos apartados que la
  plantilla de spec de la skill (Estado, Contexto y objetivo,
  Usuarios, Historias de usuario, Definiciones, Requisitos
  funcionales, Requisitos no funcionales, Casos límite, Fuera
  de alcance, Criterios de finalización y Dudas abiertas) con
  un ejemplo dentro de cada apartado que haya ejemplo
  (formato HU y RF en EARS incluidos); en el plan molde, los
  contenidos que la skill exige para un plan (archivos y
  responsabilidades, funciones puras con «hoy» como parámetro
  o «no aplica» justificado, algoritmo en pseudocódigo,
  interfaz si la hay, decisiones justificadas con su
  alternativa descartada, estrategia de tests con el comando
  de «Comandos útiles» del proyecto —ya generalizado por
  RF-3— y qué RF cubre cada parte); y en el tasks molde, el
  formato por tarea de la skill (título de la tarea, RF que
  cubre y sublínea «Hecho cuando: …») con al menos una tarea
  de ejemplo completa. Comprobación: lista de apartados y de
  contenidos mínimos de la skill frente a los tres moldes,
  apartado a apartado y contenido a contenido, sin apartados
  propios inventados ni exigencias de la skill ausentes en el
  molde.
- RF-16: EL SISTEMA DEBE declarar al inicio del manual para
  principiantes, en su cabecera y antes que el índice de RF-12
  y la sección 1, que la plantilla está orientada a Windows
  con PowerShell (sus scripts y pasos asumen Windows), para
  que nadie la espere multiplataforma. El orden en la
  cabecera es, por tanto: título e introducción, declaración
  de Windows/PowerShell, índice y sección 1. Comprobación: esa
  declaración aparece antes del índice, y el índice antes de
  la sección 1.
- RF-17: SI la verificación local completa no ha terminado en
  verde o no existe aprobación de publicación del usuario,
  ENTONCES no se hará push al remoto ni se creará la etiqueta
  de la nueva versión. El objetivo de publicación tras la
  aprobación sigue siendo la v1.2.6; si la aprobación pidiera
  otro número, ese cambio se registra antes de etiquetar y esta
  comprobación se reescribe con el número aprobado.
  Comprobación, medida en el punto de parada anterior a la
  aprobación (no como criterio permanente, porque tras publicar
  sí existirá la etiqueta): los cambios están solo en commits
  locales por encima de f2bcbbb, la rama remota
  (`origin/main`) no se ha movido, la etiqueta v1.2.6 no existe
  ni en local ni en el remoto consultado, y acto seguido se
  pide la aprobación y se espera.

Cobertura de la auditoría: hallazgos 1 → RF-1; 2 → RF-2;
3 → RF-3; 4 → RF-5 y RF-6; 5 → RF-6 y RF-7; 6 → RF-8;
7 → RF-9 y RF-10; 8 → RF-11; 9 → RF-12 y RF-13; 10 → RF-14;
11 → RF-15; 12 → RF-16. La decisión sobre la memoria (RF-4) y
la puerta de publicación (RF-17) son transversales a la
auditoría.

## Requisitos no funcionales

- RNF-1: Textos, interfaz y documentación en español; código e
  identificadores en inglés, conservando los nombres ya
  existentes de la plantilla.
- RNF-2: Ningún secreto real en el repo, en los ejemplos ni en
  el chat: solo nombres de variable y valores de ejemplo vacíos
  o ficticios.
- RNF-3: Cambios en commits locales pequeños y por bloques,
  con mensajes limpios y cortos, sin trailers de atribución.
  Nada se da por terminado con una verificación en rojo. Quién
  ejecuta cada commit local y con qué confirmación lo fija
  RF-8 (sin push en ningún caso de esta spec).
- RNF-4: Simplicidad primero (constitution): la comprobación
  automática es local, corre en PowerShell 5.1 y no introduce
  CI, servicios externos ni dependencias nuevas; reutiliza lo
  que una persona con la plantilla ya tiene en Windows.
- RNF-5: Nada de lo ya guardado se rompe: la actualización no
  invalida proyectos creados desde versiones anteriores ni el
  historial ni las etiquetas ya publicadas (v1.0.0–v1.2.5).
- RNF-6: La verificación usa el comando definido en «Comandos
  útiles» de cada proyecto (RF-3). En la propia Base ese
  comando de mantenimiento es el verificador de RF-6 (más la
  prueba de creación de proyecto de los criterios); el ejemplo
  `node --test` de RF-3 solo aplica a un proyecto copiado que
  sea JavaScript y lo declare suyo.

## Casos límite

- Token ausente o vacío: la sustitución queda vacía y el MCP de
  GitHub no autentica, sin que el resto de la plantilla dependa
  de él ni se bloquee; y escribir el valor solo en `.env.local`
  no lo hace llegar a OpenCode si no entra en su entorno
  (RF-1).
- `.env.local` previo con acentos, comentarios, líneas en
  blanco, duplicadas y valores con `=` o espacios: se lee en
  UTF-8 explícito y se conserva todo lo no afectado; la
  variable guardada queda una sola vez (RF-2).
- JSON estricto frente a JSONC: comentarios y comas finales
  solo valen donde RF-6 los admite (`opencode.json` y `.jsonc`);
  en el resto de `.json` son fallo, igual que las llaves de
  más en cualquier formato.
- Skill añadida solo en una copia, o script de `scripts/` sin
  aparecer en la documentación pública: el verificador falla
  nombrando la ruta o el script, y acumula ese fallo con
  cualquier otro en la misma pasada (RF-5, RF-6).
- Proyecto recién creado sin historial ni etiquetas de Base: el
  verificador debe pasar igual en esa copia; la comprobación de
  fechas del registro de cambios se hace contra las etiquetas
  de Base, no dentro del proyecto nuevo (RF-6, RF-7).
- «Comandos útiles» de la Base frente a los de un proyecto
  copiado: el verificador es el comando de mantenimiento de
  Base; en un proyecto nuevo ese ejemplo se sustituye por el
  comando de tests real de su stack, y si no hay ninguno
  declarado se pide su definición en vez de imponer el ejemplo
  JavaScript (RF-3, RNF-6).
- Comando no enumerado en los permisos (otro comando de tests,
  el propio verificador, un `--version` de otra herramienta o
  `git commit`): se pide confirmación esa vez, sin memorizarla;
  el commit solo se ejecuta si se aprueba, y nunca hay push
  (RF-8).
- `opencode mcp list` en rojo tras pasar a `cmd /c npx`: RF-9
  no se cumple y se corrige la declaración; no es una vía para
  volver a `npx` directo ni para dejar ese MCP sin declarar.
- Acentos rotos en pantalla: el aviso debe permitir distinguir
  «el archivo está mal» de «la consola lo pinta mal» antes de
  tocar el encoding de ningún archivo (RF-13).
- Cambiar de ruta SDD solo puede ocurrir entre tareas de una
  misma spec, con la anterior marcada y el contexto al día;
  dentro de una tarea no se cambia (RF-11).
- Índice del manual: los pasos internos de la sección 3 no son
  secciones y no aparecen en el índice; la declaración de
  Windows va antes que el índice (RF-12, RF-16).

## Fuera de alcance

- Push al remoto y creación de la etiqueta v1.2.6: quedan fuera
  de la implementación hasta tener la verificación local en
  verde y la aprobación explícita del usuario (RF-17). Esa
  publicación, si se aprueba, tampoco incluye crear antes de
  tiempo la entrada de v1.2.6 en el registro retrospectivo
  (RF-7).
- El trabajo se rige por fases, cada una con su aprobación:
  redactar esta spec no implementa nada; el plan y las tareas
  no escriben código; y la implementación de esta spec no
  incluye publicar. Ninguna fase se salta a la siguiente sin
  aprobación del usuario.
- Cambiar `docs/constitution.md`: su línea de tests ya es
  condicional al stack y queda excluida de la búsqueda de RF-3
  por ese motivo, no por olvido.
- CI o cualquier servicio externo de comprobación: la
  verificación decidida es local (RNF-4).
- Probar cuentas, tokens u OAuth reales (GitHub, Figma,
  Supabase u otros): se documenta dónde va cada valor, no se
  usa ninguno real durante la verificación.
- Soporte multiplataforma (macOS/Linux) de la plantilla: la
  declaración de Windows/PowerShell (RF-16) lo deja fuera de
  forma explícita.
- Declarar en Claude Code o VS Code ningún MCP fuera del
  reparto exacto de RF-10 (`github`, `figma` y `supabase`
  quedan solo documentados en esos editores), ni rediseñar el
  harness, los agentes o el flujo SDD más allá de lo listado
  en los RF.
- Reescribir el historial, las etiquetas o las notas ya
  publicadas de v1.0.0–v1.2.5.

## Criterios de finalización

La spec se considera cumplida en su fase de implementación
cuando, además de pasar la comprobación RF por RF (cada RF
trae la suya arriba), se haya ejecutado en verde esta
verificación ya decidida:

1. Sintaxis válida de todos los scripts de `scripts/`
   (lectura con el parser de PowerShell 5.1, sin errores).
2. Ejecución de `scripts/verificar-plantilla.ps1` en la raíz
   de Base: código de salida 0, resumen sin fallos y una
   línea de resultado por chequeo de RF-6 (sintaxis, JSON
   estricto y JSONC según su reparto, frontmatter, sincronía
   de skills, sin BOM, sin secretos y documentación pública
   que nombra todos los scripts). Un código distinto de 0 con
   la lista acumulada de fallos es el único «rojo» posible de
   este verificador. Ejecutarlo desde el agente implementador
   pedirá confirmación por RF-8; eso es lo esperado, no un
   fallo.
3. Ejecución de `scripts/comprobar-entorno.ps1`: cuenta como
   éxito que el proceso termine con normalidad (sin error
   terminante ni corte antes de completar su informe) y que
   la salida recorra las herramientas que comprueba; las
   líneas que solo dicen «falta» o «no instalado» son
   información sobre esta máquina, no un error de esta spec.
4. Prueba de codificación con `scripts/pedir-clave.ps1` en una
   copia temporal, con el `.env.local` ficticio de RF-2
   (acentos previos, comentario, blanco, duplicada, `=` y
   espacios) y un valor nuevo ficticio acentuado: releído
   íntegro, sin BOM, conservando lo demás y una sola aparición
   de la variable guardada, sin ningún secreto real.
5. Prueba de creación de proyecto: `scripts/nuevo-proyecto.ps1`
   hacia una carpeta temporal fuera de Base; en el proyecto
   resultante, su memoria coincide con la plantilla vacía de
   RF-4 y el verificador de RF-6 pasa también en esa copia,
   con código 0.
6. Barrido RF por RF y búsquedas de coherencia: la línea exacta
   del token y las dos vías de RF-1; ningún comando de tests
   impuesto en prosa fuera de los ejemplos etiquetados de
   «Comandos útiles» (RF-3, con la exclusión justificada de
   la constitución); memoria de Base con el umbral de RF-4;
   permisos del implementador patrón a patrón según RF-8;
   ningún `npx` directo en las tres configuraciones MCP ni
   recomendación `npx.cmd` en el manual, y `opencode mcp list`
   en éxito enumerando los locales (RF-9); conjuntos MCP por
   editor y tabla del manual coincidentes (RF-10); subapartado
   de rutas SDD en la sección 4 con el contenido de RF-11;
   índice de nueve secciones tras la declaración de Windows
   (RF-12 y RF-16), aviso de acentos en la sección 7 (RF-13),
   aviso de `.gitignore` en ese archivo (RF-14) y molde
   000-plantilla comprobado contenido a contenido frente a la
   skill SDD (RF-15).
7. Registro de cambios contrastado con git: una sección por
   etiqueta de v1.0.0 a v1.2.5, sin secciones de más, cada
   fecha igual a la fecha local del commit etiquetado en
   formato AAAA-MM-DD y cada entrada trazable a commits de su
   intervalo (RF-7).
8. Git en local, en el punto de parada anterior a la
   aprobación: cambios commiteados por bloques pequeños
   (alta, media, baja y transversales), mensajes limpios sin
   trailers, árbol limpio, `origin/main` sin moverse y la
   etiqueta v1.2.6 ausente en local y en el remoto consultado
   (RF-17). Actualización de `MEMORY.md` de Base al terminar
   cada tarea, como memoria real de mantenimiento (RF-4).
9. Parada y petición de aprobación: se presenta el resultado
   de la verificación y se pide aprobación explícita para el
   push y la etiqueta. Sin esa aprobación, el trabajo termina
   aquí, publicado solo en local.

## Dudas abiertas

- Ninguna duda bloquea aprobar esta spec en su corrección de
  clarificación: RF-10 y la forma de lanzar MCP (RF-9) están
  cerrados por decisión del usuario, y el resto de puntos del
  reviewer quedan fijados como invariantes verificables arriba.

### A cerrar en el plan (no son dudas bloqueantes)

- RF-6: método concreto para validar JSON/JSONC en PowerShell
  5.1 sin dependencias nuevas y lista final cerrada de
  placeholders exactos, sin reducir conjuntos ni cambiar la
  acumulación de fallos ni los códigos de salida.
- RF-7: granularidad y orden/agrupación de las entradas del
  retrospectivo; la fecha por etiqueta ya está fijada en la
  spec (local del commit etiquetado, AAAA-MM-DD).
- RF-10: sintaxis exacta con la que Claude Code y VS Code
  declaran el MCP remoto `context7` (y cómo se escribe el
  `cmd /c npx` de Chrome DevTools en cada formato); el
  conjunto declarado por editor ya está fijado.
- RF-2: procedimiento de la prueba temporal interactiva del
  guardado de claves; lectura UTF-8, escritura sin BOM y los
  invariantes de conservación ya están fijados.
- RF-4: dónde vive la plantilla vacía de memoria (archivo
  propio o texto dentro del script de creación); su contenido
  exacto y el umbral de la memoria de Base ya están fijados.
