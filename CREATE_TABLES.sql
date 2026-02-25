-- ========================================
-- HC HAMBURGUERIA - CRIAÇÃO DE TABELAS SUPABASE
-- ========================================
-- Execute este SQL no painel SQL Editor do seu projeto Supabase
-- URL: https://bx1ik3-vca4sqrvm3qrzra-pitwufpf.supabase.co

-- 1. Tabela de Categorias
CREATE TABLE IF NOT EXISTS categories (
  id SERIAL PRIMARY KEY,
  name TEXT UNIQUE NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Tabela de Adicionais
CREATE TABLE IF NOT EXISTS add_ons (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. Tabela de Produtos
CREATE TABLE IF NOT EXISTS products (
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

-- 4. Tabela de Pedidos
CREATE TABLE IF NOT EXISTS orders (
  id TEXT PRIMARY KEY,
  number INTEGER NOT NULL,
  date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  items JSONB NOT NULL,
  total_final DECIMAL(10,2) NOT NULL,
  delivery_fee DECIMAL(10,2) DEFAULT 0,
  type TEXT NOT NULL,
  customer_name TEXT NOT NULL,
  status TEXT DEFAULT 'Pendente',
  user_id TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 5. Inserir Categorias Iniciais
INSERT INTO categories (name) VALUES 
  ('Hambúrguer'),
  ('Batata recheada'),
  ('Bebidas'),
  ('Acompanhamentos'),
  ('Mexicano')
ON CONFLICT (name) DO NOTHING;

-- 6. Inserir Adicionais Iniciais
INSERT INTO add_ons (id, name, price) VALUES
  ('100', 'Bacon Extra', 5.0),
  ('101', 'Ovo', 2.0),
  ('102', 'Cheddar', 4.0)
ON CONFLICT (id) DO NOTHING;

-- 7. Inserir Produtos Iniciais
INSERT INTO products (id, name, price, category, image_name, ingredients) VALUES
  ('1769630730296', 'Classic', 26.0, 'Hambúrguer', '1769888709404.jpg', ARRAY['Pão brioche', 'Hamburguer 180g', 'Queijo cheddar']),
  ('1769634968484', 'Batata +3 acompanhamentos', 23.0, 'Batata recheada', '1769888726071.jpg', ARRAY[]),
  ('1769636980427', 'Melt', 30.0, 'Hambúrguer', '1769888755192.JPG', ARRAY['Pão australiano', 'Hamburguer 180g', 'Queijo cheddar', 'Bacon', 'Cheddar melt', 'Cebola caramelizada']),
  ('1769637186411', 'No meat', 34.0, 'Hambúrguer', '1769888768259.jpg', ARRAY['Pão brioche', 'Provolone empanado', 'Onion rings', 'Mussarela', 'Alface', 'Tomate', 'Cebola', 'Molho verde']),
  ('1769637287062', 'Monkey salad', 30.0, 'Hambúrguer', '1769888784935.jpg', ARRAY['Pão brioche', 'Hamburguer 180g', 'Queijo cheddar', 'Alface', 'Tomate', 'Cebola', 'Molho especial']),
  ('1769637391269', 'Nacho burguer', 32.0, 'Hambúrguer', '1769888827410.JPG', ARRAY['Pão brioche', 'Hamburguer 180g', 'Vinagrete', 'Queijo cheddar', 'Farofa de nachos', 'Molho picante', 'Bacon']),
  ('1769637540260', 'Hardcore', 34.0, 'Hambúrguer', '1769888845093.jpg', ARRAY['Pão brioche', 'Hamburguer 180g', 'Queijo cheddar', 'Cebola caramelizada', 'Bacon', 'Molho verde', 'Picles']),
  ('1769637681401', 'Redneck', 34.0, 'Hambúrguer', '1769888860789.jpg', ARRAY['Pão brioche', 'Hamburguer 180g', 'Mussarela', 'Cream cheese', 'Onion rings', 'Molho BBQ']),
  ('1769637777582', 'The braber', 40.0, 'Hambúrguer', '1769888881382.JPG', ARRAY['Hamburguer 180g', 'Pão australiano', 'Mussarela', 'Molho verde', 'Provolone empanado', 'Picles']),
  ('1769638021456', 'Frango HC', 25.0, 'Mexicano', '1769888915661.jpg', ARRAY['Pão brioche', 'Peito de frango empanado', 'Queijo cheddar', 'Alface', 'Mionese', 'Bacon']),
  ('1769638114883', 'Loly', 48.0, 'Mexicano', '1769888926092.jpg', ARRAY['Pão brioche', '2 Haburgueres 180g', 'Queijo cheddar', 'Alface', 'Tomate', 'Cebola', 'Onion rings', 'Cheddar melt', 'Bacon']),
  ('1769638451828', 'Burrito carne', 30.0, 'Mexicano', '1769888937400.JPG', ARRAY['Carne', 'Beans', 'Cebola caramelizada', 'Tomate', 'Alface', 'Cheddar melt', 'Sour cream', 'Guacamole']),
  ('1769638531783', 'Burrito frango', 30.0, 'Mexicano', '1769888942192.JPG', ARRAY['Frango', 'Alface', 'Tomate', 'Beans', 'Cebola caramelizada', 'Cheddar melt', 'Sour cream', 'Guacamole']),
  ('1769638622873', 'Burrito vegetariano', 30.0, 'Mexicano', '1769888947674.JPG', ARRAY['Beans', 'Cebola caramelizada', 'Carne de soja', 'Tomate', 'Alface', 'Cheddar melt', 'Sour cream', 'Guacamole'])
ON CONFLICT (id) DO NOTHING;

-- 8. Habilitar RLS (Row Level Security) para segurança
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE add_ons ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

-- 9. Criar Políticas de Acesso (permitir leitura pública)
CREATE POLICY "Enable read access for all users" ON categories
  FOR SELECT USING (true);

CREATE POLICY "Enable read access for all users" ON add_ons
  FOR SELECT USING (true);

CREATE POLICY "Enable read access for all users" ON products
  FOR SELECT USING (true);

CREATE POLICY "Enable insert for all users" ON orders
  FOR INSERT WITH CHECK (true);

CREATE POLICY "Enable read access for all users" ON orders
  FOR SELECT USING (true);

CREATE POLICY "Enable update for all users" ON orders
  FOR UPDATE USING (true);

-- 10. Criar Índices para Performance
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category);
CREATE INDEX IF NOT EXISTS idx_products_active ON products(is_active);
CREATE INDEX IF NOT EXISTS idx_orders_date ON orders(date DESC);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);

-- ========================================
-- CONCLUÍDO! 
-- ========================================
-- 
-- Agora execute o app Flutter e ele irá:
-- 1. Conectar ao seu Supabase
-- 2. Importar todos os dados automaticamente
-- 3. Sincronizar em tempo real
-- 4. Funcionar online e offline
--
-- Dashboard: https://app.supabase.com/project/bx1ik3-vca4sqrvm3qrzra-pitwufpf
