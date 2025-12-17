# 🎯 FinControl - Sistema de Gestão Financeira e Empréstimos

Uma plataforma completa e escalável para gerenciamento de empréstimos, com suporte a múltiplos níveis de usuários (Master Admin, Gestores, Operadores e Clientes).

## ✨ Características

- ✅ **Autenticação com JWT** - Sistema seguro de login por role
- ✅ **Gestão Hierárquica** - Master → Gestores → Operadores → Clientes
- ✅ **Dashboard Responsivo** - Interface adaptável para desktop e mobile
- ✅ **Gestão de Empréstimos** - Criar, editar, acompanhar empréstimos
- ✅ **Sistema de Parcelas** - Parcelas de 1 a 36 vezes
- ✅ **Cobrança Automática** - Integração com WhatsApp e Telegram
- ✅ **Gestão de Rotas** - Planejamento de rotas de cobrança
- ✅ **Indicações** - Sistema de indicação com descontos
- ✅ **Relatórios** - Análise completa de dados
- ✅ **Auditoria** - Log de todas as ações
- ✅ **Notificações** - Sistema de alertas em tempo real

## 🛠️ Tech Stack

- **Frontend:** Next.js 14, React, TypeScript, CSS
- **Backend:** Next.js API Routes, Node.js
- **Database:** Supabase (PostgreSQL)
- **Auth:** JWT + Bcrypt
- **Deployment:** Vercel
- **Extras:** Supabase RLS, Audit Logs, Notifications

## 📦 Instalação

### 1. Pré-requisitos

- Node.js 18+
- npm ou yarn
- Conta Supabase (gratuita)
- Conta Vercel (gratuita)

### 2. Clonar e Instalar

```bash
# Clonar repositório
git clone https://github.com/seu-usuario/fincontrol.git
cd fincontrol

# Instalar dependências
npm install
```

### 3. Configurar Variáveis de Ambiente

```bash
# Copiar arquivo de exemplo
cp .env.example .env.local

# Preencher com suas credenciais Supabase
nano .env.local
```

### 4. Executar Schema SQL

1. Acesse [Supabase](https://supabase.com)
2. Crie um novo projeto
3. Vá em SQL Editor
4. Cole o conteúdo de `supabase-schema.sql`
5. Execute o script

### 5. Rodar Localmente

```bash
npm run dev
```

Acesse http://localhost:3000

## 🚀 Deploy no Vercel

```bash
# 1. Push para GitHub
git add .
git commit -m "Deploy FinControl"
git push origin main

# 2. Acesse https://vercel.com
# 3. Importe seu repositório
# 4. Configure variáveis de ambiente
# 5. Deploy automático
```

## 📚 Documentação da API

### Autenticação

```bash
# Login
POST /api/auth/login
{
  "email": "user@example.com",
  "password": "senha123"
}
```

### Gestores

```bash
# Listar
GET /api/gestores
Authorization: Bearer {token}

# Criar
POST /api/gestores
Authorization: Bearer {token}
{
  "email": "...",
  "password": "...",
  "full_name": "...",
  "area_name": "...",
  "commission_type": "percentual",
  "commission_value": 5,
  "initial_budget": 50000
}
```

### Operadores

```bash
# Listar
GET /api/operadores

# Criar
POST /api/operadores
{
  "email": "...",
  "password": "...",
  "full_name": "..."
}

# Liberar Caixa
PUT /api/operadores/{id}/liberar-caixa
{
  "amount": 5000
}
```

### Clientes

```bash
# Listar
GET /api/clientes

# Criar
POST /api/clientes
{
  "full_name": "...",
  "cpf_cnpj": "...",
  "phone": "...",
  "monthly_income": 3000,
  "address_cep": "...",
  ...
}
```

### Empréstimos

```bash
# Listar
GET /api/emprestimos

# Criar
POST /api/emprestimos
{
  "cliente_id": "...",
  "amount": 5000,
  "installments": 12,
  "interest_rate": 2.5,
  "due_date": "2025-03-20"
}
```

## 🔐 Segurança

- Senhas hasheadas com bcrypt
- JWT com expiração de 24h
- Row Level Security (RLS) no banco
- HTTPS obrigatório em produção
- Validação de entrada em cliente e servidor
- Auditoria de todas as ações

## 📊 Estrutura de Dados

### Hierarquia de Usuários

```
MASTER ADMIN (você)
├── GESTOR (gerencia área específica)
│   ├── OPERADOR (faz empréstimos)
│   │   └── CLIENTE (recebe empréstimo)
│   └── OPERADOR
│       └── CLIENTE
└── GESTOR
    └── OPERADOR
        └── CLIENTE
```

### Fluxo de Empréstimos

```
Cliente cadastrado → Análise → Aprovação → Empréstimo criado
→ Parcelas geradas → Cobrança → Pagamento → Finalizado
```

## 🎨 Componentes Principais

- `Sidebar` - Menu lateral responsivo
- `Topbar` - Barra superior com notificações
- `Card` - Componente de card genérico
- `Table` - Tabela responsiva
- `Modal` - Modal para ações
- `Chart` - Gráficos e análises

## 📱 Responsividade

- ✅ Desktop (1920px+)
- ✅ Tablet (768px - 1024px)
- ✅ Mobile (320px - 767px)

Testes em: Chrome, Firefox, Safari, Edge

## 🧪 Testes

```bash
# Usuários de teste (após SQL)
Master:
- Email: laboratorioganso@gmail.com
- Senha: pix281500

Gestor:
- Email: gestor@financeiro.com
- Senha: 123456

Operador:
- Email: operador@financeiro.com
- Senha: 123456
```

## 📝 Roadmap

- [ ] Integração WhatsApp API (beta)
- [ ] Integração Telegram API (beta)
- [ ] Integração de Pagamentos (PIX/Boleto)
- [ ] Dashboard gráfico avançado
- [ ] App Mobile Nativa (React Native)
- [ ] Busca de dados (Serasa, SPC, BACEN)
- [ ] Relatórios em PDF

## 🤝 Suporte

Para dúvidas e sugestões:
- 📧 Email: seu@email.com
- 💬 Discord: seu-servidor
- 🐛 Issues: GitHub Issues

## 📄 Licença

Este projeto é propriedade do Agencia Rocket.

---

**Desenvolvido com ❤️ para FinControl**

Versão: 1.0.0
Última atualização: Janeiro 2025
