@echo off
echo Criando atalho do HC Hamburgueria PDV na área de trabalho...
echo.

REM Criar atalho usando PowerShell
powershell -Command "
$WshShell = New-Object -comObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut('%USERPROFILE%\Desktop\HC Hamburgueria PDV.lnk')
$Shortcut.TargetPath = 'C:\Hc_Hamburgueria\flutter_application_1\build\windows\x64\runner\Release\flutter_application_1.exe'
$Shortcut.WorkingDirectory = 'C:\Hc_Hamburgueria\flutter_application_1\build\windows\x64\runner\Release'
$Shortcut.IconLocation = 'C:\Hc_Hamburgueria\flutter_application_1\hc_icon.png'
$Shortcut.Save()
"

echo.
echo ✅ Atalho criado com sucesso!
echo 📍 Local: Área de Trabalho\HC Hamburgueria PDV.lnk
echo.
pause
