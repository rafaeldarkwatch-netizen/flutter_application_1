-- ========================================
-- CRIAR TABELA ADD_ONS DIRETAMENTO
-- ========================================

-- Criar tabela add_ons (nome correto)
CREATE TABLE public.add_ons (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Habilitar RLS
ALTER TABLE public.add_ons ENABLE ROW LEVEL SECURITY;

-- Criar políticas de forma correta
CREATE POLICY Enable_read_access ON public.add_ons FOR SELECT USING (true);
CREATE POLICY Enable_insert_access ON public.add_ons FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY Enable_update_access ON public.add_ons FOR UPDATE WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY Enable_delete_access ON public.add_ons FOR DELETE USING (auth.role() = 'authenticated');

-- Criar publicação Realtime
CREATE PUBLICATION supabase_realtime;
ALTER PUBLICATION supabase_realtime ADD TABLE public.add_ons;

-- Criar índices
CREATE INDEX idx_add_ons_name ON public.add_ons(name);
CREATE INDEX idx_add_ons_price ON public.add_ons(price);

-- Inserir dados iniciais
INSERT INTO public.add_ons (name, price) VALUES
('Bacon', 3.00),
('Ovo', 2.00),
('Queijo Extra', 2.50),
('Cebola Caramelizada', 1.50),
('Calabresa', 1.00),
('Cheddar', 2.00),
('Tomate Seco', 1.00),
('Alface', 1.00),
('Pickle', 1.00),
('Cebola Roxa', 1.00),
('Molho Barbecue', 2.00);

-- ========================================
-- CONCLUÍDO!
-- ========================================
-- Tabela add_ons criada com sucesso
- Estrutura correta (add_ons)
- RLS reconfigurada
- Realtime habilitado
- Dados iniciais inseridos
- Índices criados
- Pronto para uso!

-- Para verificar:
-- SELECT * FROM public.add_ons ORDER BY name;
-- SELECT * FROM pg_publication_tables WHERE pubname = 'supabase_realtime';
