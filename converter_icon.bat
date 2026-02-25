@echo off
echo Criando arquivo .ico a partir do PNG...
echo.

REM Criar um arquivo .ico simples usando PowerShell
powershell -Command "
Add-Type -AssemblyName System.Drawing
$bitmap = [System.Drawing.Bitmap]::FromFile((Resolve-Path 'hc_icon.png'))
$icon = [System.Drawing.Icon]::FromHandle($bitmap.GetHicon())
$fileStream = [System.IO.FileStream]::new('hc_icon.ico', [System.IO.FileMode]::Create)
$icon.Save($fileStream)
$fileStream.Close()
$bitmap.Dispose()
$icon.Dispose()
Write-Host 'Ícone .ico criado com sucesso!'
"

echo.
echo Ícone convertido para .ico
pause
