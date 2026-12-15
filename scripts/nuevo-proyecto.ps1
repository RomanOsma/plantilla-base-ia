<#
.SYNOPSIS
  Crea un proyecto nuevo desde esta plantilla (ritual de la seccion 3).
.DESCRIPTION
  1) Copia la plantilla al destino SIN la carpeta .git ni node_modules
     (ni el material solo-Base: scripts/memoria-vacia.md,
     ejemplo-mini/ y docs/resumen-v1.2.6.md).
  2) Deja esa memoria vacia como MEMORY.md del proyecto nuevo y hace
     git init limpio y el primer commit en el destino.
  No borra ni sobrescribe nada: si el destino existe y no esta
  vacio, aborta con un mensaje. Si falta tu identidad de Git
  (user.name / user.email), deja el repo iniciado con todo
  anadido y te avisa de configurarla y hacer el commit a mano.
.NOTES
  Uso (desde la raiz de la plantilla, en PowerShell):
    .\scripts\nuevo-proyecto.ps1 -Destino D:\proyectos\mi-proyecto
  Requiere Git instalado (https://git-scm.com).
#>
param(
  [Parameter(Mandatory = $true)][string]$Destino,
  [string]$Nombre
)
$ErrorActionPreference = 'Stop'

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  throw 'No se encuentra Git. Instalalo desde https://git-scm.com y abre una terminal NUEVA.'
}
if (-not (Get-Command robocopy -ErrorAction SilentlyContinue)) {
  throw 'No se encuentra robocopy (viene con Windows). Revisa tu instalacion de Windows.'
}

$plantillaDir = Split-Path -Parent $PSScriptRoot
$plantillaFull = [IO.Path]::GetFullPath($plantillaDir)
if ([IO.Path]::IsPathRooted($Destino)) {
  $destinoFull = [IO.Path]::GetFullPath($Destino)
} else {
  $destinoFull = [IO.Path]::GetFullPath((Join-Path (Get-Location).Path $Destino))
}

if ($destinoFull -eq $plantillaFull -or
    $destinoFull.StartsWith($plantillaFull + '\') -or
    $plantillaFull.StartsWith($destinoFull + '\')) {
  throw 'El destino no puede ser la plantilla ni estar dentro de ella (ni al reves). Elige otra carpeta.'
}

if ((Test-Path $destinoFull) -and (Get-ChildItem -Force $destinoFull | Select-Object -First 1)) {
  throw "El destino '$destinoFull' ya existe y no esta vacio. Elige una carpeta vacia o nueva; no se sobrescribe nada."
}

if (-not $Nombre) { $Nombre = Split-Path -Leaf $destinoFull }

Write-Host "`n==> Creando '$Nombre' en $destinoFull" -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $destinoFull | Out-Null
robocopy $plantillaFull $destinoFull /E /XD .git node_modules ejemplo-mini /XF memoria-vacia.md resumen-v1.2.6.md /NFL /NDL /NJH /NJS | Out-Null
if ($LASTEXITCODE -ge 8) { throw "Fallo la copia de la plantilla (robocopy, codigo $LASTEXITCODE)." }

# La memoria de Base no se hereda: el proyecto nuevo nace con la
# plantilla vacia, byte a byte desde scripts/memoria-vacia.md.
# Con $ErrorActionPreference = 'Stop', si esta copia falla el
# script se detiene en vez de entregar la memoria de Base.
Copy-Item -LiteralPath (Join-Path $plantillaFull 'scripts\memoria-vacia.md') -Destination (Join-Path $destinoFull 'MEMORY.md') -Force

Write-Host "`n==> git init y primer commit" -ForegroundColor Cyan
git -C $destinoFull init | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Fallo git init en el destino.' }
git -C $destinoFull add -A
git -C $destinoFull commit -m 'chore: inicio del proyecto desde plantilla Base' | Out-Null
if ($LASTEXITCODE -ne 0) {
  Write-Host "`n[AVISO] Repo creado y todo anadido, pero el primer commit fallo." -ForegroundColor Yellow
  Write-Host 'Suele faltar tu identidad de Git. Configurala una vez y commitea a mano:'
  Write-Host '  git config --global user.name "Tu nombre"'
  Write-Host '  git config --global user.email "tu@email.com"'
  Write-Host "  git -C '$destinoFull' commit -m 'chore: inicio del proyecto desde plantilla Base'"
} else {
  Write-Host "Proyecto '$Nombre' creado con su primer commit." -ForegroundColor Green
}

Write-Host @'

Siguiente paso:
1) Entra en la carpeta nueva:   cd <destino>
2) Abrela en VS Code:           code .
3) Haz la checklist Primeros 10 minutos de la cabecera
   de LEEME-PRIMERO.txt, en orden.
4) Corre la comprobacion de arranque desde la raiz del
   proyecto nuevo:
   powershell -ExecutionPolicy Bypass -File .\scripts\verificar-plantilla.ps1 -ProyectoNuevo
'@
