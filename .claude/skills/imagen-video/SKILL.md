---
name: imagen-video
description: Úsala cuando el usuario pida generar imágenes o vídeos, o trabajar en ImagenVideo/ComfyUI (FLUX, SDXL, LTX-2), lotes por la noche o control de calidad visual.
---

# Imagen y video en local (ComfyUI)

Proyecto: `D:\proyectos\ImagenVideo`. **Su `AGENTS.md` manda sobre esta skill**; léelo antes de generar. La skill operativa del proyecto es `comfy-artista` (`.opencode/skills/comfy-artista/generar_comfy.py`): úsala primero, no reinventes el pipeline.

## Motores y puertos

- ComfyUI Desktop: `http://127.0.0.1:8188`. Strata (lenguaje): `8080`. LM Studio (visión/sin censura): `1234`, solo cuando hace falta (ver AGENTS).
- Flujos en `ImagenVideo/flujos/`: `flux_api.json` (fotorrealista, ~20-25 s), `sdxl_api.json` (rápido, ~8-12 s), `video_api.json` (LTX-2.3, ~25-40 min/clip).

## Regla de oro de VRAM (no negociable)

- Los 16 GB de la RX 7800 XT son **exclusivos**: nunca a la vez modelos grandes de texto y de imagen/vídeo.
- `generar_comfy.py` ya gestiona el ciclo: descarga LM Studio, para Strata **con puerta de RAM libre ≥16 GB** (sin ella hubo crashes HIP reales), genera, libera VRAM y rearranca Strata. No atajos manuales.

## Cómo generar

- Prompts de generación **en inglés** (mejor calidad); en la conversación se reportan en español con su traducción. Consulta siempre la bible (`bibles/`) para continuidad de personajes/estilo.
- Lanza los scripts con el CWD en la raíz de `ImagenVideo` (los `.py` usan `RAIZ = os.getcwd()`).
- Local por defecto. Nube (`tools.generate_image`/`generate_video`) solo si local no alcanza **y con permiso explícito del usuario**, explicando servicio y coste antes.
- Lotes en PowerShell: `--no-rearrancar-strata` en todas las llamadas menos la última.
- Vídeos/lotes largos: **maratón nocturno** (`scripts/maraton.bat`) en ventana propia vía `Start-Process`, con el retardo de 30 s **obligatorio** antes de ejecutar (el primer job para Strata; sin retardo se corta la respuesta del agente). Log en `logs/maraton_<fecha>.log`.
- Si un job muere a mitad, mira antes los huérfanos en `%LOCALAPPDATA%\Comfy-Desktop\ComfyUI-Shared\output\video\` antes de regenerar.
- Control de calidad: `scripts/qc_*.py`; veredictos en `produccion/puerta_*.md`.
