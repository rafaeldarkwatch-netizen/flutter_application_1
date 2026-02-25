[Setup]
; Informações do Setup
AppName=HC Hamburgueria PDV
AppVersion=1.1.0
AppPublisher=HC Hamburgueria
AppPublisherURL=https://hamburgueria.com
AppSupportURL=https://hamburgueria.com/suporte
AppUpdatesURL=https://hamburgueria.com/updates
DefaultDirName={pf}\HC Hamburgueria PDV
DefaultGroupName=HC Hamburgueria PDV
AllowNoIcons=yes
OutputDir=Instalador
OutputBaseFilename=HC_Hamburgueria_Setup_v1.1.0
Compression=lzma
SolidCompression=yes
WizardStyle=modern

; Requisitos
MinVersion=6.1sp1
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "quicklaunchicon"; Description: "{cm:CreateQuickLaunchIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; Arquivos do aplicativo
Source: "build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "DOC\*"; DestDir: "{app}\imagens"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "hc_icon.png"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\HC Hamburgueria PDV v1.1.0"; Filename: "{app}\flutter_application_1.exe"; IconFilename: "{app}\hc_icon.png"; Comment: "Sistema Profissional de PDV com Ingredientes e Adicionais"
Name: "{group}\{cm:UninstallProgram,HC Hamburgueria PDV}"; Filename: "{uninstallexe}"
Name: "{commondesktop}\HC Hamburgueria PDV v1.1.0"; Filename: "{app}\flutter_application_1.exe"; Tasks: desktopicon; IconFilename: "{app}\hc_icon.png"; Comment: "PDV Profissional - Ingredientes vs Adicionais"
Name: "{userappdata}\Microsoft\Internet Explorer\Quick Launch\HC Hamburgueria PDV"; Filename: "{app}\flutter_application_1.exe"; Tasks: quicklaunchicon; IconFilename: "{app}\hc_icon.png"

[Run]
Filename: "{app}\flutter_application_1.exe"; Description: "Iniciar HC Hamburgueria PDV"; Flags: nowait postinstall skipifsilent
