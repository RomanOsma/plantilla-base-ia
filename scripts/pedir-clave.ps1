<#
.SYNOPSIS
  Guarda una clave de API en .env.local de forma segura (generico).
.DESCRIPTION
  - Pide la clave OCULTA (no se ve al escribir).
  - La escribe en .env.local como NOMBRE=clave, conservando el
    resto de variables que ya hubiera en el archivo.
  - Con -Extra puedes guardar ademas otra variable en la misma
    pasada (p. ej. el modelo):  -Extra 'GEMINI_MODEL=gemini-3.8-flash'
  - NO valida la clave contra ningun servicio: cada proyecto usa
    APIs distintas. Para validar, usa el script propio de la app
    si existe (p. ej. configurar-gemini.ps1 en proyectos con Gemini).
.NOTES
  Uso (desde la raiz del proyecto, en PowerShell):
    .\scripts\pedir-clave.ps1
    .\scripts\pedir-clave.ps1 -Nombre GEMINI_API_KEY -Extra 'GEMINI_MODEL=gemini-3.8-flash'
  Despues reinicia tu servidor de desarrollo (Ctrl+C y arranca de
  nuevo) para que lea el .env.local actualizado.
#>
param(
  [string]$Nombre = 'API_KEY',
  [string]$Extra = ''
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$envFile = Join-Path $root '.env.local'

$secureKey = Read-Host "Pega el valor de ${Nombre} (no se mostrara)" -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureKey)
try { $apiKey = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr) }
finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
if ([string]::IsNullOrWhiteSpace($apiKey)) { throw 'La clave esta vacia: no se ha guardado nada.' }

# Conservar el resto de variables: quitar solo las lineas de las
# variables que vamos a escribir ahora.
$nombres = @($Nombre)
if (-not [string]::IsNullOrWhiteSpace($Extra)) {
  $nombres += ($Extra -split '=')[0].Trim()
}
$lineas = @()
if (Test-Path $envFile) {
  $lineas = @(Get-Content $envFile -Encoding UTF8 | Where-Object {
    $linea = $_.Trim()
    $coincide = $false
    foreach ($n in $nombres) {
      if ($linea -match "^$([regex]::Escape($n))\s*=") { $coincide = $true }
    }
    -not $coincide
  })
}
$lineas += "${Nombre}=$apiKey"
if (-not [string]::IsNullOrWhiteSpace($Extra)) { $lineas += $Extra }
# UTF-8 sin BOM: en PS 5.1, Set-Content -Encoding UTF8 anade BOM
# y -Encoding Ascii sustituia los caracteres acentuados por '?'.
[IO.File]::WriteAllLines($envFile, [string[]]$lineas, (New-Object Text.UTF8Encoding($false)))

$apiKey = $null
Write-Host "`nGuardado en: $envFile" -ForegroundColor Green
Write-Host "Recuerda: reinicia tu servidor de desarrollo para que lea el .env.local nuevo."
