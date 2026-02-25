# 🚀 GUIA RÁPIDO - CONFIGURAR SUPABASE HC HAMBURGUERIA

## ⏰ TEMPO ESTIMADO: 5-10 MINUTOS

---

## 📋 PASSO 1 - CRIAR PROJETO SUPABASE

1. Acesse: https://supabase.com
2. Clique em "Start your project"
3. Faça login com Google/GitHub
4. Clique em "New Project"
5. Nome do projeto: `hc-hamburgueria-pdv`
6. Senha do banco: `hc123456` (anote!)
7. Região: `South America East (São Paulo)`
8. Aguarde criação (2-3 minutos)

---

## 🔑 PASSO 2 - OBTER CREDENCIAIS

1. No painel do seu projeto, clique em **Settings** (ícone de engrenagem)
2. Na seção **API**, copie:
   - **Project URL**: `https://xxxxxxxxx.supabase.co`
   - **anon public**: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...`

---

## ⚙️ PASSO 3 - CONFIGURAR APP FLUTTER

1. Abra o arquivo: `lib/supabase_config.dart`
2. Substitua as linhas 12 e 13:

```dart
// ANTES:
static const String supabaseUrl = 'https://YOUR_SUPABASE_URL.supabase.co';
static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

// DEPOIS (substitua xxxxxxxxxxx):
static const String supabaseUrl = 'https://xxxxxxxxx.supabase.co';
static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
```

---

## 🗄️ PASSO 4 - CRIAR TABELAS NO BANCO

1. No painel Supabase, clique em **SQL Editor**
2. Clique em **New query**
3. Copie e cole todo o código abaixo:

```sql
-- Tabela de produtos
CREATE TABLE products (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  category TEXT NOT NULL,
  image_name TEXT,
  ingredients TEXT[],
  image_url TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela de adicionais
CREATE TABLE add_ons (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  price DECIMAL(10,2) NOT NULL
);

-- Tabela de categorias
CREATE TABLE categories (
  id SERIAL PRIMARY KEY,
  name TEXT UNIQUE NOT NULL
);

-- Tabela de pedidos
CREATE TABLE orders (
  id TEXT PRIMARY KEY,
  number INTEGER NOT NULL,
  date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  items JSONB NOT NULL,
  total_final DECIMAL(10,2) NOT NULL,
  delivery_fee DECIMAL(10,2) DEFAULT 0,
  type TEXT NOT NULL,
  customer_name TEXT NOT NULL,
  status TEXT DEFAULT 'Pendente',
  user_id TEXT NOT NULL
);

-- Inserir categorias iniciais
INSERT INTO categories (name) VALUES 
  ('Hambúrguer'), ('Batata recheada'), ('Bebidas'), 
  ('Acompanhamentos'), ('Mexicano');
```

4. Clique em **Run** para executar

---

## 🚀 PASSO 5 - TESTAR

1. Feche e reabra o aplicativo Flutter
2. Deve aparecer: **"✅ Supabase conectado com sucesso!"**
3. Os produtos serão importados automaticamente
4. Pronto! 🎉

---

## 📱 COMO USAR EM OUTRAS MÁQUINAS

### Opção A - Copiar Pasta (Mais Fácil)
1. Copie toda a pasta `flutter_application_1`
2. Cole em outras máquinas
3. Execute `flutter run` em cada uma
4. Todos compartilham os mesmos dados online!

### Opção B - Compilar e Distribuir
1. Execute: `flutter build windows`
2. Envie o executável para outras máquinas
3. O executável já vem com as credenciais

---

## 🔥 VANTAGENS DO SUPABASE

✅ **Gratuito** para pequenos negócios  
✅ **Dados na nuvem** - nunca perca informações  
✅ **Real-time** - atualizações instantâneas  
✅ **Backup automático**  
✅ **Acessível de qualquer lugar**  
✅ **Dashboard online** para gerenciar  
✅ **Funciona offline** se cair internet  

---

## 🆘 SUPORTE

### Problemas Comuns:

**"Supabase não configurado"**
- Verifique se colou as credenciais corretamente
- Salve o arquivo e reinicie o app

**"Erro de conexão"**
- Verifique sua internet
- Confirme se as credenciais estão corretas

**"Dados não aparecem"**
- Execute o SQL novamente
- Verifique o console do app para erros

---

## 📊 DASHBOARD ONLINE

Acesse seu dashboard em: https://app.supabase.com
- Veja todos os dados em tempo real
- Exporte relatórios
- Gerencie usuários
- Monitore performance

---

## 🎯 RESULTADO FINAL

Após configurar:
- ✅ App online em qualquer máquina
- ✅ Dados sincronizados em tempo real
- ✅ Backup automático na nuvem
- ✅ Funciona offline se necessário
- ✅ Dashboard para gerenciamento
- ✅ Escalável para crescimento

**PARABÉNS! Seu PDV agora é profissional e moderno! 🍔✨**
