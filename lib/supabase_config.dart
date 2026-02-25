import 'package:supabase_flutter/supabase_flutter.dart';

/// Configuração Supabase para HC Hamburgueria PDV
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
  // Configuração REAL - HC Hamburgueria PDV
  static const String supabaseUrl = 'https://bx1ik3-vca4sqrvm3qrzra-pitwufpf.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_bx1Ik3-vca4sqRvM3qRZrA_pitWUFpF';
  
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
      return 'Supabase configurado automaticamente';
    } else {
      return 'Supabase não configurado';
    }
  }
}
