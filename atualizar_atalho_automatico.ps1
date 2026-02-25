# Script para atualizar atalho automaticamente
# Executa sempre que houver alterações no aplicativo

Write-Host "🔄 Atualizando atalho do HC Hamburgueria PDV..." -ForegroundColor Green

# Remover atalho antigo se existir
$DesktopPath = [Environment]::GetFolderPath("Desktop")
$OldShortcut = "$DesktopPath\HC Hamburgueria PDV.lnk"

if (Test-Path $OldShortcut) {
    Remove-Item $OldShortcut -Force
    Write-Host "🗑️  Atalho antigo removido" -ForegroundColor Yellow
}

# Verificar se o executável existe
$ExePath = "$PWD\build\windows\x64\runner\Debug\flutter_application_1.exe"
if (Test-Path $ExePath) {
    # Criar novo atalho
    $WshShell = New-Object -comObject WScript.Shell
    $Shortcut = $WshShell.CreateShortcut("$DesktopPath\HC Hamburgueria PDV.lnk")
    $Shortcut.TargetPath = $ExePath
    $Shortcut.WorkingDirectory = "$PWD\build\windows\x64\runner\Debug"
    $Shortcut.IconLocation = "$PWD\assets\custom_icon.png"
    $Shortcut.Description = "Sistema PDV Profissional para HC Hamburgueria - v$(Get-Date -Format 'yyyyMMdd_HHmmss')"
    $Shortcut.Save()
    
    Write-Host "✅ Atalho atualizado com sucesso!" -ForegroundColor Green
    Write-Host "📍 Local: $DesktopPath\HC Hamburgueria PDV.lnk" -ForegroundColor Cyan
    Write-Host "🔗 Executável: $ExePath" -ForegroundColor Cyan
} else {
    Write-Host "❌ Executável não encontrado: $ExePath" -ForegroundColor Red
    Write-Host "💡 Execute 'flutter run -d windows' primeiro" -ForegroundColor Yellow
}

Write-Host "🎯 Atalho pronto para uso!" -ForegroundColor Green
