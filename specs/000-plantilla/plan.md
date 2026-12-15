# Plan 000 — [Título corto de la funcionalidad]

Spec: `specs/000-[nombre]/spec.md` (molde: siguiente número libre: mira las
carpetas que ya hay en `specs/` y no
reutilices ninguna —como foto de la Base actual, las
historias heredadas ocupan la `001` y la `002`, y esta
misma spec ocupa la `003` al publicarse; la `000` es el
molde—; copia la carpeta a ese número libre con tu
nombre y sustituye el ejemplo por tu plan real).

<!--
Debe contener, como mínimo: archivos y responsabilidades,
funciones puras con «hoy» como parámetro o «no aplica»
justificado, algoritmo en pseudocódigo, interfaz si la hay,
decisiones justificadas con su alternativa descartada,
estrategia de tests con el comando de tests definido en
«Comandos útiles» del proyecto y qué RF cubre cada parte.
-->

## Archivos y responsabilidades

Ejemplo:

| Archivo | Responsabilidad |
|---|---|
| `src/tareas.js` | Lógica pura de la lista: marcar como hecha devuelve una lista nueva, sin tocar la original. |
| `src/lista.js` | Interfaz: pinta cada tarea y su botón «Hecha»; llama a la lógica y guarda el resultado. |

## Funciones puras

<!-- La lógica separada: recibe los datos por parámetro
(p. ej. «hoy» si hay fechas) y devuelve un resultado, sin
leer ni escribir nada. Si no hay lógica, escribe «No aplica:
<por qué>». -->
Ejemplo:

- `marcarHecha(tareas, id)`: recibe la lista y el id; si la
  tarea existe y no está hecha, devuelve una lista nueva con
  esa tarea marcada. No lee el reloj ni el almacenamiento.

## Algoritmo en pseudocódigo

Ejemplo:

```
al pulsar «Hecha» en una tarea:
  lista = marcarHecha(listaActual, idDeLaTarea)
  guardar(lista)
  volver a pintar la lista sin esa tarea pendiente
```

## Interfaz

<!-- Si no hay interfaz ni DOM, escribe «No aplica: <por qué>». -->
Ejemplo: cada tarea pendiente muestra un botón «Hecha» a
su derecha; al pulsarlo desaparece de las pendientes y no
hay navegación nueva.

## Decisiones (con su alternativa descartada)

Ejemplo:

- **Marcar crea una lista nueva** en vez de mutar la que ya
  hay: así la lógica se puede probar sola, sin pantalla.
  Descartado: mutar la lista en el botón, porque mezclaría
  interfaz y lógica y el test tendría que abrir la página.

## Estrategia de tests

Los tests van primero (en rojo) y después el código, hasta
dejarlos en verde con el comando de tests definido en
«Comandos útiles» del proyecto. Nunca se da una tarea por
terminada con tests en rojo.

Ejemplo: un test por cada RF de la spec (marcar una tarea,
marcar una ya hecha, id inexistente), ejecutados con ese
mismo comando.

## Cobertura RF

Ejemplo (qué RF cubre cada parte):

| Parte | RF que cubre |
|---|---|
| `marcarHecha` (`src/tareas.js`) | RF-1, RF-2 |
| Botón «Hecha» (`src/lista.js`) | RF-1 |
