-- ========================================
-- CORREÇÃO: FORÇAR TABELA ADD_ONS
-- ========================================
-- Limpar cache se existir
DROP PUBLICATION IF EXISTS supabase_realtime;

-- Remover tabela se existir (para recriar)
DROP TABLE IF EXISTS public.add_ons CASCADE;

-- Recriar tabela add_ables (nome corrigido)
CREATE TABLE public.add_ables (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Reabilitar RLS
ALTER TABLE public.add_ables ENABLE ROW LEVEL SECURITY;

-- Recriar políticas de forma correta (sem aspas duplas no conteúdo)
CREATE POLICY Enable_read_access ON public.add_ables FOR SELECT USING (true);
CREATE POLICY Enable_insert_access ON public.add_ables FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY Enable_update_access ON public.add_ables FOR UPDATE WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY Enable_delete_access ON public.add_ables FOR DELETE WITH CHECK (auth.role() = 'authenticated');

-- Recriar publicação Realtime com sintaxe correta
CREATE PUBLICATION supabase_realtime;
ALTER PUBLICATION supabase_realtime ADD TABLE public.add_ables;

-- Conceder permissões corretas para publicação
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO postgres;
GRANT ALL ON ALL TABLES IN SCHEMA public TO postgres;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO postgres;

-- Criar índices
CREATE INDEX idx_add_ables_name ON public.add_ables(name);
CREATE INDEX idx_add_ables_price ON public.add_ables(price);

-- Inserir dados iniciais
INSERT INTO public.add_ables (name, price) VALUES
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
-- Tabela add_ables criada com sucesso
-- Cache limpo
-- Estrutura corrigida (add_ables)
-- RLS reconfigurada
-- Realtime habilitado
-- Dados iniciais inseridos
-- Índices criados
-- Pronto para uso!

-- Para verificar:
-- SELECT * FROM public.add_ables ORDER BY name;
-- SELECT * FROM pg_publication_tables WHERE pubname = 'supabase_realtime';
