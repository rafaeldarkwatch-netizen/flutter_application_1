@echo off
echo Criando atalho do HC Hamburgueria PDV...
echo.

REM Criar atalho na área de trabalho
echo [InternetShortcut] > "%USERPROFILE%\Desktop\HC Hamburgueria PDV.url"
echo URL=file:///C:/Hc_Hamburgueria/flutter_application_1/build/windows/x64/runner/Release/flutter_application_1.exe >> "%USERPROFILE%\Desktop\HC Hamburgueria PDV.url"
echo IconFile=C:/Hc_Hamburgueria/flutter_application_1/hc_icon.png >> "%USERPROFILE%\Desktop\HC Hamburgueria PDV.url"
echo IconIndex=0 >> "%USERPROFILE%\Desktop\HC Hamburgueria PDV.url"

echo.
echo ✅ Atalho criado com sucesso!
echo 📍 Local: Área de Trabalho\HC Hamburgueria PDV.url
echo 🎨 Ícone: Seu ícone personalizado
echo.
echo Para usar: Dê duplo clique no atalho na área de trabalho!
echo.
pause
