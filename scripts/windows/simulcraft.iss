#ifndef AppVersion
#define AppVersion "0.1.0"
#endif

[Setup]
AppId={{B62E8C34-6B2A-4DBA-BD96-FA07C96F1E7D}
AppName=SimulCraft
AppVersion={#AppVersion}
AppPublisher=SimulCraft
AppPublisherURL=https://github.com/kodkapsul/SimulCraft
AppSupportURL=https://github.com/kodkapsul/SimulCraft/issues
AppUpdatesURL=https://github.com/kodkapsul/SimulCraft/releases
DefaultDirName={autopf}\SimulCraft
DefaultGroupName=SimulCraft
OutputDir=..\..\release-assets
OutputBaseFilename=SimulCraft-{#AppVersion}-windows-x86_64-setup
SetupIconFile=..\..\resources\icons\simulcraft.ico
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
WizardStyle=modern
PrivilegesRequired=lowest

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Files]
Source: "..\..\dist\windows\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{group}\SimulCraft"; Filename: "{app}\SimulCraft.exe"
Name: "{autodesktop}\SimulCraft"; Filename: "{app}\SimulCraft.exe"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Shortcuts:"

[Run]
Filename: "{app}\SimulCraft.exe"; Description: "Launch SimulCraft"; Flags: nowait postinstall skipifsilent
