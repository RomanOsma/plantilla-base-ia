---
name: cierre-semanal
description: Úsala cuando el usuario pida cerrar la semana, hacer el ritual de cierre, una copia de seguridad de configs/memoria o un resumen del estado del taller antes de commitear.
---

# Ritual de cierre semanal

Script: `scripts/cierre.ps1` (raíz del workspace o del proyecto). **Nunca commitea ni empuja**: deja el git como estaba y la decisión de commitear es siempre del usuario.

## Qué hace, en orden

1. **Tests conocidos** (en workspace): Voz (`unittest`), UILoadBat (`node --test src/logic`), verificador de Base y `SistemaSolarBase` (`npm test` / Vitest). En proyecto suelto: su `scripts/verificar-plantilla.ps1` si existe; si no, se avisa de usar el comando de «Comandos útiles» de su AGENTS.md. Los fallos se cuentan, no se paran el resto.
2. **Foto git**: rama y nº de archivos sin commitear por proyecto (solo lectura).
3. **Copia de seguridad**: zip en `<raíz>/backups/cierre-<AAAAMMDD-HHmm>.zip` con configs y memoria (raíz + config global de OpenCode + configs clave de Voz/UILoadBat/Base/ImagenVideo), manifiesto con hashes SHA256, **sin modelos, sin `.env`, sin `node_modules`**. El log queda en `backups/cierre-<fecha>.log`.

## Uso

```powershell
powershell -ExecutionPolicy Bypass -File D:\proyectos\scripts\cierre.ps1
```

## Al terminar

- Resume: tests (qué pasó y qué falló), ruta y tamaño del zip, y la lista de lo sin commitear.
- Actualiza la memoria (área afectada + resumen si cambia el estado global).
- Si el usuario quiere commitear, es un paso aparte y explícito, proyecto a proyecto —nunca desde el script.
