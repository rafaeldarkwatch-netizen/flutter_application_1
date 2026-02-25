@echo off
echo 🔄 Atualizando atalho do HC Hamburgueria PDV...

powershell -ExecutionPolicy Bypass -Command "& { .\atualizar_atalho_automatico.ps1 }"

echo ✅ Atalho atualizado com sucesso!
echo 📍 Local: Área de Trabalho\HC Hamburgueria PDV.lnk
