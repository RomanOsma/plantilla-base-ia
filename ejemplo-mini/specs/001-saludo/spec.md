# Spec 001 — El saludo (ejemplo mini)

Estado: implementada

## Contexto y objetivo

Esta es una spec de ejemplo, ya rellena y cerrada, para ver el flujo SDD entero en pequeño. Queremos ver un saludo en la página sin servidor, separando la lógica de la pantalla para poder probarla sola.

## Usuarios

- **Persona que visita la página**: escribe su nombre si quiere y lee el saludo en la misma pantalla.

## Historias de usuario

- HU-1. Como persona que visita la página, quiero escribir mi nombre y ver un saludo con él, para comprobar que la página responde a lo que escribo.

## Definiciones

- **Saludo válido**: el texto «Hola, <nombre>» usando el nombre recortado (sin espacios al principio ni al final).
- **Visitante**: el saludo «Hola, visitante», que se usa cuando el nombre va vacío o solo tiene espacios.

## Requisitos funcionales

- RF-1: CUANDO la persona escribe un nombre y pulsa «Saludar», EL SISTEMA muestra «Hola, <nombre recortado>».
- RF-2: SI el nombre va vacío o solo tiene espacios, ENTONCES EL SISTEMA muestra «Hola, visitante».

## Requisitos no funcionales

- RNF-1: La página se abre sin servidor ni claves, con sus textos en español, y la lógica del saludo vive separada de la página en `saludo.js`.

## Casos límite

- Un nombre muy largo se muestra tal cual, recortado solo por los extremos.
- Un nombre con solo espacios cuenta como vacío y saluda como visitante.

## Fuera de alcance

- Varias pantallas, servidor o backend, y guardar los nombres escritos quedan fuera de este ejemplo.

## Criterios de finalización

1. La única prueba del ejemplo pasa en verde: desde `ejemplo-mini/`, `node --test saludo.test.js` termina con código 0 y 1 prueba superada.
2. Al abrir `index.html` sin servidor se ve «Hola, Ana» con ese nombre y «Hola, visitante» si va vacío o solo espacios.

## Dudas abiertas

- Ninguna: ejemplo cerrado e implementado.
