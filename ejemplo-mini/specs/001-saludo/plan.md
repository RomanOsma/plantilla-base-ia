# Plan 001 — El saludo (ejemplo mini)

Spec: `specs/001-saludo/spec.md` (ejemplo ya implementado, no una plantilla).

## Archivos y responsabilidades

| Archivo | Responsabilidad |
|---|---|
| `saludo.js` | Lógica pura del saludo: recibe un nombre y devuelve el texto, sin tocar la pantalla. |
| `index.html` | Interfaz de una pantalla: lee el campo, llama a la lógica y pinta el resultado. |
| `saludo.test.js` | La única prueba: importa la lógica de `saludo.js` y afirma los tres casos. |

## Funciones puras

- `crearSaludo(nombre)`: recorta los espacios del nombre recibido y devuelve «Hola, <nombre>», o «Hola, visitante» si queda vacío. No lee la pantalla ni guarda nada; «hoy» no aplica porque no hay fechas.

## Algoritmo en pseudocódigo

```
al pulsar «Saludar»:
  nombre = leer el campo de texto
  resultado = crearSaludo(nombre)
  pintar resultado en la página
```

## Interfaz

Una sola pantalla: un campo para el nombre, un botón «Saludar» y el texto del saludo debajo. Sin navegación ni servidor.

## Decisiones (con su alternativa descartada)

- **Lógica separada en `saludo.js`**, cargada por la página y por la prueba, en vez del saludo escrito dentro del HTML: así la lógica se prueba sola y la página solo cablea leer y pintar. Descartado el HTML con la lógica dentro, porque mezclaría interfaz y lógica y la prueba no podría importar nada.
- **La prueba importa la misma lógica** en vez de repetirla en el test: una sola fuente para el saludo. Descartado duplicar el saludo en la prueba, porque podría pasar el test y fallar la página (o al revés).

## Estrategia de tests

Primero la prueba en rojo y después la lógica hasta dejarla en verde, verificando desde `ejemplo-mini/` con el comando del README del ejemplo (`node --test saludo.test.js`): una sola prueba con tres afirmaciones —con nombre, sin nombre y solo espacios—. Esto verifica el ejemplo; no es la puerta de la Base.

## Cobertura RF

| Parte | RF que cubre |
|---|---|
| `crearSaludo` (`saludo.js`) | RF-1, RF-2 |
| Página (`index.html`) | RF-1, RF-2 |
| Prueba (`saludo.test.js`) | RF-2 |
