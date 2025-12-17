
# 🚀 GUIA COMPLETO DE IMPLEMENTAÇÃO - FINCONTROL

## 📋 ÍNDICE
1. Configuração Supabase
2. Estrutura do Projeto Next.js
3. Variáveis de Ambiente
4. Deploy no Vercel
5. Documentação das APIs
6. Fluxo de Autenticação
7. Estrutura de Pastas
8. Comandos Úteis

---

## 1️⃣ CONFIGURAÇÃO SUPABASE

### Passo 1: Criar Projeto Supabase

1. Acesse https://supabase.com
2. Clique em "Sign Up" ou "Login"
3. Crie um novo projeto:
   - Nome: `fincontrol`
   - Banco de dados: PostgreSQL
   - Região: Mais próxima (ex: us-east-1 ou sa-east-1)
   - Senha do banco: Salve em local seguro

### Passo 2: Executar Schema SQL

1. No painel Supabase, vá em SQL Editor
2. Cole o conteúdo do arquivo `supabase-schema.sql`
3. Clique em "Run"
4. Aguarde conclusão

### Passo 3: Copiar Credenciais

1. Vá em Settings → API
2. Copie:
   - **Project URL** → `NEXT_PUBLIC_SUPABASE_URL`
   - **anon public** → `NEXT_PUBLIC_SUPABASE_ANON_KEY`
   - **service_role secret** → `SUPABASE_SERVICE_ROLE_KEY`

### Passo 4: Habilitar Authentication

1. Vá em Authentication → Providers
2. Ative "Email"
3. Configure confirmar email (opcional)

---

## 2️⃣ ESTRUTURA DO PROJETO NEXT.JS

### Criar Projeto

```bash
# Clone ou copie a estrutura
cd /seu/caminho
mkdir fincontrol-app
cd fincontrol-app

# Instale dependências
npm install
```

### Estrutura de Pastas Esperada

```
fincontrol-app/
├── app/
│   ├── layout.tsx
│   ├── page.tsx (página inicial)
│   ├── login/
│   │   └── page.tsx
│   ├── dashboard/
│   │   ├── layout.tsx
│   │   ├── page.tsx (home dashboard)
│   │   ├── master/
│   │   │   ├── gestores/
│   │   │   ├── operadores/
│   │   │   └── relatorios/
│   │   ├── gestor/
│   │   │   ├── operadores/
│   │   │   ├── clientes/
│   │   │   └── cobrancas/
│   │   └── operador/
│   │       ├── clientes/
│   │       ├── emprestimos/
│   │       ├── rotas/
│   │       └── meu-caixa/
│   └── api/
│       ├── auth/
│       │   ├── login/
│       │   ├── register/
│       │   └── logout/
│       ├── gestores/
│       ├── operadores/
│       ├── clientes/
│       ├── emprestimos/
│       ├── cobrancas/
│       └── notificacoes/
├── components/
│   ├── Sidebar.tsx
│   ├── Topbar.tsx
│   ├── Card.tsx
│   ├── Button.tsx
│   ├── Input.tsx
│   ├── Modal.tsx
│   ├── Table.tsx
│   └── Chart.tsx
├── lib/
│   ├── supabase.ts
│   ├── auth.ts
│   ├── utils.ts
│   └── validations.ts
├── types/
│   └── index.ts
├── styles/
│   ├── globals.css
│   └── dashboard.css
├── .env.example
├── package.json
├── next.config.js
├── tsconfig.json
└── README.md
```

---

## 3️⃣ VARIÁVEIS DE AMBIENTE

### Criar arquivo .env.local

```bash
cp .env.example .env.local
```

### Preencher arquivo .env.local

```
# SUPABASE
NEXT_PUBLIC_SUPABASE_URL=https://seu-projeto.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=sua_chave_anonima
SUPABASE_SERVICE_ROLE_KEY=sua_service_role_key

# API
NEXT_PUBLIC_API_URL=http://localhost:3000/api

# JWT
JWT_SECRET=sua_chave_super_secreta_min_32_caracteres

# APP
NODE_ENV=development
NEXT_PUBLIC_APP_NAME=FinControl
```

---

## 4️⃣ DEPLOY NO VERCEL

### Passo 1: Preparar Repositório GitHub

```bash
# Inicialize git
git init
git add .
git commit -m "Initial commit - FinControl"

# Crie repositório no GitHub e faça push
git remote add origin https://github.com/seu-usuario/fincontrol.git
git branch -M main
git push -u origin main
```

### Passo 2: Deploy no Vercel

1. Acesse https://vercel.com
2. Clique em "Import Project"
3. Selecione seu repositório GitHub
4. Configure:
   - Framework: Next.js
   - Root Directory: ./
   - Build Command: `next build`
   - Output Directory: `.next`

### Passo 3: Adicionar Variáveis de Ambiente

1. Vá em Settings → Environment Variables
2. Adicione todas as variáveis do `.env.local`:

```
NEXT_PUBLIC_SUPABASE_URL=...
NEXT_PUBLIC_SUPABASE_ANON_KEY=...
SUPABASE_SERVICE_ROLE_KEY=...
JWT_SECRET=...
NEXT_PUBLIC_API_URL=https://seu-dominio.vercel.app/api
```

### Passo 4: Deploy

1. Clique em "Deploy"
2. Aguarde conclusão
3. Acesse seu domínio público

---

## 5️⃣ DOCUMENTAÇÃO DAS APIs

### Autenticação

#### Login
```
POST /api/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "senha123"
}

Response:
{
  "user": { ... },
  "token": "jwt_token",
  "role": "MASTER"
}
```

#### Logout
```
POST /api/auth/logout

Response:
{
  "success": true
}
```

### Gestores

#### Listar Gestores (MASTER)
```
GET /api/gestores
Authorization: Bearer token

Response:
{
  "gestores": [
    {
      "id": "...",
      "user": { "full_name": "...", "email": "..." },
      "area_name": "...",
      "budget_available": 10000,
      ...
    }
  ]
}
```

#### Criar Gestor (MASTER)
```
POST /api/gestores
Authorization: Bearer token
Content-Type: application/json

{
  "email": "gestor@example.com",
  "full_name": "Nome Gestor",
  "password": "senha123",
  "area_name": "Centro",
  "commission_type": "percentual",
  "commission_value": 5,
  "initial_budget": 50000
}

Response:
{
  "gestor": { ... }
}
```

### Operadores

#### Listar Operadores (GESTOR)
```
GET /api/operadores
Authorization: Bearer token

Response:
{
  "operadores": [...]
}
```

#### Liberar Caixa para Operador (GESTOR)
```
PUT /api/operadores/:operadorId/liberar-caixa
Authorization: Bearer token
Content-Type: application/json

{
  "amount": 5000
}

Response:
{
  "operador": { "cash_available": 5000, ... }
}
```

### Clientes

#### Listar Clientes (OPERADOR)
```
GET /api/clientes
Authorization: Bearer token

Response:
{
  "clientes": [...]
}
```

#### Registrar Cliente (OPERADOR)
```
POST /api/clientes
Authorization: Bearer token
Content-Type: application/json

{
  "full_name": "João Silva",
  "cpf_cnpj": "123.456.789-10",
  "phone": "(11) 98765-4321",
  "monthly_income": 3000,
  "address_cep": "01310100",
  "address_street": "Av. Paulista",
  "address_number": "1000",
  "address_city": "São Paulo",
  "address_state": "SP",
  "mother_name": "Maria Silva",
  "father_name": "José Silva"
}

Response:
{
  "cliente": { "id": "...", "referral_code": "CLI123456", ... }
}
```

### Empréstimos

#### Criar Empréstimo (OPERADOR)
```
POST /api/emprestimos
Authorization: Bearer token
Content-Type: application/json

{
  "cliente_id": "...",
  "amount": 5000,
  "interest_rate": 2.5,
  "installments": 12,
  "due_date": "2025-03-20"
}

Response:
{
  "emprestimo": { "id": "...", "parcelas": [...], ... }
}
```

#### Listar Empréstimos
```
GET /api/emprestimos?status=ativo&cliente_id=...
Authorization: Bearer token

Response:
{
  "emprestimos": [...]
}
```

### Cobrança

#### Enviar Cobrança
```
POST /api/cobrancas/enviar
Authorization: Bearer token
Content-Type: application/json

{
  "parcela_id": "...",
  "contact_method": "whatsapp",
  "message": "Sua parcela está vencendo em 3 dias"
}

Response:
{
  "cobranca": { ... }
}
```

---

## 6️⃣ FLUXO DE AUTENTICAÇÃO

```
1. Usuário acessa /login
2. Preenche email e senha
3. Clica em "Entrar"
4. Frontend envia POST /api/auth/login
5. Backend valida credenciais no Supabase
6. Retorna JWT token
7. Token armazenado no localStorage
8. Frontend redireciona para dashboard (baseado no role)
9. Todas as requisições incluem Authorization: Bearer token
10. Middleware valida token a cada requisição
```

### Tokens JWT

```javascript
// Estrutura do token
{
  "sub": "user_id",
  "email": "user@example.com",
  "role": "MASTER",
  "iat": 1234567890,
  "exp": 1234571490 // 1 hora
}
```

---

## 7️⃣ ESTRUTURA DE PASTAS DETALHADA

### /app/api
Contém todas as rotas da API REST

### /app/dashboard
Páginas dashboard por role (MASTER, GESTOR, OPERADOR, CLIENTE)

### /components
Componentes reutilizáveis (UI, formulários, tabelas)

### /lib
Funções utilitárias e clientes (Supabase, auth, validações)

### /types
Tipos TypeScript compartilhados

### /styles
CSS global e módulos de estilo

---

## 8️⃣ COMANDOS ÚTEIS

### Desenvolvimento

```bash
# Instalar dependências
npm install

# Rodar em desenvolvimento
npm run dev

# Verificar código
npm run lint

# Build para produção
npm run build

# Iniciar servidor de produção
npm start
```

### Git

```bash
# Fazer commit
git add .
git commit -m "sua mensagem"
git push origin main
```

### Supabase CLI (Opcional)

```bash
# Instalar
npm install -g supabase

# Inicializar local
supabase init

# Executar migrations
supabase migration list
```

---

## 🔒 SEGURANÇA

### Boas Práticas

1. **JWT Secret:** Mantenha com pelo menos 32 caracteres
2. **Variáveis de Ambiente:** Nunca commit `.env.local`
3. **RLS (Row Level Security):** Sempre ativar no Supabase
4. **Rate Limiting:** Implementar em APIs críticas
5. **Validação:** Validar dados no frontend E backend
6. **HTTPS:** Sempre usar em produção
7. **CORS:** Configurar corretamente

---

## 📊 RESUMO DE FLUXOS

### Fluxo MASTER ADMIN
```
Login → Dashboard Principal → Criar Gestores → Configurações Gerais → Relatórios
```

### Fluxo GESTOR
```
Login → Meu Dashboard → Criar Operadores → Liberar Caixa → Cobrança → Análise Clientes
```

### Fluxo OPERADOR
```
Login → Meu Dashboard → Cadastrar Cliente → Criar Empréstimo → Rota Cobrança → Relatórios
```

### Fluxo CLIENTE
```
Login → Meu Portal → Meus Empréstimos → Extrato → Indicações → Fazer Pagamento
```

---

## 🎯 PRÓXIMOS PASSOS

1. ✅ Executar schema SQL no Supabase
2. ✅ Copiar variáveis de ambiente
3. ✅ Instalar dependências npm
4. ✅ Rodar localmente (`npm run dev`)
5. ✅ Testar login
6. ✅ Criar repositório GitHub
7. ✅ Deploy no Vercel
8. ✅ Configurar domínio personalizado

---

## 📞 SUPORTE

Para dúvidas:
- Documentação Supabase: https://supabase.com/docs
- Documentação Next.js: https://nextjs.org/docs
- Documentação Vercel: https://vercel.com/docs

---

**Desenvolvido com ❤️ para FinControl**
Data: 2025
