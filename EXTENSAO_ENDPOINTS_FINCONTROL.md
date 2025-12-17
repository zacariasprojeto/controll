
# 📖 GUIA DE EXTENSÃO - CRIANDO NOVOS ENDPOINTS

Este guia mostra como criar mais endpoints seguindo o padrão já estabelecido no projeto.

---

## 1️⃣ CRIAR API PARA CLIENTES

### Passo 1: Criar arquivo `/app/api/clientes/route.ts`

```typescript
import { NextRequest, NextResponse } from 'next/server'
import { supabase } from '@/lib/supabase'
import jwt from 'jsonwebtoken'

function verifyToken(request: NextRequest) {
  const auth = request.headers.get('authorization')
  if (!auth?.startsWith('Bearer ')) return null

  try {
    const token = auth.slice(7)
    return jwt.verify(token, process.env.JWT_SECRET || 'seu_secret_aqui') as {
      sub: string
      role: string
    }
  } catch {
    return null
  }
}

// GET - Listar Clientes
export async function GET(request: NextRequest) {
  const decoded = verifyToken(request)
  if (!decoded) return NextResponse.json({ error: 'Não autenticado' }, { status: 401 })

  try {
    let query = supabase
      .from('clientes')
      .select('*')

    // Se é OPERADOR, listar apenas seus clientes
    if (decoded.role === 'OPERADOR') {
      const { data: operadorData } = await supabase
        .from('operadores')
        .select('id')
        .eq('user_id', decoded.sub)
        .single()

      if (operadorData) {
        query = query.eq('operador_id', operadorData.id)
      }
    }

    const { data: clientes, error } = await query

    if (error) throw error

    return NextResponse.json({
      clientes,
      total: clientes?.length || 0
    })
  } catch (error) {
    console.error('Erro ao listar clientes:', error)
    return NextResponse.json(
      { error: 'Erro ao listar clientes' },
      { status: 500 }
    )
  }
}

// POST - Registrar Novo Cliente
export async function POST(request: NextRequest) {
  const decoded = verifyToken(request)

  if (decoded?.role !== 'OPERADOR') {
    return NextResponse.json({ error: 'Acesso negado' }, { status: 403 })
  }

  try {
    const body = await request.json()
    const {
      full_name,
      cpf_cnpj,
      rg,
      phone,
      email,
      mother_name,
      father_name,
      monthly_income,
      address_cep,
      address_street,
      address_number,
      address_complement,
      address_city,
      address_state,
    } = body

    // Validações
    if (!full_name || !cpf_cnpj || !phone) {
      return NextResponse.json(
        { error: 'Campos obrigatórios faltando' },
        { status: 400 }
      )
    }

    // Buscar ID do operador
    const { data: operadorData } = await supabase
      .from('operadores')
      .select('id')
      .eq('user_id', decoded.sub)
      .single()

    if (!operadorData) {
      return NextResponse.json(
        { error: 'Operador não encontrado' },
        { status: 404 }
      )
    }

    // Gerar código de referência único
    const referralCode = `CLI-${Date.now()}-${Math.random().toString(36).substr(2, 9)}`

    // Montar endereço completo
    const address_full = \`\${address_street}, \${address_number}\${address_complement ? ', ' + address_complement : ''} - \${address_city}, \${address_state}\`

    // Inserir cliente
    const { data: clienteData, error: clienteError } = await supabase
      .from('clientes')
      .insert({
        operador_id: operadorData.id,
        full_name,
        cpf_cnpj,
        rg,
        phone,
        email,
        mother_name,
        father_name,
        monthly_income,
        address_cep,
        address_street,
        address_number,
        address_complement,
        address_city,
        address_state,
        address_full,
        referral_code: referralCode,
        status: 'ativo',
        payment_status: 'em_dia',
        client_rating: 'nao_avaliado',
      })
      .select()
      .single()

    if (clienteError) throw clienteError

    // Criar notificação para operador
    await supabase
      .from('notificacoes')
      .insert({
        user_id: decoded.sub,
        title: 'Novo Cliente',
        message: \`Cliente \${full_name} foi cadastrado com sucesso.\`,
        type: 'informacao',
      })

    // Registrar auditoria
    await supabase
      .from('audit_log')
      .insert({
        user_id: decoded.sub,
        action: 'REGISTRAR_CLIENTE',
        table_name: 'clientes',
        record_id: clienteData.id,
        new_values: clienteData,
      })

    return NextResponse.json({
      success: true,
      cliente: clienteData,
      message: 'Cliente registrado com sucesso',
    })
  } catch (error) {
    console.error('Erro ao registrar cliente:', error)
    return NextResponse.json(
      { error: 'Erro ao registrar cliente' },
      { status: 500 }
    )
  }
}
```

### Passo 2: Criar endpoint para atualizar cliente

```typescript
// PUT - Atualizar Cliente
// Arquivo: /app/api/clientes/[clienteId]/route.ts

export async function PUT(
  request: NextRequest,
  { params }: { params: { clienteId: string } }
) {
  const decoded = verifyToken(request)
  if (decoded?.role !== 'OPERADOR') {
    return NextResponse.json({ error: 'Acesso negado' }, { status: 403 })
  }

  try {
    const body = await request.json()

    // Buscar operador
    const { data: operadorData } = await supabase
      .from('operadores')
      .select('id')
      .eq('user_id', decoded.sub)
      .single()

    // Atualizar cliente
    const { data: updatedCliente, error } = await supabase
      .from('clientes')
      .update(body)
      .eq('id', params.clienteId)
      .eq('operador_id', operadorData!.id)
      .select()
      .single()

    if (error) throw error

    return NextResponse.json({
      success: true,
      cliente: updatedCliente,
    })
  } catch (error) {
    return NextResponse.json(
      { error: 'Erro ao atualizar cliente' },
      { status: 500 }
    )
  }
}
```

---

## 2️⃣ CRIAR API PARA EMPRÉSTIMOS

```typescript
// POST - Criar Empréstimo
// Arquivo: /app/api/emprestimos/route.ts

export async function POST(request: NextRequest) {
  const decoded = verifyToken(request)

  if (decoded?.role !== 'OPERADOR') {
    return NextResponse.json({ error: 'Acesso negado' }, { status: 403 })
  }

  try {
    const body = await request.json()
    const {
      cliente_id,
      amount,
      interest_rate = 0,
      installments = 1,
      due_date,
    } = body

    // Validações
    if (!cliente_id || !amount || !due_date) {
      return NextResponse.json(
        { error: 'Campos obrigatórios faltando' },
        { status: 400 }
      )
    }

    // Validar limites
    if (installments < 1 || installments > 36) {
      return NextResponse.json(
        { error: 'Parcelas devem estar entre 1 e 36' },
        { status: 400 }
      )
    }

    // Buscar dados operador
    const { data: operadorData } = await supabase
      .from('operadores')
      .select('*')
      .eq('user_id', decoded.sub)
      .single()

    if (!operadorData) {
      return NextResponse.json(
        { error: 'Operador não encontrado' },
        { status: 404 }
      )
    }

    // Verificar caixa disponível
    if (operadorData.cash_available < amount) {
      return NextResponse.json(
        { error: 'Caixa insuficiente' },
        { status: 400 }
      )
    }

    // Buscar cliente
    const { data: clienteData } = await supabase
      .from('clientes')
      .select('*')
      .eq('id', cliente_id)
      .eq('operador_id', operadorData.id)
      .single()

    if (!clienteData) {
      return NextResponse.json(
        { error: 'Cliente não encontrado' },
        { status: 404 }
      )
    }

    // Buscar gestor
    const { data: gestorData } = await supabase
      .from('gestores')
      .select('id')
      .eq('id', operadorData.gestor_id)
      .single()

    // Calcular valores
    const totalWithInterest = amount * (1 + interest_rate / 100)
    const installmentAmount = totalWithInterest / installments

    // Criar empréstimo
    const { data: emprestimoData, error: emprestimoError } = await supabase
      .from('emprestimos')
      .insert({
        cliente_id,
        operador_id: operadorData.id,
        gestor_id: gestorData!.id,
        amount,
        interest_rate,
        total_with_interest: totalWithInterest,
        installments,
        installment_amount: installmentAmount,
        due_date,
        status: 'ativo',
        payment_status: 'pendente',
      })
      .select()
      .single()

    if (emprestimoError) throw emprestimoError

    // Gerar parcelas
    const parcelasDatas = []
    for (let i = 1; i <= installments; i++) {
      const parcela_due_date = new Date(new Date(due_date).getTime() + (i * 30 * 24 * 60 * 60 * 1000))
      
      parcelasDatas.push({
        emprestimo_id: emprestimoData.id,
        installment_number: i,
        amount: installmentAmount,
        due_date: parcela_due_date.toISOString(),
        status: 'pendente',
      })
    }

    const { error: parcelasError } = await supabase
      .from('parcelas')
      .insert(parcelasDatas)

    if (parcelasError) throw parcelasError

    // Atualizar caixa do operador
    await supabase
      .from('operadores')
      .update({
        cash_available: operadorData.cash_available - amount,
        cash_used: operadorData.cash_used + amount,
      })
      .eq('id', operadorData.id)

    // Atualizar cliente
    await supabase
      .from('clientes')
      .update({
        total_borrowed: clienteData.total_borrowed + amount,
      })
      .eq('id', cliente_id)

    return NextResponse.json({
      success: true,
      emprestimo: emprestimoData,
      parcelas: parcelasDatas,
      message: 'Empréstimo criado com sucesso',
    })
  } catch (error) {
    console.error('Erro ao criar empréstimo:', error)
    return NextResponse.json(
      { error: 'Erro ao criar empréstimo' },
      { status: 500 }
    )
  }
}
```

---

## 3️⃣ PADRÃO A SEGUIR

Todos os endpoints devem:

1. **Verificar autenticação**
   ```typescript
   const decoded = verifyToken(request)
   if (!decoded) return NextResponse.json({ error: 'Não autenticado' }, { status: 401 })
   ```

2. **Validar permissões**
   ```typescript
   if (decoded.role !== 'OPERADOR') {
     return NextResponse.json({ error: 'Acesso negado' }, { status: 403 })
   }
   ```

3. **Validar dados de entrada**
   ```typescript
   if (!email || !name) {
     return NextResponse.json({ error: 'Campos obrigatórios' }, { status: 400 })
   }
   ```

4. **Executar operação**
   ```typescript
   const { data, error } = await supabase
     .from('tabela')
     .select('*')
   ```

5. **Registrar auditoria**
   ```typescript
   await supabase.from('audit_log').insert({
     user_id: decoded.sub,
     action: 'ACAO_REALIZADA',
     ...
   })
   ```

6. **Criar notificações**
   ```typescript
   await supabase.from('notificacoes').insert({
     user_id: decoded.sub,
     title: '...',
     message: '...',
     type: 'informacao'
   })
   ```

7. **Retornar resposta**
   ```typescript
   return NextResponse.json({
     success: true,
     data: resultado,
     message: 'Operação realizada'
   })
   ```

---

## 4️⃣ ENDPOINTS A CRIAR

### Auth
- [x] POST /api/auth/login
- [ ] POST /api/auth/logout
- [ ] POST /api/auth/refresh-token

### Gestores (Master)
- [x] GET /api/gestores
- [x] POST /api/gestores
- [ ] PUT /api/gestores/:id
- [ ] DELETE /api/gestores/:id

### Operadores (Gestor)
- [x] GET /api/operadores
- [x] POST /api/operadores
- [x] PUT /api/operadores/:id/liberar-caixa
- [ ] PUT /api/operadores/:id
- [ ] DELETE /api/operadores/:id

### Clientes (Operador)
- [ ] GET /api/clientes
- [ ] POST /api/clientes
- [ ] PUT /api/clientes/:id
- [ ] DELETE /api/clientes/:id
- [ ] GET /api/clientes/:id/documentos
- [ ] POST /api/clientes/:id/upload-documentos

### Empréstimos
- [ ] GET /api/emprestimos
- [ ] POST /api/emprestimos
- [ ] PUT /api/emprestimos/:id
- [ ] GET /api/emprestimos/:id/parcelas

### Parcelas
- [ ] GET /api/parcelas
- [ ] PUT /api/parcelas/:id/registrar-pagamento

### Cobrança
- [ ] POST /api/cobrancas/enviar
- [ ] GET /api/cobrancas
- [ ] PUT /api/cobrancas/:id

### Rotas
- [ ] GET /api/rotas
- [ ] POST /api/rotas
- [ ] PUT /api/rotas/:id/clientes

### Indicações
- [ ] GET /api/indicacoes
- [ ] POST /api/indicacoes

### Notificações
- [ ] GET /api/notificacoes
- [ ] PUT /api/notificacoes/:id/marcar-como-lido

### Relatórios
- [ ] GET /api/relatorios/gestores
- [ ] GET /api/relatorios/operadores
- [ ] GET /api/relatorios/clientes
- [ ] GET /api/relatorios/emprestimos

---

## 5️⃣ EXEMPLO COMPLETO: REGISTRAR PAGAMENTO

```typescript
// POST /api/parcelas/:id/registrar-pagamento

export async function POST(
  request: NextRequest,
  { params }: { params: { parcelaId: string } }
) {
  const decoded = verifyToken(request)
  if (!decoded) return NextResponse.json({ error: 'Não autenticado' }, { status: 401 })

  try {
    const { amount_paid } = await request.json()

    // Buscar parcela
    const { data: parcela } = await supabase
      .from('parcelas')
      .select('*')
      .eq('id', params.parcelaId)
      .single()

    if (!parcela) {
      return NextResponse.json({ error: 'Parcela não encontrada' }, { status: 404 })
    }

    // Calcular novo status
    const newAmountPaid = (parcela.amount_paid || 0) + amount_paid
    const status = newAmountPaid >= parcela.amount 
      ? 'pago' 
      : 'parcialmente_pago'

    // Atualizar parcela
    const { data: updatedParcela } = await supabase
      .from('parcelas')
      .update({
        amount_paid: newAmountPaid,
        status,
        paid_date: status === 'pago' ? new Date().toISOString() : null,
      })
      .eq('id', params.parcelaId)
      .select()
      .single()

    // Registrar log
    await supabase.from('audit_log').insert({
      user_id: decoded.sub,
      action: 'REGISTRAR_PAGAMENTO',
      table_name: 'parcelas',
      record_id: params.parcelaId,
      new_values: { amount_paid: newAmountPaid, status },
    })

    return NextResponse.json({
      success: true,
      parcela: updatedParcela,
      message: 'Pagamento registrado com sucesso',
    })
  } catch (error) {
    return NextResponse.json(
      { error: 'Erro ao registrar pagamento' },
      { status: 500 }
    )
  }
}
```

---

## 🎯 ORDEM RECOMENDADA

1. Clientes (base para empréstimos)
2. Empréstimos (central do sistema)
3. Parcelas (complemento de empréstimos)
4. Cobrança (acompanhamento)
5. Rotas (planejamento)
6. Indicações (bônus)
7. Relatórios (análise)

---

**Tempo estimado por endpoint: 15-20 minutos**

Total para todos: 3-4 horas de desenvolvimento

