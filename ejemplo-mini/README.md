# Ejemplo mini: el saludo

Material didáctico de la carpeta maestra Base. Esto **no es código de tu proyecto**: `nuevo-proyecto.ps1` excluye `ejemplo-mini/` al crear un proyecto nuevo, así que esta carpeta nunca viaja a tu proyecto.

Sirve para ver el flujo SDD entero en pequeño, ya relleno y en verde: una página que pide un nombre y muestra el saludo, con la lógica separada en `saludo.js` y su `spec.md`, `plan.md` y `tasks.md` en [`specs/001-saludo/`](specs/001-saludo/spec.md).

## Cómo verlo y probarlo

- **Ver la página:** abre `index.html` con doble clic (sin servidor). Con un nombre se ve «Hola, <nombre>»; vacío o solo espacios, «Hola, visitante».
- **Correr la única prueba** (desde dentro de esta carpeta `ejemplo-mini/`):

  ```bash
  node --test saludo.test.js
  ```

  Debe terminar con código 0 y **1 prueba superada**, con las tres afirmaciones: con nombre, sin nombre y solo espacios.
  Si `node` no se reconoce, instala Node.js (>=18) siguiendo la sección 2 del manual, «LO QUE YA ESTÁ HECHO UNA VEZ Y NO HAY QUE REPETIR» (`../LEEME-PRIMERO.txt`).
