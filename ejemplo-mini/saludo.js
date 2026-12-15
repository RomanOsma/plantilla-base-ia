// La lógica del saludo, separada de la página.
// No lee la pantalla ni guarda nada: recibe un nombre y devuelve el saludo.
function crearSaludo(nombre) {
  const limpio = (nombre || '').trim();
  if (limpio === '') {
    return 'Hola, visitante';
  }
  return 'Hola, ' + limpio;
}

// En el navegador esta línea no hace nada (no hay `module`);
// en la prueba sirve para importar esta misma lógica.
if (typeof module !== 'undefined' && module.exports) {
  module.exports = { crearSaludo: crearSaludo };
}
