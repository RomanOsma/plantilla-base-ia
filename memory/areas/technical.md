# Área técnica

- technical-001 — Verificador local en PowerShell 5.1 como puerta
- technical-002 — Memoria vacía como archivo fuente excluido al copiar
- technical-003 — MCP locales con `cmd /c npx` y reparto por editor
- technical-005 — Lector confirma en zona fría

## technical-001 — Verificador local en PowerShell 5.1 como puerta

- Tipo: decisión
- Estado: vigente
- Fecha: 2026-12-15
- Qué: Verificador local en PowerShell 5.1 (`scripts/verificar-plantilla.ps1`) como puerta de Base; comprueba la plantilla en Windows sin `node --test` ni dependencias nuevas.
- Por qué: Comprobar la plantilla en Windows sin `node --test` ni dependencias nuevas.
- Alternativa descartada: (ninguna)
- Sustituye a: (ninguna)
- Sustituida por: (ninguna)
- Copia de: (ninguna)

## technical-002 — Memoria vacía como archivo fuente excluido al copiar

- Tipo: decisión
- Estado: vigente
- Fecha: 2026-12-15
- Qué: Memoria vacía como archivo fuente excluido al copiar, no como texto dentro del `.ps1`.
- Por qué: PowerShell 5.1 lee los `.ps1` como ANSI, así que el texto (con acentos) dentro del `.ps1` se rompería y no se puede llevar ahí.
- Alternativa descartada: Texto dentro del `.ps1`, por esa misma lectura ANSI de PowerShell 5.1.
- Sustituye a: (ninguna)
- Sustituida por: (ninguna)
- Copia de: (ninguna)

## technical-003 — MCP locales con `cmd /c npx` y reparto por editor

- Tipo: decisión
- Estado: vigente
- Fecha: 2026-12-15
- Qué: MCP locales con `cmd /c npx` en los tres editores y reparto declarado/documentado por editor (RF-9/RF-10).
- Por qué: `npx` directo falla según el editor, y token/OAuth no son portables como credencial de plantilla.
- Alternativa descartada: `npx` directo, porque falla según el editor.
- Sustituye a: (ninguna)
- Sustituida por: (ninguna)
- Copia de: (ninguna)

## technical-005 — Lector confirma en zona fría

- Tipo: decisión
- Estado: vigente
- Fecha: 2026-03-02
- Qué: El lector de códigos confirma cada caja en la zona fría. Apoya la doble revisión de product-005: cada caja queda confirmada al pasar.
- Por qué: Apoya la doble revisión de product-005: cada caja queda confirmada al pasar.
- Alternativa descartada: Confirmar solo de palabra, porque en frío nadie apuntaba bien.
- Sustituye a: (ninguna)
- Sustituida por: (ninguna)
- Copia de: (ninguna)
