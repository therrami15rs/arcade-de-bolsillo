; ================================================================
;  Instalador de "Arcade de bolsillo" (Inno Setup)
;  Lo compila COMPILAR.ps1; también puedes abrirlo en Inno Setup y
;  darle Compilar (usa la versión 1.0.0 si no se indica otra).
; ================================================================
#define MyAppName "Arcade de bolsillo"
#ifndef MyAppVersion
  #define MyAppVersion "1.0.0"
#endif
#define MyAppPublisher "Ramiro Rojas"
#define MyAppExeName "arcade_de_bolsillo.exe"
#define BuildDir "..\build\windows\x64\runner\Release"

[Setup]
; GUID fijo: identifica la app para que las actualizaciones se instalen encima.
; NO lo cambies entre versiones.
AppId={{6D104679-E364-4B30-AF42-D262FC04B3C9}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={localappdata}\Programs\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
DisableDirPage=auto
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
WizardStyle=modern
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName}
OutputDir=salida
OutputBaseFilename=Instalar_ArcadeDeBolsillo_{#MyAppVersion}
Compression=lzma2
SolidCompression=yes
CloseApplications=yes

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
; Cierra el juego si está abierto antes de borrar sus archivos.
Filename: "{sys}\taskkill.exe"; Parameters: "/F /IM {#MyAppExeName}"; Flags: runhidden; RunOnceId: "CerrarArcade"
