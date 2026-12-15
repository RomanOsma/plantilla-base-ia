# Plan 003 — Arranque amable: ruta única, MCP sin sustos y token guiado

Spec: `specs/003-arranque-amable/spec.md` (aprobada).
Este plan cierra el detalle fino que la spec dejaba abierto
(textos de las ocho peticiones de fase y de la guía del token)
sin cambiar ningún invariante ni el reparto MCP de la 001.

## Archivos y responsabilidades

| Archivo | Cambio / responsabilidad | RF |
|---|---|---|
| `LEEME-PRIMERO.txt` | Cabecera: promesa de tiempo honesta y recomendación de ruta; paso 8 con la regla de numeración al frente. §4: recomendación al abrir las rutas, ocho peticiones Claude/VS Code, numeración en el punto de `specs/`, guía del token junto a las dos vías. §7: nota única «MCP en rojo». | RF-1–RF-4 |
| `README.md` | Sin cambios salvo que alguna cita de numeración/ruta lo exija (la checklist ya remite a LEEME); no se toca el título heredado de la Base (lo vigila RF-5 solo en proyectos nuevos). | RF-1, RF-2 |
| `specs/README.md` | Paso 1 con la regla de numeración; pasos 2–4 con cada `/sdd-*` calificado «En OpenCode» o remitido a las fases en texto de LEEME §4 para Claude/VS Code. | RF-1, RF-2 |
| `specs/000-plantilla/spec.md` | Comentario de molde (línea 6): regla de numeración en vez de «(001, 002...)». | RF-1 |
| `specs/000-plantilla/tasks.md` | Comentario de molde (línea 4): igual. | RF-1 |
| `specs/000-plantilla/plan.md` | Cabecera (líneas 3–4): igual, con la regla explícita. | RF-1 |
| `.opencode/agents/planner.md` | Séptimo sitio: solo verificar que ya dice «siguiente número libre»; no tocar si el grep lo confirma. | RF-1 |
| `CLAUDE.md` | Sección SDD/harness corregida para Claude: sin flujo `/sdd-*` ni `coordinator` como propios, skills en `.claude/skills/`, MCP sobre `.mcp.json` y remisión a las fases en texto de LEEME §4. | RF-2 |
| `scripts/verificar-plantilla.ps1` | Modo `-ProyectoNuevo` ampliado: títulos heredados exactos de constitución y README + aviso `data/`, solo en ese modo. | RF-5 |
| `scripts/nuevo-proyecto.ps1` | Sin cambios previstos: su mensaje final no cita numeración vieja (se comprueba por grep en T1; solo se tocaría si apareciera la redacción antigua). | RF-1 |
| `MEMORY.md` | Al cerrar (T5): estado de la 003 en local pendiente de aprobación; el backlog de futura spec queda renombrado sin número 003. | cierre |

No se tocan: configuraciones MCP (`opencode.json`, `.mcp.json`,
`.vscode/mcp.json`: nombres, `enabled: true`, `cmd /c npx`),
`AGENTS.md` en su ruta OpenCode (correcta tal cual),
`docs/constitution.md` en la Base (su título solo se vigila en
proyectos nuevos) ni la carpeta `ejemplo-mini/` de la 002.

## Textos cerrados (copiar tal cual, salvo ajuste de línea)

### Promesa de tiempo honesta (cabecera del manual)

Sustituye a «lee esto entero (5 minutos)»:

> Este archivo es el manual completo: si vuelves dentro de un
> mes sin acordarte de nada, léelo entero sin prisa y lo
> tendrás todo de nuevo en la cabeza. La lista «Primeros 10
> minutos» de abajo sí son unos 10 minutos guiados; el manual
> entero lleva más.

### Recomendación de ruta (checklist y §4)

- Checklist, como frase previa al paso 1:
  «Ruta recomendada para empezar: OpenCode gratis con
  coordinator (lo demás es referencia).»
- §4, primera frase del apartado de rutas:
  «Para empezar, la ruta recomendada es OpenCode gratis con
  coordinator; el resto es referencia.»

### Las ocho peticiones de fase para Claude/VS Code (LEEME §4)

Bloque propio tras las dos rutas OpenCode, presentado con la
frase: «En Claude Code (y en VS Code con Claude) no existen
comandos `/sdd-*` ni el agente `coordinator` —viven en
`.opencode/` y solo funcionan en OpenCode—. Pide en su lugar
cada fase en texto, así (la skill `sdd` se carga sola cuando
la tarea encaja, por su descripción en `.claude/skills/`):»
y estas ocho peticiones copiables, ni una para «constitution»
(el cuerpo de la constitución es plantilla a adaptar):

1. spec: «Usa la skill sdd. Lee `docs/constitution.md`,
   `CLAUDE.md` y `MEMORY.md`. Pregúntame lo necesario y
   redacta `specs/<siguiente número libre>-<nombre>/spec.md`
   en borrador. Para y espera mi aprobación.»
2. clarify: «Usa la skill sdd como revisor QA. Revisa
   `specs/<NNN-...>/spec.md` requisito por requisito y lista
   solo problemas (ambigüedades, contradicciones, casos
   límite o conflictos con la constitución); no resuelvas
   nada. Para y enséñame la lista.»
3. plan: «Con la spec aprobada, usa la skill sdd. Lee la spec
   y genera su `plan.md` (archivos, funciones puras,
   pseudocódigo, decisiones con su alternativa descartada,
   tests con el comando de «Comandos útiles» y qué RF cubre
   cada parte). Para y espera mi aprobación.»
4. tasks: «Con el plan aprobado, usa la skill sdd y genera
   `tasks.md`: tareas en orden, pocas y verificables, cada
   una con sus RF y su «Hecho cuando». Para y espera mi
   aprobación.»
5. implement: «Implementa solo la tarea <Tn> de
   `specs/<NNN-...>/tasks.md`, con su plan delante: primero
   el test o la comprobación en rojo y después el código, con
   el comando de «Comandos útiles». Marca la tarea y para; no
   sigas con la siguiente.»
6. validate: «Valida `specs/<NNN-...>/spec.md` requisito por
   requisito: di qué test o comprobación cubre cada RF y su
   resultado, ejecutando el comando de «Comandos útiles».
   Termina con veredicto claro: ¿está cumplida?»
7. estado (variante): «Usa la skill sdd y dime, de
   `specs/<NNN-...>/`, qué fase está hecha, cuál sigue y qué
   falta aprobar.»
8. cambio (variante): «Quiero un cambio en
   `specs/<NNN-...>/spec.md`: primero actualiza la spec
   (nuevo RF y casos límite) y enséñame el diff; no toques
   plan, tareas ni código hasta que lo apruebe.»

### `specs/README.md` pasos 2–4 (redacción exacta)

- Paso 2: «Rellena `spec.md`. En OpenCode, con el agente
  `planner` o tecleando `/sdd-spec`; en Claude/VS Code, con
  la petición de fase spec de la sección 4 del manual. Si
  falta información, pide aclaraciones (en OpenCode,
  `/sdd-clarify`; en Claude/VS Code, la petición clarification
  de esa misma sección).»
- Paso 3: «Rellena `plan.md` y `tasks.md`. En OpenCode,
  `/sdd-plan` y `/sdd-tasks`; en Claude/VS Code, las peticiones
  de fase plan y tasks de la sección 4 del manual.»
- Paso 4: «Implementa tarea a tarea. En OpenCode,
  `/sdd-implement` y `/sdd-validate`, y consulta el estado con
  `/sdd-status`; en Claude/VS Code, las peticiones implement,
  validate y estado de la sección 4 del manual.»

Cada `/sdd-*` queda en la misma frase con «En OpenCode» o con
la remisión a Claude/VS Code: esa es la forma del grep limpio
de T5 (buscar `/sdd-` en el archivo y comprobar, aparición a
aparición, que su frase lleva el calificativo o la remisión).

### `CLAUDE.md` (sección SDD/harness, sustitución)

- Flujo: «Flujo SDD sin comandos: en Claude Code no existen
  comandos `/sdd-*` ni el agente `coordinator` (viven en
  `.opencode/`, solo OpenCode). Pide cada fase en texto
  cargando la skill `sdd` según las peticiones de la sección 4
  del manual (spec → clarify → plan → tasks → implement →
  validate; estado y cambio en la misma forma) y para en cada
  aprobación. Una tarea cada vez: tests primero y en rojo,
  después código, tests en verde, marcar la tarea y parar.
  `/feature` tampoco existe aquí: para una idea pequeña, pide
  en texto solo el plan.»
- Agentes: «Agentes `.opencode/` (`coordinator`, `planner`,
  `implementer`, `reviewer`): solo existen en OpenCode; en
  Claude no los llames, usa las fases en texto de la sección
  4 del manual.»
- Skills: «Skills en `.claude/skills/`: cárgalas cuando la
  tarea encaje con su `description` (p. ej. `sdd` para el
  flujo y `local-dates` para fechas en hora local).»
- MCP: «MCPs en `.mcp.json` (Claude Code): `google-cloud` y
  `chrome-devtools` en local con `cmd /c npx`, y `context7`
  remoto, declarados; `github`, `figma` y `supabase` quedan
  solo documentados en la sección 4 del manual (`github` con
  el token en la variable de usuario de Windows, según su
  guía; `figma` y `supabase` al conectarlos en este editor
  cuando toque). Sin claves en los archivos: siempre
  variables de entorno o conexión del editor.»

Sin la cadena `/mcps` como instrucción para Claude y sin
`.agents/skills` en todo el archivo.

### Nota MCP amable (LEEME §7, sustituye al bullet genérico actual)

Titular dentro de la viñeta: «MCP en rojo al empezar (puede no
bloquear):» y texto en este orden:

1. «Primero corre `.\scripts\comprobar-entorno.ps1` desde la
   raíz del proyecto y mira qué falta instalar o conectar.»
2. «Node ≥18 hace falta también en proyectos que no son
   JavaScript, porque `npx` —con el que se lanzan los MCP
   locales— y las rutas `npm` que uses vienen con Node:
   instálalo antes si falta.»
3. «No bloquean empezar —puedes seguir con tu proyecto y
   dejar el MCP para después—: `google-cloud` si falta la CLI
   de Google Cloud o su sesión (`gcloud auth login`),
   `chrome-devtools` si falta Node, y `figma`/`supabase` hasta
   conectarlos la primera vez (en OpenCode, con `/mcps`).»
4. «Abre OpenCode y sigue con tu primera spec; los MCP en
   rojo se arreglan después, sin prisa.»

La checklist remite en una línea dentro de su paso 6 (ignorar):
«Si un MCP sale en rojo al empezar, no bloquea: mira la nota
de la sección 7.»

### Guía del token (LEEME §4, tras las dos vías)

Subapartado con este orden y estos datos (única opción):

1. «Crea tu llave en GitHub (solo si quieres el MCP de
   GitHub): abre
   `https://github.com/settings/personal-access-tokens/new`,
   ponle un nombre que reconozcas (p. ej. `opencode-mcp`),
   caducidad de 1 año (apúntate renovarlo al año), propietario
   tu cuenta, acceso a **todos los repositorios** y permisos
   de solo lectura: Metadata, Contents, Issues y Pull
   requests. Nada de administración, workflows, secretos ni
   escritura. Pulsa crear y copia el token en ese momento:
   GitHub lo enseña una sola vez.»
   Justificación fijada en la guía en una frase: todos los
   repos porque al empezar puedes no tener aún ningún remoto
   creado, y ya creado te sirve sin rehacerlo; el riesgo lo
   acotan la caducidad de 1 año y que no puede escribir nada.
2. «Ponlo en Windows: busca «variables de entorno» y abre el
   editor de variables de entorno; en «Variables de usuario»,
   Nueva: nombre `GITHUB_PERSONAL_ACCESS_TOKEN` y valor el
   token que copiaste (solo en ese campo). Acepta todo.»
3. «Cierra las terminales, OpenCode y VS Code que tengas
   abiertos —también la terminal integrada de un VS Code
   abierto antes— y vuelve a abrirlos: la variable nueva solo
   la ven los procesos nuevos.»
4. «Verifica desde la raíz del proyecto con
   `opencode mcp list`: `github` debe aparecer sin error de
   conexión y el token no debe salir en la salida. Si no
   conecta, revisa que la variable sea de USUARIO, esté bien
   escrita y hayas reabierto todo; no lo pegues en
   `.env.local` como vía para este MCP.»
Sin marcador de valor en ningún paso: donde se menciona el
valor se dice «el token que copiaste». La checklist remite en
su paso 5: «Si quieres el MCP de GitHub (opcional), sigue la
guía de la llave en la sección 4: va en la variable de usuario
de Windows; solo en `.env.local` no basta.»

## Funciones puras y pseudocódigo (verificador)

Se reutiliza la estructura de la 001/002 (guardar fallos
acumulados, códigos 0/1, chequeos por kind). Todo lo nuevo
solo se ejecuta bajo `-ProyectoNuevo`, tras el bloque actual
de placeholders (líneas ~558–588), y el `.ps1` sigue en ASCII
sin BOM: los literales con acentos se construyen por códigos
de carácter, como ya hace `Get-StartupFieldLabels`.

- `Get-UsedTitleLine(lines)` junto a
  `Test-InheritedTitle(lines, expected)`: recibe las líneas del
  archivo y el texto esperado ya construido; devuelve fallo
  solo si la primera línea, tras `Trim()`, es exactamente el
  esperado (sin detección parcial). Esperados:
  constitución `'# Constituci' + [char]0xF3 + 'n ' + [char]0x2014 + ' [NOMBRE DEL PROYECTO]'`;
  README `'# Plantilla Base ' + [char]0x2014 + ' Programa con IA desde el primer d' + [char]0xED + 'a'`.
- `Test-DataIgnored(root, gitignoreLines)`: devuelve fallo
  solo si existe al menos un archivo bajo `<root>/data/`
  (búsqueda recursiva de archivos) y alguna línea de
  `.gitignore`, tras `Trim()`, es exactamente `data/`. Pura
  respecto a esas dos entradas (rutas y líneas por parámetro).

Pseudocódigo del bloque nuevo:

```
si $ProyectoNuevo:
    # tras los 11 chequeos actuales (titulos AGENTS/CLAUDE/MEMORY,
    # campos x2, linea-ejemplo x2):
    si Trim(primera linea de docs/constitution.md) == tituloConst:
        fallo[proyecto-nuevo] "docs/constitution.md: titulo heredado sin rellenar"
    si Trim(primera linea de README.md) == tituloReadme:
        fallo[proyecto-nuevo] "README.md: titulo heredado de Base sin rellenar"
    si Test-DataIgnored(raiz, lineas .gitignore):
        fallo[proyecto-nuevo] "data/: hay archivos que git ignoraria; quita o ajusta la entrada data/ de .gitignore si deben versionarse"
```

Conteo fijado: temporal recién creado = 11 actuales + 2
títulos = 13 fallos `[proyecto-nuevo]` (sin `data/` si no hay
carpeta con archivos). Con `data/` y archivo ficticio tras
rellenar: exactamente 1 fallo `[proyecto-nuevo]` (el aviso).
Sin tocar el resumen por chequeo: el kind ya existe y solo se
muestra en modo `-ProyectoNuevo`, como en la 002.

## Interfaz

Sin interfaz nueva: textos en la documentación y en el
mensaje/checklist ya existentes. La guía del token solo
describe pantallas de GitHub y de Windows; no se ejecuta
ningún paso con un token real en la verificación.

## Decisiones (con su alternativa descartada)

- **D1. Numeración por regla + foto, no por número fijo.** Cada
  sitio lleva «siguiente número libre» primero y la foto
  001/002 (+esta 003 al publicarse) como ejemplo fechado.
  Descartado: fijar «empezad en la 003» en el texto —en las
  copias publicadas esa carpeta ya vendrá heredada y sería
  una colisión inducida por el propio manual—.
- **D2. Ocho peticiones (6+2), sin fase constitution.** Estado
  y cambio comparten el bloque de validate como variantes de
  una línea. Descartado: ocho bloques iguales —alarga §4 sin
  que estado/cambio necesiten prompt completo— y pedir
  «constitution» como fase —su cuerpo es plantilla a adaptar,
  no un paso del flujo—.
- **D3. `specs/README.md` calificado en la misma frase.**
  Cada `/sdd-*` lleva «En OpenCode» o la remisión a §4 en su
  propia frase. Descartado: una nota general al principio
  («en Claude no aplican») —el grep por aparición de la spec
  exige calificativo por mención, no por documento—.
- **D4. Nota MCP única en §7.** Sustituye al bullet genérico
  actual; checklist solo remite. Descartado: duplicarla en la
  checklist —dos textos que divergirían— y desactivar MCP
  locales en rojo —reabriría el reparto de la 001—.
- **D5. Token: un año + todos los repos, solo lectura.**
  Una sola opción verificable por grep. Descartado:
  «repositorios elegidos» —quien empieza puede no tener aún
  ningún remoto y tropezaría al crear el token— y caducidad
  corta sin fecha —inverificable y se olvida renovar—.
- **D6. `data/` avisa solo con archivos dentro.** Si no hay
  nada que ignorar, no hay aviso; si los hay y la línea sigue
  activa, falla nombrándola. Descartado: fallar siempre que
  exista la línea `data/` —obligaría a tocar `.gitignore` en
  proyectos donde `data/` no se usa— y avisar solo con la
  advertencia en comentario —la advertencia ya existe en la
  plantilla y no detectaría el despiste real—.
- **D7. Orden de bloques del verificador el último.** Los
  textos (T1–T3) van antes que el código (T4): así el modo por
  defecto sigue en verde en cada commit y el rojo de T4 es
  solo la discrepancia 11→13 medida en temporal, nunca la
  puerta de Base en rojo.

## Estrategia de verificación

Puerta de Base: el verificador por defecto (EXIT=0). El
`node --test` del ejemplo de la 002 no se usa aquí porque esta
spec no toca el ejemplo; `opencode mcp list` solo se cita como
evidencia de que la nota RF-3 no promete conexión, no como
puerta nueva.

1. Base: invocación por defecto canónica → código 0,
   «Resultado: sin fallos», con títulos heredados presentes.
2. Greps RF-1/RF-2 antes (rojo) y después: textos viejos de
   numeración en los seis sitios a corregir; `(5 minutos)` en
   la introducción; `/sdd-` sin calificar en `specs/README.md`
   (pasos 2–4, aparición a aparición); en `CLAUDE.md`:
   «Flujo SDD: `/sdd-spec`», `.agents/skills`, `/mcps` como
   instrucción. Después: cero en todos, y presencia de la
   regla de numeración y de `.claude/skills`/`.mcp.json`.
3. Temporal: crear con `nuevo-proyecto.ps1 -Destino <temp>`
   (fuera de Base). Con el verificador *actual* (antes de T4),
   `-ProyectoNuevo` debe dar código 1 con 11 fallos nombrados;
   tras T4, 13 (los dos títulos nuevos) y ningún aviso `data/`
   sin carpeta con archivos. Tras rellenar solo lo exigido
   (todos los títulos, campos, línea-ejemplo fuera en ambos),
   código 0. Con `data/` + archivo ficticio creado solo en el
   temporal y la línea aún activa: código 1 con el detalle
   `data/`; quitando la línea en el temporal: código 0.
   Borrar el temporal al terminar.
4. MCP/token como texto: posiciones en §7 (comprobar-entorno
   antes que abrir/seguir dentro de la nota), `"enabled": true`
   intacto en `opencode.json`, y en §4 los cuatro pasos del
   token en orden con «1 año», «todos los repositorios», los
   cuatro permisos de lectura por nombre y cero `tu-token`.
5. Git en el punto de parada: árbol limpio, commits locales
   por encima del HEAD registrado al empezar T5, `origin/main`
   sin moverse, sin etiqueta nueva; informe y parada sin
   publicar.

## Riesgos

- **Grep de `specs/README.md` limpio solo en apariencia**: las
  frases se parten en líneas (wrap del archivo) y un grep por
  línea puede no ver el calificativo en la misma frase.
  Mitigación: la comprobación lee cada aparición de `/sdd-`
  con su frase completa, no solo su línea física (T1/T5).
- **`-ProyectoNuevo` que rompa la Base o infle el conteo**: si
  los dos títulos nuevos se añadieran al bucle genérico de
  títulos, el README (sin marcador) no contaría o la
  constitución contaría dos veces. Mitigación: chequeos
  separados de línea exacta (D5/pseudocódigo) y conteo fijado
  11→13 verificado en temporal antes y después (T4).
- **`CLAUDE.md` corregido a medias**: quitar el flujo viejo
  pero dejar `.agents/skills` o `/mcps` seguiría mintiendo en
  Claude. Mitigación: la comprobación de T1 exige cero de las
  tres cadenas viejas en `CLAUDE.md`, no solo la del flujo.
- **Token: pasos que inviten al despiste**: un marcador
  `<tu-token>` en un comando llevaría el valor real al chat o
  al repo. Mitigación: la guía no contiene ningún marcador ni
  comando con valor (D5) y el grep `tu-token` es criterio de
  cierre, no orientación.
- **Foto de numeración que caduque en silencio**: al publicar
  la 003, el ejemplo «primera libre» de las copias pasa a ser
  la 004. Mitigación: la regla va al frente en todos los
  sitios y la foto va fechada como foto (D1), sin presentar
  la 003 como carpeta a crear en copias publicadas.

## Cobertura RF → tareas

| RF | Tareas | Verificación principal |
|---|---|---|
| RF-1 | T1, T5 | Grep en los 6 sitios corregidos + `planner.md` conforme |
| RF-2 | T1, T5 | Ruta en checklist/§4; 8 peticiones; greps en `specs/README.md` y `CLAUDE.md` |
| RF-3 | T2, T5 | Orden de la nota §7; `enabled: true` intacto |
| RF-4 | T3, T5 | Guía §4 a–d por grep; cero marcadores de valor |
| RF-5 | T4, T5 | Temporal: 11→13 fallos, aviso `data/`, 0 tras rellenar/retirar |

Commits locales previstos (tras la confirmación de permisos de
la 001; sin trailers; sin push ni etiqueta):

1. `docs: numeración y ruta única con fases en Claude` (T1)
2. `docs: nota MCP amable de primer arranque` (T2)
3. `docs: guía paso a paso del token de GitHub` (T3)
4. `feat: títulos heredados y aviso data en ProyectoNuevo` (T4)
5. `docs: memoria de cierre de la 003` (T5, solo si `MEMORY.md`
   cambia al verificar)
