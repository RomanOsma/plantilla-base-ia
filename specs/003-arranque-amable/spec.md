# Spec 003 — Arranque amable: ruta única, MCP sin sustos y token guiado

Estado: implementada

## Contexto y objetivo

La v1.2.7 dejó la Base en 7/10 como rampa para novatos según la
auditoría reciente (sin rojos; 8/10 en ruta OpenCode + web
JavaScript pequeña, 6/10 en Claude/VS Code u otros stacks). El
paquete elegido por el usuario, «quick wins novato», no añade
funciones: quita fricción en el primer arranque. Hoy el manual
presenta tres editores y dos rutas SDD y elegir paraliza («lee
esto entero (5 minutos)» subestima la lectura), los MCP locales
salen en rojo sin Node o sin gcloud y asustan sin bloquear, el
token de GitHub está explicado pero sin el paso operativo para
crearlo y ponerlo donde toca, la numeración de la primera spec
se dice de forma contradictoria entre documentos, y
`-ProyectoNuevo` aún no vigila dos títulos heredados ni el
aviso de la carpeta `data/`.

Esta spec convierte esos cinco hallazgos en requisitos
verificables de texto y de verificador, sin tocar el reparto
MCP de la spec 001 ni publicar nada: el objetivo es que una
persona principiante elija una ruta, arranque sin sustos por
los rojos iniciales, conecte GitHub si lo quiere con un paso a
paso, y numere su primera spec sin colisionar con la historia
de la plantilla. El resto del backlog (publicar-version, CI,
sincronía completa y skills en clon fresco) queda fuera para
una futura spec, sin número asignado todavía: esta es la 003 y
ese futuro paquete no se numera aquí.

## Usuarios

- **Persona principiante en Windows**: su primer proyecto con
  la Base, con OpenCode gratis o con Claude Code/VS Code, y
  nivel básico. Es la usuaria de la ruta recomendada, la nota
  MCP y la guía del token.
- **Mantenedor de Base**: mantiene los textos que se copian a
  cada proyecto nuevo; en la propia Base los títulos
  heredados y el marcador de la constitución son legítimos y
  el modo por defecto del verificador no debe fallar por
  ellos.
- **Proyecto nuevo creado desde la Base**: hereda los textos
  corregidos (checklist, §3/§4/§7 del manual, README, CLAUDE.md
  como plantilla) y el verificador ampliado.

## Historias de usuario

- HU-1. Como persona principiante, quiero que en todos los
  documentos se diga igual cómo se numera mi primera spec,
  para no pisar las que ya trae la plantilla.
- HU-2. Como persona principiante, quiero una ruta recomendada
  para empezar y, si uso Claude, qué escribir en cada fase,
  para no paralizarme eligiendo entre tres editores y dos
  rutas ni teclear comandos que Claude no tiene.
- HU-3. Como persona principiante, quiero saber qué MCP en
  rojo no bloquean empezar, para no abandonar el primer día
  por un servidor en rojo.
- HU-4. Como persona principiante, quiero un paso a paso para
  crear el token de GitHub y ponerlo en la variable de usuario
  de Windows, para que el MCP de GitHub conecte sin que el
  token aparezca en el chat, en el repo ni en un comando.
- HU-5. Como persona principiante, quiero que la comprobación
  de arranque me avise también si olvido el título de la
  constitución o del README y si `data/` quedaría ignorada por
  git, para entregar el arranque de verdad terminado.

## Definiciones

- **Ruta recomendada de arranque**: OpenCode con su modelo
  gratuito y la ruta `coordinator` del flujo SDD. Es la ruta
  que la checklist y la sección 4 recomiendan para empezar;
  el resto (comandos `/sdd-*` a teclear, Claude Code, VS Code)
  queda como referencia, no como disyuntiva inicial.
- **Fase en texto (Claude/VS Code)**: petición en lenguaje
  natural en el chat de Claude Code (con la skill `sdd` de
  `.claude/skills/` cargada por su descripción) que hace una
  fase SDD completa y para en la aprobación correspondiente.
  En Claude no existen los comandos `/sdd-*` ni el agente
  `coordinator`: viven en `.opencode/` y solo funcionan en
  OpenCode.
- **Token (de acceso personal)**: una llave que GitHub da a tu
  cuenta para que una herramienta actúe con tus permisos sin
  tu contraseña. La de esta plantilla es *fine-grained*
  (de permiso fino: tú eliges los repositorios y solo lectura).
- **Placeholders de arranque (ampliados en esta spec)**: los
  de la spec 002 (títulos de AGENTS.md/CLAUDE.md/MEMORY.md con
  `[NOMBRE DEL PROYECTO]`, campos de «De qué va» y línea de
  ejemplo de «Comandos útiles») más dos títulos heredados, cada
  uno por su texto completo tras recortar espacios de la línea
  (`Trim()`): la primera línea de `docs/constitution.md`,
  `# Constitución — [NOMBRE DEL PROYECTO]`, y la primera línea
  del `README.md` heredado,
  `# Plantilla Base — Programa con IA desde el primer día`.
  En esta spec la constitución entra solo por su título; su
  cuerpo de principios sigue siendo plantilla a adaptar
  cuando toque, no un placeholder de arranque. La comparación
  es siempre de la línea completa recortada: solo se detecta
  el título heredado intacto; un título parecido pero no
  idéntico (por ejemplo, otra frase tras el guion) ya no
  cuenta como heredado y no se promete detectarlo.
- **Aviso `data/`**: el fallo de `-ProyectoNuevo` cuando
  existe la carpeta `data/` en la raíz del proyecto nuevo con
  al menos un archivo dentro y `.gitignore` aún contiene la
  línea activa `data/` (recortada, exactamente `data/`), caso
  en el que git ignoraría esos archivos en silencio. Sin
  carpeta `data/` con archivos, o sin la línea activa, no hay
  aviso.

## Requisitos funcionales

- RF-1: CUANDO una persona busca cómo numerar su primera spec
  en cualquier documento de la plantilla, EL SISTEMA DEBE
  decirle lo mismo en todos los sitios que citan la
  numeración, con la regla al frente: «siguiente número
  libre: mira las carpetas que ya hay en `specs/` y no
  reutilices ninguna (como foto de la Base actual, las
  historias heredadas ocupan la `001` y la `002`, y esta
  misma spec ocupará la `003` al publicarse; la `000` es el
  molde)». Esa redacción no presenta ninguna carpeta concreta
  como la que hay que crear en las copias ya publicadas: en
  una copia con esta spec heredada, la primera propia será
  la siguiente libre de verdad (la `004`). Sitios a corregir:
  la checklist de la cabecera del manual
  (`LEEME-PRIMERO.txt`), la sección 4 del manual en su punto
  de `specs/`, `specs/README.md` (paso 1 de «Cómo crear una
  funcionalidad nueva») y el comentario de molde de
  `specs/000-plantilla/spec.md`, el de
  `specs/000-plantilla/tasks.md` y el de
  `specs/000-plantilla/plan.md`; y ninguna otra redacción
  («renómbrala (001, 002…)», «`001-nombre-corto`,
  `002-otra-cosa`…») puede quedar en esos sitios. Como
  séptimo sitio ya conforme se incluye
  `.opencode/agents/planner.md` («NNN = siguiente número
  libre»), que ya dice la regla y no necesita cambio: se
  comprueba, no se toca salvo que el grep exhaustivo de
  textos viejos lo contradiga. Comprobación: búsqueda de
  `001, 002`, `001-nombre-corto` y `002-otra-cosa` en los
  siete sitios con cero resultados, y la regla «siguiente
  número libre» presente en cada uno (con la foto de
  `001`/`002`/`003`/`000` en los seis corregidos, y ya
  correcta en el séptimo). Al publicarse esta spec, la foto
  envejece en un detalle (la siguiente libre en las copias
  pasará a ser la `004`): por eso la regla va al frente y el
  ejemplo va marcado como foto, no como carpeta a crear.
- RF-2: CUANDO una persona principiante abre la checklist o
  la sección 4 del manual, EL SISTEMA DEBE recomendarle una
  única ruta para empezar —OpenCode gratis con `coordinator`,
  «lo demás es referencia»— antes de explicar las demás
  opciones, y la promesa de tiempo del manual DEBE ser
  honesta: la frase actual «lee esto entero (5 minutos)» se
  sustituye por un texto que distinga la checklist guiada
  (~10 minutos) de la lectura completa del manual (más
  tiempo, sin prisa), sin fijar un total de minutos falso.
  Además, en la sección 4, justo después de las dos rutas
  OpenCode, EL SISTEMA DEBE dar el camino para Claude Code o
  VS Code con Claude en forma de fases en texto: ocho
  peticiones copiables en total —seis bloques de fase (spec,
  clarify, plan, tasks, implement, validate) y dos variantes
  de una línea (estado y cambio)—, cada una cargando la skill
  `sdd`, leyendo constitución e instrucciones, haciendo solo
  esa fase y parando en su aprobación, diciendo expresamente
  que en Claude no existen comandos `/sdd-*` ni `coordinator`
  (son de `.opencode/`, solo OpenCode) y que no se promete
  ningún comando que Claude no tenga. No hay petición para la
  fase «constitution»: el cuerpo de la constitución es
  plantilla a adaptar cuando toque (Definiciones), no una
  fase que se pida en cada arranque. `CLAUDE.md` (el que
  hereda el proyecto nuevo) DEBE dejar de presentar `/sdd-*` y
  `coordinator` como su flujo y remitir a esas fases en texto
  de la sección 4, con sus skills en `.claude/skills/`; su
  párrafo de MCP DEBE corregirse para Claude (su configuración
  es `.mcp.json`, con los tres declarados de la spec 001 y el
  resto solo documentado en la sección 4), sin presentar
  `opencode.json` ni «conéctalos con `/mcps`» como propios de
  Claude. Y `specs/README.md` —que viaja a todo proyecto nuevo
  y al que la sección 4 remite— DEBE calificar por editor sus
  pasos 2 a 4: cada mención a `/sdd-*` irá en una frase que
  diga «En OpenCode» o remitirá a las fases en texto de la
  sección 4 para Claude/VS Code, sin ningún imperativo
  `/sdd-*` sin calificar como hoy (pasos «con el agente
  `planner` o `/sdd-spec`», `/sdd-plan`, `/sdd-implement`…). La
  ruta de comandos de `.opencode/commands/` no se toca: solo
  se deja de presentarla donde no existe.
  Comprobación: la recomendación «OpenCode gratis con
  coordinator» aparece en la checklist (antes del paso 1) y
  al abrir el apartado de rutas de la sección 4; el texto
  «(5 minutos)» ya no está en la introducción del manual y sí
  la distinción checklist/manual completo sin prisa; la
  sección 4 contiene las ocho peticiones (seis bloques más
  estado y cambio) con la skill `sdd`, la parada en aprobación
  y la frase de que en Claude no existen `/sdd-*` ni
  `coordinator`, y ninguna petición de fase constitution; en
  `CLAUDE.md` ya no aparece como flujo propio la cadena
  «Flujo SDD: `/sdd-spec`», ni `.agents/skills` presentado
  como suyo, sí la remisión a las fases en texto,
  `.claude/skills` y su configuración MCP en `.mcp.json` (sin
  «conéctalos con `/mcps`» como instrucción para Claude); y
  en `specs/README.md` ya no queda ningún `/sdd-*` sin
  calificar en los pasos 2 a 4 (grep de `/sdd-` en ese archivo:
  cada aparición va con «En OpenCode» o con la remisión a las
  fases en texto de la sección 4 para Claude/VS Code).
- RF-3: SI un MCP local sale en rojo en el primer arranque, o
  un remoto pide conectarse, ENTONCES la documentación DEBE
  tranquilizar con una única nota canónica en la sección 7
  del manual («MCP en rojo al empezar puede no bloquear» o
  titular equivalente que contenga «MCP en rojo») que diga,
  en este orden: (1) primero corre
  `.\scripts\comprobar-entorno.ps1` desde la raíz del proyecto
  y mira qué falta instalar o conectar; (2) Node ≥18 hace
  falta también en proyectos que no son JavaScript, porque
  `npx` —con el que se lanzan los MCP locales— y las rutas
  `npm` que uses vienen con Node: instálalo antes si falta;
  (3) no bloquean empezar y
  puedes seguir con tu proyecto dejando el MCP para después:
  `google-cloud` si falta la CLI de Google Cloud o su sesión,
  `chrome-devtools` si falta Node, y `figma`/`supabase` hasta
  conectarlos la primera vez; y (4) abrir OpenCode y seguir
  con la primera spec. La checklist DEBE remitir a esa nota
  en una línea (en su paso de ignorar/arranque), sin repetir
  el texto. Ningún MCP cambia su declaración: los locales
  siguen `enabled: true` en `opencode.json` como fijó la
  spec 001. Comprobación: la nota existe en la sección 7 con
  ese orden (la mención a `comprobar-entorno.ps1` aparece
  antes que la invitación a abrir OpenCode dentro de la
  propia nota), nombra los cuatro rojos no bloqueantes y
  Node para proyectos no-JavaScript, la checklist la enlaza
  en una línea, y `opencode.json` mantiene `"enabled": true`
  en `google-cloud` y `chrome-devtools`.
- RF-4: CUANDO una persona quiere usar el MCP de GitHub,
  EL SISTEMA DEBE darle en la sección 4 del manual, junto a
  la explicación de las dos vías de la spec 001 (variable del
  sistema/sesión frente a `.env.local`), un procedimiento
  guiado y único en este orden: (a) crear el token en GitHub
  como *fine-grained* en la página oficial de tokens de
  acceso personal, con nombre reconocible, caducidad de
  1 año (con aviso de renovarlo al año) y acceso a todos los
  repositorios en solo lectura (Metadata, Contents, Issues y
  Pull requests en lectura; nada de administración, workflows,
  secretos ni escritura) —todos, y no «solo los elegidos»,
  porque quien empieza puede no tener aún ningún remoto y el
  token ya creado debe seguir sirviendo cuando lo cree; el
  riesgo se acota con la caducidad y con que no puede escribir
  nada—, copiándolo una sola vez en el momento de crearlo; (b) pegarlo solo en el campo de valor al crear la
  variable de USUARIO `GITHUB_PERSONAL_ACCESS_TOKEN` en la
  GUI de variables de entorno de Windows (buscar «variables
  de entorno», abrir el editor de variables, sección
  «Variables de usuario», Nueva), sin escribirlo nunca en el
  chat, en el repo, en `.env.local` como vía del MCP ni en
  ningún comando de la documentación; (c) cerrar terminales,
  OpenCode y VS Code abiertos (también quien tenga la terminal
  integrada de un VS Code abierto antes de crear la variable)
  y reabrirlos (la variable nueva solo la ven los procesos
  nuevos); y (d) verificar desde la raíz
  del proyecto que `opencode mcp list` enumera `github` sin
  error y sin mostrar el token en la salida. El procedimiento
  NO DEBE contener marcador alguno del tipo
  `<tu-token>` ni ejemplo con valor: donde haya que referirse
  al valor se dirá «el token que copiaste», porque un
  marcador en un comando del manual invita a pegar el valor
  real donde no debe. La checklist DEBE remitir a esta guía
  en una línea dentro de su paso de claves, marcada como
  opcional (sin GitHub MCP se trabaja igual). Comprobación:
  la guía está en la sección 4 junto a las dos vías, con los
  cuatro pasos en orden, la caducidad de 1 año y el acceso a
  todos los repositorios fijados como única opción, los
  permisos de solo lectura enumerados por su nombre, la
  creación de la variable de usuario por la GUI y el cierre y
  reapertura de terminales, OpenCode y VS Code, la verificación
  con `opencode mcp list` sin mostrar el token, cero
  marcadores de valor (búsqueda de `tu-token`
  y de asignaciones con valor real en esos pasos) y la
  remisión de una línea en la checklist. Quien verifique la
  guía no creará ningún token real para la prueba.
- RF-5: CUANDO se corre el verificador en modo
  `-ProyectoNuevo` sobre un proyecto nuevo, EL SISTEMA DEBE
  comprobar además de lo de la spec 002: (a) que la primera
  línea recortada de `docs/constitution.md` ya no es la
  heredada `# Constitución — [NOMBRE DEL PROYECTO]` y que la
  primera línea recortada del `README.md` ya no es la
  heredada `# Plantilla Base — Programa con IA desde el
  primer día`, fallando con código 1 y nombrando el archivo
  si la línea recortada es exactamente esa (comparación de
  línea completa: un título parecido pero no idéntico ya no
  cuenta como heredado y no se promete detectarlo); y (b) el aviso `data/` de las Definiciones:
  si existe `data/` con archivos y `.gitignore` mantiene la
  línea activa `data/`, falla con código 1 nombrando `data/`
  y diciendo que hay que quitar o ajustar esa entrada si esos
  archivos deben versionarse. El modo por defecto de la Base
  NO DEBE fallar por nada de esto (los títulos heredados son
  los de la propia plantilla y la Base no tiene por qué
  cumplir el aviso). La checklist DEBE pedir los dos títulos
  nuevos en su paso de nombre (junto a AGENTS/CLAUDE/MEMORY)
  y la decisión sobre `data/` en su caja de ignorar o paso
  equivalente. Comprobación: en un proyecto temporal recién
  creado, `-ProyectoNuevo` termina con código 1 y exactamente
  13 fallos de placeholders (los 11 de la 002 más constitución
  y README), sin fallo `data/` si no hay carpeta `data/` con
  archivos; tras rellenar también esos dos títulos, código 0;
  creando además `data/` con un archivo ficticio y manteniendo
  la línea activa, código 1 solo por el aviso `data/`; y
  quitando o comentando esa línea en el temporal, código 0 de
  nuevo. En la Base, el modo por defecto sigue en código 0.

Cobertura de la auditoría: numeración → RF-1; ruta única y
fases en Claude (+ promesa de tiempo honesta) → RF-2; MCP
amable sin tocar el reparto 001 → RF-3; token guiado → RF-4;
`-ProyectoNuevo` completo → RF-5.

## Requisitos no funcionales

- RNF-1: Español sencillo en todo texto nuevo; cada término
  nuevo para un novato (token fine-grained, OAuth, MCP en
  rojo, variable de usuario) se explica en una frase donde
  aparece. Sin secretos ni marcadores de valor en ningún
  ejemplo (RF-4).
- RNF-2: Cero cambios en las configuraciones MCP declaradas
  por la spec 001 (nombres, `enabled: true`, forma
  `cmd /c npx`): esta spec solo documenta y comprueba, no
  desactiva ni redescubre servidores (RF-3).
- RNF-3: Los textos nuevos no multiplican las fuentes de
  verdad: la nota MCP vive entera en la sección 7, la guía
  del token entera en la sección 4 y las fases de Claude en
  la sección 4; checklist y README solo remiten (como ya
  manda la spec 002 para el arranque).
- RNF-4: El modo por defecto del verificador sigue sirviendo
  para mantener la Base: todo lo nuevo de RF-5 es opt-in con
  `-ProyectoNuevo`, y los textos de RF-1 a RF-4 no hacen
  fallar ningún chequeo anterior (la puerta de Base sigue en
  código 0 antes y después).
- RNF-5: Commits locales pequeños por bloques, mensajes
  limpios sin trailers; nada se publica sin la aprobación
  posterior del usuario (ver Fuera de alcance).

## Casos límite

- Persona que empieza en Claude Code sin haber abierto nunca
  OpenCode: la ruta recomendada no le sirve y debe encontrar
  en la sección 4 sus ocho peticiones de fase y la frase de
  que `/sdd-*` y `coordinator` no existen ahí; si teclea
  `/sdd-spec` en Claude, el manual ya le ha dicho que no
  existe ese comando (RF-2).
- Persona sin Node instalado (proyecto no JavaScript): la
  nota MCP y `comprobar-entorno.ps1` le dicen instalar Node
  LTS ≥18 igual, porque `npx` y las rutas `npm` vienen con
  Node; sin Node, `chrome-devtools` puede salir en rojo y eso
  no bloquea empezar (RF-3).
- Token pegado solo en `.env.local`: el MCP de GitHub seguirá
  sin conectar aunque el archivo sea correcto para otras
  claves; la guía de la sección 4 debe repetir en su último
  paso que la vía que alimenta a OpenCode es la variable de
  usuario ya creada y la terminal reabierta, no el archivo
  (RF-4).
- Token creado pero terminal sin reabrir o VS Code abierto
  antes de crear la variable: `opencode mcp list` aún puede
  mostrar `github` sin conectar, porque los procesos viejos
  (incluida la terminal integrada de ese VS Code) no ven la
  variable nueva; el paso (c) de cerrar y reabrir terminales,
  OpenCode y VS Code es parte del procedimiento, no un
  detalle (RF-4).
- Proyecto donde `data/` sí debe versionarse: el aviso salta
  en cuanto hay archivos dentro de `data/` y la línea
  sigue activa; la salida es quitar o ajustar esa entrada en
  `.gitignore` (la comprobación deja de fallar), no crear la
  carpeta vacía ni mover los datos a otro sitio (RF-5).
- Carpeta `data/` vacía o entrada ya quitada/comentada: el
  aviso no salta; el modo `-ProyectoNuevo` no obliga a tener
  `data/` ni a borrar la entrada si no hay nada que versionar
  (RF-5).
- README al que solo se le cambia el sufijo del título
  manteniendo la frase heredada tras el guion (p. ej.
  `# MiProyecto — Programa con IA desde el primer día`): la
  línea recortada ya no es la heredada intacta, así que no
  cuenta como título heredado y pasa la comprobación; solo
  se detecta la línea heredada sin tocar (Definiciones,
  RF-5). Quien quiera dejarla perfecta debe cambiar la
  línea entera, no solo el prefijo.
- Al publicarse esta misma spec, la foto de RF-1 quedará
  vieja en un detalle en las copias siguientes (la primera
  libre propia pasará a ser la `004`, porque la `003` ya
  vendrá heredada): por eso en los sitios la regla «siguiente
  número libre» va al frente y la foto (`001`/`002` y esta
  `003`) no se presenta como carpeta a crear en una copia ya
  publicada (RF-1).

## Fuera de alcance

- Mini-recetas por stack (Python, proyectos sin código, y
  equivalentes): fuera de esta spec, quick wins solamente.
- `scripts/publicar-version.ps1` y CI en GitHub con runner
  Windows: fuera, para una futura spec (sin número asignado
  aquí para no colisionar con esta 003).
- Sincronía completa entre `AGENTS.md` y `CLAUDE.md` más allá
  de «Comandos útiles» (sus secciones SDD difieren a propósito
  por herramienta, RF-2), y chequeo de skills como archivos
  reales en un clon fresco: fuera, para la misma futura spec
  o mantenimiento.
- Cambios en el reparto MCP de la spec 001 (qué se declara en
  cada editor, `enabled: true`, forma `cmd /c npx`): ninguno;
  esta spec solo añade la nota amable y la guía del token
  (RF-3, RF-4).
- Crear, probar o usar un token de GitHub, una cuenta OAuth o
  cualquier secreto real durante la verificación: la guía se
  comprueba como texto (RF-4) y ningún valor aparece en el
  repo, en el chat ni en los criterios.
- Push al remoto y creación de cualquier etiqueta de versión:
  fuera de la implementación hasta tener la verificación en
  verde y la aprobación explícita posterior del usuario; esta
  spec no fija el número de versión resultante.
- Asistentes interactivos, scripts nuevos de arranque o
  reescribir el manual entero: los cambios son de textos
  concretos (§4, §7, cabecera, CLAUDE.md) y de dos chequeos
  del verificador, nada más.

## Criterios de finalización

1. Puerta de la plantilla: desde la raíz de Base,
   `powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1`
   termina con código 0 y «Resultado: sin fallos», con los
   títulos heredados presentes y sin que cuenten como fallo
   (RF-5).
2. Numeración y ruta: los seis sitios corregidos de RF-1
   contienen la regla «siguiente número libre» con su foto y
   ninguno contiene «(001, 002…)» ni los ejemplos viejos (el
   séptimo, `planner.md`, ya conforme se comprueba igual); la
   recomendación de ruta aparece en la checklist y al abrir
   las rutas de la sección 4; «(5 minutos)» ya no está en la
   introducción y sí la distinción checklist/manual completo;
   la sección 4 trae las ocho peticiones en texto (seis
   bloques más estado y cambio, sin fase constitution) con la
   skill `sdd`, la parada en aprobación y la no existencia en
   Claude de `/sdd-*` ni `coordinator`; `CLAUDE.md` ya no
   presenta ese flujo como propio, ni `.agents/skills` como
   suyo, y su MCP se describe sobre `.mcp.json` sin la
   instrucción `/mcps` para Claude; y en `specs/README.md`
   ningún `/sdd-*` de los pasos 2 a 4 queda sin calificar
   («En OpenCode» o remisión a las fases en texto) (RF-1,
   RF-2).
3. MCP y token como texto: la nota de la sección 7 cumple el
   orden comprobar-entorno → Node → rojos que no bloquean →
   abrir/seguir, con la remisión de una línea en la checklist
   y `"enabled": true` intacto en `opencode.json`; la guía de
   la sección 4 cumple a–d de RF-4 (fine-grained de solo
   lectura enumerado, variable de usuario por GUI, cierre y
   reapertura, `opencode mcp list` sin mostrar token) sin
   marcador de valor alguno, y la checklist la remite en una
   línea como opcional (RF-3, RF-4). Ningún token real se
   crea para esta comprobación.
4. `-ProyectoNuevo` ampliado: en un proyecto temporal recién
   creado sin rellenar, la invocación literal de la spec 002
   termina con código 1 nombrando 13 fallos de placeholder
   (los 11 anteriores más constitución y README) y sin aviso
   `data/`; tras rellenar solo lo que exigen RF-3/RF-5 de esta
   spec (incluidos los dos títulos nuevos, con la línea del
   README ya no idéntica a la heredada intacta: un título
   parecido pero no idéntico también da código 0, porque solo
   se detecta la línea completa sin tocar), termina con
   código 0; creando `data/` con un archivo ficticio y con la
   línea activa aún presente, vuelve a código 1 solo por el
   aviso `data/`; quitando esa línea en el temporal, código 0
   (RF-5).
5. Barrido RF por RF (RF-1 a RF-5) con esas búsquedas y
   posiciones, y git en local: árbol limpio, commits por
   bloques sin trailers, sin push y sin etiqueta nueva. Solo
   tras la verificación en verde se pide aprobación explícita
   para publicar; sin ella, el trabajo termina publicado solo
   en local.

## Dudas abiertas

- Ninguna duda bloquea redactar esta spec: el texto canónico
  de numeración y sus siete sitios, la ruta recomendada y las
  fases en texto para Claude, la nota MCP única y su orden,
  el procedimiento del token con su alcance de solo lectura y
  sin marcadores de valor, y el criterio literal del aviso
  `data/` quedan cerrados arriba por la decisión del paquete
  «quick wins novato». El detalle fino de redacción de las
  peticiones de fase y de la guía del token queda a cerrar en
  el plan, sin cambiar ninguno de estos invariantes.
