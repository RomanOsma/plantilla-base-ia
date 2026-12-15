# Plan 004 — Memoria escalable en capas

Spec: `specs/004-memoria-escalable/spec.md` (aprobada).
Rama: `experimental/memoria-escalable`. `main` no se toca.
La adopción depende de la medida: sin veredicto
«adoptar», no hay migración ni memoria real en capas.

## Idea en una frase

La capa inicial sigue siendo corta (máx. 50 líneas
visibles no vacías). El detalle vive por áreas y solo
se abre bajo demanda. Un comprobador en PowerShell
vigila líneas, campos, índice y secretos. La medida
con corpus ficticio decide si se adopta.

## Archivos y responsabilidades

Medida (prueba, no se hereda a proyectos nuevos):

| Archivo | Responsabilidad |
|---|---|
| `specs/004-memoria-escalable/medida/corpus/areas/*.md` | Corpus ficticio: detalle por área (mismo formato que la memoria real). |
| `specs/004-memoria-escalable/medida/corpus/respuestas-esperadas.md` | Creado por el planner en archivo separado, apartado de las sesiones: respuesta esperada y apunte objetivo por pregunta. No lo ve quien responde (implementer); lo consulta el reviewer solo al puntuar. |
| `specs/004-memoria-escalable/medida/corpus/MANIFEST.txt` | Creado por el planner: hash SHA256 por archivo del corpus, ordenado por ruta. La congelación se acredita con el commit que introduce corpus y manifiesto. Corpus NEUTRO para ambas condiciones (información compacta y localizable + información repartida entre áreas). |
| `specs/004-memoria-escalable/medida/resumenes/curada-50.md`, `resumen-30.md`, `indice-20.md` | Construidos por el agente curador en sesión nueva (contexto limpio; no el planner que creó el corpus ni el reviewer que puntúa; sesión distinta de las que responden en T5), solo leyendo `corpus/areas/*.md` y su `MANIFEST.txt` (nunca `corpus-esperado/` ni `preguntas.md`) y aplicando la regla fija de abajo. Resumen curado (≤50, una línea por apunte), resumen de capas (≤30) e índice de áreas (≤20, una línea por área). La persona mantenedora los revisa y da el visto bueno **antes** de congelarlos con commit. |
| `specs/004-memoria-escalable/medida/resumenes/MANIFEST.txt` | Hash SHA256 de cada resumen, generado por el curador y congelado con commit tras el visto bueno de la mantenedora, antes de las preguntas. |
| `specs/004-memoria-escalable/medida/preguntas.md` | P1-P10 formuladas por el reviewer en texto y transcritas literalmente por el implementer, tras congelar resúmenes. |
| `specs/004-memoria-escalable/medida/sesiones/enunciado.md` | Enunciado único fijado por mantenedora y reviewer, transcrito por el implementer, con hueco para el material permitido. |
| `specs/004-memoria-escalable/medida/sesiones/curada/input/` | Solo el resumen curado (copia entregada a esa sesión). |
| `specs/004-memoria-escalable/medida/sesiones/capas/input/` | Solo resumen 30 + índice + áreas (copia entregada). |
| `specs/004-memoria-escalable/medida/sesiones/*/respuestas.md` | Responde el implementer (no el planner, autor del corpus, ni el agente curador de T3, en sesión distinta de la suya) en dos sesiones nuevas, una por condición, mismo modelo y enunciado; solo lee su `input/`, sin ver respuestas esperadas. Respuestas tal cual, pasos y traza, por sesión. |
| `specs/004-memoria-escalable/medida/actas/A.md` y `B.md` | Respuestas anonimizadas para puntuar a ciegas. |
| `specs/004-memoria-escalable/medida/actas/puntuacion-A.md`, `puntuacion-B.md` | Puntuación dictada por el reviewer en su respuesta de texto (nunca escribe archivos) y transcrita literalmente por el implementer, antes de desellar. |
| `specs/004-memoria-escalable/medida/actas/correspondencia.md` | A/B y orden al azar; sellada con hash antes de puntuar, y ese hash queda en el acta. |
| `specs/004-memoria-escalable/medida/acta-medida.md` | Transcripción literal del implementer de la puntuación y la clasificación dictadas por el reviewer, con hash del texto del reviewer y fecha local; además hashes, tiempos, totales, veredicto calculado por el script y visto bueno de la mantenedora. |
| `specs/004-memoria-escalable/medida/tools/check-layered-memory.ps1` | Comprobador: funciones puras + lectura fina de archivos. |
| `specs/004-memoria-escalable/medida/tools/examples/` | Memoria de ejemplo incorrecta (rojo) y corregida (verde) para probar el comprobador. |

Memoria real en capas (solo si el veredicto es adoptar):

| Archivo | Responsabilidad |
|---|---|
| `MEMORY.md` (raíz) | Resumen inicial: máx. 30 líneas visibles no vacías. |
| `memory/index.md` | Índice de áreas: máx. 20 líneas visibles no vacías. |
| `memory/areas/product.md` | Detalle del área producto. |
| `memory/areas/technical.md` | Detalle del área técnica. |
| `memory/areas/known-errors.md` | Detalle del área errores conocidos. |
| `memory/areas/process.md` | Detalle del área proceso general. |
| `memory/archive/MEMORY-pre-capas.md` | Resumen antiguo archivado, solo con visto bueno. |

No se tocan: `main`, `docs/constitution.md`, agentes,
flujo SDD, `scripts/memoria-vacia.md` ni
`scripts/nuevo-proyecto.ps1`. Lo experimental no se
hereda a proyectos nuevos hasta una promoción futura.

## Formato de un apunte (corpus y memoria real)

Encabezado con id y título; campos en viñetas:

```
## technical-003 — Título corto y único
- Tipo: decisión
- Estado: vigente
- Fecha: AAAA-MM-DD
- Qué: qué se decidió o qué consta
- Por qué: motivo
- Alternativa descartada: qué y por qué no
- Sustituye a: (vacío si no aplica)
- Sustituida por: (vacío si no aplica)
- Copia de: (vacío si no aplica)
```

- Id: `<area>-NNN`, único en todo el conjunto.
- `Tipo`: `decisión`, `hecho` o `error`.
- `Estado`: `vigente` o `sustituida`.
- Solo `decisión` exige `Por qué` y `Alternativa...`.
- Hecho/error: motivo según tipo (error: cómo evitar).
- Fecha siempre local `AAAA-MM-DD`; nunca desde UTC.

Índice de un área: lista con el título exacto de cada
encabezado de esa área. Índice de áreas: una línea por
área (nombre, ruta y apuntes vigentes). Si hay más de
20 áreas, se forman áreas superiores hasta dejarlo
en 20, sin borrar detalle.

## Funciones puras

El `.ps1` lleva ASCII sin BOM (PowerShell 5.1 lo lee
como ANSI). Las funciones puras reciben líneas y
`$Today` como parámetro; no leen reloj ni disco.
La parte fina lee archivos y las llama.

- `Get-VisibleLineCount -Lines`: cuenta líneas no vacías.
- `Test-ContextBudget -SummaryLines -IndexLines`: 30/20/50.
- `Test-DecisionEntry -Lines -Today`: campos, fecha
  local válida y no futura, estado válido.
- `Test-AreaIndex -IndexLines -Headings`: título a título.
- `Test-CoherencePairs`: sustituye/sustituida por,
  copias, duplicados exactos y posible conflicto
  (dos vigentes del mismo tema sin enlace entre sí).
- `Find-SecretIssueType -Lines`: devuelve solo el tipo
  (correo, clave en texto, documento), nunca el valor.
- `Get-MeasureVerdict -ScoresCapas -ScoresCurada
  -GraveCapas -RnfOk`: totales, diferencia neta y
  veredicto según umbrales 8/10 y mejora ≥2.

## Algoritmo en pseudocódigo

Arranque de sesión (RF-1, RF-3):

```
leer MEMORY.md (≤30) y memory/index.md (≤20)
elegir áreas del índice que pide la tarea (todas si varias)
abrir solo esas áreas; anotar pasos (máx. 3 por pregunta)
responder con traza al apunte; si no está, decir: no consta
```

Resumen curado de medida, regla fija (antes de P1-P10).
La ejecuta el agente curador en sesión nueva, sin
criterio propio; no la persona mantenedora:

```
ordenar apuntes: decisiones vigentes, errores vigentes,
hechos vigentes, referencia breve a sustituidas
dentro de cada grupo, orden del corpus
emitir una línea por apunte hasta 50 líneas; congelar hash
el resumen de capas es la misma regla hasta 30 líneas
```

Precisión ejecutable de la regla fija:

- **Orden exacto** (sin saltos ni reordenar por tema):
  1.º decisiones vigentes; 2.º errores vigentes;
  3.º hechos vigentes; 4.º sustituidas, solo como
  referencia breve al final. Dentro de cada grupo
  manda el orden del corpus: primero el orden de
  archivos de `corpus/MANIFEST.txt` (ordenado por
  ruta) y, dentro de cada archivo, el orden de
  aparición de los encabezados.
- **Una línea por apunte incluido**, con este formato
  fijo y texto literal del corpus (nada que no esté
  en el corpus; prohibido resumir con palabras
  nuevas, completar huecos ni añadir apuntes):
  - Decisión vigente:
    `- <id> — <Qué exacto>; por qué: <Por qué exacto>`
  - Hecho vigente: `- <id> — <Qué exacto>`
  - Error vigente:
    `- <id> — <Qué exacto>; evitar: <Por qué exacto>`
    (en ese campo va el «cómo evitar» del apunte).
  - Sustituida (referencia breve, sin repetir su
    contenido): `- <id> (sustituida) — <título exacto>;
    manda: <id exacto de «Sustituida por»>`.
  Se emiten en el orden fijado hasta agotar el
  límite (50 en `curada-50.md`, 30 en
  `resumen-30.md`) y ahí se para: no se salta a un
  apunte posterior para rellenar huecos, no se parte
  un apunte en dos líneas ni se juntan dos en una.
- **`indice-20.md`**: una línea por área, sin más
  áreas que las del corpus, con este formato fijo:
  `- <área> — specs/004-memoria-escalable/medida/corpus/areas/<archivo>.md`
  (la ruta exacta de su área, tal como consta en el
  `MANIFEST.txt` del corpus).
- **Conteo de línea visible**: línea física con texto
  no blanco; las blancas no cuentan. Los tres
  archivos no llevan títulos ni líneas en blanco:
  cada línea es un apunte (`curada-50.md`,
  `resumen-30.md`) o un área (`indice-20.md`), así
  que líneas visibles = líneas del archivo.
- **Enunciado que se da al curador:** «Eres el agente
  curador en sesión nueva, con contexto limpio. No
  eres el planner que creó el corpus, no eres el
  reviewer que puntúa y no responderás en T5. Solo
  puedes leer
  `specs/004-memoria-escalable/medida/corpus/areas/*.md`
  y su `MANIFEST.txt`. Te está prohibido leer
  `corpus-esperado/` y `preguntas.md` (que aún no
  existe). Aplica sin criterio propio la regla fija
  del plan y produce en `medida/resumenes/`:
  `curada-50.md`, `resumen-30.md`, `indice-20.md` y
  su `MANIFEST.txt` con SHA256. No añadas nada que
  no esté en el corpus.»
- **Punto de control:** la persona mantenedora
  revisa los tres archivos y su `MANIFEST.txt` y da
  el visto bueno **antes** de congelarlos con
  commit. Sin ese visto bueno no hay congelación y
  no se pasa a T4.

Comprobador:

```
para cada archivo: contar visibles; validar entradas
contrastar índice ↔ encabezados; enlaces sustituida/copia
buscar tipos de secreto sin imprimir valores
mostrar problemas por archivo y línea; salir 0 solo si no hay
```

## Interfaz

No aplica: no hay web ni DOM. Lo visible son textos
en Markdown, en español sencillo. Rutas e ids en
inglés, como pide RNF-5.

## Decisiones (con su alternativa descartada)

- **Comprobador en `medida/tools/`**, no en `scripts/`:
  el verificador exige documentar todo `scripts/*.ps1`
  en README y `LEEME-PRIMERO.txt`; eso tocaría docs de
  `main` antes del veredicto. Descartado `scripts/`:
  promover el comprobador sería otra spec si se adopta.
- **Hash SHA256 por archivo** (`Get-FileHash`, ya usado
  por el verificador) en un `MANIFEST.txt` ordenado.
  Descartado hash único concatenado: opaco para una
  persona principiante y sensible al orden de unión.
- **`MEMORY.md` acortada + `memory/index.md`**, sin
  marcadores dentro del archivo. Descartado un solo
  archivo con marcas: contar visibles sería ambiguo.
- **Sin tocar `AGENTS.md`/`CLAUDE.md`**: las reglas de
  capas (leer solo inicial, abrir bajo demanda, índice
  en el mismo cambio, aviso de secreto) van en la
  cabecera de `MEMORY.md`. Descartado tocar ambos
  archivos ahora: doble sincronía antes de la medida.
- **Aislamiento por carpetas `input/`**: cada sesión
  recibe solo su material permitido; el curador, solo
  `corpus/areas/*.md` y su `MANIFEST.txt`, con el
  enunciado que prohíbe `corpus-esperado/` y
  `preguntas.md`. Descartado confiar en «no mirar el
  resto del repo»: el enunciado fija ruta permitida y
  pasos; el riesgo queda declarado. Es un aislamiento
  por enunciado y carpeta permitida, no técnico.
- **Correspondencia sellada con hash**: antes de
  puntuar se anota el SHA256 de `correspondencia.md`.
  Descartado «sobre cerrado» sin hash: no sería
  verificable después.
- **Tiempo total por condición: 30 minutos**, anotado
  en el acta antes de empezar. Sin consultas externas.
- **Conflicto: alerta, decide la persona**: el
  comprobador marca posibles pares; nunca dirime solo.
  Descartado algoritmo semántico: caro y fuera de spec.

## Estrategia de tests

Tests primero (en rojo), luego código, luego verde.
Sin dependencias nuevas: solo PowerShell 5.1 y Git.

1. `check-layered-memory.ps1` en PowerShell puro,
   sin Pester ni `*.Tests.ps1` (cero dependencias,
   como `verificar-plantilla.ps1`): exit 0 si todo
   pasa, exit != 0 si algo falla, con cada motivo.
   Rojo primero: contra la memoria de ejemplo
   incorrecta debe dar exit != 0 (el rojo viene del
   ejemplo mal formado, no de que falte el script);
   corregido el ejemplo, debe dar exit 0. Casos:
   conteos 30/20/50, campos y fecha con `$Today`,
   índice↔detalle, sustitución, copia, duplicado,
   conflicto, secreto ficticio (solo tipo, sin eco),
   agrupación >20 áreas, totales y umbrales 8/2.
2. La función de secreto de ese mismo script actúa
   como prueba RF-12 del comprobador; la de sesión
   va en T9. Sin volcar valores secretos al repo.
3. Cierre: `.\scripts\verificar-plantilla.ps1` en verde
   (comando de «Comandos útiles»), sin BOM ni secretos.

## Cobertura RF por pieza

| Pieza | RF | RNF |
|---|---|---|
| `MEMORY.md` ≤30 + `memory/index.md` ≤20 | RF-1, RF-6 | RNF-6 |
| Formato de apunte y campos | RF-2, RF-5, RF-6 | RNF-5 |
| Apertura por índice, traza, «no consta» | RF-3, RF-4 | RNF-3 |
| Memoria breve sin capas (proyecto vacío) | RF-7 | RNF-4 |
| Migración con inventario (solo si adoptar) | RF-8 | RNF-4 |
| Corpus, resúmenes, sesiones, A/B, rúbrica | RF-9, RF-10, RF-11 | RNF-1, RNF-2, RNF-6 |
| Comprobador (funciones puras) | RF-1, RF-2, RF-5, RF-6, RF-12 | RNF-6 |
| Arranque ×3 y prueba principiante | — (criterio medida) | RNF-2, RNF-7 |

## Riesgos (no se cambia la spec; se declara)

- **Aislamiento débil**: un agente podría leer fuera
  de su carpeta `input/`. Mitigación: copias mínimas,
  enunciado cerrado y pasos anotados. No es permiso
  técnico; si se duda, la medida se repite.
- **Fuga de condición al puntuar**: la traza (área vs.
  línea) puede delatar A/B. Mitigación: normalizar
  orígenes a «id o línea» al anonimizar.
- **RNF-2 variable**: arranques en frío dependen del
  equipo. Se anota SO y memoria; mediana de 3.
- **RNF-7 subjetivo**: lo observa el reviewer y queda
  anotado; sin éxito no se cierra (lo fija la spec).
- **Conflicto semántico**: el comprobador solo alerta
  por tema y enlaces; el resto es revisión humana.
- **Corpus ≥60 a mano**: es la tarea larga; sin
  respuestas esperadas separadas no hay medida válida.
- **Roles en la práctica**: el reviewer tiene
  `edit: deny` y nunca escribe ningún archivo:
  puntúa y dicta en su respuesta de texto, y el
  implementer transcribe literal en el acta (con
  hash del texto dictado y fecha local). El planner
  crea el corpus y el `MANIFEST.txt` (congelación
  acreditada por el commit que los introduce); el
  agente curador construye los resúmenes en T3 en
  sesión nueva distinta de las que responden y de la
  que puntúa, solo leyendo `corpus/areas/*.md` y su
  `MANIFEST.txt`, y la persona mantenedora revisa y
  aprueba antes de congelarlos; el implementer
  responde en T5 sin ver las respuestas esperadas.
  El acta registra quién hizo qué (RF-11).
- **Aislamiento del curador (no técnico)**: igual que
  en las sesiones que responden, el aislamiento del
  curador descansa en el enunciado y en la carpeta
  permitida (solo `corpus/areas/*.md` y su
  `MANIFEST.txt`; prohibidos `corpus-esperado/` y
  `preguntas.md`), no en un control técnico que le
  impida leer el resto del repo. La garantía que
  queda es el enunciado registrado, la sesión nueva
  y distinta, y el visto bueno previo de la
  mantenedora antes de congelar.

## Orden obligatorio

1. Comprobador en verde (T1).
2. Corpus NEUTRO creado por el planner y congelado
   con `MANIFEST.txt` (SHA256 por archivo); la
   congelación se acredita con el commit que los
   introduce (T2).
3. El agente curador en sesión nueva construye los
   resúmenes con la regla fija (T3); la persona
   mantenedora los revisa y da el visto bueno, y solo
   entonces se congelan con hash y commit. ¡Sin
   preguntas! El curador no ve `preguntas.md` (aún no
   existe) ni `corpus-esperado/`.
4. Preguntas y enunciado: los formula el reviewer en
   texto, solo después de T3, y los transcribe el
   implementer (T4).
5. Dos sesiones nuevas del implementer, una por
   condición, mismo modelo y enunciado, en sesión
   distinta de la del curador, leyendo solo su
   carpeta `input/` y sin ver respuestas esperadas (T5).
6. Anonimizar y sellar la correspondencia A/B antes
   de puntuar (hash en el acta); el reviewer puntúa
   a ciegas en su respuesta de texto y el implementer
   transcribe literal, con hash de ese texto y fecha
   local (T6).
7. Desellar; el reviewer dicta la clasificación de
   fallos y el implementer la transcribe literal; el
   veredicto lo calcula el script de la medida y la
   persona mantenedora revisa y da el visto bueno (T7).
8. Solo si «adoptar»: migración real (T8).
9. Prueba de secreto y de proyecto vacío (T9).
10. Verificación final y cierre (T10).

`main` no se toca en ninguna tarea. Si el veredicto
es «no adoptar», T8 queda «no aplica» y la rama guarda
solo la evidencia de la medida.
