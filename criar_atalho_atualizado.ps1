# Criar Quarto Atalho - HC Hamburgueria PDV v1.1.0 ATUALIZADO
$WshShell = New-Object -comObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut("$env:USERPROFILE\Desktop\HC PDV v1.1.0 - ATUALIZADO.lnk")
$Shortcut.TargetPath = "c:\Hc_Hamburgueria\flutter_application_1\build\windows\x64\runner\Release\flutter_application_1.exe"
$Shortcut.IconLocation = "c:\Hc_Hamburgueria\flutter_application_1\hc_icon.png"
$Shortcut.Description = "HC Hamburgueria PDV v1.1.0 - Ingredientes vs Adicionais - ATUALIZADO"
$Shortcut.Save()
Write-Host "Quarto atalho criado com sucesso na área de trabalho!"
