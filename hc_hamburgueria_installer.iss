[Setup]
AppName=HC Hamburgueria PDV
AppVersion=1.0.0
DefaultDirName={pf}\HC Hamburgueria PDV
DefaultGroupName=HC Hamburgueria PDV
OutputDir=Output
OutputFile=HC_Hamburgueria_PDV_Setup.exe
SetupIconFile=icon.ico
Compression=lzma
SolidCompression=yes

[Languages]
Name: "brazilian"
MessagesFile: "compiler:Languages\Brazilian.isl"

[Files]
Source: "build\windows\x64\runner\Release\flutter_application_1.exe"; DestDir: "{app}"
Source: "GUIA_SUPABASE.md"; DestDir: "{app}"
Source: "README.md"; DestDir: "{app}"

[Icons]
Name: "{group}\HC Hamburgueria PDV"; Filename: "{app}\flutter_application_1.exe"
Name: "{commondesktop}\HC Hamburgueria PDV"; Filename: "{app}\flutter_application_1.exe"

[Run]
Filename: "{app}\flutter_application_1.exe"; Description: "Executar HC Hamburgueria PDV"; Flags: nowait postinstall skipifsilent

[Code]
function InitializeSetup(): Boolean;
begin
  Result := True;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then
  begin
    // Mensagem de boas-vindias
    MsgBox('Bem-vindo ao HC Hamburgueria PDV!' + #13#10 +
          'Sistema profissional de ponto de venda para hamburguerias.' + #13#10 +
          #13#10 +
          'Após a instalação:' + #13#10 +
          '1. Configure o Supabase seguindo o GUIA_SUPABASE.md' + #13#10 +
          '2. Execute o aplicativo' + #13#10 +
          '3. Use: admin/admin para login' + #13#10 +
          #13#10 +
          'Suporte: Desenvolvedor' + #13#10 +
          'Versão: 1.0.0',
          mbInformation, MB_OK);
  end;
end;
