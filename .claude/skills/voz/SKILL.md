---
name: voz
description: Úsala cuando el usuario pida escuchar al agente, activar o desactivar la voz (/voz on|off|perfil|estado), usar push-to-talk, cambiar la voz o enviar audio al móvil.
---

# Voz local para agentes

Proyecto: `D:\proyectos\Voz`. El plugin global de OpenCode (`Voz/plugin/server.js`) habla solo las respuestas finales y las manda a `http://127.0.0.1:17890/hablar`.

## Activar y parar

- `/voz on` — activa: arranca servidor de voz + push-to-talk y pone `activado:true` en `Voz/estado.json`.
- `/voz off` — desactiva y **detiene todo**, sin enlace de audio.
- `/voz perfil <nombre>` — cambia el perfil. `/voz estado` — consulta.
- Equivalente manual: `D:\proyectos\Voz\arrancar.bat` / `detener.bat` (delegan en `.ps1`).
- Salud: `GET http://127.0.0.1:17890/salud`. Tests: `C:\Users\roman\AppData\Local\Programs\Python\Python312\python.exe -m unittest discover -s tests` desde `D:\proyectos\Voz` (17 tests).

## Perfiles (en `Voz/perfiles.json`)

- `ximena-amiga` (`es-ES-XimenaNeural`, modo humanizado `amiga`) — por defecto para teamleader/planner/general.
- `alvaro-claro` (modo `claro`) — para `implementer`/`reviewer`/`explore`.
- Otros acentos es-MX/es-AR/es-CO y motores locales sin internet (`kokoro-alex`, `qwen-acento-caracter`) en CPU.
- Edge TTS no usa VRAM; Kokoro/Qwen3 corren en CPU: la voz convive con Strata/ComfyUI.

## Como suena (humanizado local)

- `motor.limpiar_texto` deja prosa legible (sin código, rutas, tablas ni markdown) y corta a ~550 caracteres: **un audio de ~1 minuto cabe en un solo envío**; textos largos se truncan por la última frase.
- `motor.humanizar_texto` quita muletillas y parte frases largas sin reescribir el contenido. Modo `amiga` (frases cortas) o `claro` (ordenadas), según `humanizar_modo` del perfil.
- No enviar nunca secretos ni datos sensibles al TTS: sale por red (Edge) salvo motores locales.

## Movil en la misma wifi

- Con la voz activa, abre `http://<IP-del-PC>:17890/voz_web.html` y déjala abierta (modo Auto, polling 2 s, cola sin cortes).
- Android puede pedir un toque a «Escuchar ahora» la primera vez (autoplay bloqueado); después suenan solas con la pestaña abierta.
- Fuera de la wifi/LAN: usa la skill `tailscale-acceso`.
