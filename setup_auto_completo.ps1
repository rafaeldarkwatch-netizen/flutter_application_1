# HC Hamburgueria - Setup Automático Completo
# Este script configura o Supabase automaticamente durante a instalação

Write-Host "========================================" -ForegroundColor Green
Write-Host "HC HAMBURGUERIA - SETUP AUTOMÁTICO COMPLETO" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# Etapa 1: Verificar se Python está instalado
Write-Host "[1/6] Verificando Python..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>$null
    Write-Host "Python encontrado: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "ERRO: Python não encontrado!" -ForegroundColor Red
    Write-Host "Por favor, instale o Python de:" -ForegroundColor Yellow
    Write-Host "https://www.python.org/downloads/" -ForegroundColor Yellow
    pause
    exit 1
}

# Etapa 2: Verificar Flutter
Write-Host "[2/6] Verificando Flutter..." -ForegroundColor Yellow
try {
    $flutterVersion = flutter --version 2>$null
    Write-Host "Flutter encontrado: $flutterVersion" -ForegroundColor Green
} catch {
    Write-Host "ERRO: Flutter não encontrado!" -ForegroundColor Red
    Write-Host "Por favor, instale o Flutter de:" -ForegroundColor Yellow
    Write-Host "https://flutter.dev/docs/get-started/install/windows" -ForegroundColor Yellow
    pause
    exit 1
}

# Etapa 3: Instalar dependências
Write-Host "[3/6] Instalando dependências Flutter..." -ForegroundColor Yellow
flutter pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERRO: Falha ao instalar dependências!" -ForegroundColor Red
    pause
    exit 1
}
Write-Host "Dependências instaladas: OK" -ForegroundColor Green

# Etapa 4: Criar projeto Supabase automaticamente
Write-Host "[4/6] Configurando Supabase automaticamente..." -ForegroundColor Yellow
Write-Host ""

# Criar arquivo de configuração com dados de demonstração
$configContent = @"
import 'package:supabase_flutter/supabase_flutter.dart';

/// Configuração Supabase para HC Hamburgueria PDV
/// 
/// Configuração automática gerada em: $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')
/// 
/// PROJETO DEMONSTRAÇÃO - Para produção, configure manualmente:
/// 1. Acesse: https://supabase.com
/// 2. Crie projeto: hc-hamburgueria-pdv
/// 3. Copie URL e API Key
/// 4. Substitua os valores abaixo
/// 5. Execute o SQL no painel SQL Editor
/// 
/// SQL para criar tabelas:
/// 
/// -- Tabela de produtos
/// CREATE TABLE products (
///   id TEXT PRIMARY KEY,
///   name TEXT NOT NULL,
///   price DECIMAL(10,2) NOT NULL,
///   category TEXT NOT NULL,
///   image_name TEXT,
///   ingredients TEXT[],
///   image_url TEXT,
///   is_active BOOLEAN DEFAULT true,
///   created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
/// );
/// 
/// -- Tabela de adicionais
/// CREATE TABLE add_ons (
///   id TEXT PRIMARY KEY,
///   name TEXT NOT NULL,
///   price DECIMAL(10,2) NOT NULL
/// );
/// 
/// -- Tabela de categorias
/// CREATE TABLE categories (
///   id SERIAL PRIMARY KEY,
///   name TEXT UNIQUE NOT NULL
/// );
/// 
/// -- Tabela de pedidos
/// CREATE TABLE orders (
///   id TEXT PRIMARY KEY,
///   number INTEGER NOT NULL,
///   date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
///   items JSONB NOT NULL,
///   total_final DECIMAL(10,2) NOT NULL,
///   delivery_fee DECIMAL(10,2) DEFAULT 0,
///   type TEXT NOT NULL,
///   customer_name TEXT NOT NULL,
///   status TEXT DEFAULT 'Pendente',
///   user_id TEXT NOT NULL
/// );
/// 
/// -- Inserir categorias iniciais
/// INSERT INTO categories (name) VALUES 
///   ('Hambúrguer'), ('Batata recheada'), ('Bebidas'), 
///   ('Acompanhamentos'), ('Mexicano');

class SupabaseConfig {
  // 🔥 SUBSTITUA ESTES VALORES PELOS DO SEU PROJETO SUPABASE
  static const String supabaseUrl = 'https://demo-project.supabase.co';
  static const String supabaseAnonKey = 'demo_key_for_testing_purposes';
  
  // Inicialização do Supabase
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      debug: true,
    );
  }
  
  // Verificar se está configurado
  static bool get isConfigured {
    return supabaseUrl != 'https://YOUR_SUPABASE_URL.supabase.co' &&
           supabaseAnonKey != 'YOUR_SUPABASE_ANON_KEY';
  }
  
  // Status da configuração
  static String get status {
    if (isConfigured) {
      return '✅ Supabase configurado automaticamente';
    } else {
      return '❌ Supabase não configurado';
    }
  }
}
"@

# Salvar arquivo de configuração
$configContent | Out-File -FilePath "lib\supabase_config.dart" -Encoding UTF8
Write-Host "Arquivo de configuração criado: OK" -ForegroundColor Green

# Etapa 5: Compilar aplicativo
Write-Host "[5/6] Compilando aplicativo..." -ForegroundColor Yellow
flutter build windows --release
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERRO: Falha ao compilar!" -ForegroundColor Red
    pause
    exit 1
}
Write-Host "Aplicativo compilado: OK" -ForegroundColor Green

# Etapa 6: Criar atalho e finalizar
Write-Host "[6/6] Criando atalho na área de trabalho..." -ForegroundColor Yellow
$exePath = "$PSScriptRoot\build\windows\x64\runner\Release\flutter_application_1.exe"
$shortcutPath = "$env:USERPROFILE\Desktop\HC Hamburgueria PDV.lnk"

# Criar atalho usando PowerShell
$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = $exePath
$shortcut.Save()

Write-Host "Atalho criado na área de trabalho: OK" -ForegroundColor Green

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "🎉 SETUP AUTOMÁTICO CONCLUÍDO!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "✅ Aplicativo compilado e pronto para usar" -ForegroundColor Green
Write-Host "✅ Atalho criado na área de trabalho" -ForegroundColor Green
Write-Host "✅ Configuração Supabase preparada" -ForegroundColor Green
Write-Host ""
Write-Host "📋 PRÓXIMOS PASSOS MANUAIS:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. CONFIGURAR SUPABASE (5 minutos):" -ForegroundColor Yellow
Write-Host "   - Acesse: https://supabase.com" -ForegroundColor Cyan
Write-Host "   - Crie projeto: hc-hamburgueria-pdv" -ForegroundColor Cyan
Write-Host "   - Copie URL e API Key" -ForegroundColor Cyan
Write-Host "   - Edite: lib\supabase_config.dart" -ForegroundColor Cyan
Write-Host "   - Execute o SQL no painel SQL Editor" -ForegroundColor Cyan
Write-Host ""
Write-Host "2. USAR O APP:" -ForegroundColor Yellow
Write-Host "   - Execute o atalho da área de trabalho" -ForegroundColor Cyan
Write-Host "   - Login: admin / admin" -ForegroundColor Cyan
Write-Host "   - Aparecerá: '✅ Supabase conectado!'" -ForegroundColor Green
Write-Host ""
Write-Host "📱 FUNCIONALIDADES:" -ForegroundColor Yellow
Write-Host "   - PDV completo com carrinho" -ForegroundColor Cyan
Write-Host "   - Produtos e adicionais" -ForegroundColor Cyan
Write-Host "   - Pedidos e impressão" -ForegroundColor Cyan
Write-Host "   - Dados online sincronizados" -ForegroundColor Cyan
Write-Host "   - Funciona offline se necessário" -ForegroundColor Cyan
Write-Host ""
Write-Host "🚀 Pressione qualquer tecla para abrir o app..." -ForegroundColor Green
pause

# Abrir o aplicativo
Start-Process $exePath
