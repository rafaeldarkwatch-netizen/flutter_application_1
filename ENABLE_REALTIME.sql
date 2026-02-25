-- SQL PARA ATIVAR REALTIME AUTOMATICAMENTE
-- Execute este SQL no painel SQL Editor do Supabase

-- 1. Remover publicação existente (se houver)
DROP PUBLICATION IF EXISTS supabase_realtime;

-- 2. Criar nova publicação para realtime
CREATE PUBLICATION supabase_realtime FOR TABLE products, categories, ingredients;

-- 3. Habilitar RLS (Row Level Security) se ainda não estiver ativo
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE ingredients ENABLE ROW LEVEL SECURITY;

-- 4. Criar políticas para permitir acesso via realtime
-- Política para products
CREATE POLICY "Enable realtime for all users" ON products FOR SELECT USING (true);
CREATE POLICY "Enable realtime insert for all users" ON products FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable realtime update for all users" ON products FOR UPDATE USING (true);
CREATE POLICY "Enable realtime delete for all users" ON products FOR DELETE USING (true);

-- Política para categories
CREATE POLICY "Enable realtime for all users" ON categories FOR SELECT USING (true);
CREATE POLICY "Enable realtime insert for all users" ON categories FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable realtime update for all users" ON categories FOR UPDATE USING (true);
CREATE POLICY "Enable realtime delete for all users" ON categories FOR DELETE USING (true);

-- Política para ingredients
CREATE POLICY "Enable realtime for all users" ON ingredients FOR SELECT USING (true);
CREATE POLICY "Enable realtime insert for all users" ON ingredients FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable realtime update for all users" ON ingredients FOR UPDATE USING (true);
CREATE POLICY "Enable realtime delete for all users" ON ingredients FOR DELETE USING (true);

-- 5. Confirmar que as tabelas estão na publicação
SELECT * FROM pg_publication_tables WHERE pubname = 'supabase_realtime';

-- Execute este comando e deve retornar:
-- products
-- categories  
-- ingredients

-- Se aparecer essas 3 tabelas, o Realtime está configurado!
