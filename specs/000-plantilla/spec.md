# Spec 000 — [Título corto de la funcionalidad]

Estado: borrador

<!--
Molde: siguiente número libre: mira las carpetas que ya hay
en `specs/` y no reutilices ninguna (como foto de la Base
actual, las historias heredadas ocupan la `001` y la `002`,
y esta misma spec ocupa la `003` al publicarse; la `000`
es el molde). Copia esta carpeta a ese número libre con
tu nombre y sustituye el ejemplo por tu funcionalidad
real. Conserva estos apartados
en este orden: son los que pide la skill sdd. Los textos de
ejemplo se borran al rellenar de verdad. La spec describe el
QUÉ y el POR QUÉ. Nada de stack, arquitectura ni nombres de
archivos.
-->

## Contexto y objetivo

<!-- Qué queremos conseguir y para quién, en 2-4 frases. -->
Ejemplo: quien usa la lista de tareas no puede marcar una
tarea como hecha sin abrirla; queremos poder marcarla con un
solo gesto para cerrar el día de un vistazo.

## Usuarios

Ejemplo:

- **Persona que usa la app**: abre su lista cada mañana y
  necesita ver qué queda pendiente.

## Historias de usuario

Ejemplo (formato HU):

- HU-1. Como persona que usa la lista, quiero marcar una
  tarea como hecha sin abrirla, para cerrar el día de un
  vistazo.

## Definiciones

<!-- Solo si hay términos que puedan interpretarse de varias
formas; si no hay, deja esta sección y dilo. -->
Ejemplo:

- **Tarea hecha**: tarea cuyo estado pasa a «hecha» y cuya
  fecha de cierre queda registrada el mismo día.

## Requisitos funcionales

Ejemplo (formato EARS):

- RF-1: CUANDO la persona pulsa «Hecha» en una tarea de su
  lista, EL SISTEMA la marca como hecha y la saca de las
  pendientes.
- RF-2: SI la tarea ya está marcada como hecha, ENTONCES
  EL SISTEMA no la vuelve a contar ni cambia su fecha.

## Requisitos no funcionales

Ejemplo:

- RNF-1: Los textos visibles van en español y ningún dato
  de la persona se pierde al actualizar la app.

## Casos límite

Ejemplo:

- Marcar una tarea que no existe (ya borrada en otra
  pestaña): no debe romperse nada ni marcar otra tarea.

## Fuera de alcance

Ejemplo:

- Borrar tareas, reordenar la lista y compartir la lista
  con otra persona quedan fuera de esta funcionalidad.

## Criterios de finalización

Ejemplo:

1. RF-1 y RF-2 se cumplen con los tests en verde usando el
   comando de tests definido en «Comandos útiles».
2. Sin avisos visibles rotos ni datos perdidos al recargar.

## Dudas abiertas

<!-- Si hay una duda que bloquea, márcala así y para:
- [NECESITA ACLARACIÓN] <duda> -->
Ninguna duda bloquea: si surge una, escríbela arriba con
ese formato y para hasta resolverla con la persona.
