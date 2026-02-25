@echo off
echo ========================================
echo CRIANDO ATALHO HC HAMBURGERIA v1.1.0
echo ========================================
echo.

echo [1/4] Verificando se o aplicativo esta instalado...
if not exist "%ProgramFiles%\HC Hamburgueria PDV\flutter_application_1.exe" (
    echo ERRO: Aplicativo nao encontrado!
    echo Por favor, instale o HC Hamburgueria PDV primeiro.
    pause
    exit /b 1
)

echo [2/4] Criando atalho na area de trabalho...
powershell -Command "$WshShell = New-Object -comObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%USERPROFILE%\Desktop\HC Hamburgueria PDV v1.1.0.lnk'); $Shortcut.TargetPath = '%ProgramFiles%\HC Hamburgueria PDV\flutter_application_1.exe'; $Shortcut.IconLocation = '%ProgramFiles%\HC Hamburgueria PDV\hc_icon.png'; $Shortcut.Description = 'PDV Profissional - Ingredientes vs Adicionais v1.1.0'; $Shortcut.Save()"

echo [3/4] Criando atalho no Menu Iniciar...
powershell -Command "$WshShell = New-Object -comObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%APPDATA%\Microsoft\Windows\Start Menu\Programs\HC Hamburgueria PDV v1.1.0.lnk'); $Shortcut.TargetPath = '%ProgramFiles%\HC Hamburgueria PDV\flutter_application_1.exe'; $Shortcut.IconLocation = '%ProgramFiles%\HC Hamburgueria PDV\hc_icon.png'; $Shortcut.Description = 'Sistema Profissional de PDV com Ingredientes e Adicionais'; $Shortcut.Save()"

echo [4/4] Criando atalho de Quick Launch...
powershell -Command "$WshShell = New-Object -comObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%APPDATA%\Microsoft\Internet Explorer\Quick Launch\HC Hamburgueria PDV.lnk'); $Shortcut.TargetPath = '%ProgramFiles%\HC Hamburgueria PDV\flutter_application_1.exe'; $Shortcut.IconLocation = '%ProgramFiles%\HC Hamburgueria PDV\hc_icon.png'; $Shortcut.Description = 'PDV Profissional v1.1.0'; $Shortcut.Save()"

echo.
echo ========================================
echo ATALHOS CRIADOS COM SUCESSO!
echo ========================================
echo.
echo Atalhos criados:
echo - Area de Trabalho: HC Hamburgueria PDV v1.1.0
echo - Menu Iniciar: HC Hamburgueria PDV v1.1.0  
echo - Quick Launch: HC Hamburgueria PDV
echo.
echo Caracteristicas:
echo - Icone personalizado do HC Hamburgueria
echo - Versao v1.1.0 (Ingredientes vs Adicionais)
echo - Descricao informativa
echo - Acesso rapido ao sistema
echo.
echo Para testar:
echo 1. Clique no atalho da area de trabalho
echo 2. Aguarde o aplicativo abrir
echo 3. Confirme se o icone esta correto
echo.
echo ========================================
pause
