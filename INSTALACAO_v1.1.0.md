# 🚀 INSTALAÇÃO HC HAMBURGERIA v1.1.0

## 🎯 **VERSÃO 1.1.0 - INGREDIENTES VS ADICIONAIS**

### **✅ Novidades Principais:**
- 🔄 **Ingredientes** (sem preço) - Base do produto
- 💰 **Adicionais** (com preço) - Extras cobrados  
- 📋 **Copiar ingredientes** → Adicionais com preço
- 💳 **Cálculo automático** apenas de Adicionais
- 🛒 **Carrinho inteligente** com duas seções

---

## 📋 **REQUISITOS:**

### **Sistema:**
- ✅ Windows 10/11 (64-bit)
- ✅ 4GB RAM mínimo
- ✅ 500MB espaço em disco

### **Conexão:**
- ✅ Internet para primeira configuração
- ✅ Acesso ao Supabase

---

## 🚀 **PASSO A PASSO:**

### **1. Baixar o Setup:**
- 📁 Arquivo: `HC_Hamburgueria_Setup_v1.1.0.exe`
- 📏 Tamanho: ~50MB
- 🔗 Link: [Download aqui]

### **2. Executar Instalação:**
1. 🖱️ Clique duplo no `HC_Hamburgueria_Setup_v1.1.0.exe`
2. ✅ Aceite os termos
3. 📂 Escolha pasta de instalação (padrão: `C:\Program Files\HC Hamburgueria PDV`)
4. ✅ Marque "Criar atalho na área de trabalho"
5. 🚀 Clique em "Instalar"
6. ⏳ Aguarde instalação (~2 minutos)
7. ✅ Clique em "Finalizar"

### **3. Configurar Supabase (Primeira vez):**
1. 🚀 Abra o aplicativo (atalho na área de trabalho)
2. 🔑 Configure URL e Chave do Supabase
3. 🌐 Teste conexão
4. ✅ Sistema pronto para uso!

---

## 🎯 **CONFIGURAÇÃO SUPABASE:**

### **Dados Necessários:**
```
URL: https://bx1ik3-vca4sqrvm3qrzra-pitwufpf.supabase.co
Chave: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### **Ativar Realtime:**
1. 🌐 Acesse: https://supabase.com/dashboard
2. 🔐 Login → Projeto: `hchamburgueria-3e396`
3. 📊 Table Editor → products → ⚙️ → Edit table
4. ✅ Marque: **Enable Realtime**
5. 💾 Save

---

## 🍔 **COMO USAR - NOVIDADES v1.1.0:**

### **1. Cadastrar Ingredientes (Base):**
1. 🚀 Abra HC Hamburgueria PDV
2. ⚙️ Vá para aba **Admin**
3. 🍽️ Menu (☰) → **Ingredientes**
4. ➕ Clique no **+** para adicionar
5. 📝 Digite apenas o **nome** (sem preço)
6. ✅ Salve

**Exemplos:**
- Pão
- Carne
- Queijo
- Alface
- Tomate

### **2. Cadastrar Adicionais (Extras):**
1. ⚙️ Admin → Menu (☰) → **Adicionais**
2. ➕ Clique no **+** para adicionar
3. 📝 Digite **nome** e **preço**
4. ✅ Salve

**Exemplos:**
- Bacon - R$ 3,00
- Ovo - R$ 2,00
- Queijo Extra - R$ 2,50
- Cebola Caramelizada - R$ 1,50

### **3. Copiar Ingrediente → Adicional:**
1. 🍽️ Admin → **Ingredientes**
2. 📋 Clique no **📋** (copiar) ao lado do ingrediente
3. 💰 Digite o **preço** para o adicional
4. ✅ Clique em **Copiar**
5. 🎉 Ingrediente copiado como Adicional!

### **4. Criar Produto:**
1. ⚙️ Admin → **Produtos**
2. ➕ **Novo Produto**
3. 📝 **Dados Básicos**: Nome, Preço, Categoria
4. 🥬 **Ingredientes**: Selecione ingredientes base
5. 📸 **Foto**: Adicione imagem (opcional)
6. ✅ Salve

### **5. Fazer Pedido (PDV):**
1. 🛒 Abra aba **PDV**
2. 🍔 Clique no produto para adicionar ao carrinho
3. ❌ **Remover Ingredientes** (sem custo):
   - Desmarque ingredientes que não quer
4. ➕ **Adicionar Adicionais** (com custo):
   - Marque adicionais desejados
5. 💰 Veja o **total** calculado automaticamente
6. ✅ **Adicionar** ao carrinho

---

## 💰 **EXEMPLO PRÁTICO:**

### **X-Burger Tradicional:**
- **Base**: Pão + Carne + Queijo = **R$ 15,00**
- **Cliente remove**: Queijo = **R$ 15,00** (sem custo)
- **Cliente adiciona**: Bacon = **R$ 18,00** (+R$ 3,00)
- **Cliente adiciona**: Ovo = **R$ 20,00** (+R$ 2,00)

### **Resultado no Carrinho:**
```
🍔 X-Burger Tradicional
   ❌ Removidos: Queijo
   ➕ Adicionais: Bacon (+R$ 3,00), Ovo (+R$ 2,00)
   💰 Total: R$ 20,00
```

---

## 🔧 **FUNCIONALIDADES COMPLETAS:**

### **✅ Ingredientes (Grátis):**
- Base do hambúrguer
- Podem ser removidos sem custo
- Não afetam o preço final

### **✅ Adicionais (Cobrados):**
- Extras opcionais
- Cobrados quando adicionados
- Preços definidos no cadastro

### **✅ Copia Inteligente:**
- Transforma ingrediente em adicional
- Define preço personalizado
- Mantém nome original

### **✅ Carrinho Inteligente:**
- Mostra ingredientes removidos
- Mostra adicionais incluídos
- Calcula total automaticamente

---

## 🎯 **VANTAGENS DA VERSÃO 1.1.0:**

### **🏪 Para o Negócio:**
- 💰 **Precisão nos preços** - Apenas extras são cobrados
- 🔄 **Flexibilidade** - Cliente remove/add como quiser
- 📊 **Controle total** - Define preços de adicionais
- 🎯 **Clareza** - Cliente vê exatamente o que paga

### **👥 Para o Cliente:**
- 🍔 **Personalização** - Monte seu hambúrguer
- 💳 **Transparência** - Veja o custo de cada extra
- 🎯 **Escolha** - Remova ingredientes sem custo
- 📱 **Facilidade** - Interface intuitiva

---

## 🚨 **SOLUÇÃO DE PROBLEMAS:**

### **❌ Problema: "Adicionais não aparecem"**
**Solução:**
1. ⚙️ Admin → Menu → Adicionais
2. ➕ Cadastre alguns adicionais
3. 🔄 Atualize a tela PDV

### **❌ Problema: "Preço calculado errado"**
**Solução:**
1. 🌐 Verifique se Realtime está ativado no Supabase
2. 🔄 Reinicie o aplicativo
3. 📊 Verifique preços cadastrados

### **❌ Problema: "Não consigo copiar ingrediente"**
**Solução:**
1. 🍽️ Vá para Admin → Ingredientes
2. 📋 Clique no ícone de copiar (📋)
3. 💰 Defina o preço e confirme

---

## 📞 **SUPORTE:**

### **🆘 Ajuda:**
- 📧 Email: suporte@hamburgueria.com
- 🌐 Site: hamburgueria.com/suporte
- 📱 WhatsApp: (XX) XXXXX-XXXX

### **📚 Documentação:**
- 📖 Manual completo: hamburgueria.com/manual
- 🎥 Vídeos tutoriais: hamburgueria.com/tutoriais
- ❓ FAQ: hamburgueria.com/faq

---

## 🎉 **PRONTO PARA USAR!**

### **🚀 Sistema Profissional Multiusuário:**
- ✅ **Ingredientes base** gratuitos
- ✅ **Adicionais pagos** 
- ✅ **Cópia inteligente**
- ✅ **Cálculo automático**
- ✅ **Interface completa**
- ✅ **Multiusuário real-time**

**🎊 HC Hamburgueria v1.1.0 - Sistema Profissional Completo! 🎊**
