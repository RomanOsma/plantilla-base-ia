// La única prueba del ejemplo: las tres variantes en un solo test.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const { crearSaludo } = require('./saludo.js');

test('el saludo con nombre, sin nombre y solo espacios', () => {
  assert.equal(crearSaludo('Ana'), 'Hola, Ana');
  assert.equal(crearSaludo(''), 'Hola, visitante');
  assert.equal(crearSaludo('   '), 'Hola, visitante');
});
