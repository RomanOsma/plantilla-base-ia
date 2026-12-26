# Ejemplos del comprobador de memoria en capas

Dos memorias de ejemplo para probar
`../check-layered-memory.ps1`:

- `incorrecto/`: debe fallar (exit distinto de 0) por su
  contenido: se pasa de líneas, una decisión sin motivo y
  con fecha futura, índice que apunta a archivos y apuntes
  inexistentes, áreas sin entrada, un duplicado sin marcar,
  un posible conflicto entre vigentes, una sustitución sin
  reciprocidad y datos ficticios de contacto (solo se avisa
  del tipo, nunca del valor).
- `correcto/`: debe pasar (exit 0). Incluye una sustitución
  bien enlazada y una copia bien marcada.

Se usa siempre la misma fecha de referencia, para que el
resultado se pueda repetir:

```powershell
powershell -ExecutionPolicy Bypass -File .\specs\004-memoria-escalable\medida\tools\check-layered-memory.ps1 -Path .\specs\004-memoria-escalable\medida\tools\ejemplos\incorrecto -Hoy 2026-12-15
powershell -ExecutionPolicy Bypass -File .\specs\004-memoria-escalable\medida\tools\check-layered-memory.ps1 -Path .\specs\004-memoria-escalable\medida\tools\ejemplos\correcto -Hoy 2026-12-15
```
