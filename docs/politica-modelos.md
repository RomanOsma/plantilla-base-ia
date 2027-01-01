# Politica de modelos y recursos (Fase 4, 2027-01-01)

> Principio rector: **gratis/local primero; pagar solo con confirmacion expresa del usuario.**
> Esta politica vive en dos sitios a proposito: este documento (detalle) y la seccion
> "Modelos y recursos" de los agentes (`teamleader` en la raiz, `coordinator` en Base).
> Si cambia una, cambia la otra. Copia gemela: `Base/docs/politica-modelos.md`.

## Pines actuales (config global de OpenCode)

Fichero: `C:\Users\roman\.config\opencode\opencode.json` (respaldo pre-Fase 4:
`opencode.json.bak-pre-fase4-20270101`). Las alternativas validas estan comentadas
junto a cada pin en el propio fichero: no inventes modelos fuera de esa lista.

| Que | Modelo activo | Por que |
|---|---|---|
| Modelo por defecto de sesion | `strata/qwen4-35b-a3b-compact` (local) | Offline, sin coste; es el "suelo" si un agente no tiene pin |
| `teamleader` | `openrouter/openrouter/free` (desde Fase 4) | Conversacion y voz fluidas sin ocupar VRAM ni esperar ~90 s de arranque de Strata |
| `coordinator`, `planner`, `implementer`, `reviewer`, `title` | `openrouter/openrouter/free` | Roles SDD en nube free: no hacen cola en la RX 7800 XT mientras se trabaja |
| `explore` / `general` (integrados) | heredan la sesion | Sin pin propio; su trabajo es leer/buscar o tareas sueltas |

## Escalada de modelos (cuando subir de nivel)

1. **T0 — Gratis por defecto**: pins de arriba + alternativas free comentadas
   (`opencode/big-pickle`, `muse-ember-1.1-free`, `deepseek-v4.1-flash-free`,
   `nvidia/*:free`). Todo el trabajo diario vive aqui.
2. **T1 — Economico** (OpenRouter <$2/tarea tipo `qwen/qwen4-35b-a3b`,
   `deepseek/deepseek-v4.1-flash`, `mistral/mistral-5-nano`): planner ante una
   spec compleja, o implementer atascado tras 2 intentos documentados.
3. **T2 — Razonamiento** (`openrouter/deepseek/deepseek-r1`,
   `openrouter/meta/muse-ember-1.1`): reviewer en verificacion critica o
   decisiones de arquitectura irreversibles.
4. **Regla de gasto**: T1/T2 **nunca en automatico**. El teamleader/coordinator
   propone modelo, motivo y coste estimado, y espera el «si, hazlo» del usuario.
   Cambiar de modelo en una sesion es con `/models` (manual), no editando pines al vuelo.

## Local: Strata, LM Studio y la VRAM compartida

- Hardware: RX 7800 XT 16 GB VRAM + 32 GB RAM. **La VRAM es exclusiva**: nunca
  Strata (o LM Studio) cargado a la vez que ComfyUI generando en grande.
- Strata local (`qwen4-35b-a3b-compact`, contexto 64K/128K) rinde para borradores
  y roles de ImagenVideo; arranque ~85-150 s segun config (ver skill `strata-bench`).
  En OpenCode su uso natural es como proveedor `strata/...`, no como default de chat.
- LM Studio (`qwen2.5-vl-7b`): solo para **ver imagenes** (QC) o contenido que
  Strata no puede hacer. Fuera de eso, apagado con auto-unload a 1 minuto.
- Ciclo seguro entre motores (el de `generar_comfy.py`): descargar el modelo del
  otro motor → esperar puerta RAM libre ≥16 GB (Strata ocupa ~18 GB de RAM) →
  generar → `POST /free` en ComfyUI → esperar ~5 s a que el driver suelte la VRAM
  → rearrancar lo que haga falta. Nada de `sleep(2)` como sincronizacion.
- Voz **no compite**: Edge TTS va por red sin VRAM y Kokoro/Qwen3-TTS corren en CPU.
  La voz puede estar activa mientras Strata o ComfyUI trabajan.

## Inventario en disco (2027-01-01)

- Strata-data: ~90,8 GB. LM Studio: ~19,8 GB tras limpieza Fase A (antes 28,7 GB;
  liberados 8,8 GB). Con la cache de Hugging Face, ~114,6 GB en modelos locales.
- `Voz/modelos`: ~4,7 GB. Disco D: ~296 GB libres de 1.863 GB (doctor).
- Al crecer: el doctor lo canta; limpiar primero caches y duplicados (como Fase A),
  nunca a ojo borrando packs en uso.

## Comprobacion

- `powershell -ExecutionPolicy Bypass -File D:\proyectos\scripts\doctor.ps1`:
  salud de Strata/ComfyUI/Voz, config global y discos.
- `opencode agent list`: confirma que cada pin carga sin error de config.
