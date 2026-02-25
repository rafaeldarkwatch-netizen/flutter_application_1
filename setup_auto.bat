@echo off
echo ========================================
echo HC HAMBURGUERIA - SETUP AUTOMATICO
echo ========================================
echo.

echo [1/5] Verificando Flutter...
flutter --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERRO: Flutter nao encontrado!
    echo Por favor, instale o Flutter primeiro:
    echo https://flutter.dev/docs/get-started/install/windows
    pause
    exit /b 1
)
echo Flutter encontrado: OK

echo.
echo [2/5] Instalando dependencias...
flutter pub get
if %errorlevel% neq 0 (
    echo ERRO: Falha ao instalar dependencias!
    pause
    exit /b 1
)
echo Dependencias instaladas: OK

echo.
echo [3/5] Configurando Supabase...
echo.
echo ATENCAO: Voce precisa configurar o Supabase manualmente!
echo.
echo 1. Acesse: https://supabase.com
echo 2. Crie projeto: hc-hamburgueria-pdv
echo 3. Copie URL e API Key
echo 4. Edite o arquivo: lib\supabase_config.dart
echo 5. Siga o GUIA_SUPABASE.md
echo.
echo Pressione qualquer tecla quando terminar de configurar...
pause >nul

echo.
echo [4/5] Compilando aplicativo...
flutter build windows --release
if %errorlevel% neq 0 (
    echo ERRO: Falha ao compilar!
    pause
    exit /b 1
)
echo Aplicativo compilado: OK

echo.
echo [5/5] Criando atalho na area de trabalho...
set "EXE_PATH=%~dp0build\windows\x64\runner\Release\flutter_application_1.exe"
set "SHORTCUT=%USERPROFILE%\Desktop\HC Hamburgueria PDV.lnk"

powershell "$s=(New-Object -COM WScript.Shell).CreateShortcut('%SHORTCUT%');$s.TargetPath='%EXE_PATH%';$s.Save()"

echo Atalho criado na area de trabalho: OK

echo.
echo ========================================
echo SETUP CONCLUIDO COM SUCESSO!
echo ========================================
echo.
echo O aplicativo esta pronto para usar!
echo.
echo Arquivos importantes:
echo - Executavel: %EXE_PATH%
echo - Atalho: %SHORTCUT%
echo - Guia Supabase: GUIA_SUPABASE.md
echo.
echo Para usar em outras maquinas:
echo 1. Copie a pasta flutter_application_1
echo 2. Execute este setup.bat em cada maquina
echo 3. Configure o Supabase (uma vez apenas)
echo.
echo Pressione qualquer tecla para abrir o app...
pause >nul

start "" "%EXE_PATH%"
