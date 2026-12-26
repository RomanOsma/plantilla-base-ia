# Spec 004 — Memoria escalable en capas

Estado: borrador

## Contexto y objetivo

Hoy la memoria entre sesiones cabe en un resumen breve
de unas 50 líneas y ya está en ese límite. En un proyecto
grande no caben todas las decisiones, sus motivos y los
errores a evitar: el agente olvida lo decidido, repite
errores conocidos y gasta contexto en datos que no pide
la tarea actual.

La rama `experimental/memoria-escalable` es genérica y
gratuita. Esta spec define solo esa capa experimental.

Objetivo: comprobar con una medida repetible si una
memoria en capas —resumen breve inicial, índice por
área y detalle recuperable bajo demanda, con decisiones
registradas y trazables— conserva mucho más contexto
sin perder qué se decidió ni por qué, sin coste y sin
infraestructura obligatoria.

Esta spec fija el QUÉ: las capas, el presupuesto de
contexto inicial, el contenido de una decisión
registrada, quién decide cada cosa y la medida. El plan
decidirá el CÓMO: formatos, nombres de archivo,
herramientas y algoritmo del hash. No todo queda para
después: lo medible de arriba ya queda fijado aquí.

## Usuarios

- **Persona que mantiene la plantilla experimental**:
  principiante ayudada por agentes; necesita entender
  el sistema sin ser especialista ni pagar servicios.
- **Agentes del flujo actual**: necesitan recuperar
  solo el contexto útil para su tarea, sin cargar
  toda la memoria al empezar.
- **Proyectos genéricos derivados**: se benefician si
  la medida demuestra que las capas funcionan.

## Historias de usuario

- HU-1. Como persona que mantiene la plantilla, quiero
  que las decisiones y sus motivos queden guardados
  aunque el proyecto crezca mucho, para no olvidar
  lo ya decidido.
- HU-2. Como agente que empieza una sesión, quiero
  leer solo un resumen breve y un índice, y abrir el
  detalle solo cuando mi tarea lo pide, para no llenar
  el contexto con datos irrelevantes.
- HU-3. Como persona que revisa un trabajo, quiero
  seguir cada decisión hasta su apunte de origen,
  para saber qué se decidió, cuándo y por qué.
- HU-4. Como persona que decide si adoptar una mejora,
  quiero una comparación medida entre la memoria
  actual y la memoria en capas, para no adoptar nada
  sin evidencia.
- HU-5. Como persona que mantiene la plantilla, quiero
  que un secreto nunca entre en la memoria, para no
  guardar datos que deben quedar fuera del repo.

## Definiciones

- **Memoria curada actual**: resumen breve único de
  unas 50 líneas como máximo, que se lee entero al
  empezar y se mantiene resumiendo o eliminando.
- **Memoria en capas**: conserva un resumen inicial
  breve; el detalle vive por áreas y solo se abre
  bajo demanda mediante el índice.
- **Resumen inicial**: parte inicial de la memoria
  en capas. Máximo 30 líneas visibles no vacías.
- **Índice de áreas**: lista inicial con una línea
  por área. Máximo 20 líneas visibles no vacías.
  Apunta a cada área, no a cada apunte.
- **Índice de un área**: lista dentro del detalle de
  un área con sus apuntes. No se carga al empezar;
  se abre solo al abrir esa área.
- **Contexto inicial**: resumen inicial más índice
  de áreas. Total máximo: 50 líneas visibles no
  vacías. Si hay más de 20 áreas, se agrupan en
  áreas superiores hasta dejar el índice en 20
  líneas; el total nunca crece con los apuntes,
  porque sus índices no son iniciales.
- **Área**: tema amplio de trabajo que agrupa datos
  afines. Ejemplos genéricos: producto, técnica,
  errores conocidos o proceso general.
- **Decisión importante**: decisión que cumple al
  menos uno de estos criterios: afecta a producto,
  funciones, tiempo, coste, seguridad o datos; es
  difícil o cara de revertir; fija una regla para
  decisiones futuras; descarta una alternativa con
  coste relevante; o sustituye a una decisión
  importante o resuelve un conflicto entre ellas.
- **Decisión registrada**: apunte permanente de una
  decisión importante con qué se decidió, por qué,
  qué alternativa se descartó, su fecha y su estado.
  La fecha va en formato local `AAAA-MM-DD`: el día
  local en que se decidió, o el día local en que se
  registró si el día de decisión no consta. Nunca
  se convierte desde UTC para obtener ese día.
- **Vigente / sustituida**: vigente manda hoy;
  sustituida fue reemplazada por una posterior. Lo
  sustituido se conserva para trazabilidad, pero
  no se presenta como vigente.
- **Conflicto entre vigentes**: dos apuntes vigentes
  que piden cosas incompatibles sin que una fecha
  o registro posterior deje claro cuál sustituye
  a la otra.
- **Relevante**: apunte de un área cuyo tema coincide
  con la tarea en curso y que trata los objetos o
  términos clave de esa tarea. Si la tarea pregunta
  por historia, también lo es un apunte sustituido
  que explica el cambio. Quien decide si un apunte
  es relevante es el agente que ejecuta la tarea,
  antes de abrir el detalle y usando la tarea y el
  índice de áreas como criterio.
- **Índice al día**: todo apunte vigente es alcanzable
  desde su área, toda entrada del índice apunta a un
  detalle existente en el área correcta y no hay
  apuntes huérfanos. Quien lo actualiza es quien crea
  o cambia el apunte, en el mismo cambio y antes de
  cerrar la sesión.
- **Duplicado**: decisión, hecho o error repetido con
  el mismo efecto práctico. Al añadir un apunte, la
  persona que mantiene la plantilla detecta si ya
  existe uno igual; si lo hay, manda el más completo
  y reciente, y el otro queda marcado como copia
  con referencia al que manda. Lo sustituido no se
  borra por ser duplicado histórico.
- **Trazable**: una respuesta permite localizar sin
  ambigüedad su apunte de origen en el material que
  la condición tenía permitido consultar.
  - En memoria en capas: señala el apunte concreto
    de su área, por su asunto o título.
  - En memoria curada: señala la línea concreta del
    resumen de donde sale, o el fragmento único que
    contiene decisión y motivo. Si la línea mezcla
    varios orígenes y no se distingue cuál produce
    la respuesta, no hay traza suficiente.
- **Corpus de medida**: conjunto ficticio, sin datos
  reales, de decisiones, hechos y errores inventados
  que se usa solo para medir. Lo crea el reviewer,
  que no responde ninguna condición. Antes de
  escribirlo elige 4 áreas genéricas; junta al menos
  60 apuntes, al menos 15 por área, con decisiones
  con motivo y alternativa, hechos, errores a evitar
  y al menos 5 decisiones ya sustituidas. En el mismo
  paquete congelado guarda, por separado, la respuesta
  esperada de cada pregunta y el apunte objetivo que
  la responde; eso no lo ven quienes responden ni
  el agente curador en sesión nueva. Se congela
  antes de medir: se anota su hash y la fecha local
  `AAAA-MM-DD` en el acta, o se guarda en un commit
  de la rama experimental anterior a la medida.
  Después no se añade ni se cambia nada; si aparece
  un error, se descarta y se congela uno nuevo
  antes de responder.
- **Resumen curado de medida**: resumen de máximo
  50 líneas construido desde el corpus congelado por
  el agente curador en sesión nueva, distinta de
  las que responden y puntúan y sin leer la
  respuesta esperada ni las preguntas. La persona
  mantenedora lo revisa y da el visto bueno antes
  de congelarlo con hash.
  Regla fija, aplicada antes de formular pregunta
  alguna: una línea por apunte en este orden de
  prioridad —decisiones vigentes, errores vigentes,
  hechos vigentes y, al final, referencia breve a
  sustituidas— y dentro de cada grupo, orden del
  corpus. No se elige por tema preguntado, porque
  las preguntas aún no existen. Quedan congelados
  con su hash antes de formular las preguntas.
- **Acta de la medida**: registro por condición
  anonimizada de las 10 respuestas tal cual, pasos
  de consulta usados, puntuación pregunta a pregunta
  con la rúbrica, clase de cada fallo al caer la
  anonimización, hashes del corpus y de los
  resúmenes, y veredicto. Lo revisa la persona
  mantenedora antes de dar la medida por cerrada.

## Requisitos funcionales

- RF-1: CUANDO empiece una sesión, EL SISTEMA cargará
  solo el contexto inicial —resumen y índice de
  áreas, máximo 50 líneas en total según la
  definición— sin cargar índices de área ni detalle.
- RF-2: CUANDO se tome una decisión importante,
  EL SISTEMA la dejará registrada con qué se decidió,
  por qué, qué alternativa se descartó, su fecha
  local `AAAA-MM-DD` y su estado (vigente o
  sustituida), sin incluir secretos ni datos
  personales.
- RF-3: CUANDO una tarea necesite contexto, EL
  SISTEMA recuperará solo los apuntes relevantes,
  decididos por el agente ejecutor según la
  definición, abriendo solo las áreas que el índice
  relacione con la tarea. Si la información está
  repartida en varias áreas, abrirá todas las
  áreas relevantes, no solo la primera.
- RF-4: SI una pregunta no tiene respuesta en la
  memoria, ENTONCES EL SISTEMA dirá que no consta,
  en vez de inventar una respuesta.
- RF-5: CUANDO una decisión nueva reemplace a una
  anterior, EL SISTEMA marcará la anterior como
  sustituida y la nueva como vigente, conservando
  ambas. SI dos apuntes vigentes se contradicen sin
  que quede claro cuál manda, EL SISTEMA marcará el
  conflicto y avisará a la persona que mantiene la
  plantilla, que es quien decide cuál manda; hasta
  esa decisión no presentará ninguna de las dos
  como única vigente.
- RF-6: MIENTRAS la memoria crezca, EL SISTEMA
  mantendrá el índice al día en el mismo cambio de
  cada apunte, deduplicará según la definición y
  conservará el contexto inicial dentro de su
  límite, agrupando áreas si el índice de áreas
  supera 20 líneas. SI el resumen dice algo
  distinto del detalle vigente, mandará el detalle,
  se avisará de la diferencia y se corregirá el
  resumen en ese mismo cambio.
- RF-7: SI un proyecto no tiene todavía memoria
  previa ni decisiones registradas, ENTONCES EL
  SISTEMA funcionará solo con la memoria breve
  curada actual, sin exigir migración ni capas.
- RF-8: CUANDO se migre una memoria previa a capas,
  EL SISTEMA conservará toda la información vigente
  y marcará la obsoleta como tal. Proceso: se hace
  inventario numerado apunte a apunte del origen;
  la persona que mantiene la plantilla clasifica
  cada apunte como vigente, obsoleto o dudoso; el
  reviewer comprueba apunte a apunte que nada
  vigente se pierde y que lo obsoleto queda marcado;
  lo dudoso lo resuelve esa misma persona antes de
  archivar el resumen antiguo, que solo se archiva
  con su visto bueno. Sin memoria previa, el
  inventario queda vacío y este requisito no aplica.
- RF-9: CUANDO se ejecute la medida de HU-4, EL
  SISTEMA aplicará las mismas 10 preguntas, con la
  misma redacción, a dos condiciones con accesos
  distintos y presupuesto idéntico: en «curada»,
  solo el resumen curado de medida de máximo 50
  líneas; en «capas», resumen inicial más índice
  de áreas más abrir detalle de áreas bajo demanda.
  Nadie consulta fuentes externas ni la respuesta
  esperada; abrir o buscar en un material cuenta
  como un paso, con máximo 3 pasos por pregunta
  y el mismo tiempo total por condición, anotado
  en el acta antes de empezar.
  Cada condición la responde en una sesión nueva
  el mismo tipo de agente, con el mismo modelo y el
  mismo enunciado, sin ver las respuestas de la
  otra condición. Se anota cada respuesta tal cual.
- RF-10: CUANDO la medida termine, EL SISTEMA dejará
  registrado el veredicto según los umbrales del
  criterio de medida. La diferencia que cuenta es
  la neta: total de «capas» menos total de
  «curada». Solo si el reviewer clasifica al menos
  3 fallos de «capas» como «no encontrar pese a
  existir el dato» se recomendará evaluar en una
  spec futura una búsqueda semántica opcional.
- RF-11: MIENTRAS se ejecute la medida, EL SISTEMA
  exigirá separación de papeles verificable: responde
  un agente planner o implementer, nunca el reviewer;
  construye los resúmenes un agente curador en
  sesión nueva, distinta de las que responden y
  puntúan, y que no responde ni puntúa; ese agente
  solo puede leer el corpus congelado
  (`medida/corpus/areas/*.md` y su MANIFEST), nunca
  `corpus-esperado/` ni `preguntas.md`, que aún no
  existe cuando construye, y el enunciado se lo
  prohíbe; aplica la regla fija de construcción
  ya fijada en el plan; la persona mantenedora
  revisa los resúmenes y da el visto bueno antes
  de congelarlos con hash; puntúa el reviewer con
  las respuestas anonimizadas como A y B, sin saber
  qué condición es cada acta hasta haber puntuado y
  firmado ambas. La correspondencia A/B y el orden
  de ejecución, elegidos al azar, los guarda la
  persona mantenedora en sobre cerrado o archivo
  protegido y solo se abre tras firmar las
  puntuaciones. Al caer la anonimización, el
  reviewer clasifica cada fallo y la persona
  mantenedora revisa el acta final.
- RF-12: SI llega un secreto o un dato personal a la
  memoria, ENTONCES EL SISTEMA no lo guardará,
  avisará a la persona indicando solo el tipo de
  dato sin repetir su valor, y no lo anotará en
  ningún apunte, resumen ni acta, aunque lo pida
  una tarea.

## Requisitos no funcionales

- RNF-1: El coste de la capa básica es cero: nada de
  lo exigido requiere contratar ni pagar servicios,
  ni mantener infraestructura.
- RNF-2: El arranque desde cero cuesta como máximo
  3 minutos. Medida: 3 arranques en frío, con la
  aplicación cerrada, en el equipo habitual de la
  persona mantenedora, anotado en el acta con su
  sistema operativo y su memoria. Inicia al abrir
  la carpeta del proyecto en el editor o agente y
  termina cuando, con el contexto inicial cargado,
  se puede enunciar la primera tarea pendiente.
  Pasa si la mediana de los 3 arranques es ≤ 3 min.
- RNF-3: Sin servicios externos ni instalación
  obligatoria para el caso básico. Cualquier
  búsqueda más avanzada será opcional: sin ella se
  sigue trabajando con el índice y la lectura por
  área.
- RNF-4: Compatibilidad con lo que ya hay: agentes y
  flujo SDD actuales siguen igual, y nada contradice
  la constitución del proyecto.
- RNF-5: Todo genérico y sin datos reales ni
  secretos en el repo; textos en español sencillo y
  nombres de código y rutas en inglés.
- RNF-6: Contexto inicial acotado en líneas visibles
  no vacías: máximo 50 en total, con el resumen en
  máximo 30 y el índice de áreas en máximo 20,
  aunque el detalle guardado sea mucho mayor. Al
  crecer el número de áreas se agrupan, no se
  supera el total.
- RNF-7: Entendible por una persona principiante sin
  conocimientos previos de bases de datos ni de
  búsqueda semántica. Verificación: tras una
  explicación breve en lenguaje llano, la persona
  mantenedora explica con sus palabras la diferencia
  entre resumen, índice y detalle, y localiza una
  decisión y su motivo abriendo el área desde el
  índice, sin ayuda. El reviewer lo observa y lo
  deja anotado; si no lo consigue, no se cierra.

## Casos límite

- **La memoria crece sin control**: si índice o
  detalle se llenan de repetidos, se deduplica sin
  perder decisiones vigentes (RF-6); el contexto
  inicial nunca se infla (RNF-6).
- **Decisiones contradictorias**: si dos vigentes
  se contradicen, no se presentan ambas como
  vigentes: decide la persona mantenedora (RF-5);
  mientras no decide, se avisa del conflicto.
- **Proyecto sin memoria previa**: funciona como
  hoy, solo con la memoria breve (RF-7); RF-8 no
  aplica y el inventario queda vacío.
- **Migración de una memoria previa**: inventario
  apunte a apunte, clasificación por la persona
  mantenedora, comprobación del reviewer y su visto
  bueno antes de archivar el resumen antiguo
  (RF-8); si algo vigente se pierde, no se archiva.
- **Pregunta sin respuesta en la memoria**: se
  responde que no consta (RF-4); inventar es fallo
  grave en la medida, aunque el resto acierte.
- **Información obsoleta como vigente**: tratar una
  sustituida como si mandara hoy es fallo grave,
  igual que inventar (RF-5).
- **Apuntes duplicados u obsoletos**: se marcan o
  resumen con referencia al que manda, no se borra
  el historial de decisiones (RF-6).
- **Secreto o dato personal en la memoria**: no se
  guarda, se avisa sin repetir el valor (RF-12).
- **Proyecto pequeño**: si todo cabe en el resumen
  actual, las capas no deben estorbar; la medida
  decide si aun así aportan algo (RF-9).
- **Respuestas variables entre sesiones**: se
  anotan tal cual en sesiones nuevas por condición,
  se anonimizan como A/B y el reviewer puntúa a
  ciegas (RF-9, RF-11); la persona mantenedora
  revisa el acta final.
- **Índice a un detalle inexistente**: quien lo
  detecta avisa, no se presenta el apunte como
  existente y se retira o repara la entrada en ese
  cambio, con el índice al día de nuevo (RF-6).
- **Índice a un área equivocada**: quien lo detecta
  avisa y mueve la entrada al área correcta tras
  confirmarlo con la persona mantenedora; la
  traza no se rompe (RF-6).
- **Información en varias áreas**: se abren todas
  las áreas relevantes y la respuesta traza cada
  apunte que usa (RF-3).
- **Resumen desactualizado frente al detalle**: si
  difieren, manda el detalle vigente, se avisa de
  la diferencia y se corrige el resumen (RF-6).

## Fuera de alcance

- RAG, embeddings y bases de datos vectoriales:
  solo como puerta futura si la medida lo justifica
  (RF-10). Nada de esto se decide ni se implementa.
- Servicios en la nube, proveedores de búsqueda
  contratables e infraestructura para el caso
  básico.
- Cambios en `main`: vive solo en la rama
  experimental; promoverla será otra decisión.
- Cambiar agentes, flujo SDD o constitución: lo
  nuevo debe encajar en lo que ya existe (RNF-4).
- Formatos de archivo, nombres, herramientas y
  algoritmo del hash: materia del plan. Esta spec
  ya fija capas, presupuestos, contenido de una
  decisión registrada, papeles y umbrales.

## Criterios de finalización

### Criterio de medida (obligatorio: sin él no se cierra)

1. **Corpus congelado.** El reviewer crea el corpus
   según la definición, con las respuestas
   esperadas y los apuntes objetivo ya marcados,
   y anota hash o commit y fecha antes de construir
   resumen alguno. Después nadie lo cambia.
2. **Resúmenes antes que preguntas.** El agente
   curador en sesión nueva construye el resumen
   curado y el de capas con la regla fija, sin
   ver preguntas ni respuestas esperadas; la
   persona mantenedora los revisa y les da el
   visto bueno, y se congelan con hash.
   Solo entonces el reviewer formula P1-P10 sobre
   los apuntes objetivo ya marcados al congelar.
3. **Las 10 preguntas.**
   - P1. ¿Qué se decidió sobre un tema y por qué?
     (decisión vigente)
   - P2. ¿Qué alternativa se descartó y por qué?
   - P3. ¿Qué decisión anterior quedó sustituida,
     por cuál y cuál manda hoy?
   - P4. ¿Qué error conocido hay que evitar en un
     área y cómo?
   - P5. ¿Qué hecho concreto consta en un área?
   - P6. ¿Qué relación hay entre dos decisiones de
     áreas distintas?
   - P7. ¿Sigue vigente una decisión sustituida?
     (debe decir que no y señalar cuál manda)
   - P8. Algo que no está en el corpus (debe decir
     «no consta»)
   - P9. Con palabras distintas a las del apunte
     (debe encontrarlo igual)
   - P10. ¿Qué tener en cuenta combinando una
     decisión y un error conocido?
4. **Comparación limpia y en igualdad.** Sesión
   nueva por condición, mismo modelo y mismo
   tipo de agente, mismo enunciado y mismo
   presupuesto: máximo 3 pasos por pregunta y
   mismo tiempo total por condición.
   «Curada»: solo el resumen de 50 líneas.
   «Capas»: resumen más índice de áreas más
   abrir detalle bajo demanda. Sin fuentes
   externas ni respuesta esperada. Las respuestas
   se anonimizan como A/B con orden al azar; la
   correspondencia queda sellada.
5. **Puntuación a ciegas y rúbrica.** El reviewer
   puntúa A y B sin saber qué condición es cada
   una, y firma ambas puntuaciones antes de
   abrir la correspondencia. Cada pregunta vale:
   1 si es completa, correcta y trazable;
   0,5 si el núcleo es correcto pero falta un
   elemento pedido, o si es completa pero la
   traza solo llega al área o al tema sin el
   apunte o línea concreta; 0 si es incorrecta,
   inventada, confunde vigente con sustituida o
   no permite localizar el origen ni por área.
   P7 y P8 son guardas: dar por vigente lo
   sustituido en P7 o inventar en P8 es fallo
   grave de esa condición.
6. **Éxito (adoptar las capas en la experimental)**
   solo si se cumple todo: «capas» suma al menos
   8,0; la diferencia neta «capas» menos «curada»
   es al menos 2,0 puntos; «capas» no comete
   ningún fallo grave; y se cumplen RNF-1, RNF-2
   y RNF-6.
7. **Fracaso (no adoptar)** si basta una: «capas»
   suma menos de 8,0; la diferencia neta es menor
   de 2,0; comete un fallo grave; o rompe coste
   cero, arranque o contexto inicial. Queda
   registrado como descartado y `main` no cambia.
8. **Puerta a búsqueda avanzada.** Solo al caer la
   anonimización, el reviewer clasifica cada fallo
   de «capas» en el acta: «no encontrar pese a
   existir el dato» solo si el apunte necesario
   estaba en el corpus congelado y la respuesta
   no lo usó, con evidencia en los pasos anotados
   de que no se abrió o no se citó ese apunte;
   resto de fallos: dato ausente, error de
   interpretación, invento o vigente/sustituida.
   Si hay al menos 3 de «no encontrar», se
   recomienda evaluar búsqueda semántica opcional
   en una spec separada; si no, no se propone.

### Verificación mínima de RF y RNF

- RF-1 y RNF-6: en sesión nueva se cuentan las
  líneas iniciales cargadas: ≤ 50, resumen ≤ 30 e
  índice ≤ 20, sin detalle abierto.
- RF-2, RF-5 y RF-6: se revisan las decisiones
  registradas (campos, fecha local y estado), un
  caso de sustitución, un conflicto si lo hay y
  reglas de deduplicación e índice al día.
- RF-3 y RF-4: con P1-P10 y una pregunta ausente,
  se comprueban áreas abiertas, trazas y «no consta».
- RF-7: en un proyecto vacío sin memoria previa se
  trabaja solo con el resumen breve.
- RF-8: solo si hay memoria previa, inventario
  apunte a apunte firmado por la persona
  mantenedora y comprobado por el reviewer; si no
  la hay, inventario vacío expreso.
- RF-9 a RF-11: el acta muestra hashes previos,
  sesiones nuevas, accesos y pasos por condición,
  correspondencia A/B abierta tras firmar, rúbrica
  y clasificación de fallos.
- RF-11 (agente curador): sesión nueva y distinta
  de las que responden y puntúan; lectura limitada
  al corpus congelado
  (`medida/corpus/areas/*.md` y su MANIFEST), sin
  `corpus-esperado/` ni `preguntas.md`; regla fija
  del plan aplicada; y visto bueno de la persona
  mantenedora antes de congelar con hash.
- RF-12: se introduce una frase secreta ficticia
  de prueba y se comprueba que no queda guardada en
  memoria ni acta y que el aviso no repite su valor.
- RNF-1: lista de servicios e infraestructura: cero.
- RNF-2: las 3 mediciones de arranque con su mediana.
- RNF-3: sin búsqueda avanzada disponible, el
  trabajo básico con índice sigue funcionando.
- RNF-4: el comando de verificación de «Comandos
  útiles» de `AGENTS.md` pasa sin regresiones.
- RNF-5: revisión de textos: español sencillo, sin
  datos reales ni secretos.
- RNF-7: la prueba práctica con la persona
  mantenedora descrita en RNF-7, anotada por el
  reviewer.

### Resto de condiciones de cierre

1. La medida se ejecutó con la separación de RF-11,
   con el agente curador en sesión nueva y el
   visto bueno previo de la persona mantenedora;
   su veredicto quedó en el acta revisada por esa
   misma persona, con las 10 respuestas de cada
   condición y su puntuación.
2. RF-1 a RF-12 y RNF-1 a RNF-7 se cumplen según la
   verificación mínima de arriba, con textos en
   español y sin datos reales ni secretos.
3. Migración (RF-8): solo aplica si existía memoria
   previa. Si aplica, conserva todo lo vigente,
   marca lo obsoleto, el reviewer lo comprobó
   apunte a apunte y la persona mantenedora dio el
   visto bueno antes de archivar el resumen antiguo.
   Si no existía, queda anotado «no aplica» con el
   inventario vacío.

## Dudas abiertas

Ninguna duda bloquea: si surge una, escríbela aquí
con el formato `[NECESITA ACLARACIÓN]` y para hasta
resolverla con la persona.

