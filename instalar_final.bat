@echo off
echo ========================================
echo HC HAMBURGUERIA - INSTALADOR FINAL
echo ========================================
echo.
echo ✅ COM SEU ÍCONE PERSONALIZADO ✅
echo.

REM Criar diretório de instalação
set INSTALL_DIR=C:\HC_Hamburgueria
echo Criando diretório de instalação em %INSTALL_DIR%...
if not exist "%INSTALL_DIR%" (
    mkdir "%INSTALL_DIR%"
)

echo Copiando arquivos do aplicativo COM SEU ÍCONE...
xcopy "build\windows\x64\runner\Release\*" "%INSTALL_DIR%\" /E /H /C /I /Y

echo Criando atalho na área de trabalho COM SEU ÍCONE...
powershell -Command "$desktop = [Environment]::GetFolderPath('Desktop'); $target = '%INSTALL_DIR%\flutter_application_1.exe'; $shortcut = Join-Path $desktop 'HC Hamburgueria.lnk'; $shell = New-Object -ComObject WScript.Shell; $link = $shell.CreateShortcut($shortcut); $link.TargetPath = $target; $link.WorkingDirectory = '%INSTALL_DIR%'; $link.Description = 'HC Hamburgueria - Sistema PDV com Ícone Personalizado'; $link.Save()"

echo.
echo ========================================
echo ✅ INSTALAÇÃO CONCLUÍDA COM SUCESSO! ✅
echo ========================================
echo.
echo 🎨 SEU ÍCONE PERSONALIZADO está aplicado em:
echo    - Executável
echo    - Atalho da área de trabalho
echo    - Barra de tarefas
echo    - Gerenciador de tarefas
echo.
echo 📁 Instalado em: %INSTALL_DIR%
echo 🚀 Pronto para uso!
echo.
pause
