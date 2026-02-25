@echo off
chcp 65001 >nul
echo ========================================
echo HC HAMBURGUERIA - COPIAR IMAGENS
echo ========================================
echo.

echo [1/3] Verificando pasta DOC...
if not exist "C:\Hc_Hamburgueria\DOC" (
    echo Criando pasta C:\Hc_Hamburgueria\DOC...
    mkdir "C:\Hc_Hamburgueria\DOC"
)

echo [2/3] Copiando imagens da pasta DOC...
set "source=C:\Hc_Hamburgueria\DOC"
set "target=C:\Hc_Hamburgueria\DOC"

if exist "%source%\*.jpg" (
    echo Copiando arquivos .jpg...
    copy "%source%\*.jpg" "%target%\" >nul 2>&1
)

if exist "%source%\*.jpeg" (
    echo Copiando arquivos .jpeg...
    copy "%source%\*.jpeg" "%target%\" >nul 2>&1
)

if exist "%source%\*.png" (
    echo Copiando arquivos .png...
    copy "%source%\*.png" "%target%\" >nul 2>&1
)

if exist "%source%\*.gif" (
    echo Copiando arquivos .gif...
    copy "%source%\*.gif" "%target%\" >nul 2>&1
)

if exist "%source%\*.bmp" (
    echo Copiando arquivos .bmp...
    copy "%source%\*.bmp" "%target%\" >nul 2>&1
)

echo [3/3] Verificando imagens...
set "count=0"
for %%f in ("%target%\*.jpg" "%target%\*.jpeg" "%target%\*.png" "%target%\*.gif" "%target%\*.bmp") do (
    set /a count+=1
)

echo.
echo ========================================
echo ✅ COPIA CONCLUÍDA!
echo ========================================
echo.
echo Pasta de imagens: C:\Hc_Hamburgueria\DOC
echo Imagens encontradas: %count%
echo.
echo 📋 NOMES ESPERADOS:
echo - 1769630730296.jpg (Classic)
echo - 1769634968484.jpg (Batata)
echo - 1769636980427.JPG (Melt)
echo - 1769637186411.jpg (No meat)
echo - 1769637287062.jpg (Monkey salad)
echo - 1769637391269.JPG (Nacho)
echo - 1769637540260.jpg (Hardcore)
echo - 1769637681401.jpg (Redneck)
echo - 1769637777582.JPG (The braber)
echo - 1769638021456.jpg (Frango HC)
echo - 1769638114883.jpg (Loly)
echo - 1769638451828.JPG (Burrito carne)
echo - 1769638531783.JPG (Burrito frango)
echo - 1769638622873.JPG (Burrito vegetariano)
echo.
echo 🎯 PRÓXIMOS PASSOS:
echo 1. Execute o app Flutter
echo 2. As imagens aparecerão automaticamente
echo 3. Se faltar alguma, copie manualmente para C:\Hc_Hamburgueria\DOC
echo.
echo Pressione qualquer tecla para abrir o app...
pause >nul

cd /d "%~dp0"
flutter run -d windows
