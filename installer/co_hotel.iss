; co_hotel Inno Setup installer (v1.0.0)
; Build prerequisites:
; 1) Build Release: co_hotel.exe
; 2) Stage with windeployqt into ..\dist\co_hotel_v1.0.0\
; 3) Ensure 3d_modula\ is present in staging
; 4) Compile: ISCC.exe installer\co_hotel.iss

#define MyAppName "Hotel OOP Management System"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "MESSOUAKA ABDELHAY"
#define MyAppExeName "co_hotel.exe"
#define MyAppId "{{8F6D9D2E-6D5D-4A4D-9F0A-COHOTEL100}"

[Setup]
AppId={#MyAppId}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
VersionInfoVersion=1.0.0.0
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
OutputDir=..\Output
OutputBaseFilename=co_hotel-Setup-1.0.0
SetupIconFile=..\app_icon.ico
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
UninstallDisplayIcon={app}\{#MyAppExeName}

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; Staged Release app + Qt runtime/plugins/QML modules + 3d_modula assets (prepared by windeployqt + copy)
Source: "..\dist\co_hotel_v1.0.0\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
