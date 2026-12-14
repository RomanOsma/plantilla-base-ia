<#
.SYNOPSIS
  Comprueba que tienes instalado lo necesario para usar la plantilla.
.DESCRIPTION
  Solo lee el sistema: NO instala ni cambia nada. Para cada cosa
  que falte te dice el comando o la web para instalarla.
  Comprueba: Node.js, npm, Git, VS Code (comando code) y OpenCode.
  Google Cloud CLI es opcional (solo si quieres usar su MCP).
.NOTES
  Uso (desde la raiz de la plantilla, en PowerShell):
    .\scripts\comprobar-entorno.ps1
#>
$ErrorActionPreference = 'Continue'

function Probar-Comando {
  param([string]$Nombre, [string]$QueEs, [string]$Instalar)
  $cmd = Get-Command $Nombre -ErrorAction SilentlyContinue
  if ($cmd) {
    $ver = & $Nombre --version 2>$null | Select-Object -First 1
    Write-Host "[OK]     $QueEs ($Nombre) $ver" -ForegroundColor Green
  } else {
    Write-Host "[FALTA]  $QueEs ($Nombre) -> $Instalar" -ForegroundColor Yellow
  }
}

Write-Host "`n=== Comprobacion del entorno (plantilla base) ===`n" -ForegroundColor Cyan
Probar-Comando 'node'     'Node.js'              'descarga Node LTS desde https://nodejs.org'
Probar-Comando 'npm'      'npm (viene con Node)' 'se instala junto a Node.js'
Probar-Comando 'git'      'Git'                  'descarga Git desde https://git-scm.com'
Probar-Comando 'code'     'VS Code'              'descarga VS Code desde https://code.visualstudio.com'
Probar-Comando 'opencode' 'OpenCode (CLI)'       'ejecuta .\scripts\instalar-opencode.ps1'
Write-Host "`n[OPCIONAL] Google Cloud CLI (gcloud): solo si quieres el MCP de Google Cloud." -ForegroundColor DarkCyan
Probar-Comando 'gcloud'   'Google Cloud CLI'     'https://cloud.google.com/sdk/docs/install'
Write-Host "`nSi falta algo: instala ese elemento y abre una terminal NUEVA de PowerShell antes de seguir."
Write-Host "Despues, conecta tus proveedores una sola vez:  opencode auth login"
Write-Host "(Sin conectar ninguno, OpenCode ya funciona con sus modelos gratuitos.)"

# Pausa final solo en consola interactiva (si alguien lo lanzo con
# doble clic / "Ejecutar con PowerShell", que pueda leer el resultado).
# Con la entrada redirigida (automatizacion) no espera nada.
if (-not [Console]::IsInputRedirected) {
  Write-Host "`nPulsa Enter para cerrar esta ventana..."
  [void][Console]::ReadLine()
}
