# Script para criar release no GitHub
# Execute: .\create_github_release.ps1

param(
    [string]$Token = $env:GITHUB_TOKEN,
    [string]$Owner = "rafaeldarkwatch-netizen",
    [string]$Repo = "flutter_application_1",
    [string]$Tag = "v1.0.0",
    [string]$Title = "Versão 1.0.0",
    [string]$Description = "Primeira versão estável do HC Hamburgueria PDV

## Novidades:
- Sistema PDV completo
- Impressão de comandas em PDF
- Suporte para Supabase online
- Desconto 10% em hambúrgueres
- Sistema de auto-atualização

## Instalação:
1. Baixe o arquivo HC_Hamburgueria_PDV_Setup.exe
2. Execute e siga as instruções",
    [string]$InstallerPath = "installer\output\HC_Hamburgueria_PDV_Setup.exe"
)

if (-not $Token) {
    Write-Host "ERRO: GITHUB_TOKEN não encontrado!" -ForegroundColor Red
    Write-Host "Crie um token em: https://github.com/settings/tokens" -ForegroundColor Yellow
    Write-Host "E execute: `$env:GITHUB_TOKEN = 'seu_token_aqui'" -ForegroundColor Yellow
    exit 1
}

if (-not (Test-Path $InstallerPath)) {
    Write-Host "ERRO: Instalador não encontrado em $InstallerPath" -ForegroundColor Red
    exit 1
}

# Headers para API do GitHub
$headers = @{
    "Authorization" = "token $Token"
    "Accept" = "application/vnd.github.v3+json"
}

Write-Host "Criando release $Tag no GitHub..." -ForegroundColor Green

# Criar release
$releaseData = @{
    tag_name = $Tag
    target_commitish = "main"
    name = $Title
    body = $Description
    draft = $false
    prerelease = $false
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "https://api.github.com/repos/$Owner/$Repo/releases" -Method Post -Headers $headers -Body $releaseData
    Write-Host "Release criado com sucesso!" -ForegroundColor Green
    Write-Host "ID: $($response.id)" -ForegroundColor Cyan
    Write-Host "Upload URL: $($response.upload_url)" -ForegroundColor Cyan
    
    # Fazer upload do instalador
    $installerName = Split-Path $InstallerPath -Leaf
    $uploadUrl = $response.upload_url -replace '\{.*\}', "?name=$installerName"
    
    Write-Host "Fazendo upload do instalador..." -ForegroundColor Green
    
    $installerBytes = [System.IO.File]::ReadAllBytes((Resolve-Path $InstallerPath).Path)
    
    $uploadResponse = Invoke-RestMethod -Uri $uploadUrl -Method Post -Headers @{
        "Authorization" = "token $Token"
        "Content-Type" = "application/octet-stream"
    } -Body $installerBytes
    
    Write-Host "Upload concluído!" -ForegroundColor Green
    Write-Host "Release URL: $($response.html_url)" -ForegroundColor Cyan
    
} catch {
    Write-Host "ERRO: $($_.Exception.Message)" -ForegroundColor Red
    if ($_.ErrorDetails.Content) {
        Write-Host "Detalhes: $($_.ErrorDetails.Content)" -ForegroundColor Red
    }
    exit 1
}

Write-Host "✅ Release publicado com sucesso!" -ForegroundColor Green
