<#
.SYNOPSIS
  Instala el comando de terminal de OpenCode (opencode) en Windows.
.DESCRIPTION
  Hace exactamente lo que funciona en un PC limpio:
  1) Permite una vez el script de instalacion del paquete en tu
     cuenta de usuario (npm config allow-scripts).
  2) Instala el paquete global opencode-ai con npm.
  3) Comprueba "opencode --version".
  NO pide ni guarda tus claves: eso va aparte, con
  "opencode auth login" en tu terminal, solo si quieres
  conectar OpenRouter o Google. Sin ese paso, OpenCode ya
  funciona con sus modelos gratuitos (opencode/big-pickle
  y similares), sin claves ni coste.
  IMPORTANTE: al terminar, CIERRA la terminal y abre una
  NUEVA: las terminales ya abiertas no ven el comando nuevo.
.NOTES
  Uso (desde la raiz de la plantilla, en PowerShell):
    .\scripts\instalar-opencode.ps1
  Requiere Node.js >= 18 (npm). Si falta Node, instalalo
  primero desde https://nodejs.org (version LTS).
#>
$ErrorActionPreference = 'Stop'

if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
  throw 'No se encuentra Node.js. Instalalo (LTS) desde https://nodejs.org y abre una terminal NUEVA.'
}
if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
  throw 'No se encuentra npm (viene incluido con Node.js).'
}

Write-Host "`n==> Permitiendo el script de instalacion de opencode-ai (solo tu usuario)" -ForegroundColor Cyan
npm config set allow-scripts=opencode-ai --location=user
if ($LASTEXITCODE -ne 0) { throw 'Fallo al guardar el permiso de npm.' }

Write-Host "`n==> Instalando OpenCode (puede tardar un minuto)" -ForegroundColor Cyan
npm install -g opencode-ai
if ($LASTEXITCODE -ne 0) { throw 'Fallo la instalacion de opencode-ai. Revisa tu conexion e intentalo de nuevo.' }

Write-Host "`n==> Comprobacion" -ForegroundColor Cyan
$cmd = Get-Command opencode -ErrorAction SilentlyContinue
if ($cmd) {
  Write-Host "opencode detectado: $(opencode --version)" -ForegroundColor Green
} else {
  Write-Host "Instalado, pero esta ventana aun no lo ve (normal en Windows)." -ForegroundColor Yellow
}

Write-Host @'

Siguiente paso:
1) CIERRA esta ventana de PowerShell y abre una NUEVA.
2) Comprueba:  opencode --version
3) (Opcional) Conecta tus proveedores, una sola vez para
   todos tus proyectos:
     opencode auth login
   Elige OpenRouter o Google y pega TU clave en la terminal.
   Sin este paso, OpenCode ya funciona con sus modelos
   gratuitos (opencode/big-pickle y similares).
'@

# Pausa final solo en consola interactiva (ver comprobar-entorno.ps1).
if (-not [Console]::IsInputRedirected) {
  Write-Host "`nPulsa Enter para cerrar esta ventana..."
  [void][Console]::ReadLine()
}
