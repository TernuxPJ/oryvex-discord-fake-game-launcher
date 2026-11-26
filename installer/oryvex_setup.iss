#ifndef MyAppVersion
  #define MyAppVersion "1.0.0"
#endif
#ifndef MyAppTag
  #define MyAppTag "v1.0.0"
#endif

#define MyAppName "Oryvex Discord Fake Game Launcher"
#define MyAppPublisher "Oryvex"
#define MyAppURL "https://github.com/oryvexofficial/oryvex-discord-fake-game-launcher"
#define MyAppExeName "oryvex_discord_fake_game_launcher.exe"

[Setup]
AppId={{8E74A690-4A31-4E53-9F7B-74C9F3A05E21}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL=https://github.com/oryvexofficial/oryvex-discord-fake-game-launcher/releases
DefaultDirName={autopf}\Oryvex\DiscordFakeGameLauncher
DefaultGroupName=Oryvex
AllowNoIcons=yes
OutputDir=..\dist
OutputBaseFilename=Oryvex-Discord-Fake-Game-Launcher-{#MyAppTag}-Windows-x64-Setup
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\Uninstall {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
