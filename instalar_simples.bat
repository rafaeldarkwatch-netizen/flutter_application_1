@echo off
echo ========================================
echo HC HAMBURGUERIA - INSTALADOR SIMPLES
echo ========================================
echo.
echo Sistema simplificado - Apenas Supabase
echo.

REM Criar diretório de instalação
set INSTALL_DIR=C:\HC_Hamburgueria
echo Criando diretório de instalação em %INSTALL_DIR%...
if not exist "%INSTALL_DIR%" (
    mkdir "%INSTALL_DIR%"
)

echo Copiando arquivos do aplicativo...
xcopy "build\windows\x64\runner\Release\*" "%INSTALL_DIR%\" /E /H /C /I /Y

echo Criando atalho na área de trabalho...
powershell -Command "$desktop = [Environment]::GetFolderPath('Desktop'); $target = '%INSTALL_DIR%\flutter_application_1.exe'; $shortcut = Join-Path $desktop 'HC Hamburgueria.lnk'; $shell = New-Object -ComObject WScript.Shell; $link = $shell.CreateShortcut($shortcut); $link.TargetPath = $target; $link.WorkingDirectory = '%INSTALL_DIR%'; $link.Description = 'HC Hamburgueria - Sistema PDV (Apenas Supabase)'; $link.Save()"

echo.
echo ========================================
echo INSTALAÇÃO CONCLUÍDA COM SUCESSO!
echo ========================================
echo.
echo ✅ Apenas Supabase - Sem modo local
echo ✅ Ingredientes visíveis para remoção
echo ✅ Botão + para adicionar
echo ✅ Ícone personalizado
echo ✅ Sincronização automática
echo.
echo 📁 Instalado em: %INSTALL_DIR%
echo 🚀 Pronto para uso!
echo.
pause
