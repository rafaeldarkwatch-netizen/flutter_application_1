# 🍔 GUIA COMPLETO PARA LEIGOS - HC HAMBURGUERIA PDV

## 📋 O QUE VOCÊ PRECISA:

### ✅ REQUISITOS:
- Windows 10 ou 11
- Conexão com internet
- 10 minutos de tempo

### ❌ NÃO PRECISA:
- Saber programar
- Conhecer Flutter
- Instalar nada manualmente

---

## 🚀 PASSO A PASSO AUTOMÁTICO

### 📥 ETAPA 1 - BAIXAR OS ARQUIVOS
1. **Copie a pasta** `flutter_application_1` para seu computador
2. **Dê duplo clique** no arquivo: `setup_auto.bat`
3. **Aguarde** o processo automático

### ⚙️ ETAPA 2 - CONFIGURAR SUPABASE (ÚNICA VEZ)
O setup vai pedir para você configurar o Supabase:

1. **Acesse**: https://supabase.com
2. **Clique**: "Start your project"
3. **Faça login** com Google ou GitHub
4. **Crie projeto**:
   - Nome: `hc-hamburgueria-pdv`
   - Senha: `hc123456`
   - Região: `South America East (São Paulo)`
5. **Aguarde** 2-3 minutos
6. **Copie as credenciais**:
   - **Project URL**: `https://xxxxx.supabase.co`
   - **anon public**: `eyJhbGciOiJIUzI1NiIs...`
7. **Edite o arquivo**: `lib\supabase_config.dart`
8. **Substitua** as linhas 12 e 13:
   ```dart
   // ANTES:
   static const String supabaseUrl = 'https://YOUR_SUPABASE_URL.supabase.co';
   static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
   
   // DEPOIS (cole suas credenciais):
   static const String supabaseUrl = 'https://xxxxx.supabase.co';
   static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIs...';
   ```
9. **Volte ao setup** e pressione Enter

### 🗄️ ETAPA 3 - CRIAR TABELAS NO BANCO
1. **No painel Supabase**, clique em **SQL Editor**
2. **Clique em** "New query"
3. **Copie e cole** todo este código:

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

4. **Clique em** "Run" para executar

### 🎯 ETAPA 4 - FINALIZAR INSTALAÇÃO
1. **Aguarde** o setup compilar tudo
2. **Atalho** será criado na área de trabalho
3. **Pronto!** App instalado e funcionando

---

## 🎮 COMO USAR O APP

### 🔑 LOGIN:
- **Usuário**: `admin`
- **Senha**: `admin`

### 📱 TELAS:
- **PDV**: Vender produtos e gerenciar carrinho
- **Produtos**: Ver todos os produtos e preços
- **Pedidos**: Histórico de vendas
- **Configurações**: Taxa de entrega e status

### 🍔 FUNCIONALIDADES:
- ✅ **Ponto da carne** obrigatório para hambúrguer
- ✅ **Adicionais**: Bacon, Ovo, Cheddar
- ✅ **Impressão**: Cupom fiscal em PDF
- ✅ **Online/Offline**: Funciona nos dois modos
- ✅ **Sincronização**: Dados salvos na nuvem

---

## 📱 USAR EM OUTRAS MÁQUINAS

### MÉTODO FÁCIL:
1. **Copie a pasta** `flutter_application_1` 
2. **Cole** na outra máquina
3. **Execute** `setup_auto.bat`
4. **Pronto!** Dados sincronizados automaticamente

### MÉTODO PROFISSIONAL:
1. **Execute** `flutter build windows` na pasta original
2. **Copie** o executável `flutter_application_1.exe`
3. **Cole** em outras máquinas
4. **Execute** diretamente

---

## 🆘 SUPORTE E PROBLEMAS

### ❌ PROBLEMAS COMUNS:

**"Flutter não encontrado"**
- Baixe o Flutter: https://flutter.dev/docs/get-started/install/windows
- Execute `setup_auto.bat` novamente

**"Supabase não configurado"**
- Verifique se colou as credenciais corretamente
- Salve o arquivo e feche/abra o app

**"Erro de conexão"**
- Verifique sua internet
- Confirme se as credenciais estão corretas

**"App não abre"**
- Execute como Administrador
- Verifique se o Windows Defender não bloqueou

### 📞 AJUDA:
- **Guia completo**: `GUIA_SUPABASE.md`
- **Setup automático**: `setup_auto.bat`
- **Instalador**: `hc_hamburgueria_installer.iss`

---

## 🎉 RESULTADO FINAL

Após seguir este guia você terá:

✅ **App profissional** funcionando  
✅ **Dados online** e sincronizados  
✅ **Setup automático** para instalar em qualquer máquina  
✅ **Backup automático** na nuvem  
✅ **Suporte offline** se cair internet  
✅ **Interface moderna** e fácil de usar  
✅ **Impressão de cupons**  
✅ **Gestão completa** do negócio  

---

## 🏆 VANTAGENS DO SISTEMA

- **💰 Custo ZERO**: Supabase gratuito para pequenos negócios
- **☁️ Na Nuvem**: Nunca perca seus dados
- **📱 Multiplataforma**: Funciona em qualquer Windows
- **🔄 Real-time**: Vendas sincronizadas instantaneamente
- **🛡️ Seguro**: Criptografia e autenticação
- **📊 Dashboard**: Gerencie online pelo navegador
- **🎨 Design Moderno**: Interface profissional e bonita
- **🔧 Fácil**: Não precisa saber programar

---

## 🎯 PARABÉNS!

Você acabou de instalar um **sistema PDV profissional** para sua hamburgueria!

**Agora é só usar e gerenciar seu negócio com tecnologia moderna! 🍔✨**

---
*Desenvolvido com ❤️ para HC Hamburgueria*
