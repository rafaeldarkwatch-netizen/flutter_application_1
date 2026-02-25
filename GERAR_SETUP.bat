@echo off
echo Gerando Setup do HC Hamburgueria PDV...
echo.

echo Compilando aplicativo para Release...
flutter build windows --release

echo Gerando Setup com Inno Setup...
"C:\Program Files (x86)\Inno Setup 6\iscc.exe" HC_Hamburgueria_Setup.iss

echo Setup gerado com sucesso!
echo Arquivo salvo em: Instalador\HC_Hamburgueria_Setup.exe
echo.
pause
