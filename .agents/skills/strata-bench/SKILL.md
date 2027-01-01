---
name: strata-bench
description: Úsala para lanzar modelos locales con Strata, comparar configuraciones de los .bat de UILoadBat o medir tok/s y TTFT con el benchmark.
---

# Strata y benchmark de configs

Proyecto: `D:\proyectos\UILoadBat`. Lanzadores en `bats/` (comprobando `strata` en PATH, terminando con `pause`); `strata.cmd` vive en `C:\Users\roman\AppData\Local\Strata\terminal\current\bin\strata.cmd`. Los modelos ya están en disco (`Strata-data`): **no hay que descargar nada**.

## Benchmark (carpeta `bats/bench/`)

- Python a usar: `C:\Users\roman\AppData\Local\Programs\Python\Python312\python.exe`.
- Comparativa de las 6 configs × 3 casos: `python comparar_config.py` (sin filtro) o por config: `python comparar_config.py 3_udq4_64K`. Salida: `comparacion.csv` (18 filas) + tabla resumen.
- Un solo caso contra servidor vivo: `python bench.py` → `resultados.csv`. Cuenta `reasoning_content` + `content` (Strata es razonador).
- Configs: `1_compact_64K_basic/opt`, `2_compact_128K_basic/opt`, `3_udq4_64K_basic/opt`. Ganadora medida (2026-12-31): `2_compact_128K_opt` (~79.8 tok/s decode medio). Nombres de modelo válidos: `compact` y `ud-q4_k_xl` (el `expected` interno es `ud-q4`).

## Trampas ya conocidas (no redescubras)

- El lanzador con `--no-tui` puede terminar con código 0 y el servidor arranca en otro proceso: `wait_ready` lo tolera y espera a que `/v1/models` devuelva el modelo esperado (`compact`/`ud-q4`).
- Entre configs hay que esperar a que el puerto 8080 **cierre de verdad**, no un sleep fijo; si no, mides el modelo anterior.
- Cargas lentas son normales: compact ~85-96 s, udq4 ~90-150 s por config. Presupuesto total de una corrida completa: varios minutos.
- Al terminar, el script para Strata y deja la VRAM libre. Regla de oro compartida con `imagen-video`: Strata grande y ComfyUI grande **nunca a la vez** en los 16 GB.
