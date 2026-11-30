; Inno Setup script for Inventaire (Windows desktop)
; Build: flutter build windows --release --dart-define-from-file=config/env.json
;   (REQUIRED: without it API_KEY is empty and every request returns 401), then
;   "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" installer\installer.iss

#define AppName "Inventaire"
#define AppVersion "1.0.0"
#define AppExe "invontaire_win.exe"
#define SrcDir "..\build\windows\x64\runner\Release"

[Setup]
AppId={{7E3B2A61-4C8D-4F2E-9B1A-5D6C7E8F9A01}
AppName={#AppName}
AppVersion={#AppVersion}
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
; Always show the "choose install folder" page (proposes DefaultDirName)
DisableDirPage=no
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\{#AppExe}
OutputDir=output
OutputBaseFilename=Inventaire_Setup_{#AppVersion}
SetupIconFile=..\windows\runner\resources\app_icon.ico
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
WizardStyle=modern
PrivilegesRequiredOverridesAllowed=dialog

[Languages]
Name: "french"; MessagesFile: "compiler:Languages\French.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#SrcDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{group}\Désinstaller {#AppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent
