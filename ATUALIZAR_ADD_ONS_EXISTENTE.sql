-- ========================================
-- ATUALIZAR TABELA ADD_ONS JÁ EXISTENTE
-- ========================================

-- Recriar índices para melhor performance
DROP INDEX IF EXISTS idx_add_ables_name;
DROP INDEX IF EXISTS idx_add_ables_price;

-- Criar índices com o nome correto
CREATE INDEX idx_add_ons_name ON public.add_ons(name);
CREATE INDEX idx_add_ons_price ON public.add_ons(price);

-- Atualizar publicação Realtime para garantir que esteja funcionando
DROP PUBLICATION IF EXISTS supabase_realtime;
CREATE PUBLICATION supabase_realtime;
ALTER PUBLICATION supabase_realtime ADD TABLE public.add_ons;

-- Verificar se a tabela existe e tem dados
SELECT * FROM public.add_ons ORDER BY name LIMIT 5;

-- ========================================
-- CONCLUÍDO!
-- ========================================
-- Índices recriados
-- Publicação Realtime atualizada
-- Tabela add_ons já existe e funcionando
- Pronto para uso!

-- Para verificar:
-- SELECT * FROM public.add_ons ORDER BY name;
-- SELECT * FROM pg_publication_tables WHERE pubname = 'supabase_realtime';
