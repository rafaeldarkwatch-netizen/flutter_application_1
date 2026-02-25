@echo off
echo ========================================
echo HC Hamburgueria - Instalador COM ÍCONE
echo ========================================
echo.
echo Este script vai instalar o HC Hamburgueria com ícone personalizado
echo.

REM Criar diretório de instalação
set INSTALL_DIR=C:\HC_Hamburgueria
echo Criando diretório de instalação em %INSTALL_DIR%...
if not exist "%INSTALL_DIR%" (
    mkdir "%INSTALL_DIR%"
)

echo Copiando arquivos do aplicativo com ícone personalizado...
xcopy "build\windows\x64\runner\Release\*" "%INSTALL_DIR%\" /E /H /C /I /Y

echo Criando atalho na área de trabalho com ícone personalizado...
powershell -Command "$desktop = [Environment]::GetFolderPath('Desktop'); $target = '%INSTALL_DIR%\flutter_application_1.exe'; $shortcut = Join-Path $desktop 'HC Hamburgueria.lnk'; $shell = New-Object -ComObject WScript.Shell; $link = $shell.CreateShortcut($shortcut); $link.TargetPath = $target; $link.WorkingDirectory = '%INSTALL_DIR%'; $link.Description = 'HC Hamburgueria - Sistema PDV'; $link.Save()"

echo.
echo ========================================
echo Instalação concluída com sucesso!
echo ========================================
echo.
echo ✅ O aplicativo foi instalado em: %INSTALL_DIR%
echo ✅ Um atalho foi criado na sua área de trabalho
echo ✅ Ícone personalizado HC Hamburgueria aplicado
echo.
echo Agora o aplicativo terá o ícone HC Hamburgueria em todos os lugares!
echo.
pause
