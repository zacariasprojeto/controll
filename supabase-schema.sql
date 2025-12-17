-- ============================================
-- FINCONTROL - SCHEMA COMPLETO SUPABASE
-- ============================================

-- 1. TABELA DE USUÁRIOS (Auth + Dados Adicionais)
CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR UNIQUE NOT NULL,
  password_hash VARCHAR NOT NULL,
  full_name VARCHAR NOT NULL,
  role VARCHAR NOT NULL CHECK (role IN ('MASTER', 'GESTOR', 'OPERADOR', 'CLIENTE')),
  area VARCHAR,
  status VARCHAR DEFAULT 'ativo' CHECK (status IN ('ativo', 'inativo')),
  unique_code VARCHAR UNIQUE NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- 2. TABELA DE GESTORES FINANCEIROS
CREATE TABLE IF NOT EXISTS gestores (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  master_admin_id UUID REFERENCES users(id) NOT NULL,
  area_name VARCHAR NOT NULL,
  commission_type VARCHAR CHECK (commission_type IN ('percentual', 'fixo', 'comissao')),
  commission_value DECIMAL(10,2),
  budget_available DECIMAL(15,2) DEFAULT 0,
  budget_used DECIMAL(15,2) DEFAULT 0,
  status VARCHAR DEFAULT 'ativo',
  created_at TIMESTAMP DEFAULT NOW()
);

-- 3. TABELA DE OPERADORES
CREATE TABLE IF NOT EXISTS operadores (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  gestor_id UUID REFERENCES gestores(id) NOT NULL,
  unique_code VARCHAR UNIQUE NOT NULL,
  cash_available DECIMAL(15,2) DEFAULT 0,
  cash_used DECIMAL(15,2) DEFAULT 0,
  clients_count INT DEFAULT 0,
  referrals_count INT DEFAULT 0,
  status VARCHAR DEFAULT 'ativo',
  last_login TIMESTAMP,
  last_ip VARCHAR,
  last_device VARCHAR,
  created_at TIMESTAMP DEFAULT NOW()
);

-- 4. TABELA DE CLIENTES
CREATE TABLE IF NOT EXISTS clientes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  operador_id UUID REFERENCES operadores(id) NOT NULL,
  full_name VARCHAR NOT NULL,
  cpf_cnpj VARCHAR UNIQUE NOT NULL,
  rg VARCHAR,
  phone VARCHAR NOT NULL,
  email VARCHAR,
  mother_name VARCHAR,
  father_name VARCHAR,
  monthly_income DECIMAL(12,2),
  address_cep VARCHAR,
  address_street VARCHAR,
  address_number VARCHAR,
  address_complement VARCHAR,
  address_city VARCHAR,
  address_state VARCHAR,
  address_full VARCHAR,
  status VARCHAR DEFAULT 'ativo' CHECK (status IN ('ativo', 'inativo', 'bloqueado')),
  payment_status VARCHAR DEFAULT 'em_dia' CHECK (payment_status IN ('em_dia', 'vencido', 'pendente')),
  credit_limit DECIMAL(15,2) DEFAULT 0,
  total_borrowed DECIMAL(15,2) DEFAULT 0,
  total_paid DECIMAL(15,2) DEFAULT 0,
  client_rating VARCHAR CHECK (client_rating IN ('bom_pagador', 'pagador_dificil', 'nao_avaliado')),
  referral_code VARCHAR UNIQUE NOT NULL,
  referred_by UUID REFERENCES clientes(id),
  document_rg_path VARCHAR,
  document_cnh_path VARCHAR,
  document_comprovante_path VARCHAR,
  analysis_requested BOOLEAN DEFAULT FALSE,
  analysis_status VARCHAR CHECK (analysis_status IN ('pendente', 'aprovado', 'rejeitado')),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- 5. TABELA DE EMPRÉSTIMOS
CREATE TABLE IF NOT EXISTS emprestimos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  cliente_id UUID REFERENCES clientes(id) NOT NULL,
  operador_id UUID REFERENCES operadores(id) NOT NULL,
  gestor_id UUID REFERENCES gestores(id) NOT NULL,
  amount DECIMAL(15,2) NOT NULL,
  interest_rate DECIMAL(5,2) DEFAULT 0,
  total_with_interest DECIMAL(15,2),
  installments INT DEFAULT 1 CHECK (installments >= 1 AND installments <= 36),
  installment_amount DECIMAL(15,2),
  start_date TIMESTAMP DEFAULT NOW(),
  due_date TIMESTAMP NOT NULL,
  status VARCHAR DEFAULT 'ativo' CHECK (status IN ('ativo', 'finalizado', 'vencido', 'pendente')),
  payment_status VARCHAR DEFAULT 'pendente',
  created_at TIMESTAMP DEFAULT NOW()
);

-- 6. TABELA DE PARCELAS
CREATE TABLE IF NOT EXISTS parcelas (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  emprestimo_id UUID REFERENCES emprestimos(id) NOT NULL,
  installment_number INT NOT NULL,
  amount DECIMAL(15,2) NOT NULL,
  due_date TIMESTAMP NOT NULL,
  paid_date TIMESTAMP,
  status VARCHAR DEFAULT 'pendente' CHECK (status IN ('pendente', 'pago', 'vencido', 'parcialmente_pago')),
  amount_paid DECIMAL(15,2) DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW()
);

-- 7. TABELA DE COBRANÇAS
CREATE TABLE IF NOT EXISTS cobrancas (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  parcela_id UUID REFERENCES parcelas(id),
  emprestimo_id UUID REFERENCES emprestimos(id),
  cliente_id UUID REFERENCES clientes(id) NOT NULL,
  operador_id UUID REFERENCES operadores(id) NOT NULL,
  amount DECIMAL(15,2) NOT NULL,
  status VARCHAR DEFAULT 'pendente' CHECK (status IN ('pendente', 'enviada', 'paga', 'vencida')),
  contact_method VARCHAR CHECK (contact_method IN ('whatsapp', 'telegram', 'email', 'ligacao')),
  message_sent BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- 8. TABELA DE ROTAS
CREATE TABLE IF NOT EXISTS rotas (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  operador_id UUID REFERENCES operadores(id) NOT NULL,
  gestor_id UUID REFERENCES gestores(id) NOT NULL,
  route_date DATE NOT NULL,
  status VARCHAR DEFAULT 'planejada' CHECK (status IN ('planejada', 'em_andamento', 'concluida')),
  created_at TIMESTAMP DEFAULT NOW()
);

-- 9. TABELA DE CLIENTES NA ROTA
CREATE TABLE IF NOT EXISTS rota_clientes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  rota_id UUID REFERENCES rotas(id) ON DELETE CASCADE NOT NULL,
  cliente_id UUID REFERENCES clientes(id) NOT NULL,
  visit_order INT,
  visited BOOLEAN DEFAULT FALSE,
  visited_at TIMESTAMP,
  amount_collected DECIMAL(15,2) DEFAULT 0
);

-- 10. TABELA DE INDICAÇÕES
CREATE TABLE IF NOT EXISTS indicacoes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  cliente_referidor_id UUID REFERENCES clientes(id) NOT NULL,
  cliente_indicado_id UUID REFERENCES clientes(id) NOT NULL,
  discount_offered DECIMAL(5,2) DEFAULT 0,
  status VARCHAR DEFAULT 'ativo',
  created_at TIMESTAMP DEFAULT NOW()
);

-- 11. TABELA DE DESCONTOS
CREATE TABLE IF NOT EXISTS descontos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  cliente_id UUID REFERENCES clientes(id) NOT NULL,
  operador_id UUID REFERENCES operadores(id),
  gestor_id UUID REFERENCES gestores(id),
  discount_percentage DECIMAL(5,2) NOT NULL,
  reason VARCHAR,
  applied_date TIMESTAMP DEFAULT NOW(),
  expiry_date TIMESTAMP,
  active BOOLEAN DEFAULT TRUE
);

-- 12. TABELA DE TRANSFERÊNCIAS DE DÍVIDAS
CREATE TABLE IF NOT EXISTS transferencias_dividas (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  emprestimo_id UUID REFERENCES emprestimos(id) NOT NULL,
  from_operador_id UUID REFERENCES operadores(id),
  to_operador_id UUID REFERENCES operadores(id),
  transfer_date TIMESTAMP DEFAULT NOW(),
  reason VARCHAR,
  status VARCHAR DEFAULT 'concluida'
);

-- 13. TABELA DE LOG DE AÇÕES (Audit)
CREATE TABLE IF NOT EXISTS audit_log (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  action VARCHAR NOT NULL,
  table_name VARCHAR,
  record_id UUID,
  old_values JSONB,
  new_values JSONB,
  timestamp TIMESTAMP DEFAULT NOW()
);

-- 14. TABELA DE NOTIFICAÇÕES
CREATE TABLE IF NOT EXISTS notificacoes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) NOT NULL,
  title VARCHAR NOT NULL,
  message TEXT NOT NULL,
  type VARCHAR CHECK (type IN ('alerta', 'informacao', 'urgencia')),
  read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW()
);

-- 15. TABELA DE CONFIGURAÇÕES DO ADMIN
CREATE TABLE IF NOT EXISTS admin_config (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  master_admin_id UUID REFERENCES users(id) NOT NULL,
  max_installments INT DEFAULT 36,
  default_interest_rate DECIMAL(5,2) DEFAULT 0,
  payment_deadline_days INT DEFAULT 30,
  enable_whatsapp BOOLEAN DEFAULT TRUE,
  enable_telegram BOOLEAN DEFAULT TRUE,
  enable_email BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- ÍNDICES PARA OTIMIZAÇÃO
-- ============================================

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_unique_code ON users(unique_code);

CREATE INDEX idx_gestores_user_id ON gestores(user_id);
CREATE INDEX idx_gestores_master_admin_id ON gestores(master_admin_id);

CREATE INDEX idx_operadores_user_id ON operadores(user_id);
CREATE INDEX idx_operadores_gestor_id ON operadores(gestor_id);

CREATE INDEX idx_clientes_operador_id ON clientes(operador_id);
CREATE INDEX idx_clientes_cpf_cnpj ON clientes(cpf_cnpj);
CREATE INDEX idx_clientes_referral_code ON clientes(referral_code);

CREATE INDEX idx_emprestimos_cliente_id ON emprestimos(cliente_id);
CREATE INDEX idx_emprestimos_operador_id ON emprestimos(operador_id);
CREATE INDEX idx_emprestimos_gestor_id ON emprestimos(gestor_id);
CREATE INDEX idx_emprestimos_status ON emprestimos(status);

CREATE INDEX idx_parcelas_emprestimo_id ON parcelas(emprestimo_id);
CREATE INDEX idx_parcelas_status ON parcelas(status);

CREATE INDEX idx_cobrancas_cliente_id ON cobrancas(cliente_id);
CREATE INDEX idx_cobrancas_operador_id ON cobrancas(operador_id);
CREATE INDEX idx_cobrancas_status ON cobrancas(status);

CREATE INDEX idx_rotas_operador_id ON rotas(operador_id);
CREATE INDEX idx_rotas_date ON rotas(route_date);

CREATE INDEX idx_audit_user_id ON audit_log(user_id);
CREATE INDEX idx_audit_timestamp ON audit_log(timestamp);

CREATE INDEX idx_notificacoes_user_id ON notificacoes(user_id);
CREATE INDEX idx_notificacoes_read ON notificacoes(read);

-- ============================================
-- FUNÇÃO PARA GERAR UNIQUE CODES
-- ============================================

CREATE OR REPLACE FUNCTION generate_unique_code(length INT DEFAULT 8)
RETURNS VARCHAR AS $$
DECLARE
  chars VARCHAR := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  result VARCHAR := '';
  i INT;
BEGIN
  FOR i IN 1..length LOOP
    result := result || substr(chars, (random() * 36 + 1)::INT, 1);
  END LOOP;
  RETURN result;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- FUNÇÃO PARA ATUALIZAR UPDATED_AT
-- ============================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- TRIGGERS
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_clientes_updated_at BEFORE UPDATE ON clientes
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_cobrancas_updated_at BEFORE UPDATE ON cobrancas
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_admin_config_updated_at BEFORE UPDATE ON admin_config
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================

-- Habilitar RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE gestores ENABLE ROW LEVEL SECURITY;
ALTER TABLE operadores ENABLE ROW LEVEL SECURITY;
ALTER TABLE clientes ENABLE ROW LEVEL SECURITY;
ALTER TABLE emprestimos ENABLE ROW LEVEL SECURITY;
ALTER TABLE parcelas ENABLE ROW LEVEL SECURITY;
ALTER TABLE cobrancas ENABLE ROW LEVEL SECURITY;
ALTER TABLE rotas ENABLE ROW LEVEL SECURITY;
ALTER TABLE notificacoes ENABLE ROW LEVEL SECURITY;

-- Políticas de RLS (básicas - pode customizar conforme necessário)
CREATE POLICY "Users can view own data" ON users
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Gestores can view own operadores" ON operadores
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM gestores 
      WHERE gestores.user_id = auth.uid() 
      AND gestores.id = operadores.gestor_id
    )
  );

CREATE POLICY "Operadores can view own clientes" ON clientes
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM operadores 
      WHERE operadores.user_id = auth.uid() 
      AND operadores.id = clientes.operador_id
    )
  );
