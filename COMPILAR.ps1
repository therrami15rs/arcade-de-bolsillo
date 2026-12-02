# ==================================================================
#  COMPILAR.ps1 - Arcade de bolsillo
#  Genera: APK para Android + instalador .exe para Windows.
#  No lo abras directo: dale doble clic a COMPILAR.bat
# ==================================================================
$ErrorActionPreference = 'Stop'

$NombreApp  = 'Arcade de bolsillo'
$ExeApp     = 'arcade_de_bolsillo.exe'      # BINARY_NAME de windows\CMakeLists.txt
$ArchivoIss = 'instalador\arcade_de_bolsillo.iss'
$CarpetaRel = 'build\windows\x64\runner\Release'
$ApkRel     = 'build\app\outputs\flutter-apk\app-release.apk'

Set-Location -LiteralPath $PSScriptRoot
# Todo lo que sale en pantalla se guarda también en compilar_log.txt
try { Start-Transcript -LiteralPath (Join-Path $PSScriptRoot 'compilar_log.txt') -Force | Out-Null } catch { }

function Paso([string]$t) { Write-Host ""; Write-Host "==> $t" -ForegroundColor Cyan }
function Ok([string]$t)   { Write-Host "    OK: $t" -ForegroundColor Green }
function Fallar([string]$t) {
  Write-Host ""
  Write-Host "  ********************  ERROR  ********************" -ForegroundColor Red
  Write-Host "  $t" -ForegroundColor Red
  Write-Host "  *************************************************" -ForegroundColor Red
  Write-Host ""
  try { Stop-Transcript | Out-Null } catch { }
  Read-Host 'Presiona Enter para cerrar'
  exit 1
}
# Ejecuta un comando externo y revisa $LASTEXITCODE.
function Ejecutar([string]$titulo, [scriptblock]$comando) {
  Paso $titulo
  # Los avisos que los programas escriben como "error" no deben detener el script;
  # lo que manda es el código de salida ($LASTEXITCODE).
  $anterior = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  & $comando 2>&1 | ForEach-Object { "$_" } | Out-Host
  $ErrorActionPreference = $anterior
  if ($LASTEXITCODE -ne 0) { Fallar "Falló: $titulo (código $LASTEXITCODE). Revisa los mensajes de arriba." }
  Ok $titulo
}

function Buscar-ISCC {
  $raices = @($env:ProgramFiles, ${env:ProgramFiles(x86)}, (Join-Path $env:LOCALAPPDATA 'Programs')) |
            Where-Object { $_ -and (Test-Path -LiteralPath $_) }
  foreach ($r in $raices) {
    $dirs = Get-ChildItem -LiteralPath $r -Directory -Filter 'Inno Setup*' -ErrorAction SilentlyContinue |
            Sort-Object Name -Descending
    foreach ($d in $dirs) {
      $c = Join-Path $d.FullName 'ISCC.exe'
      if (Test-Path -LiteralPath $c) { return $c }
    }
  }
  # También buscar en el registro (programas instalados).
  $claves = @(
    'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*')
  foreach ($k in $claves) {
    $items = Get-ItemProperty -Path $k -ErrorAction SilentlyContinue |
             Where-Object { $_.DisplayName -like 'Inno Setup*' -and $_.InstallLocation }
    foreach ($i in $items) {
      $c = Join-Path $i.InstallLocation 'ISCC.exe'
      if (Test-Path -LiteralPath $c) { return $c }
    }
  }
  return $null
}

try {
  Write-Host "=============================================" -ForegroundColor Yellow
  Write-Host "  Compilando: $NombreApp   (script versión 3)" -ForegroundColor Yellow
  Write-Host "  Carpeta:    $PSScriptRoot" -ForegroundColor Yellow
  Write-Host "=============================================" -ForegroundColor Yellow

  # 0) Revisiones previas
  Paso 'Revisando herramientas'
  if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    Fallar 'No encuentro Flutter. Revisa que C:\src\flutter\bin (o donde lo tengas) esté en el PATH.'
  }
  if (-not (Test-Path -LiteralPath 'pubspec.yaml')) { Fallar 'COMPILAR.bat debe estar en la carpeta del proyecto (junto a pubspec.yaml).' }
  $iscc = Buscar-ISCC
  if (-not $iscc) { Fallar 'No encuentro Inno Setup (ISCC.exe). Instálalo de https://jrsoftware.org/isdl.php' }
  Ok "Inno Setup: $iscc"
  $m = Select-String -LiteralPath 'pubspec.yaml' -Pattern '^version:\s*([0-9]+\.[0-9]+\.[0-9]+)'
  $Version = if ($m) { $m.Matches[0].Groups[1].Value } else { '1.0.0' }
  Ok "Versión: $Version"

  # 1) Paquetes y compilaciones
  Ejecutar 'Descargando paquetes (flutter pub get)' { flutter pub get }
  # Carpeta para compartir en el Escritorio (respeta OneDrive)
  $escritorio = [Environment]::GetFolderPath('Desktop')
  $destino = Join-Path $escritorio (($NombreApp -replace ' ', '_') + '_para_compartir')
  New-Item -ItemType Directory -Force -Path $destino | Out-Null

  Ejecutar 'Compilando APK de Android (la primera vez tarda varios minutos)' { flutter build apk --release }
  if (-not (Test-Path -LiteralPath $ApkRel)) { Fallar "No se encontró el APK en $ApkRel" }
  $apkFinal = Join-Path $destino "ArcadeDeBolsillo_$Version.apk"
  Copy-Item -LiteralPath $ApkRel -Destination $apkFinal -Force
  Ok "APK copiado a $apkFinal"

  # El plugin del navegador interno para Windows necesita NuGet (nuget.exe).
  # Si no está instalado, se descarga una sola vez a la carpeta tool\.
  Paso 'Revisando NuGet (lo necesita la versión de Windows)'
  if (-not (Get-Command nuget -ErrorAction SilentlyContinue)) {
    $nuget = Join-Path $PSScriptRoot 'tool\nuget.exe'
    if (-not (Test-Path -LiteralPath $nuget)) {
      Write-Host '    Descargando nuget.exe de dist.nuget.org (una sola vez)...'
      [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
      Invoke-WebRequest -Uri 'https://dist.nuget.org/win-x86-commandline/latest/nuget.exe' -OutFile $nuget -UseBasicParsing
    }
    $env:PATH = (Join-Path $PSScriptRoot 'tool') + ';' + $env:PATH
  }
  if (-not (Get-Command nuget -ErrorAction SilentlyContinue)) { Fallar 'No pude preparar nuget.exe. Revisa tu conexión a internet.' }
  Ok ("NuGet listo: " + (Get-Command nuget).Source)
  # Si una compilación anterior falló sin NuGet, CMake guardó "NUGET-NOTFOUND"
  # en su caché; se borra para que lo vuelva a buscar.
  $cache = 'build\windows\x64\CMakeCache.txt'
  if ((Test-Path -LiteralPath $cache) -and (Select-String -LiteralPath $cache -Pattern 'NUGET-NOTFOUND' -Quiet)) {
    Remove-Item -LiteralPath 'build\windows' -Recurse -Force
    Ok 'Se limpió la caché vieja de CMake (build\windows)'
  }

  # Visual Studio nuevo marca como error las corrutinas "experimentales"
  # que usa el paquete del navegador interno; esta opción lo vuelve aviso.
  $env:CL = '/D_SILENCE_EXPERIMENTAL_COROUTINE_DEPRECATION_WARNINGS'
  Ejecutar 'Compilando programa de Windows' { flutter build windows --release }
  Remove-Item Env:\CL -ErrorAction SilentlyContinue

  if (-not (Test-Path -LiteralPath (Join-Path $CarpetaRel $ExeApp))) { Fallar "No se encontró $ExeApp en $CarpetaRel" }

  # 2) DLLs de Visual C++ junto al .exe (así no hace falta instalar VC++ Redistributable)
  Paso 'Copiando DLLs de Visual C++'
  foreach ($dll in 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll') {
    $origen = Join-Path $env:WINDIR "System32\$dll"
    if (Test-Path -LiteralPath $origen) {
      Copy-Item -LiteralPath $origen -Destination $CarpetaRel -Force
      Ok $dll
    } else {
      Write-Host "    Aviso: no encontré $origen (instala 'Microsoft Visual C++ Redistributable x64')." -ForegroundColor Yellow
    }
  }

  # 4) Instalador con Inno Setup
  Ejecutar 'Creando instalador de Windows (Inno Setup)' { & $iscc "/DMyAppVersion=$Version" "/O$destino" $ArchivoIss }

  # 5) Copiar APK y guía
  Paso 'Copiando la guía'
  if (Test-Path -LiteralPath 'Guia_de_instalacion.pdf') {
    Copy-Item -LiteralPath 'Guia_de_instalacion.pdf' -Destination $destino -Force
    Ok 'Guia_de_instalacion.pdf'
  }

  Write-Host ""
  Write-Host "=============================================" -ForegroundColor Green
  Write-Host "  ¡LISTO! Todo quedó en:" -ForegroundColor Green
  Write-Host "  $destino" -ForegroundColor Green
  Write-Host "=============================================" -ForegroundColor Green
  Start-Process explorer.exe $destino
  try { Stop-Transcript | Out-Null } catch { }
  Read-Host 'Presiona Enter para cerrar'
  exit 0
}
catch {
  Fallar $_.Exception.Message
}
