---
name: tailscale-acceso
description: Úsala para acceder desde fuera de la LAN a un servicio web local (voz, servidores de desarrollo) vía Tailscale o Tailscale Serve, o cuando el móvil no conecta por estar en otra wifi.
---

# Acceso fuera de la LAN con Tailscale

Caso de uso habitual: escuchar la voz o abrir una página local desde el móvil **fuera de la wifi de casa**. En este PC: tailnet `tail5d1127`, equipo `pc` (`100.98.221.17`), teléfono `oppo-reno13-5g`.

## Diagnóstico en orden

1. `tailscale status` — si dice `Tailscale is stopped`, arranca con `tailscale up` (funciona sin elevación).
2. `tailscale ip -4` — la IP tailnet (100.x). Ojo: puede responder aunque el backend estaba parado; manda el `status`.
3. Que el móvil aparezca conectado (no `offline, last seen...`). La app de Tailscale del teléfono tiene que estar **activada**; eso solo lo pulsa el usuario en su móvil.
4. Servicio local sano por dentro primero: prueba el endpoint en `127.0.0.1:<puerto>` antes de culpar a la red.

## Publicar con Tailscale Serve (recomendado)

```powershell
tailscale serve --bg --https=443 http://127.0.0.1:<puerto>
tailscale serve status          # ver qué hay publicado
tailscale serve --https=443 off # quitarlo
```

- Da una URL `https://<equipo>.<tailnet>.ts.net/` solo visible dentro del tailnet, sin abrir puertos en el router ni tocar el firewall de inbound.
- Voz ya publicado: `https://pc.tail5d1127.ts.net` → `127.0.0.1:17890`.
- Verifica desde el PC pidiendo la URL HTTPS (debe dar 200) antes de decirle nada al usuario.

## Alternativa por IP tailnet directa

- `http://100.98.221.17:<puerto>/...` funciona si hay regla inbound permitida (ejemplo ya creada: `Voz-17890`, TCP 17890). Crear reglas nuevas con `netsh advfirewall` exige **terminal elevada**: no lo intentes en silencio; pide al usuario que lo ejecute como administrador.
- Dentro de la LAN sigue valiendo la IP local (`192.168.1.16` aquí).

## Lección de la web de voz (aplica a cualquier página local)

- Si la página se sirve por HTTPS, **no puede llamar por JS a `http://host:puerto`** (mixed-content bloqueado por el navegador: «Sin conexión con el servidor…»).
- Las páginas locales deben llamar a su **mismo origen** (`window.location.origin`) cuando el campo de host coincide con el actual, y solo usar `http://host:puerto` si el usuario teclea otro host a mano. Así la misma página funciona en LAN (`:17890`) y por Serve (`:443`).
