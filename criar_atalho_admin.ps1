# Criar Segundo Atalho HC Hamburgueria PDV
$WshShell = New-Object -comObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut("$env:USERPROFILE\Desktop\HC PDV - Admin v1.1.0.lnk")
$Shortcut.TargetPath = "c:\Hc_Hamburgueria\flutter_application_1\build\windows\x64\runner\Release\flutter_application_1.exe"
$Shortcut.IconLocation = "c:\Hc_Hamburgueria\flutter_application_1\hc_icon.png"
$Shortcut.Description = "Admin - Gerenciar Ingredientes e Adicionais v1.1.0"
$Shortcut.Save()
Write-Host "Segundo atalho criado com sucesso na área de trabalho!"
