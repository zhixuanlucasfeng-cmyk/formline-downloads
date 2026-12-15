#ifndef AppVersion
  #error AppVersion must be supplied by the release build
#endif

[Setup]
AppId=app.formline.editor
AppName=Formline
AppVersion={#AppVersion}
AppPublisher=Formline
VersionInfoVersion={#AppVersion}
VersionInfoDescription=Formline Installer
DefaultDirName={localappdata}\Programs\Formline
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
SetupArchitecture=x86
ArchitecturesAllowed=x64os or arm64
ArchitecturesInstallIn64BitMode=x64os or arm64
MinVersion=10.0
WizardStyle=modern
ShowLanguageDialog=no
LanguageDetectionMethod=uilanguage
SetupIconFile=formline.ico
UninstallDisplayIcon={app}\Formline.exe
OutputBaseFilename=Formline-Setup
OutputDir=out
Compression=lzma2/normal
SolidCompression=yes

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "zh"; MessagesFile: "compiler:Languages\ChineseSimplified.isl"

[Files]
Source: "Formline-win32-x64\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: not IsArm64
Source: "Formline-win32-arm64\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs solidbreak; Check: IsArm64

[Icons]
Name: "{userprograms}\Formline"; Filename: "{app}\Formline.exe"; WorkingDir: "{app}"
Name: "{userdesktop}\Formline"; Filename: "{app}\Formline.exe"; WorkingDir: "{app}"

[Run]
Filename: "{app}\Formline.exe"; Description: "{cm:LaunchProgram,Formline}"; Flags: nowait postinstall skipifsilent
