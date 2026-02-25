# HC Hamburgueria PDV - Guia de Instalação

## 📋 Requisitos do Sistema

- **Windows 10 ou superior** (64 bits)
- **Conexão com internet** (para sincronização com Supabase)
- **2 GB de espaço em disco** disponível
- **4 GB de RAM** recomendado

## 🚀 Passo a Passo - Instalação Automática

### 1️⃣ Execute o Setup
- Execute o arquivo `HC_Hamburgueria_Setup.exe`
- Clique em "Sim" quando solicitado permissão de administrador
- Aguarde o processo de instalação completar

### 2️⃣ Configuração Automática
O setup irá automaticamente:
- ✅ Instalar o aplicativo HC Hamburgueria PDV
- ✅ Configurar o banco de dados Supabase
- ✅ Criar as tabelas necessárias
- ✅ Copiar imagens de exemplo
- ✅ Criar atalho na área de trabalho

### 3️⃣ Primeira Execução
- O aplicativo será iniciado automaticamente
- Faça login com suas credenciais
- O sistema estará pronto para uso!

## 🔧 Arquivos Instalados

```
C:\Arquivos de Programas\HC Hamburgueria PDV\
├── flutter_application_1.exe     # Aplicativo principal
├── imagens\                     # Imagens dos produtos
├── README_INSTALACAO.txt        # Este guia
├── LICENSE.txt                   # Licença do software
├── supabase_auto_config.py     # Configuração Supabase
├── CREATE_TABLES.sql            # Scripts do banco
└── INSTALAR.bat                 # Script de instalação
```

## 📱 Acesso Rápido

### **Atalho na Área de Trabalho**
- Menu Iniciar → HC Hamburgueria PDV

### **Atalho no Menu Iniciar**
- Digite "HC Hamburgueria" e clique no aplicativo

## 🔑 Login Inicial

**Credenciais Padrão:**
- **Email:** hc_rafa@hotmail.com
- **Senha:** (definida durante a configuração)

## 📊 Estrutura do Sistema

### **Abas Principais**
- **PDV**: Ponto de Venda para vendas diárias
- **Admin**: Cadastro de produtos, categorias e ingredientes

### **Funcionalidades**
- ✅ Cadastro de produtos com fotos
- ✅ Gestão de ingredientes e adicionais
- **Carrinho de compras** com cálculo automático
- **Relatórios de vendas**
- **Sincronização automática** entre dispositivos

## 🌐 Configuração do Supabase

A instalação configura automaticamente:
- **URL**: https://intfunegsvelhybcbwxc.supabase.co
- **Tabelas criadas**: products, ingredients, categories, orders
- **Políticas de segurança**: RLS configurado para acesso seguro

## 🔄 Sincronização

### **Modo Local (Padrão)**
- Trabalhe offline, sincroniza quando houver internet
- Dados salvos localmente e no Supabase
- Ideal para locais com conexão instável

### **Modo Online**
- Acesso direto ao banco de dados
- Atualizações em tempo real
- Ideal para múltiplos usuários

## 🆘 Suporte Técnico

### **Problemas Comuns**

**Aplicativo não inicia:**
- Verifique se o Windows está atualizado
- Execute como administrador
- Desabilite temporariamente o antivírus

**Erro de conexão:**
- Verifique sua conexão com a internet
- Confirme as credenciais do Supabase
- Tente alternar entre modo Local/Online

**Dados não sincronizam:**
- Verifique a conexão com a internet
- Force a sincronização manual no menu Admin
- Reinicie o aplicativo

### **Contato**
- **Email**: hc_rafa@hotmail.com
- **Telefone**: (informar durante o suporte)
- **Horário**: Segunda a Sexta, 9h às 18h

## 📝 Atualizações

O sistema verifica automaticamente por atualizações:
- Updates são baixados e instalados automaticamente
- Mantém seus dados seguros durante o processo
- Notifica sobre novas funcionalidades

## 🗑️ Desinstalação

Para remover o HC Hamburgueria PDV:
1. Vá em "Painel de Controle" → "Programas e Recursos"
2. Procure por "HC Hamburgueria PDV"
3. Clique em "Desinstalar"
4. Siga as instruções na tela

---

## 🎉 Parabéns!

Você acaba de instalar o HC Hamburgueria PDV com sucesso!

O sistema está pronto para uso e todas as funcionalidades estão disponíveis.

**Próximos Passos:**
1. Faça login no sistema
2. Cadastre seus produtos na aba Admin
3. Comece a vender no PDV!

Para dúvidas, consulte este guia ou entre em contato com o suporte técnico.
