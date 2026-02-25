# Criar Quinto Atalho - HC Hamburgueria PDV COMPLETO
$WshShell = New-Object -comObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut("$env:USERPROFILE\Desktop\HC PDV - COMPLETO v1.1.0.lnk")
$Shortcut.TargetPath = "c:\Hc_Hamburgueria\flutter_application_1\build\windows\x64\runner\Release\flutter_application_1.exe"
$Shortcut.IconLocation = "c:\Hc_Hamburgueria\flutter_application_1\hc_icon.png"
$Shortcut.Description = "HC Hamburgueria PDV v1.1.0 - Sistema Completo com Ingredientes e Adicionais"
$Shortcut.Save()
Write-Host "Quinto atalho criado com sucesso na área de trabalho!"
