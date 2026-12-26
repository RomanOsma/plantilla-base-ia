# Spec 005 — Harness para Base: doble revisión zona fría, lector, incidente, cajas frágiles
Estado: borrador

## Contexto y objetivo
El proyecto necesita un harness que documente y gestione casos de uso específicos (doble revisión en zona fría con lector, control de incidencias, cajas frágiles) siguiendo la plantilla SDD, con requisitos funcionales en formato EARS y requisitos no funcionales que aseguren que la memoria en capas y la verificación se cumplan sin sobrecargar el contexto inicial.

## Usuarios
- **Mantenedor de la plantilla**: principiante que necesita entender cómo se registran decisiones y casos límite en la memoria escalable.
- **Agentes del flujo SDD**: requieren recuperar solo el contexto útil para su tarea sin cargar toda la memoria.
- **Revisores**: deben poder validar que la spec cubre todos los RF y RNF y que el contexto inicial cumple los límites de líneas.

## Historias de usuario
- HU-1. Como mantenedor, quiero que la spec del caso 005 quede en `specs/005-harness-para-base/spec.md` con RF y casos límite claros, para que el equipo la use como ejemplo de aplicación de la memoria en capas.
- HU-2. Como agente que inicia una sesión, quiero que el contexto inicial (resumen + índice) tenga máximo 50 líneas visibles, para no cargar información irrelevante.
- HU-3. Como revisor, quiero que cada apunte del caso 005 tenga todos sus campos (asunto, decisión, por qué, alternativa, fecha local, estado) y que no haya secretos ni datos personales, para validar la trazabilidad.

## Definiciones
- **Resumen inicial**: máximo 30 líneas visibles no vacías que forman parte del contexto inicial.
- **Índice de áreas**: máximo 20 líneas visibles no vacías que apuntan a áreas, no a apuntes.
- **Área**: tema amplio que agrupa datos afines (producto, técnica, errores, proceso).
- **Decisión importante**: afecta producto, funciones, tiempo, coste, seguridad o datos; es difícil o cara de revertir; fija regla para decisiones futuras.
- **Decisión registrada**: apunte permanente con qué se decidió, por qué, qué alternativa se descartó, fecha local `AAAA-MM-DD` y estado (vigente o sustituida).
- **Vigente / sustituida**: vigente manda hoy; sustituida se conserva para trazabilidad, pero no se presenta como vigente.
- **Conflicto entre vigentes**: dos apuntes vigentes incompatibles sin claridad de cuál manda.
- **Relevante**: apunte de un área cuyo tema coincide con la tarea y trata los objetos o términos clave de esa tarea.
- **Índice al día**: todo apunte vigente es alcanzable desde su área, sin apuntes huérfanos; se actualiza en el mismo cambio que crea o modifica el apunte.
- **Duplicado**: decisión, hecho o error repetido con mismo efecto práctico; se marca como copia con referencia al que manda, no se borra.
- **Corpus de medida**: conjunto ficticio de decisiones, hechos y errores inventados, sin datos reales, usado para medir.

## Requisitos funcionales (EARS)
- **RF-1**: CUANDO empiece una sesión, EL SISTEMA cargará solo el contexto inicial —resumen y el índice de áreas (máximo 20 líneas, que apuntan a áreas y no a apuntes), máximo 50 líneas en total— sin cargar los índices de un área (listas dentro del detalle de cada área) ni el detalle.
- **RF-2**: CUANDO se tome una decisión importante, EL SISTEMA la dejará registrada con su asunto, qué se decidió, por qué, qué alternativa se descartó, su fecha local `AAAA-MM-DD` y su estado (vigente o sustituida), sin incluir secretos ni datos personales.
- **RF-3**: CUANDO una tarea necesite contexto, EL SISTEMA recuperará solo los apuntes relevantes, decididos por el agente ejecutor según la definición, abriendo solo las áreas que el índice relacione con la tarea. Si la información está repartida en varias áreas, abrirá todas las áreas relevantes.
- **RF-4**: SI una pregunta no tiene respuesta en la memoria, ENTONCES EL SISTEMA dirá que no consta, en vez de inventar una respuesta.
- **RF-5**: CUANDO una decisión nueva reemplace a una anterior, EL SISTEMA marcará la anterior como sustituida y la nueva como vigente, conservando ambas. SI dos apuntes vigentes se contradicen sin que quede claro cuál manda, EL SISTEMA marcará el conflicto y avisará a la persona que mantiene la plantilla.
- **RF-6**: MIENTRAS la memoria crezca, EL SISTEMA mantendrá el índice al día en el mismo cambio de cada apunte, deduplicará según la definición y conservará el contexto inicial dentro de su límite, agrupando áreas si el número de áreas supera 20, para mantener el índice en su tope de 20 líneas.
- **RF-7**: SI un proyecto no tiene todavía memoria previa ni decisiones registradas, ENTONCES EL SISTEMA funcionará solo con la memoria breve curada actual, sin exigir migración ni capas.
- **RF-8**: CUANDO se migre una memoria previa a capas, EL SISTEMA conservará toda la información vigente y marcará la obsoleta como tal, realizando inventario apunte a apunte, clasificación por la persona mantenedora y visto bueno del reviewer antes de archivar el resumen antiguo.
- **RF-9**: CUANDO se ejecute la medida de HU-4, EL SISTEMA aplicará las mismas 10 preguntas, con la misma redacción, a dos condiciones con accesos distintos y presupuesto idéntico: en «curada», solo el resumen curado de medida de máximo 50 líneas; en «capas», resumen inicial más índice de áreas más abrir detalle de áreas bajo demanda. Nadie consulta fuentes externas ni la respuesta esperada; abrir o buscar en un material cuenta como un paso, con máximo 3 pasos por pregunta y el mismo tiempo total por condición, medido durante cada condición y anotado en el acta al finalizar la condición. Cada condición la responde en una sesión nueva el mismo tipo de agente, con el mismo modelo y el mismo enunciado, sin ver las respuestas de la otra condición. Se anota cada respuesta tal cual.
- **RF-10**: CUANDO la medida termine, EL SISTEMA dejará registrado el veredicto según los umbrales del criterio de medida. La diferencia que cuenta es la neta: total de «capas» menos total de «curada». Solo si el reviewer clasifica al menos 3 fallos de «capas» como «no encontrar pese a existir el dato» se recomendará evaluar en una spec futura una búsqueda semántica opcional.
- **RF-11**: MIENTRAS se ejecute la medida, EL SISTEMA exigirá separación de papeles verificable: responde un agente planner o implementer, nunca el reviewer; construye los resúmenes un agente curador en sesión nueva, distinta de las que responden y puntúan, y que no responde ni puntúa; ese agente solo puede leer el corpus congelado (`medida/corpus/areas/*.md` y su MANIFEST), nunca `corpus-esperado/` ni `preguntas.md`, ni el **enunciado** (el conjunto único de 10 preguntas P1‑P10 definido en el plan `plan.md` y creado por el reviewer antes de iniciar la medida, guardado en `sesiones/enunciado.md`), que le queda prohibido mientras construye los resúmenes; una vez finalizada la construcción de los resúmenes y tras el visto bueno de la persona mantenedora, el enunciado queda disponible para su uso en la generación de preguntas; `preguntas.md` y `corpus-esperado/` dejan de estar prohibidos para el curador solo tras la revisión y el visto bueno de la persona mantenedora sobre los resúmenes congelados con hash; aplica la regla fija de construcción ya fijada en `plan.md`, que determina el orden, los pasos permitidos y el material permitido para construir los resúmenes; la persona mantenedora revisa los resúmenes y da el visto bueno antes de congelarlos con hash; puntúa el reviewer con las respuestas anonimizadas como A y B, sin saber qué condición es cada acta hasta haber puntuado y firmado ambas. La correspondencia A/B y el orden de ejecución, elegidos al azar, los guarda la persona mantenedora en sobre cerrado o archivo protegido y solo se abre tras firmar las puntuaciones. Al caer la anonimización, el reviewer clasifica cada fallo y la persona mantenedora revisa el acta final.
- **RF-12**: SI llega un secreto o un dato personal a la memoria, ENTONCES EL SISTEMA no lo guardará, avisará a la persona indicando solo el tipo de dato sin repetir su valor, y no lo anotará en ningún apunte, resumen ni acta, aunque lo pida una tarea.

## Requisitos no funcionales (RNF)
- **RNF-1**: El coste de la capa básica es cero: nada de lo exigido requiere contratar ni pagar servicios, ni mantener infraestructura.
- **RNF-2**: El arranque desde cero cuesta como máximo 3 minutos. Medida: 3 arranques en frío, con la aplicación cerrada, en el equipo habitual de la persona mantenedora, anotado en el acta con su sistema operativo y su memoria. Pasa si la mediana de los 3 arranques es ≤ 3 min.
- **RNF-3**: Sin servicios externos ni instalación obligatoria para el caso básico. Cualquier búsqueda más avanzada será opcional: sin ella se sigue trabajando con el índice y la lectura por área.
- **RNF-4**: Compatibilidad con lo que ya hay: agentes y flujo SDD actuales siguen igual, y nada contradice la constitución del proyecto.
- **RNF-5**: Todo genérico y sin datos reales ni secretos en el repo; textos en español sencillo y nombres de código y rutas en inglés.
- **RNF-6**: Contexto inicial acotado en líneas visibles no vacías: máximo 50 en total, con el resumen en máximo 30 y el índice de áreas en máximo 20, aunque el detalle guardado sea mucho mayor. Al crecer el número de áreas se agrupan, no se supera el total.

## Casos límite
- **Deduplicación**: si un apunte se repite con el mismo efecto práctico, se marca como copia con referencia al que manda; no se borra el original ni se duplica en el índice.
- **Fecha local AAAA-MM-DD**: la fecha de una decisión registrada siempre se anota en el formato local `AAAA-MM-DD`; nunca se convierte desde UTC para obtener el día.
- **Secreto o dato personal**: si llega un secreto o dato personal a la memoria, no se guarda, se avisa indicando solo el tipo de dato sin repetir su valor, y no se anota en ningún apunte, resumen ni acta.
- **Índice desactualizado**: si el índice no coincide con los detalles vigentes (apunta a un detalle inexistente o a un área equivocada), quien lo detecte avisa y mueve o retira la entrada en ese mismo cambio, dejando el índice al día.
- **Memoria crece sin control**: si índice o detalle se llenan de repetidos, se deduplica sin perder decisiones vigentes (RF-6).
- **Decisiones contradictorias**: si dos vigentes se contradicen, no se presentan ambas como vigentes: decide la persona mantenedora (RF-5).
- **Proyecto sin memoria previa**: funciona solo con la memoria breve (RF-7).
- **Resumen desactualizado frente al detalle**: si difieren, manda el detalle vigente, se avisa de la diferencia y se corrige el resumen (RF-6).

## Decisiones cerradas
- **D1**: El caso 005 es un ejemplo de aplicación de la memoria en capas, no una especificación nueva numerada; los apuntes product-005 y technical-005 se registran como decisiones y hechos en la memoria de Base bajo `MEMORY.md` y el índice de áreas de la 004. Descartado: crear una spec 005 numerada aparte que duplique la 004.
- **D2**: Una tarea cada vez, tests en rojo primero. Descartado: escribir código y test a la vez —rompe la regla SDD de este proyecto—.
- **D3**: Fecha local siempre en formato `AAAA-MM-DD`. Descartado: usar hora local sin formato fijo —pierde trazabilidad entre sesiones—.

## Verificación mínima (criterios de finalización)
- RF-1 y RNF-6: en sesión nueva se cuenta las líneas iniciales cargadas: ≤ 50, resumen ≤ 30 e índice ≤ 20, sin detalle abierto.
- RF-2, RF-5 y RF-6: se revisan las decisiones registradas (campos, fecha local y estado), un caso de sustitución, un conflicto si lo hay y reglas de deduplicación e índice al día.
- RF-3 y RF-4: con P1‑P10 y una pregunta ausente, se comprueban áreas abiertas, trazas y «no consta».
- RF-7: en un proyecto vacío sin memoria previa se trabaja solo con el resumen breve.
- RF-8: solo si hay memoria previa, inventario apunte a apunte firmado por la persona mantenedora y comprobado por el reviewer; si no la hay, inventario vacío expreso.
- RF-9 a RF-11: el acta muestra hashes previos, sesiones nuevas, accesos y pasos por condición, correspondencia A/B abierta tras firmar, rúbrica y clasificación de fallos.
- RF-11 (agente curador): sesión nueva y distinta de las que responden y puntúan; lectura limitada al corpus congelado (`medida/corpus/areas/*.md` y su MANIFEST), sin `corpus-esperado/` ni `preguntas.md`; regla fija del plan aplicada; y visto bueno de la persona mantenedora antes de congelar con hash.
- RF-12: se introduce una frase secreta ficticia de prueba y se comprueba que no queda guardada en memoria ni acta y que el aviso no repite su valor.
- RNF-1: lista de servicios e infraestructura: cero.
- RNF-2: las 3 mediciones de arranque con su mediana.
- RNF-3: sin búsqueda avanzada disponible, el trabajo básico con índice sigue funcionando.
- RNF-4: el comando de verificación de «Comandos útiles» de `AGENTS.md` pasa sin regresiones.
- RNF-5: revisión de textos: español sencillo, sin datos reales ni secretos.

## Dudas abiertas
- [NECESITA ACLARACIÓN] Ninguna duda bloquea: si surge una, escríbela aquí con el formato `[NECESITA ACLARACIÓN]` y para hasta resolverla con la persona.