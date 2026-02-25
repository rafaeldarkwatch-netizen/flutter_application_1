@echo off
echo ========================================
echo GERANDO SETUP HC HAMBURGERIA v1.1.0
echo ========================================
echo.
echo Versao: 1.1.0 - Ingredientes vs Adicionais
echo Novas funcionalidades:
echo - Ingredientes sem preco (base do produto)
echo - Adicionais com preco (extras cobrados)
echo - Copiar ingredientes para adicionais
echo - Calculo automatico correto
echo - Carrinho inteligente com duas secoes
echo - Atalhos personalizados com versao
echo.

echo [1/4] Limpando build anterior...
if exist build\windows\x64\runner\Release (
    rmdir /s /q build\windows\x64\runner\Release
)
if exist Instalador (
    rmdir /s /q Instalador
)

echo [2/4] Compilando aplicativo...
cd build\windows\x64\runner
flutter build windows --release
cd ..\..\..

echo [3/4] Gerando instalador...
if not exist Instalador mkdir Instalador
"C:\Program Files (x86)\Inno Setup 6\ISCC.exe" HC_Hamburgueria_Setup.iss

echo [4/4] Criando atalhos personalizados...
CRIAR_ATALHO_v1.1.0.bat

echo.
echo ========================================
echo SETUP GERADO COM SUCESSO!
echo ========================================
echo Arquivo: Instalador\HC_Hamburgueria_Setup_v1.1.0.exe
echo.
echo Novidades da versao 1.1.0:
echo - Separacao completa de Ingredientes e Adicionais
echo - Ingredientes base gratuitos (sem preco)
echo - Adicionais pagos (com preco)
echo - Copiar ingredientes para adicionais
echo - Calculo automatico apenas de adicionais
echo - Carrinho mostra removidos vs adicionais
echo - Menu Admin com tela de Adicionais
echo - Atalhos personalizados com versao e icone
echo.
echo Atalhos criados:
echo - Area de Trabalho: HC Hamburgueria PDV v1.1.0
echo - Menu Iniciar: HC Hamburgueria PDV v1.1.0
echo - Quick Launch: HC Hamburgueria PDV
echo.
echo Caracteristicas dos atalhos:
echo - Nome com versao (v1.1.0)
echo - Icone HC Hamburgueria personalizado
echo - Descricao informativa
echo - Acesso rapido ao sistema
echo.
echo Tamanho: ~50MB
echo Pronto para instalacao!
echo ========================================
pause
