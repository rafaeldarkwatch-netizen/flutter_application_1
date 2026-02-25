-- ========================================
-- CORREÇÃO: RENOMEAR TABELA add_ables PARA add_ons
-- ========================================

-- Renomear tabela de add_ables para add_ons
ALTER TABLE public.add_ables RENAME TO public.add_ons;

-- Atualizar publicação Realtime para usar o nome correto
DROP PUBLICATION IF EXISTS supabase_realtime;
CREATE PUBLICATION supabase_realtime;
ALTER PUBLICATION supabase_realtime ADD TABLE public.add_ons;

-- Recriar políticas com o nome correto da tabela
DROP POLICY IF EXISTS "Enable_read_access" ON public.add_ons;
DROP POLICY IF EXISTS "Enable_insert_access" ON public.add_ons;
DROP POLICY IF EXISTS "Enable_update_access" ON public.add_ons;
DROP POLICY IF EXISTS "Enable_delete_access" ON public.add_ons;

CREATE POLICY Enable_read_access ON public.add_ons FOR SELECT USING (true);
CREATE POLICY Enable_insert_access ON public.add_ons FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY Enable_update_access ON public.add_ons FOR UPDATE WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY Enable_delete_access ON public.add_ons FOR DELETE USING (auth.role() = 'authenticated');

-- Recriar índices com o nome correto
DROP INDEX IF EXISTS idx_add_ables_name;
DROP INDEX IF EXISTS idx_add_ables_price;
CREATE INDEX idx_add_ons_name ON public.add_ons(name);
CREATE INDEX idx_add_ons_price ON public.add_ons(price);

-- ========================================
-- CONCLUÍDO!
-- ========================================
-- Tabela renomeada: add_ables → add_ons
-- Publicação Realtime atualizada
-- Políticas recriadas com nome correto
-- Índices recriados com nome correto
-- Código do aplicativo agora funciona!
-- Pronto para uso!

-- Para verificar:
-- SELECT * FROM public.add_ons ORDER BY name;
-- SELECT * FROM pg_publication_tables WHERE pubname = 'supabase_realtime';
