@echo off
title HC Hamburgueria PDV - Build e Atalho Automático
color 0A

echo.
echo  ╔══════════════════════════════════════════════════════════════╗
echo  ║     HC HAMBURGUERIA PDV - SISTEMA DE BUILD AUTOMÁTICO          ║
echo  ║     Build + Atualização Automática do Atalho                  ║
echo  ╚══════════════════════════════════════════════════════════════╝
echo.

echo  [1/4] Limpando build anterior...
flutter clean
if %errorlevel% neq 0 (
    echo  ❌ Erro ao limpar build
    pause
    exit /b 1
)

echo.
echo  [2/4] Obtendo dependências...
flutter pub get
if %errorlevel% neq 0 (
    echo  ❌ Erro ao obter dependências
    pause
    exit /b 1
)

echo.
echo  [3/4] Compilando aplicativo...
echo    Aguarde o aplicativo abrir...
flutter run -d windows
if %errorlevel% neq 0 (
    echo  ❌ Erro na compilação
    pause
    exit /b 1
)

echo.
echo  [4/4] Atualizando atalho na área de trabalho...
cmd /c atualizar_atalho.bat

echo.
echo  ╔══════════════════════════════════════════════════════════════╗
echo  ║           ✅ SISTEMA PRONTO COM SUCESSO!                   ║
echo  ║                                                           ║
echo  ║  📍 Atalho: HC Hamburgueria PDV.lnk (Área de Trabalho)   ║
echo  ║  🚀 Sistema atualizado e funcional                        ║
echo  ╚══════════════════════════════════════════════════════════════╝
echo.

pause
