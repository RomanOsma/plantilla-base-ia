# Spec 002 — Arranque de un proyecto nuevo para una persona principiante

Estado: implementada

## Contexto y objetivo

La spec 001 dejó Base verificada en la v1.2.6: verificador
propio como puerta, memoria vacía automática en los proyectos
nuevos, manual con índice y molde de specs alineado. Lo que aún
cuesta es el primer arranque: quien copia la plantilla por
primera vez encuentra tres sitios donde rellenar lo mismo
(AGENTS.md / CLAUDE.md), ejemplos de otro stack en «Comandos
útiles», un resumen de la auditoría de Base colando en su
proyecto y ninguna lista corta que diga «toca esto, en este
orden, y comprueba así que arrancaste bien».

Esta spec cierra ese hueco con lo mínimo para usar bien la
Base desde el minuto cero: una checklist única de «primeros 10
minutos», la limpieza de lo que no debe viajar al proyecto
nuevo, un ejemplo mini completo que se pueda leer entero y una
comprobación de arranque que no rompa la propia Base, donde los
marcadores de plantilla son legítimos.

Mejora 5 (del backlog): entra solo la parte mínima que apoya el
arranque —que «Comandos útiles» sea idéntico en AGENTS.md y
CLAUDE.md, comprobado por el verificador—, porque si una
persona edita un solo archivo, el agente ejecutaría comandos
distintos según el editor. Queda fuera la sincronía completa de
esos dos archivos (difieren a propósito: cada uno habla a su
herramienta) y el diagnóstico de skills como archivos reales
en un clon fresco (no bloquea arrancar con el script de
creación, que ya copia el contenido). Ambas cosas, si se
quieren, irán a una futura spec 003 junto a las mejoras 2 y 3.

## Usuarios

- **Persona principiante que crea su primer proyecto con la
  Base**: copia la carpeta en Windows, la abre con su agente
  (OpenCode o Claude Code) y no sabe aún qué es una spec, una
  tarea o un script. Es la usuaria principal de esta spec.
- **Mantenedor de Base**: mantiene la plantilla maestra; en la
  propia Base los marcadores `[NOMBRE DEL PROYECTO]` y el
  ejemplo de JavaScript siguen siendo correctos y no deben
  contar como error.
- **Agente de IA en el proyecto nuevo**: lee AGENTS.md o
  CLAUDE.md según el editor y ejecuta el comando que encuentre
  en «Comandos útiles»; necesita que ambos archivos digan lo
  mismo en esa sección.

## Historias de usuario

- HU-1. Como persona principiante, quiero una lista corta y en
  orden de lo que tengo que tocar al copiar la Base, para saber
  en 10 minutos qué va primero sin perderme entre archivos.
- HU-2. Como persona principiante, quiero que el mensaje final
  del script de creación y el principio del README me manden a
  esa misma lista, para no tener que buscarla.
- HU-3. Como persona principiante, quiero saber qué puedo
  ignorar o borrar de lo que trae la plantilla de serie, para
  no confundir el historial de Base con mi proyecto.
- HU-4. Como persona principiante, quiero un comando exacto
  (`powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1 -ProyectoNuevo`,
  desde la raíz de mi proyecto) que me diga «tu arranque está
  bien» o qué marcador me falta, para comprobarlo yo misma sin
  preguntar qué falla.
- HU-5. Como persona principiante, quiero un ejemplo acabado y
  pequeño, con su spec, su plan y su tarea rellenos, para ver
  el flujo entero antes de escribir el mío.
- HU-6. Como persona principiante, quiero que el ejemplo no
  venga en mi proyecto nuevo, para que mi carpeta nazca solo
  con mi trabajo y la plantilla limpia.

## Definiciones

- **Novato**: persona que copia la Base por primera vez en
  Windows, guiada por el agente, y que puede no saber qué son
  una spec, una tarea, un script o una terminal. Los únicos
  términos técnicos que la checklist puede usar sin explicar
  son la lista cerrada de RF-1, cada uno con su frase en la
  propia checklist.
- **Placeholders de arranque**: los únicos marcadores que deben
  desaparecer al terminar el arranque de un proyecto nuevo:
  `[NOMBRE DEL PROYECTO]` en los títulos de `AGENTS.md`,
  `CLAUDE.md` y `MEMORY.md`; los tres campos vacíos («Qué es:»,
  «Para quién es:», «Tecnologías:») de «De qué va este
  proyecto» en `AGENTS.md` y `CLAUDE.md` (vacío = nada tras los
  dos puntos salvo espacios, tras recortar espacios de la
  línea); y la línea de ejemplo sin tocar de «Comandos útiles»,
  definida por su texto completo exacto
  `- Tests de un proyecto JavaScript (ejemplo, si aplica): \`node --test\``
  (comparada tras recortar espacios de ambos extremos de la
  línea), que debe borrarse o convertirse en el comando real
  del proyecto. El mismo marcador en `docs/constitution.md` o
  en los moldes de `specs/000-plantilla/` no es placeholder de
  arranque: es plantilla legítima y se rellena cuando toca.
- **Material solo-Base**: lo que existe en la carpeta maestra
  pero no debe viajar al proyecto nuevo: `ejemplo-mini/`
  (RF-5) y `docs/resumen-v1.2.6.md` (resumen de la auditoría
  v1.2.6, que sigue en Base para el mantenedor). Distinto es
  el **material heredado que se ignora**: el proyecto nuevo sí
  hereda `specs/001-auditoria-plantilla/` y, cuando exista,
  `specs/002-arranque-novato/`, además del `CHANGELOG.md` con
  el historial de Base; son historia de la plantilla, no
  funcionalidades del proyecto de la persona, y la checklist
  debe decir que se pueden ignorar (sin obligación de
  borrarlos). Por eso la primera spec propia no puede ser la
  `001`: usa el siguiente número libre (ver RF-1).
- **Arranque terminado**: un proyecto nuevo en el que ya no
  queda ningún placeholder de arranque y el verificador en
  modo proyecto nuevo (RF-4) termina en verde.
- **Ejemplo mini**: la carpeta `ejemplo-mini/` de RF-5:
  material didáctico de la carpeta maestra, excluido al crear
  proyectos nuevos, nunca código del proyecto de la persona.

## Requisitos funcionales

- RF-1: EL SISTEMA DEBE dar a la persona principiante una
  única checklist canónica titulada «Primeros 10 minutos» en
  la cabecera del manual (`LEEME-PRIMERO.txt`, después de la
  declaración de Windows y antes del índice), y el primer
  apartado del `README.md` DEBE apuntar a ella como primer
  paso sin duplicar su texto. Esa checklist es la única fuente
  de verdad del arranque: el ritual numerado de la sección 3
  del manual queda subordinado a ella, de modo que tras crear
  y abrir el proyecto, su paso de arranque sea solo remitir a
  la cabecera («Sigue en orden la lista «Primeros 10 minutos»»)
  y solo puede añadir la advertencia de git propia de la copia
  manual, sin ningún paso de rellenar, de claves ni de
  comprobación propio que pueda divergir o quedarse incompleto
  (nombre y tres líneas en ambos archivos, nombre en
  `MEMORY.md`, «Comandos útiles» en ambos y la comprobación
  `-ProyectoNuevo` viven solo en la checklist). La checklist
  DEBE ser una lista numerada corta (máximo 8 pasos), en orden
  de ejecución —abrir la carpeta; poner el nombre y las tres
  líneas de «De qué va» en AGENTS.md y CLAUDE.md (y el nombre
  en MEMORY.md); dejar «Comandos útiles» en ambos archivos con
  tu comando real o, si aún no tienes tests, borrar la línea
  de ejemplo (RF-3); crear tus claves solo si las necesitas;
  saber qué puedes ignorar; correr la comprobación de arranque
  con el comando literal de RF-4; y hacer tu primera spec
  copiando `specs/000-plantilla/` al siguiente número libre de
  tu proyecto, sin reutilizar los que ya trae la plantilla con
  historia (`001`, `002`; en una copia recién hecha, la
  primera tuya será normalmente la `003`)—. La lista cerrada
  de términos técnicos con explicación de una frase en la
  propia checklist es exactamente: spec, tarea, script,
  terminal, «Comandos útiles», changelog, molde y commit;
  fuera de esa lista quedan, por lengua común y sin explicar,
  «correr» y el resto de palabras ordinarias del texto.
  Comprobación: el título «Primeros 10 minutos» aparece en la
  cabecera del manual antes del índice, el README lo enlaza
  en su primer apartado, la lista tiene como máximo 8 pasos
  numerados que cubren ese orden y la opción de borrar la
  línea-ejemplo, cada término de la lista cerrada lleva su
  frase explicativa en la propia checklist (y ningún otro
  término técnico aparece sin ella), el paso de la primera
  spec pide el siguiente número libre sin colisionar con
  `001`/`002`, y la sección 3 ya no contiene como pasos
  propios «Rellena CLAUDE.md y AGENTS.md: título y 2-4 líneas»
  ni «Crea las claves de TU proyecto», sino solo la remisión
  a la cabecera y, en su caso, la advertencia de git de la
  copia manual.
- RF-2: CUANDO se crea un proyecto nuevo con el script de
  creación, EL SISTEMA DEBE dejarlo sin material solo-Base: la
  copia DEBE excluir `ejemplo-mini/` y
  `docs/resumen-v1.2.6.md` (además de las exclusiones actuales
  `.git`, `node_modules` y `scripts/memoria-vacia.md` como
  fuente), el `README.md` del proyecto nuevo NO DEBE enlazar
  al resumen excluido, y el mensaje final del script DEBE
  decir, en este orden, que se entre en la carpeta, se abra en
  el editor, se haga la lista «Primeros 10 minutos» de la
  cabecera del manual y se corra la comprobación de arranque
  con la invocación literal
  `powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1 -ProyectoNuevo`
  (la forma canónica de RF-4, tal cual, sin abreviarla),
  conservando el aviso actual si el primer commit falló por
  identidad de git. Si la persona copia la carpeta a mano en
  vez de usar el script, la checklist DEBE decirle que borre o
  ignore `ejemplo-mini/` y `docs/resumen-v1.2.6.md` de su
  copia, y que las `specs/001-…`/`002-…` heredadas son historia
  de la plantilla que puede ignorar. Comprobación: en un
  proyecto creado para la verificación no existe ni
  `ejemplo-mini/` ni `docs/resumen-v1.2.6.md`, el README no
  enlaza al resumen, la salida del script contiene la
  referencia a «Primeros 10 minutos» y la cadena literal
  completa anterior, y la checklist contiene la instrucción
  para la copia manual y la nota de las specs heredadas.
  Se elige excluir en la copia (y quitar el enlace del README)
  frente a dejar el archivo y pedir que se borre: así el
  proyecto nace limpio sin depender de que el novato se acuerde
  de borrar, y el único coste es que el enlace al resumen
  desaparece también en la Base, donde el archivo sigue
  disponible en `docs/` para el mantenedor.
- RF-3: CUANDO una persona termina el arranque de su proyecto
  nuevo siguiendo la checklist, EL SISTEMA DEBE haber dejado
  los tres archivos del proyecto sin placeholders de arranque
  definidos arriba: el nombre del proyecto sustituye al
  marcador en los títulos de `AGENTS.md`, `CLAUDE.md` y
  `MEMORY.md`; los tres campos de «De qué va este proyecto»
  tienen texto en `AGENTS.md` y en `CLAUDE.md`; y la línea de
  ejemplo de «Comandos útiles» ya no está sin tocar en ninguno
  de los dos (borrada si el proyecto no es JavaScript o no
  tiene tests todavía, o convertida en el comando real si los
  tiene), quedando la sección idéntica en ambos archivos.
  Comprobación: en el proyecto temporal de los criterios de
  finalización, rellenado con datos ficticios siguiendo solo
  la checklist, no aparece `[NOMBRE DEL PROYECTO]` en esos
  tres títulos, los tres campos tienen texto no vacío en ambos
  archivos de instrucciones (tras recortar espacios a la
  línea y a cada valor), la línea completa exacta del ejemplo
  sin tocar definida en Definiciones no aparece en ninguno
  tras recortar espacios de ambos extremos, y «Comandos
  útiles» coincide en ambos.
- RF-4: EL SISTEMA (el verificador `scripts/verificar-plantilla.ps1`)
  DEBE soportar dos modos sin mezclarse, con una única forma
  canónica de invocación en toda la documentación de esta
  spec: desde la raíz del proyecto que se comprueba,
  `powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1`
  es el modo por defecto de mantenimiento de la Base, y
  `powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1 -ProyectoNuevo`
  es el modo de proyecto nuevo ya rellenado que usa la
  checklist. En ambos, código de salida 0 con la línea final
  «Resultado: sin fallos» y ninguna línea `[FALLO]` significa
  bien; código de salida 1 con «Resultado: HAY FALLOS» y una
  línea de detalle por fallo significa mal (mismo formato y
  códigos que el verificador actual de la spec 001). El modo
  por defecto DEBE fallar si el texto de «Comandos útiles»
  difiere entre `AGENTS.md` y `CLAUDE.md` (comparando solo esa
  sección, con cada línea recortada por la derecha y sin las
  líneas en blanco finales de la sección; no los archivos
  enteros, que difieren a propósito por herramienta), si falta
  el título «Primeros 10 minutos» en la cabecera del manual o
  si la línea activa de copia (la invocación de robocopy, no
  los comentarios) de `nuevo-proyecto.ps1` deja de declarar
  las exclusiones del material solo-Base, y NO DEBE fallar
  por los placeholders de la propia Base. El modo
  `-ProyectoNuevo` DEBE ejecutar además las comprobaciones de
  RF-3 (con el recorte de espacios allí definido) y terminar
  con código 1 nombrando cada placeholder de arranque que
  quede. Es la única parte de la mejora 5 que entra en esta
  spec: sí la identidad de «Comandos útiles» (afecta a qué
  ejecuta el agente en cada editor desde el primer día) y no
  la sincronía completa de archivos ni el diagnóstico de
  skills en clon fresco (ver «Fuera de alcance»).
  Comprobación: en la Base, la invocación por defecto termina
  con código 0 y «Resultado: sin fallos» con los placeholders
  presentes; en un proyecto temporal recién creado sin
  rellenar, la invocación `-ProyectoNuevo` desde su raíz
  termina con código 1 nombrando los placeholders; tras
  rellenar siguiendo la checklist, ambas invocaciones
  terminan con código 0 en ese proyecto; y en copias
  temporales provocan también código 1, cada uno por su
  defecto, cambiar una línea de «Comandos útiles» en un solo
  archivo, retirar el título «Primeros 10 minutos» de la
  cabecera y quitar una exclusión de la línea activa de
  robocopy de `nuevo-proyecto.ps1` (dejándola solo en un
  comentario no vale).
- RF-5: EL SISTEMA DEBE incluir en la carpeta maestra un
  ejemplo mini completo y acabado en `ejemplo-mini/`, que no
  se copia a proyectos nuevos (RF-2), formado por como máximo
  7 archivos de texto y 250 líneas en total: un `README.md`
  que lo abre declarándolo material didáctico de Base que no
  viaja al proyecto nuevo; una página estática de una sola
  pantalla (`index.html`) que pide un nombre y muestra el
  saludo («Hola, <nombre>», o «Hola, visitante» si va vacío o
  solo espacios), cargando y usando la lógica separada de
  `saludo.js` (con su etiqueta de script hacia ese archivo:
  la lógica del saludo no se duplica en línea en el HTML, solo
  el cableado de leer el campo, el botón y pintar el texto),
  en cumplimiento del principio 3 de la constitución (lógica
  separada de la interfaz); una prueba trivial pero real
  (`saludo.test.js`) que importa esa misma lógica de
  `saludo.js` y afirma las dos cosas: el saludo con un nombre
  (p. ej. `Hola, Ana`) y el saludo de visitante sin nombre; y
  su flujo SDD relleno en pequeño
  (`specs/001-saludo/spec.md`, `plan.md` y `tasks.md`, con la
  spec en estado implementada y las tareas marcadas), cuyos
  apartados y contenidos siguen el molde
  `specs/000-plantilla/` (secciones de la plantilla de spec,
  contenidos del plan y formato de tareas de la skill SDD;
  la adaptación concreta de cada ejemplo queda a cerrar en el
  plan, sin bajar el invariante de seguir el molde). El
  README del ejemplo DEBE escribir la verificación exacta:
  desde dentro de `ejemplo-mini/`, el comando de su ejemplo
  JavaScript etiquetado (`node --test saludo.test.js`, o su
  equivalente desde la raíz) termina con código 0 y 1 prueba
  superada, y la página se ve abriendo `index.html` sin
  servidor. Comprobación literal: el ejemplo tiene ≤7
  archivos y ≤250 líneas; `index.html` referencia
  `saludo.js` y no define la función del saludo en línea;
  `saludo.test.js` importa `saludo.js` y contiene las dos
  afirmaciones (con nombre y sin nombre), de modo que una
  lógica inline en la página o una prueba vacía hacen fallar
  esta comprobación; el comando de prueba termina con
  código 0 y la prueba en verde; abriendo la página se ve el
  saludo esperado para un nombre y el de visitante si va
  vacío; los tres documentos SDD siguen los apartados y
  contenidos del molde 000 y son coherentes con el resultado
  (comparación apartado a apartado y contenido a contenido,
  con el detalle fino a cerrar en el plan); y su README
  contiene la declaración de material didáctico, la exclusión
  al copiar y la verificación exacta.
- RF-6: MIENTRAS una persona está en la carpeta maestra Base,
  EL SISTEMA DEBE hacerle descubrible el ejemplo mini sin
  confundirlo con su proyecto: el README del proyecto nuevo
  DEBE mencionar `ejemplo-mini/` solo como material de la
  carpeta maestra que no se copia (una línea, sin listarlo
  como parte del proyecto creado), y la checklist DEBE
  incluir en su caja de «puedes ignorar» que el ejemplo y el
  resumen de la v1.2.6 son cosas de Base que no llegan a su
  proyecto, y que las specs heredadas `001-…`/`002-…` y el
  changelog son historia de la plantilla que puede ignorar.
  Comprobación: el README menciona el ejemplo con esa
  advertencia de solo-Base y no lo lista en la estructura del
  proyecto creado, la checklist lo nombra en «puedes ignorar»
  junto al resumen, las specs heredadas con su nota de
  siguiente número libre y el changelog explicado en una
  frase, y en el proyecto temporal de la verificación no
  aparece ningún archivo del ejemplo (RF-2).

Cobertura del encargo: checklist «primeros 10 minutos» →
RF-1; creación limpia y aviso al final → RF-2; qué tocar y qué
queda rellenado → RF-3; comprobación de arranque sin romper
Base y la parte mínima de la mejora 5 → RF-4; primera spec
desde el molde (siguiente número libre) → paso final de RF-1
y su comprobación en RF-3/RF-4 (el proyecto temporal se deja
con la primera spec copiada del molde en ese número libre);
ejemplo mini completo → RF-5 y RF-6.

## Requisitos no funcionales

- RNF-1: Textos e interfaz en español sencillo; código y rutas
  en inglés tal cual. La checklist solo usa de la lista
  cerrada de términos de RF-1, cada uno explicado en una
  frase ahí mismo; «correr» y las palabras ordinarias quedan
  fuera de esa lista por lengua común, dicho expresamente.
- RNF-2: El ejemplo mini no necesita servidor, red, claves ni
  cuentas: se abre como archivo y su prueba corre con el Node
  que el manual ya pide una sola vez (sección 2). Sin secretos
  en ningún archivo nuevo.
- RNF-3: La Base no crece sin control: el ejemplo entero cabe
  en el tope de RF-5 (≤7 archivos, ≤250 líneas) y la checklist
  es un único bloque en la cabecera del manual, sin un archivo
  nuevo en la raíz del proyecto (descartado un
  `EMPIEZA-AQUI.md` separado: duplicaría el arranque. La
  sección 3 se subordina a la checklist por RF-1 para que siga
  habiendo una sola fuente de verdad que mantener).
- RNF-4: Compatibilidad hacia atrás: en la propia Base los
  placeholders legítimos no hacen fallar el modo por defecto
  del verificador (RF-4), y los proyectos creados con
  versiones anteriores no se rompen ni quedan obligados a
  rellenar nada (el modo `-ProyectoNuevo` es opt-in y solo lo
  usa quien arranca un proyecto nuevo).
- RNF-5: Commits locales pequeños y por bloques, mensajes
  limpios sin trailers de atribución, y verificación en verde
  antes de dar cada bloque por hecho (sin fijar aquí la
  versión: ver «Fuera de alcance»).

## Casos límite

- Copia manual de la carpeta en vez del script recomendado:
  el proyecto sí puede traer `ejemplo-mini/` y el resumen; la
  checklist debe decir que se borren o se ignoren, y la
  garantía fuerte (ausencia total) solo se promete con el
  script (RF-2). En ambas vías el proyecto hereda las specs
  `001-…`/`002-…` de Base: se ignoran como historia y la
  primera spec propia usa el siguiente número libre (RF-1).
- La persona rellena solo `AGENTS.md` (su editor) y deja
  `CLAUDE.md` con marcadores: el modo `-ProyectoNuevo` debe
  fallar nombrando el otro archivo, no dar el arranque por
  bueno (RF-3, RF-4).
- Edita «Comandos útiles» en un solo archivo: ambos modos
  fallan por la sección distinta, aunque los marcadores estén
  rellenados (RF-4).
- Corre `-ProyectoNuevo` dentro de la propia Base por error:
  fallará por los placeholders legítimos de la plantilla; la
  checklist debe dejar claro que ese comando es para su
  proyecto ya rellenado, no para la carpeta maestra (RF-4).
- Proyecto JavaScript frente a otros stacks: el ejemplo de
  `node --test` puede quedarse solo si pasa a ser el comando
  real declarado del proyecto; en cualquier otro caso la
  línea sin tocar debe desaparecer (RF-3). En la Base sigue
  siendo ejemplo válido y no se toca.
- Sin identidad de git en el PC al crear el proyecto: el
  script ya avisa y deja el repo listo para commitear a mano;
  el mensaje final debe seguir señalando la checklist y la
  comprobación de arranque en ese caso también (RF-2).
- Sin Node instalado al querer ver el ejemplo: la página se
  abre igual (es un archivo estático); solo su prueba
  necesita Node, y el README del ejemplo debe remitir a la
  sección 2 del manual («lo que ya está hecho una vez») en ese
  caso (RF-5).
- Nombre de proyecto con espacios o acentos rellenado a mano:
  los títulos quedan como la persona los escribió; la
  comprobación solo exige que el marcador haya desaparecido,
  no impone ningún formato al nombre (RF-3).

## Fuera de alcance

- Mejora 2 del backlog, `scripts/publicar-version.ps1`
  (verificador + entrada de changelog + etiqueta en un paso):
  fuera de esta spec; irá, si se aprueba, en la futura 003.
- Mejora 3 del backlog, CI en GitHub con runner Windows que
  ejecute el verificador en cada push: fuera de esta spec;
  irá, si se aprueba, en la futura 003.
- El resto de la mejora 5: sincronía completa entre
  `AGENTS.md` y `CLAUDE.md` más allá de «Comandos útiles», y
  que las skills de `.claude/` lleguen como archivos reales en
  un clon fresco de git (no como junctions de esta máquina).
  No bloquean el arranque por script y requieren diagnóstico
  propio; quedan para la futura 003 o para mantenimiento.
- Push al remoto y creación de cualquier etiqueta de versión:
  fuera de la implementación hasta tener la verificación en
  verde y la aprobación explícita posterior del usuario. Esta
  spec no fija el número de versión resultante.
- Un asistente interactivo de arranque (wizard) o que el
  script rellene solo los textos del proyecto: la persona
  escribe su nombre y sus 2–4 líneas siguiendo la checklist;
  el script solo crea, excluye el material solo-Base y avisa.
- Ampliar el ejemplo mini a varias pantallas, backend, base de
  datos o despliegue: el ejemplo es una pantalla estática con
  su prueba (RF-5) y nada más.
- Borrar `docs/resumen-v1.2.6.md` de la Base: sigue existiendo
  para el mantenedor; solo deja de viajar a los proyectos
  nuevos y de enlazarse desde el README (RF-2).
- Rellenar los placeholders de `docs/constitution.md` o de los
  moldes de `specs/000-plantilla/`: no son placeholders de
  arranque (ver Definiciones) y se tratan cuando el proyecto
  adapta sus principios o copia su primera spec.
- Soporte multiplataforma o traducción del manual: la Base
  sigue siendo de Windows en español (spec 001, RF-16).

## Criterios de finalización

1. Puerta de la plantilla: desde la raíz de Base,
   `powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1`
   termina con código 0 y «Resultado: sin fallos» (modo por
   defecto), con los placeholders legítimos de la Base
   presentes y sin que eso cuente como fallo (RF-4).
2. Prueba en proyecto temporal: se crea un proyecto nuevo con
   `.\scripts\nuevo-proyecto.ps1` hacia una carpeta temporal
   fuera de Base. En el destino no deben aparecer
   `ejemplo-mini/`, `docs/resumen-v1.2.6.md` ni
   `scripts/memoria-vacia.md` como fuente; su `MEMORY.md` es
   la plantilla vacía; la salida del script contiene la
   checklist y la cadena literal
   `powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1 -ProyectoNuevo`;
   y el README del destino enlaza la checklist y no enlaza el
   resumen (RF-1, RF-2, RF-6).
3. Arranque simulado solo con la checklist: rellenando el
   temporal con datos ficticios (nombre, las tres líneas de
   «De qué va» en ambos archivos, nombre en `MEMORY.md` y
   «Comandos útiles» ya sin la línea-ejemplo sin tocar en
   ambos), la invocación literal de RF-4 con `-ProyectoNuevo`
   desde la raíz del temporal termina con código 0; antes de
   rellenar, esa misma invocación termina con código 1
   nombrando los placeholders (RF-3, RF-4). Se deja además
   copiado el molde `specs/000-plantilla/` como primera spec
   del proyecto temporal en su siguiente número libre (la
   `003-<nombre>` en una copia recién hecha, sin colisionar
   con las heredadas `001`/`002`), tal como manda el último
   paso.
4. Ejemplo mini: desde `ejemplo-mini/` (o con la ruta
   equivalente desde la raíz) su prueba escrita en su README
   termina con código 0 y 1 prueba superada; `index.html`
   carga `saludo.js` por etiqueta de script y no define el
   saludo en línea, y `saludo.test.js` importa `saludo.js`
   afirmando el saludo con nombre y el de visitante (una
   página con lógica inline o una prueba vacía no pasan);
   abriendo `index.html` se ve el saludo para un nombre y el
   de visitante si va vacío; la carpeta tiene ≤7 archivos de
   texto y ≤250 líneas en total; y sus `spec.md`/`plan.md`/
   `tasks.md` siguen los apartados y contenidos del molde 000
   (detalle fino a cerrar en el plan), con la spec
   implementada y las tareas marcadas (RF-5).
5. Búsquedas RF por RF (se recorren RF-1 a RF-6 de esta
   spec):
   título «Primeros 10 minutos» antes del índice, enlace en
   el primer apartado del README, lista cerrada de términos
   explicados y sección 3 subordinada (sin los pasos propios
   antiguos de rellenar ni de claves, solo la remisión y en su
   caso la advertencia de git) (RF-1); mención solo-Base del
   ejemplo en el README y caja «puedes ignorar» de la
   checklist con changelog explicado y las specs heredadas
   `001`/`002` (RF-6); instrucción de borrado para copia
   manual (RF-2); y, en copias temporales, los tres defectos
   provocados de RF-4 con código 1 cada uno («Comandos útiles»
   distinto en un archivo, título de la checklist retirado y
   exclusión fuera de la línea activa de robocopy) además de
   las secciones idénticas en la Base (RF-4).
6. Git en local: árbol limpio con los cambios commiteados por
   bloques pequeños y sin trailers; sin push y sin etiqueta
   nueva. Solo tras esta verificación en verde se pide
   aprobación explícita para publicar una nueva versión; sin
   ella, el trabajo termina publicado solo en local.

## Dudas abiertas

- Ninguna duda bloquea redactar esta spec: la ubicación de la
  checklist (cabecera del manual), el aviso del script, el
  alcance de placeholders de arranque, el modo
  `-ProyectoNuevo` del verificador, la exclusión del resumen
  y del ejemplo al copiar, y el tema y tamaño del ejemplo
  mini quedan cerrados arriba por decisión del usuario
  delegada en coordinación, con su justificación en cada RF.
