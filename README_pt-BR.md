# Conexa Ruby Gem

Biblioteca Ruby para integração com a API Conexa

**[English version](README.md)**

## Documentação

- [Site Conexa](https://conexa.app/)
- [Documentação da API](docs/api-v2-reference.md) - extração da documentação publicada da API v2 (19/12/2026, 95 operações)
- [Migrando para a 0.3.0](docs/MIGRATING-0.3.0.md) - mudanças que quebram compatibilidade
- [Coleção Postman da API Conexa](https://web.postman.co/workspace/8e1887b1-bef9-4e36-848f-2b6774a81022/collection/33452984-58f4d7ab-d280-4aac-8578-8366988ff7af)

## Primeiros Passos

### Instalação

```shell
gem install conexa-ruby
```

Ou adicione a seguinte linha ao seu `Gemfile`:

```ruby
gem 'conexa-ruby'
```

Depois execute `bundle install` no terminal.

### Configurar sua Chave de API

Você pode definir suas credenciais de API em Ruby:

```ruby
Conexa.configure do |config|
  config.api_token = ENV['API_TOKEN']
  config.api_host  = ENV['API_HOST']
end
```

Certifique-se de que as variáveis de ambiente `API_TOKEN` e `API_HOST` estejam configuradas com seu token e URL da API Conexa. O `api_host` é o subdomínio do seu tenant, por exemplo `https://minhaempresa.conexa.app`.

### Modo somente-leitura

Esta gem conversa com um sistema de cobrança: quitar uma cobrança movimenta
dinheiro e pode emitir NF-e. Quando a intenção é apenas consultar — auditoria,
relatório, investigação — desligue a escrita e deixe a gem recusar, em vez de
confiar na própria atenção.

```ruby
Conexa.configure { |config| config.read_only = true }

Conexa::Charge.all(status: 'unpaid')   # ok
Conexa::Charge.settle(789)              # levanta Conexa::ReadOnlyError
```

Defina `CONEXA_READ_ONLY=1` no ambiente para ligar por padrão — útil em CI, ou em
qualquer shell onde você prefira não descobrir que estava apontando para
produção.

Para um trecho específico, sem reconfigurar o cliente:

```ruby
Conexa.read_only do
  relatorio = Conexa::Charge.all(limit: 100)   # tudo aqui dentro é leitura
end
```

A verificação acontece antes de a requisição sair do processo, então uma chamada
bloqueada nunca chega ao seu tenant. `GET` é permitido, e o `POST /auth` também —
sem ele o modo leitura não conseguiria obter token.

**O bloco é fiber-local.** Ele não alcança uma `Thread` ou `Fiber` criada lá
dentro, nem iteração externa de `Enumerator`. Para qualquer coisa concorrente use
`config.read_only` (ou `CONEXA_READ_ONLY`), que é global.

## Uso

Após a configuração, você pode começar a usar a gem para interagir com os recursos da API Conexa.

### Recursos Disponíveis

- `Account` (Contas)
- `Bill` (Faturas)
- `Charge` (Cobranças)
- `Company` (Empresas)
- `Contract` (Contratos)
- `Correspondence` (Correspondências, somente leitura)
- `CostCenter` (Centros de Custo)
- `CreditCard` (Cartão de Crédito)
- `Customer` (Clientes)
- `CustomerService` (Atendimentos, somente leitura)
- `ExtraField` (Campos Extras)
- `InvoicingMethod` (Meios de Faturamento)
- `LegalPerson` (Pessoa Jurídica)
- `Person` (Pessoa)
- `Plan` (Planos)
- `PotentialCustomer` (Clientes Potenciais, somente criação)
- `Product` (Produtos)
- `RecurringSale` (Vendas Recorrentes)
- `Room` (Salas, somente leitura)
- `RoomBooking` (Reservas de Sala)
- `Sale` (Vendas)
- `Supplier` (Fornecedores)

### Padrões de Métodos

Cada recurso segue um conjunto consistente de padrões de métodos:

- `Conexa::<NomeRecurso>.new(params).create` - Criar um novo recurso.
- `Conexa::<NomeRecurso>.all(params)` - Buscar todas as entidades com os parâmetros.
- `Conexa::<NomeRecurso>.find(id)` - Recuperar um recurso por ID.
- `Conexa::<NomeRecurso>.find_by(hash_filtros)` - Recuperar recursos com filtros e paginação (`limit:`/`offset:` dentro do hash).
- `Conexa::<NomeRecurso>.destroy(id)` - Excluir um recurso por ID.
- `Conexa::<NomeRecurso>.find(id).destroy` - Buscar e excluir um recurso.

### Paginação

A gem utiliza por padrão `limit: 100, offset: 0`. O modelo legado `page`/`size` foi removido na 0.3.0 e agora levanta `Conexa::ParamError`; veja o [guia de migração](docs/MIGRATING-0.3.0.md).

#### Chamando com Paginação

```ruby
# Paginação padrão (limit: 100, offset: 0)
Conexa::Customer.all

# Com limite customizado
Conexa::Customer.all(limit: 50)

# Com offset
Conexa::Customer.all(limit: 50, offset: 100)

# Iteração automática com next_page
resultado = Conexa::Customer.all(limit: 50)
loop do
  resultado.data.each { |cliente| processa(cliente) }
  break unless resultado.has_next?
  resultado = resultado.next_page
end
```

### Objeto Result

Ao listar recursos, a API retorna um objeto `Conexa::Result` contendo:

- **data**: Array com os objetos do recurso
- **pagination**: Objeto `Conexa::Pagination` com metadados da paginação

```ruby
result = Conexa::Customer.all

# Acessar o array de dados
result.data        # => Array de objetos Conexa::Customer

# Acessar informações de paginação
result.pagination  # => Objeto Conexa::Pagination
```

#### Delegação de Métodos para Data

O objeto `Result` delega automaticamente métodos de Array para o atributo `data`. Isso significa que você pode chamar métodos como `first`, `second`, `last`, `length`, `count`, `each`, `map`, etc. diretamente no resultado:

```ruby
result = Conexa::Customer.all

# Estes métodos são delegados para result.data
result.first       # => Primeiro Conexa::Customer (equivale a result.data.first)
result.second      # => Segundo Conexa::Customer
result.last        # => Último Conexa::Customer
result.length      # => Quantidade de itens na página atual
result.count       # => Quantidade de itens na página atual
result.empty?      # => true se não houver resultados

# Iteração direta
result.each { |customer| puts customer.name }

# Transformações
result.map(&:name)     # => Array com os nomes dos clientes
result.select { |c| c.active }  # => Filtra clientes ativos
```

### Filtragem

Você pode filtrar resultados passando parâmetros junto com a paginação. Os filtros disponíveis variam por recurso.

#### Padrões Comuns de Filtro

```ruby
# Filtrar por nome
Conexa::Customer.all(name: "João", limit: 10)

# Filtrar por múltiplos IDs (sintaxe de array)
Conexa::Customer.all("id[]": [102, 103])

# Filtrar por empresa
Conexa::Customer.all("company_id[]": [3])
Conexa::Contract.all("company_id[]": [540], limit: 5, offset: 5)

# Múltiplos filtros combinados
Conexa::Company.all(
  "id[]": [3, 4],
  trade_name: "Acme",
  legal_name: "Acme Ltda",
  cnpj: "17.992.846/0001-58",
  city: "São Paulo",
  active: 1,
  limit: 5
)

# Filtrar faturas por status
Conexa::Bill.all(status: "unpaid", limit: 20)

# Filtrar vendas
Conexa::Sale.all(limit: 6, offset: 6)
```

#### Filtros Específicos por Recurso

| Recurso | Filtros Comuns |
|---------|---------------|
| Customer | `name`, `id[]`, `company_id[]` |
| Company | `id[]`, `tradeName`, `legalName`, `cnpj`, `city`, `active` |
| Contract | `company_id[]`, `active` |
| Bill | `status`, `company_id[]` |
| Plan | `id[]` |
| Sale | `date` |
| InvoicingMethod | `id[]`, `company_id[]`, `isActive`, `type` |

### Operações Específicas de Recursos (Sub-processos)

Alguns recursos possuem operações adicionais além do CRUD básico:

#### Operações de Cobrança (Charge)

```ruby
# Quitar uma cobrança
cobranca = Conexa::Charge.find(charge_id)
cobranca.settle(parametros_pagamento)

# Ou diretamente pelo ID
Conexa::Charge.settle(charge_id, parametros_pagamento)

# Obter QR Code PIX de uma cobrança
dados_pix = Conexa::Charge.pix(charge_id)
# Retorna dados do QR code para pagamento
```

#### Operações de Contrato (Contract)

```ruby
# Encerrar um contrato
contrato = Conexa::Contract.find(contract_id)
contrato.end_contract(date: "2024-12-31", reason_id: 1)

# Ou diretamente pelo ID
Conexa::Contract.end_contract(contract_id, date: "2024-12-31")
```

#### Operações de Venda Recorrente (RecurringSale)

```ruby
# Encerrar uma venda recorrente
venda_recorrente = Conexa::RecurringSale.find(recurring_sale_id)
venda_recorrente.end_recurring_sale(date: "2024-12-31")

# Ou diretamente pelo ID
Conexa::RecurringSale.end_recurring_sale(recurring_sale_id, date: "2024-12-31")
```

#### Meio de Faturamento (InvoicingMethod)

```ruby
# Listar meios de faturamento com filtros
Conexa::InvoicingMethod.all("company_id[]": [3], is_active: 1, type: "billet")

# Buscar por ID
Conexa::InvoicingMethod.find(invoicing_method_id)
```

#### Cartão de Crédito (CreditCard)

```ruby
# Cadastrar cartão de crédito para um cliente
Conexa::CreditCard.new(
  customer_id: customer_id,
  card_number: "4111111111111111",
  card_holder_name: "João Silva",
  expiration_date: "12/25",
  cvv: "123"
).create
```

#### Fornecedor (Supplier)

```ruby
# Criar fornecedor (pessoa jurídica)
Conexa::Supplier.new(
  company_id: company_id,
  legal_name: "Fornecedor Ltda",
  trade_name: "Fornecedor",
  cnpj: "12.345.678/0001-90"
).create

# Criar fornecedor (pessoa física)
Conexa::Supplier.new(
  company_id: company_id,
  name: "João Fornecedor",
  cpf: "123.456.789-00"
).create
```

#### Cobrança: ações, boleto e cartão

```ruby
# Quitar: PATCH /charge/:id/settle
Conexa::Charge.settle(789,
  settlement_date: "2024-02-10",
  receiving_method: { id: 1, installments_quantity: 1 },
  account_id: 23
)

# QR Code Pix: GET /charge/:id/pix
Conexa::Charge.pix(789)
```

`Charge#cancel` e `Charge#send_email` foram removidos na 0.3.0: a API não tem esses endpoints. Veja [docs/MIGRATING-0.3.0.md](docs/MIGRATING-0.3.0.md).

Boleto:

```ruby
cobranca = Conexa::Charge.create(
  sales_ids: [188510],
  due_date: "2024-03-10",
  generate_billet: true,
  max_credit_card_installments: 3   # de 1 a 12
)

cobranca.billet.status          # um de Conexa::Charge::BILLET_STATUSES
cobranca.billet.url
cobranca.billet.digitable_line
```

`BILLET_STATUSES`: `notGenerated`, `processing`, `issued`, `failed`, `paid`, `overdue`, `canceled`, `expired`, `protested`.

Pagamento com cartão de crédito (**experimental**):

```ruby
cobranca = Conexa::Charge.find(789)
cobranca.pay_with_credit_card(
  number: "4111111111111111",
  expiration_date: "12/30",   # MM/yy
  cvc: "123",                 # String
  name: "JOAO SILVA",
  brand: "visa",
  installments_quantity: 1    # de 1 a 12
)
```

`POST /charge/:id/payWithCreditCard` aparece como "Em Desenvolvimento" na documentação do Conexa, então a gem o trata como **experimental**: a primeira chamada em cada processo imprime um aviso `EXPERIMENTAL` e o comportamento pode mudar. Movimenta dinheiro, responde `204` e devolve a cobrança. Parâmetros opcionais: `save_card`, `default`, `enable_recurring`. Os dados do cartão são removidos de qualquer erro levantado pela chamada. Falhas usam códigos `CREDIT_CARD_xx`; `CREDIT_CARD_16` significa que o pagamento foi feito e só o cadastro do cartão falhou.

#### Assinatura digital de contrato

```ruby
contrato = Conexa::Contract.find(456)
contrato.request_signature(
  contract_template_id: 1,
  company_signers:  [{ delivery_method: "email", delivery_value: "socio@empresa.com", role: "sign" }],
  customer_signers: [{ delivery_method: "whatsapp", delivery_value: "5511911223344",
                       role: "sign", name: "Maria Silva" }]
)
# ou Conexa::Contract.request_signature(456, ...)  (um GET extra para buscar o contrato)
```

`POST /contract/:id/signature/request` responde `204` e devolve o contrato. Não é idempotente: chamar duas vezes envia duas solicitações. Opcionais: `contract_number`, `require_photo`, `require_photo_with_selfie`, `require_in_person_signature` (só D4Sign) e `cancel_pending_request_after_days` (só Conexa Sign; `0` desliga o cancelamento automático). Falhas usam códigos `SIGNATURE_xx`, por exemplo `SIGNATURE_01` quando a empresa não tem integração de assinatura ativa.

#### Fatura: atualizar e quitar

```ruby
fatura = Conexa::Bill.find(101)

# Atualizar: PATCH /bill/:id, só os atributos alterados são enviados
fatura.description = "Aluguel, março"
fatura.save
# A API recusa status, payment_date, paid_amount e payment_method_id aqui,
# e uma fatura quitada não pode mudar amount nem account_id.

# Quitar: PATCH /bill/:id/settle. Movimenta dinheiro, não repita às cegas
resultado = fatura.settle(
  settlement_date: "2024-03-10",
  payment_method: { id: 2, installments_quantity: 1 },
  account_id: 23
)
resultado.remainder_bill_id   # Integer, ou nil se não sobrou valor
# ou Conexa::Bill.settle(101, settlement_date: "2024-03-10", ...)
```

`Bill#settle` devolve um `ConexaObject`, não a fatura. Só faturas em aberto, agendadas ou recebidas podem ser quitadas. Opcionais: `paid_amount`, `is_partial`, `update_amount_on_excess`.

#### Centro de Custo (CostCenter) e Conta (Account)

```ruby
# Criar (só name). 422 COST_CENTER_01 se o nome já existir
Conexa::CostCenter.create(name: "Marketing")

# Movimentações: GET /account/:id/movements, devolve um Conexa::Result como .all
conta = Conexa::Account.find(23)
movimentos = conta.movements(
  movement_date_from: "2024-03-01",
  movement_date_to: "2024-03-31",
  direction: "in"            # all | in | out
)
movimentos = movimentos.next_page if movimentos.has_next?
# ou Conexa::Account.movements(23, limit: 50)
```

Outros filtros: `operation_date_from`, `operation_date_to`, `category` e `reconciled`. O padrão é `limit: 100, offset: 0`.

#### Simulação de reserva de sala (RoomBooking)

```ruby
cotacao = Conexa::RoomBooking.simulate(
  customer_id: 127, room_id: 5,
  date: "2024-03-10", start_time: "14:00", final_time: "16:00"
)
cotacao.value            # valor com descontos
cotacao.original_value   # valor sem descontos
cotacao.discounts        # [{ type: FIXED_ROOM | HOUR_PACKAGE | CONTRACT, description:, value: }]
```

`POST /room/booking/simulate` não cria nada, mas é um `POST`: o [modo somente-leitura](#modo-somente-leitura) o bloqueia.

#### Campo Extra (ExtraField)

CRUD completo; a chave primária é `id`.

```ruby
campo = Conexa::ExtraField.create(name: "Número do crachá", type: "customer", show_customer_service: true)
# type: customer | plan | contract. show_customer_service só vale para 'customer'

Conexa::ExtraField.find(campo.id)
Conexa::ExtraField.all(type: "customer", name: "crachá", limit: 50)   # name é busca parcial

campo.name = "Crachá"
campo.save                   # PATCH, só os atributos alterados
Conexa::ExtraField.destroy(campo.id)
```

O `DELETE` é permanente e apaga todos os valores gravados no campo.

#### Cliente Potencial (PotentialCustomer)

Somente criação (`POST /potentialCustomer`). A API não tem endpoint de leitura, então `find`, `all`, `where`, `save`, `destroy` e `fetch` levantam `Conexa::RequestError`.

```ruby
lead = Conexa::PotentialCustomer.create(
  company_id: 3,
  partner_id: 12,
  contact_names: "Maria Silva",
  name: "Acme Ltda",
  emails: ["maria@acme.com"]
)
lead.id
```

Obrigatórios: `company_id`, `partner_id`, `contact_names`. Opcionais: `name`, `field_of_activity_id`, `responsible_user_id`, `phones`, `emails`, `status_id`, `contact_method_id`, `interest_services_ids`, `website`, `notes`, `receive_informative_emails`.

#### Sala, Atendimento e Correspondência (somente leitura)

`create`, `save` e `destroy` levantam `Conexa::RequestError` sem enviar nada.

```ruby
# Salas: GET /room/:id, /rooms
Conexa::Room.all(is_active: true, capacity: 8, limit: 50)
Conexa::Room.find(5)

# Atendimentos: GET /customerService/:id, /customerServices
Conexa::CustomerService.all(customer_id: [127], created_at_from: "2024-03-01T00:00:00-03:00")

# Correspondências: GET /correspondence/:id, /correspondences
Conexa::Correspondence.all(status: "waitingPickup", receipt_date_from: "2024-03-01")
```

Filtros que a API recebe como array usam a chave com colchetes, separados por vírgula: `Conexa::Room.all("company_id[]" => "3,4")` envia `companyId[]=3,4`.

- `Room`: `id[]`, `company_id[]`, `name`, `is_active`, `capacity`, `is_customer_bookable`.
- `CustomerService`: `id[]`, `user_id[]`, `customer_id[]`, `company_id[]`, `service_type`, `status_id`, `status`, `requester`, `created_at_from/to` (data-hora W3C).
- `Correspondence`: `id[]`, `customer_id[]`, `company_id[]`, `status` (`waitingPickup`, `delivered`, `deliveredByEmail`, `forwarded`), `sender`, `tracking_code`, `shipping_method`, `receipt_date_from/to`, `delivery_date_from/to` (`yyyy-MM-dd`).

### Tratamento de Erros e Limite de Requisições

A API permite **60 requisições por minuto** (eram 100 antes de 27/04/2026). Os cabeçalhos de resposta incluem `X-Rate-Limit-Limit`, `X-Rate-Limit-Remaining` e `X-Rate-Limit-Reset` (segundos até o reset).

Uma resposta HTTP 429, em qualquer verbo, levanta `Conexa::RateLimitError`, subclasse de `Conexa::ResponseError`. Ela expõe `#limit`, `#remaining` e `#retry_after`, lidos dos três cabeçalhos (Integer, ou `nil` se o cabeçalho faltar).

```ruby
begin
  Conexa::Charge.find(1)
rescue Conexa::RateLimitError => e
  sleep(e.retry_after || 60)
  retry
rescue Conexa::NotFound => e
  # recurso não encontrado (404)
rescue Conexa::ResponseError => e
  # demais erros HTTP (4xx/5xx)
end
```

**A gem não tenta de novo, não espera e não limita a taxa.** O `retry` acima é seu. Capture `RateLimitError` antes de `ResponseError`; senão a cláusula mais ampla pega o 429 primeiro. Um 429 em uma escrita significa que a escrita não foi feita. Endpoints de listagem devolvem objetos completos: busque a listagem e junte localmente, em vez de chamar `find` para cada linha.

### Navegando Entre Páginas

```ruby
# Primeira página
pagina1 = Conexa::Customer.all(limit: 10)
puts "Página 1: #{pagina1.data.length} clientes"

# Próxima página
pagina2 = pagina1.next_page if pagina1.has_next?

# Metadados de paginação
pagina1.pagination.limit     # => 10
pagina1.pagination.offset    # => 0
pagina1.pagination.has_next  # => true/false
```

### Paginação com `limit`/`offset`/`hasNext`

```ruby
resultado = Conexa::Customer.all(limit: 50)

resultado.data                    # Array de clientes
resultado.pagination.limit        # => 50
resultado.pagination.offset       # => 0
resultado.has_next?               # => true/false

# Iterar por todas as páginas usando next_page
resultado = Conexa::Customer.all(limit: 50)
loop do
  resultado.data.each { |cliente| processa(cliente) }
  break unless resultado.has_next?
  resultado = resultado.next_page
end

# Ou manualmente com offset
offset = 0
loop do
  resultado = Conexa::Customer.all(limit: 50, offset: offset)
  resultado.data.each { |cliente| processa(cliente) }
  break unless resultado.has_next?
  offset += 50
end
```

O `page`/`size` legado foi removido na 0.3.0. Para converter chamadas antigas, use `limit: size, offset: (page - 1) * size`. O passo a passo está em [docs/MIGRATING-0.3.0.md](docs/MIGRATING-0.3.0.md).

### Exemplos

#### Clientes (Customers)

##### Criando um Cliente

```ruby
cliente = Conexa::Customer.new(
  name:  'João Silva',
  email: 'joao.silva@exemplo.com',
  phone: '11-99999-1234'
).create
```

##### Recuperando um Cliente

```ruby
cliente = Conexa::Customer.find(customer_id)
```

##### Atualizando um Cliente

```ruby
cliente = Conexa::Customer.find(customer_id)
cliente.email = 'novo.email@exemplo.com'
cliente.save
```

##### Excluindo um Cliente

```ruby
Conexa::Customer.destroy(customer_id)
```

Ou:

```ruby
cliente = Conexa::Customer.find(customer_id)
cliente.destroy
```

##### Listando Clientes

```ruby
clientes = Conexa::Customer.find({ name: 'João Silva', limit: 20 })
```

##### Sub-recursos do Cliente

```ruby
# Via instância (quando já possui o customer carregado)
cliente = Conexa::Customer.find(127)
cliente.persons     # => Lista de persons deste cliente
cliente.contracts   # => Lista de contratos deste cliente
cliente.charges     # => Lista de cobranças deste cliente

# Via classe (economiza um request, não precisa buscar o customer)
Conexa::Customer.persons(127)
Conexa::Customer.contracts(127)
Conexa::Customer.charges(127)
```

#### Faturas (Bills)

##### Criando uma Fatura

```ruby
fatura = Conexa::Bill.new(
  customer_id: customer_id,
  amount:      1000,    # em centavos
  due_date:    '2024-12-31'
).create
```

##### Recuperando uma Fatura

```ruby
fatura = Conexa::Bill.find(bill_id)
```

##### Excluindo uma Fatura

```ruby
Conexa::Bill.destroy(bill_id)
```

##### Listando Faturas

```ruby
faturas = Conexa::Bill.find_by({ status: 'unpaid', limit: 20 })
```

#### Cobranças (Charges)

##### Criando uma Cobrança

```ruby
cobranca = Conexa::Charge.new(
  customer_id:          customer_id,
  amount:               1000,    # em centavos
  payment_method:       'credit_card',
  card_number:          '4111111111111111',
  card_holder_name:     'João Silva',
  card_expiration_date: '12/25',
  card_cvv:             '123'
).create
```

##### Recuperando uma Cobrança

```ruby
cobranca = Conexa::Charge.find(charge_id)
```

##### Excluindo uma Cobrança

```ruby
Conexa::Charge.destroy(charge_id)
```

##### Listando Cobranças

```ruby
cobrancas = Conexa::Charge.find({ status: 'paid', limit: 20 })
```

#### Planos (Plans)

##### Criando um Plano

```ruby
plano = Conexa::Plan.new(
  name:          'Plano Premium',
  amount:        4990,   # em centavos
  billing_cycle: 'monthly'
).create
```

##### Recuperando um Plano

```ruby
plano = Conexa::Plan.find(plan_id)
```

##### Excluindo um Plano

```ruby
Conexa::Plan.destroy(plan_id)
```

##### Listando Planos

```ruby
planos = Conexa::Plan.find({ limit: 20 })
```

#### Contratos (Contracts)

##### Criando um Contrato

```ruby
contrato = Conexa::Contract.new(
  customer_id: customer_id,
  plan_id:     plan_id,
  start_date:  '2024-01-01',
  end_date:    '2024-12-31'
).create
```

##### Recuperando um Contrato

```ruby
contrato = Conexa::Contract.find(contract_id)
```

##### Excluindo um Contrato

```ruby
Conexa::Contract.destroy(contract_id)
```

##### Listando Contratos

```ruby
contratos = Conexa::Contract.find({ active: true, limit: 20 })
```

#### Produtos (Products)

##### Criando um Produto

```ruby
produto = Conexa::Product.new(
  name:        'Nome do Produto',
  description: 'Descrição do Produto',
  price:       2990  # em centavos
).create
```

##### Recuperando um Produto

```ruby
produto = Conexa::Product.find(product_id)
```

##### Excluindo um Produto

```ruby
Conexa::Product.destroy(product_id)
```

##### Listando Produtos

```ruby
produtos = Conexa::Product.find({ category: 'Eletrônicos', limit: 20 })
```

#### Vendas (Sales)

##### Criando uma Venda

```ruby
venda = Conexa::Sale.new(
  customer_id:  customer_id,
  product_id:   product_id,
  quantity:     2,
  total_amount: 5980  # em centavos
).create
```

##### Recuperando uma Venda

```ruby
venda = Conexa::Sale.find(sale_id)
```

##### Excluindo uma Venda

```ruby
Conexa::Sale.destroy(sale_id)
```

##### Listando Vendas

```ruby
vendas = Conexa::Sale.find({ date: '2024-01-01', limit: 20 })
```

#### Vendas Recorrentes (Recurring Sales)

##### Criando uma Venda Recorrente

```ruby
venda_recorrente = Conexa::RecurringSale.new(
  customer_id: customer_id,
  plan_id:     plan_id,
  start_date:  '2024-01-01'
).create
```

##### Recuperando uma Venda Recorrente

```ruby
venda_recorrente = Conexa::RecurringSale.find(recurring_sale_id)
```

##### Excluindo uma Venda Recorrente

```ruby
Conexa::RecurringSale.destroy(recurring_sale_id)
```

##### Listando Vendas Recorrentes

```ruby
vendas_recorrentes = Conexa::RecurringSale.find({ active: true, limit: 20 })
```

### Métodos Comuns

Cada recurso fornece métodos comuns:

- `new(params).create` - Criar um novo registro.
- `find(id)` - Recuperar um registro específico por ID.
- `find_by(hash_filtros)` - Recuperar registros com filtros e paginação (`limit:`/`offset:` dentro do hash).
- `destroy(id)` - Excluir um registro por ID.
- `find(id).destroy` - Buscar e excluir um registro.

### Operações Específicas de Recursos

Alguns recursos podem oferecer métodos adicionais específicos de sua funcionalidade. Consulte a [Documentação da API Conexa](docs/api-v2-reference.md) para informações detalhadas.

## Validando Webhooks

Para garantir que todos os webhooks recebidos são enviados pela Conexa, você deve validar a assinatura fornecida no cabeçalho HTTP `X-Signature`. Você pode validá-la usando o payload bruto e a assinatura.

```ruby
valido = Conexa::Webhook.valid_request_signature?(raw_payload, signature)
```

### Exemplo com Rails

Se você está usando Rails, pode validar o webhook no seu controller:

```ruby
class WebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token

  def receive
    if webhook_valido?
      # Processe seu código aqui
      # O payload do webhook está em params
    else
      render_resposta_webhook_invalido
    end
  end

  private

  def webhook_valido?
    raw_payload = request.raw_post
    signature   = request.headers['X-Signature']
    Conexa::Webhook.valid_request_signature?(raw_payload, signature)
  end

  def render_resposta_webhook_invalido
    render json: { error: 'Webhook inválido' }, status: 400
  end
end
```

## Funcionalidades Não Documentadas

Esta gem é estável, mas está em desenvolvimento contínuo. Este README fornece uma visão geral rápida de suas principais funcionalidades.

Você pode explorar o código-fonte para ver todos os [recursos suportados](lib/conexa/resources). Continuaremos a documentar e adicionar suporte para todas as funcionalidades listadas na [Documentação da API Conexa](docs/api-v2-reference.md).

Sinta-se à vontade para contribuir enviando pull requests.

## Suporte

Se você tiver problemas ou sugestões, por favor abra uma issue [aqui](https://github.com/guilhermegazzinelli/conexa-ruby/issues).

## Licença

Este projeto está licenciado sob a [Licença MIT](LICENSE).

## Aviso Legal

Esta gem é baseada nas definições da API Conexa disponíveis na [coleção Postman oficial](https://web.postman.co/workspace/8e1887b1-bef9-4e36-848f-2b6774a81022/collection/33452984-58f4d7ab-d280-4aac-8578-8366988ff7af). Atualmente suporta apenas autenticação via chave de API.

Para mais informações sobre a API Conexa, visite a [documentação oficial](https://conexa.app/).
