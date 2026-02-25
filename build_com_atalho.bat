@echo off
echo 🔄 Build e Atalho Automático - HC Hamburgueria PDV
echo.

echo 1. Limpando build anterior...
flutter clean

echo.
echo 2. Obtendo dependências...
flutter pub get

echo.
echo 3. Compilando aplicativo...
flutter run -d windows

echo.
echo 4. Atualizando atalho na área de trabalho...
powershell -ExecutionPolicy Bypass -Command "& { .\atualizar_atalho_automatico.ps1 }"

echo.
echo ✅ Build e atalho atualizados com sucesso!
echo 📍 Atalho: HC Hamburgueria PDV.lnk (Área de Trabalho)
echo 🚀 Sistema pronto para uso!

pause
