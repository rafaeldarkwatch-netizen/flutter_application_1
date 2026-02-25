-- ========================================
-- ATUALIZAR APENAS REALTIME
-- ========================================

-- Apenas atualizar publicação Realtime para garantir funcionamento
DROP PUBLICATION IF EXISTS supabase_realtime;
CREATE PUBLICATION supabase_realtime;
ALTER PUBLICATION supabase_realtime ADD TABLE public.add_ons;

-- Verificar se a tabela e índices existem
SELECT * FROM public.add_ons ORDER BY name LIMIT 5;
SELECT * FROM pg_indexes WHERE tablename = 'add_ons';

-- ========================================
-- CONCLUÍDO!
-- ========================================
-- Publicação Realtime atualizada
- Tabela add_ons já existe
- Índices já existem
- Sistema pronto para uso!

-- Para verificar:
-- SELECT * FROM public.add_ons ORDER BY name;
-- SELECT * FROM pg_publication_tables WHERE pubname = 'supabase_realtime';
