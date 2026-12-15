# Plan 002 — Arranque de un proyecto nuevo para una persona principiante

Spec: `specs/002-arranque-novato/spec.md` (aprobada).
Este plan no cambia repartos de la spec; cierra los residuales
dejados para el plan (prueba del ejemplo con el caso de solo
espacios, título buscado solo antes del índice, defectos
provocados de cada chequeo nuevo y adaptación fina del ejemplo
al molde 000).

## Archivos y responsabilidades

| Archivo | Cambio / responsabilidad | RF |
|---|---|---|
| `LEEME-PRIMERO.txt` | Cabecera: checklist «Primeros 10 minutos» tras la declaración Windows y antes del índice, con su caja «puedes ignorar». §3 subordinada: tras crear/abrir, solo la remisión a la cabecera y la advertencia git de la copia manual. | RF-1, RF-2, RF-6 |
| `README.md` | Primer apartado apunta a la checklist sin duplicarla; se retira el enlace a `docs/resumen-v1.2.6.md` (línea 14) y se menciona `ejemplo-mini/` solo como material solo-Base, sin listarlo en la estructura del proyecto creado. | RF-1, RF-2, RF-6 |
| `scripts/nuevo-proyecto.ps1` | Línea activa de robocopy: añade `ejemplo-mini` a `/XD` y `resumen-v1.2.6.md` a `/XF`; mensaje final con la checklist y el comando canónico literal. | RF-2, RF-6 |
| `scripts/verificar-plantilla.ps1` | Nuevos chequeos de arranque (D2): identidad de «Comandos útiles» entre AGENTS.md y CLAUDE.md, título de checklist antes del índice y exclusiones en la línea activa de copia; parámetro `-ProyectoNuevo` con las comprobaciones de RF-3. | RF-3, RF-4 |
| `ejemplo-mini/README.md` (nuevo) | Abre declarando material didáctico solo-Base que no viaja; verificación exacta (comando dentro de la carpeta ylo que se ve al abrir la página); remite a la sección 2 del manual si falta Node. | RF-5, RF-6 |
| `ejemplo-mini/index.html` (nuevo) | Una pantalla: campo de nombre, botón y resultado. Carga `saludo.js` con etiqueta de script y solo cablea leer/pintar; no contiene la lógica del saludo ni el texto «Hola, …» como lógica propia. | RF-5 |
| `ejemplo-mini/saludo.js` (nuevo) | Lógica pura separada: `crearSaludo(nombre)` recorta espacios y devuelve `Hola, <nombre>` o `Hola, visitante`; sin DOM, sin red; exporta para Node si hay `module`. | RF-5 |
| `ejemplo-mini/saludo.test.js` (nuevo) | La única prueba: un solo `test()` que importa `saludo.js` y afirma nombre, vacío y solo espacios (visitante en los dos últimos). | RF-5 |
| `ejemplo-mini/specs/001-saludo/spec.md` (nuevo) | Spec rellena siguiendo el molde 000: mismos apartados y ejemplos adaptados, Estado implementada. | RF-5 |
| `ejemplo-mini/specs/001-saludo/plan.md` (nuevo) | Plan relleno siguiendo el molde 000 (D5): archivos, funciones puras, pseudocódigo, interfaz, decisiones, tests y cobertura. | RF-5 |
| `ejemplo-mini/specs/001-saludo/tasks.md` (nuevo) | Tareas rellenas en formato molde, marcadas, con el «Hecho cuando» de la prueba. | RF-5 |
| `MEMORY.md` | Al cerrar (T6): estado de la 002 en local pendiente de aprobación y siguientes pasos (la 003 futura). | RF-4 (cierre) |
| `specs/002-arranque-novato/tasks.md` | Seguimiento: el implementador marca cada tarea y para. | — |

No se tocan: `docs/resumen-v1.2.6.md` (sigue en Base),
`docs/constitution.md`, los placeholders de la propia Base en
AGENTS.md/CLAUDE.md/MEMORY.md, ni ninguna skill. El ejemplo no
se lista en la estructura del README como parte del proyecto
creado (RF-6).

## Funciones puras y pseudocódigo

### Checklist y §3 (solo texto)

La checklist de cabecera se redacta con esta estructura fina
(8 pasos máximo, en este orden; los textos exactos los fija la
implementación dentro de este esqueleto):

1. Abre esta carpeta en VS Code (y una terminal —ventana para
   escribir comandos— dentro de ella si la quieres).
2. Pon el nombre de tu proyecto en los títulos de `AGENTS.md`,
   `CLAUDE.md` y `MEMORY.md`.
3. Rellena «De qué va este proyecto» (qué es, para quién es,
   tecnologías) igual en `AGENTS.md` y `CLAUDE.md`.
4. En «Comandos útiles» de ambos archivos: deja el verificador
   y `comprobar-entorno.ps1`, y borra la línea de ejemplo si
   aún no tienes tests o cámbiala por tu comando real.
5. Crea tus claves solo si las necesitas: copia
   `.env.example` como `.env.local` o usa el script
   `pedir-clave.ps1`.
6. Puedes ignorar por ahora: … (caja: `CHANGELOG.md` explicado;
   `specs/001-…` y `specs/002-…` heredadas, con la primera
   spec tuya en el siguiente número libre, normalmente la
   `003`; si copiaste a mano, borra `ejemplo-mini/` y
   `docs/resumen-v1.2.6.md`; el script ya hizo tu primer
   commit —commit explicado—).
7. Corre la comprobación de arranque con el comando literal
   de RF-4 desde la raíz del proyecto.
8. Tu primera spec: copia `specs/000-plantilla/` (el molde
   explicado) a `specs/003-<tu-cosa>/` (siguiente número
   libre) y pídele al agente tu primera tarea (explicada).

En §3, tras los pasos actuales 1 (crear, opciones A/B) y 2
(abrir), el paso 3 pasa a ser solo la remisión («Sigue en
orden la lista «Primeros 10 minutos» de la cabecera…») y el
antiguo paso 5 (advertencia git de la copia manual) queda
como paso 4. Desaparecen de §3 como pasos propios el antiguo
relleno de AGENTS/CLAUDE y el antiguo paso de claves.

### Verificador: funciones nuevas (puras salvo lectura)

Todas reciben rutas o líneas y devuelven textos/listas; el
programa principal sigue acumulando fallos y saliendo 0/1 como
en la 001. Ojo PS 5.1: el `.ps1` se escribe en ASCII (sin BOM
lo lee como ANSI), así que los literales con acentos que haya
que buscar en otros archivos («Comandos útiles», «Qué es:»,
«Índice:») se construyen con códigos de caracteres
(`[char]0xE9`, `[char]0xED`) o se buscan por prefijos sin
acento, nunca escritos tal cual en el script.

- `Get-SectionBody(lines, startPattern)` (pura sobre líneas):
  devuelve el cuerpo de la sección cuyo encabezado casa, con
  cada línea recortada por la derecha y sin las líneas en
  blanco finales. Se usa para «Comandos útiles» en ambos
  archivos.
- `Test-ChecklistHeader(lines)` (pura): busca
  `Primeros 10 minutos` solo en las líneas anteriores a la
  del índice (la primera línea que contiene `ndice:`).
  Devuelve fallo si no está antes del índice o si no hay
  índice (residual QA-2: un título movido tras el índice
  también falla).
- `Test-ActiveCopyExclusions(lines)` (pura): localiza la
  primera línea no comentario (no empieza por `#` tras
  recortar) que contiene `robocopy`; sobre esa línea exige
  `ejemplo-mini` tras `/XD` y `resumen-v1.2.6.md` tras `/XF`.
  Menciones en comentarios no cuentan.
- `Test-PlaceholderLine(line)` (pura, solo `-ProyectoNuevo`):
  título con el marcador, campos «Qué es:»/«Para quién es:»/
  «Tecnologías:» sin texto tras los dos puntos (recorte con
  `Trim()`), y línea-ejemplo completa exacta de Definiciones
  (comparada tras `Trim()` de ambos extremos).

Pseudocódigo de los chequeos nuevos (en el orden del programa
principal, tras la documentación de scripts):

```
si Get-SectionBody(AGENTS) != Get-SectionBody(CLAUDE):
    fallo[comandos-utiles] "Comandos utiles distinto entre AGENTS.md y CLAUDE.md"
si Test-ChecklistHeader(lineas LEEME) falla:
    fallo[cabecera] "titulo Primeros 10 minutos ausente antes del indice"
si Test-ActiveCopyExclusions(lineas nuevo-proyecto.ps1) falla:
    fallo[exclusiones] "falta exclusion en la linea activa de robocopy: ..."
si $ProyectoNuevo:
    para cada uno de AGENTS.md, CLAUDE.md, MEMORY.md:
        si titulo contiene marcador: fallo[proyecto-nuevo] "<archivo>: titulo sin rellenar"
    para AGENTS.md y CLAUDE.md:
        para cada campo de "De que va": si vacio tras Trim: fallo[...]
        si linea-ejemplo exacta presente tras Trim: fallo[...]
```

### Ejemplo mini (pseudocódigo mínimo)

```
saludo.js:
  crearSaludo(nombre):
     limpio = recortar espacios de (nombre o '')
     devolver "Hola, " + (limpio o "visitante")
index.html: al pulsar, resultado = crearSaludo(campo.value)   # solo cableado
saludo.test.js (única prueba):
  afirmar crearSaludo('Ana') == 'Hola, Ana'
  afirmar crearSaludo('') == 'Hola, visitante'
  afirmar crearSaludo('   ') == 'Hola, visitante'
```

## Interfaz

Dos superficies, sin DOM de app en Base: (a) la salida de
consola del verificador, con las líneas `[OK]`/`[FALLO]` de la
001 más las nuevas etiquetas de chequeo, el detalle acumulado
y los códigos 0/1 fijados; (b) la página estática del ejemplo
(una pantalla, sin servidor), donde el HTML solo lee el campo
y pinta el resultado de `saludo.js`. Textos en español; código
en inglés tal cual (`crearSaludo` se mantiene en español por
ser material didáctico de un novato español — nombre de
función visible en el ejemplo—; el resto de identificadores,
los existentes).

## Decisiones (con su alternativa descartada)

### D1. Checklist en la cabecera del manual, §3 subordinada — RF-1, RF-6
La checklist vive en `LEEME-PRIMERO.txt` tras la declaración de
Windows y antes del índice; el README solo enlaza. §3 remite a
ella y conserva únicamente la advertencia git de la copia
manual. Descartado: archivo raíz nuevo `EMPIEZA-AQUI.md` —
duplicaría el arranque y crearía dos fuentes de verdad— y
dejar §3 con sus pasos antiguos —divergerían de la checklist
al no mencionar `MEMORY.md`, «Comandos útiles» en ambos ni
`-ProyectoNuevo`—.

### D2. Chequeos nuevos del verificador y defectos provocados — RF-4 (residual QA-3)
Se añaden tres chequeos al modo por defecto y el bloque de
placeholders solo bajo `-ProyectoNuevo`, con kinds nuevos
(`comandos-utiles`, `cabecera`, `exclusiones`,
`proyecto-nuevo`) y sus etiquetas en el resumen. Cada chequeo
se prueba provocando su defecto en una copia temporal de la
plantilla (nunca en Base), esperando código 1, y restaurando:
(a) se cambia una línea de «Comandos útiles» solo en
`CLAUDE.md` de la copia; (b) se mueve el título «Primeros 10
minutos» a después del índice (no basta con que exista en el
archivo); (c) se quita `resumen-v1.2.6.md` de la línea activa
de robocopy dejándolo solo en un comentario. Antes de
implementar un chequeo, la misma mutación sobre el verificador
actual debe dar el rojo esperado (p. ej. código 0 actual
frente al 1 exigido): ese es el test en rojo de T3/T4.
Descartado: comparar AGENTS.md y CLAUDE.md enteros —difieren
a propósito por herramienta— y buscar las exclusiones en todo
el archivo —un comentario podría fingirlas—.

### D3. Exclusiones en la copia y enlace retirado — RF-2
Robocopy gana `/XD … ejemplo-mini` y `/XF … resumen-v1.2.6.md`
en la misma línea activa actual (que ya excluye `.git`,
`node_modules` y `memoria-vacia.md` como fuente, sin tocar el
paso posterior que copia la memoria vacía). El enlace del
`README.md:14` al resumen se retira (el archivo sigue en
`docs/` de Base). Descartado: borrar la carpeta tras copiar —
más código y un fallo a mitad dejaría el material dentro— y
dejar el enlace en el README —en el proyecto nuevo apuntaría
a un archivo inexistente—.

### D4. Mensaje final del script con el comando literal — RF-2
El bloque final pasa a: entrar, abrir, hacer la checklist de
cabecera y correr la invocación canónica literal completa en
una sola línea (sin abreviar), conservando el aviso de
identidad de git previo en su caso. El `.ps1` sigue en ASCII
sin acentos en sus textos (como hoy).
Descartado: imprimir solo «corre el verificador» —el novato
tendría que buscar la forma exacta, que es justo lo que RF-2
prohíbe abreviar—.

### D5. Ejemplo mini: estructura y adaptación al molde 000 — RF-5 (detalle fino, residual QA-3)
Siete archivos (los de la tabla), sin comentarios de molde:
cada documento es el ejemplo ya relleno, no una plantilla.
Adaptación fina por archivo:
- `spec.md`: apartados del molde con contenido real y breve —
  Estado implementada; Contexto (ver el saludo sin servidor
  para entender el flujo); Usuarios (persona que visita la
  página); HU-1 con nombre; Definiciones (saludo válido y
  visitante); RF-1 con nombre, RF-2 sin nombre/espacios en
  EARS; RNF (sin servidor ni claves; lógica separada); Casos
  límite (espacios, nombre largo); Fuera de alcance (varias
  pantallas, backend, guardar nombres); Criterios (la prueba
  del README en verde y la página visible); Dudas (ninguna).
- `plan.md`: apartados del molde — tabla de archivos
  (`saludo.js` lógica, `index.html` interfaz, `saludo.test.js`
  prueba); funciones puras (`crearSaludo(nombre)`, con «hoy»
  no aplica porque no hay fechas); pseudocódigo del botón;
  interfaz (una pantalla); decisiones (JS separado frente a
  inline; importar la lógica en el test frente a duplicarla);
  estrategia de tests (primero en rojo, comando del README del
  ejemplo); cobertura RF-1→lógica/página, RF-2→lógica/prueba.
- `tasks.md`: T1 lógica + prueba (primero en rojo) y T2 página
  y README, ambas marcadas `[x]`, con RF y «Hecho cuando» que
  nombra las tres afirmaciones.
La prueba es un único `test()` con tres `assert.equal`
(nombre, vacío y solo espacios): así sigue siendo «la única
prueba» y el código de salida esperado es el de 1 prueba
superada. Descartado: tres `test()` separados —el README
promete 1 prueba— y meter la lógica en el HTML «para verla
antes» —viola el principio 3 que el ejemplo debe enseñar—.

### D6. Orden de bloques y commits — RNF-5, RF-4
(1) manual/README, (2) script de creación, (3) chequeos por
defecto del verificador, (4) modo `-ProyectoNuevo`,
(5) ejemplo mini, (6) cierre. Cada bloque en verde antes de
su commit local; el `git commit` se pide (RF-8 de la 001 sigue
vigente en los permisos acotados) y lo ejecuta el implementador.
Descartado: implementar el verificador antes que la checklist
y las exclusiones —el modo por defecto nacería en rojo en Base
hasta los bloques siguientes, sin commit posible en verde—.

## Estrategia de verificación

Puerta de Base: siempre el verificador (nunca `node --test` como
puerta de Base; ese comando solo es la verificación *del
ejemplo* dentro de su carpeta). Flujo por tarea: defecto o
test en rojo primero donde aplica, cambio mínimo, verde,
marcar y parar.

Verificación completa, en orden:

1. Base: desde la raíz de Base,
   `powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1`
   → código 0, «Resultado: sin fallos», con placeholders
   presentes sin contar como fallo.
2. Proyecto temporal: crear con
   `powershell -ExecutionPolicy Bypass -File .\scripts\nuevo-proyecto.ps1 -Destino <temporal>`
   (fuera de Base). Comprobar: no existen `ejemplo-mini/`,
   `docs/resumen-v1.2.6.md` ni `scripts/memoria-vacia.md`;
   `MEMORY.md` resultante = `scripts/memoria-vacia.md` byte a
   byte (hash igual); la salida contiene «Primeros 10 minutos»
   y la cadena literal completa de RF-4; el README destino no
   enlaza el resumen y sí la checklist (RF-1, RF-2, RF-6).
3. Modo proyecto nuevo sobre ese temporal: la invocación
   canónica con `-ProyectoNuevo` desde su raíz da código 1
   nombrando títulos/campos/línea-ejemplo; tras rellenar solo
   con datos ficticios siguiendo la checklist (y copiar el
   molde 000 a `specs/003-<nombre>/`), la misma invocación da
   código 0, y también el modo por defecto dentro del temporal.
4. Ejemplo: desde `ejemplo-mini/`,
   `node --test saludo.test.js` → código 0, 1 prueba superada;
   conteo ≤7 archivos y ≤250 líneas; `index.html` referencia
   `saludo.js` sin definir `crearSaludo` en línea y sin el
   texto del saludo como lógica propia; la prueba importa
   `saludo.js` y afirma nombre, vacío y solo espacios; al
   abrir la página se ve `Hola, Ana` con ese nombre y
   `Hola, visitante` vacío/solo espacios (comprobación visual
   o por el cableado declarado, sin servidor).
5. Defectos provocados (copias temporales, restaurando tras
   cada uno; ver D2): los tres del modo por defecto y el de
   `-ProyectoNuevo` sin rellenar dan código 1 con su kind; al
   restaurar, código 0.
6. Barrido RF por RF (RF-1…RF-6) con las búsquedas de la spec,
   incluida la sección 3 subordinada y la lista cerrada de
   términos.
7. Git en local, punto de parada: árbol limpio; commits solo
   locales por encima del HEAD de partida registrado al
   empezar la implementación; `origin/main` sin moverse;
   sin etiqueta nueva. Informe y parada; push/etiqueta solo
   tras aprobación explícita posterior.

## Riesgos

- **Modo `-ProyectoNuevo` que rompa la Base**: si un chequeo
  de placeholders se colara en el modo por defecto, la puerta
  de la Base quedaría en rojo para siempre. Mitigación: los
  chequeos RF-3 se ejecutan solo bajo el switch (D2) y T4
  verifica explícitamente que el modo por defecto en Base
  sigue en 0 con marcadores presentes; literales con acentos
  construidos por códigos de carácter para no depender de la
  lectura ANSI del `.ps1` en PS 5.1.
- **Exclusiones robocopy que rompan la copia**: un `/XD` o
  `/XF` mal escrito podría excluir de más (p. ej. la fuente de
  memoria) o dejar de copiar. Mitigación: se añaden a la misma
  línea activa existente, se prueba con proyecto temporal
  (punto 2) antes de commitear, y el paso de memoria vacía
  posterior queda intacto (si la copia de memoria falla,
  el script se detiene, como hoy).
- **Ejemplo que se copia o se confunde con el proyecto**: si
  el `/XD ejemplo-mini` faltara en la línea activa, el ejemplo
  viajaría. Mitigación: chequeo de exclusiones sobre la línea
  activa (no comentarios), ausencia comprobada en el temporal,
  y advertencia solo-Base en su README y en el README raíz.
- **§3 subordinada que pierda la advertencia git**: al remitir
  a la checklist podría desaparecer el aviso de la `.git` de
  la plantilla en copia manual. Mitigación: ese aviso se
  conserva expresamente como único añadido de §3 (D1/T1) y el
  barrido comprobación lo busca por su texto («repo es NUEVO»
  / «borra la carpeta .git» según la redacción final).
- **Título de checklist movido tras el índice**: una búsqueda
  en todo el archivo lo daría por bueno. Mitigación: la
  búsqueda se limita a antes de la línea del índice (D2) y el
  defecto provocado (b) mueve el título tras el índice.
- **Conteo del ejemplo**: las líneas de sus documentos SDD
  podrían inflar el tope de 250. Mitigación: documentos breves
  sin comentarios de molde (D5) y conteo con
  `Get-ChildItem -Recurse` + medida de líneas en T5/T6, antes
  de commitear.

## Cobertura RF → tareas

| RF | Tareas | Verificación principal |
|---|---|---|
| RF-1 | T1, T6 | Cabecera §: título antes del índice, ≤8 pasos, términos cerrados, §3 subordinada |
| RF-2 | T2, T6 | Temporal sin solo-Base; salida con cadena literal; MEMORY vacía |
| RF-3 | T4, T6 | `-ProyectoNuevo` 1 sin rellenar / 0 tras rellenar en temporal |
| RF-4 | T3, T4, T6 | Base 0 por defecto; defectos provocados con código 1 |
| RF-5 | T5, T6 | Prueba del ejemplo en verde; conteo; enlace HTML↔JS literal |
| RF-6 | T1, T2, T5, T6 | README/checklist solo-Base; ausencia en el temporal |

Commits locales previstos (tras confirmación de RF-8 de la
001; sin trailers; sin push ni etiqueta):

1. `docs: checklist primeros 10 minutos` (T1)
2. `fix: excluir material solo-Base al crear proyecto` (T2)
3. `feat: chequeos de arranque en el verificador` (T3)
4. `feat: modo ProyectoNuevo en el verificador` (T4)
5. `feat: ejemplo mini completo` (T5)
6. `docs: memoria de cierre de la 002` (T6, solo si `MEMORY.md`
   cambia al verificar)
