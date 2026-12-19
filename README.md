# Conexa Ruby

[![Gem Version](https://badge.fury.io/rb/conexa.svg)](https://badge.fury.io/rb/conexa)
[![CI](https://github.com/guilhermegazzinelli/conexa-ruby/actions/workflows/main.yml/badge.svg)](https://github.com/guilhermegazzinelli/conexa-ruby/actions)

Ruby client for the [Conexa API](https://conexa.app/) - Billing and subscription management platform.

**[Versão em Português](README_pt-BR.md)**

## Installation

Add to your Gemfile:

```ruby
gem 'conexa'
```

Or install directly:

```shell
gem install conexa
```

## Configuration

```ruby
Conexa.configure do |config|
  config.api_host  = 'https://your-company.conexa.app'  # your tenant
  config.api_token = 'YOUR_API_TOKEN'                   # Application Token from Conexa
end
```

### Authentication Methods

1. **Application Token** (recommended): Created in Conexa at **Config > Integrações > API / Token**
2. **Username/Password**: Use the `/auth` endpoint to get a JWT token

### Read-only mode

This gem talks to a billing system: settling a charge moves money and can issue
an NF-e. When you only mean to read — auditing, reporting, investigating — turn
writing off and let the gem refuse instead of trusting yourself to be careful.

```ruby
Conexa.configure { |config| config.read_only = true }

Conexa::Charge.all(status: 'unpaid')   # fine
Conexa::Charge.settle(789)              # raises Conexa::ReadOnlyError
```

Set `CONEXA_READ_ONLY=1` in the environment to default it on — useful in CI, or
in any shell where you would rather not discover you were pointed at production.

For a single block, without reconfiguring the client:

```ruby
Conexa.read_only do
  report = Conexa::Charge.all(limit: 100)   # anything here is read-only
end
```

The guard runs before the request leaves the process, so a blocked call never
reaches your tenant. `GET` is allowed, and so is `POST /auth` — without it
read-only mode could not obtain a token.

**The block form is fiber-local.** It does not reach a `Thread` or `Fiber`
spawned inside it, nor external iteration on an `Enumerator`. For anything
concurrent use `config.read_only` (or `CONEXA_READ_ONLY`), which is global.

## Quick Start

```ruby
require 'conexa'

Conexa.configure do |config|
  config.api_host  = 'https://mycompany.conexa.app'
  config.api_token = ENV['CONEXA_API_TOKEN']
end

# List customers
customers = Conexa::Customer.all
customers.data.each do |customer|
  puts "#{customer.customer_id}: #{customer.name}"
end

# Get a specific customer
customer = Conexa::Customer.find(127)
puts customer.name
puts customer.address.city
```

## Convention

This gem follows Ruby conventions:

- **Parameters**: Use `snake_case` when calling methods - the gem automatically converts to `camelCase` for the API
- **Responses**: API responses are converted from `camelCase` to `snake_case`
- **Backwards compatibility**: `camelCase` methods are aliased (e.g., `customer.customer_id` and `customer.customerId` both work)

## Resources

### Customer

```ruby
# Create a customer (Legal Person - PJ)
customer = Conexa::Customer.create(
  company_id: 3,
  name: 'Empresa ABC Ltda',
  trade_name: 'ABC',
  cell_number: '11999998888',
  has_login_access: false,
  legal_person: {
    cnpj: '99.557.155/0001-90',
    foundation_date: '2020-06-12'
  },
  address: {
    zip_code: '13058-111',
    state: 'SP',
    city: 'Campinas',
    street: 'Rua Principal',
    number: '100',
    neighborhood: 'Centro'
  },
  phones: ['(11) 3333-4444'],
  emails_message: ['contato@empresa.com'],
  emails_financial_messages: ['financeiro@empresa.com']
)
puts customer.id  # => 114

# Create a customer (Natural Person - PF)
customer = Conexa::Customer.create(
  company_id: 3,
  name: 'João Silva',
  natural_person: {
    cpf: '516.079.209-05',
    birth_date: '1990-05-15',
    profession: 'Developer'
  },
  has_login_access: true,
  login: 'joao.silva',
  password: 'SecurePass123!'
)

# Retrieve customer
customer = Conexa::Customer.find(127)
customer.name           # => "Empresa ABC Ltda"
customer.company_id     # => 3
customer.is_active      # => true
customer.address.city   # => "Campinas"
customer.legal_person['cnpj']  # => "99.557.155/0001-90"

# Update customer
customer = Conexa::Customer.find(127)
customer.name = 'New Name'
customer.cell_number = '11888887777'
customer.save

# List customers with filters (new pagination)
customers = Conexa::Customer.all(
  company_id: [3],
  is_active: true,
  limit: 20
)

# Sub-resources (instance methods)
customer = Conexa::Customer.find(127)
customer.persons     # => persons for this customer
customer.contracts   # => contracts for this customer
customer.charges     # => charges for this customer

# Sub-resources (class methods — saves a request)
Conexa::Customer.persons(127)
Conexa::Customer.contracts(127)
Conexa::Customer.charges(127)
```

### Contract

```ruby
# Create a contract
contract = Conexa::Contract.create(
  customer_id: 127,
  plan_id: 5,
  start_date: '2024-01-01',
  payment_day: 10,
  invoicing_method_id: 1
)

# Create contract with custom items
contract = Conexa::Contract.create_with_products(
  customer_id: 127,
  start_date: '2024-01-01',
  payment_day: 10,
  items: [
    { product_id: 101, quantity: 1, amount: 299.90 },
    { product_id: 102, quantity: 2, amount: 49.90 }
  ]
)

# Retrieve contract
contract = Conexa::Contract.find(456)

# End a contract, or change its end date (PATCH /contract/:id/end)
Conexa::Contract.set_end_date(456, date: '2024-12-31')

# Request a digital signature (POST /contract/:id/signature/request)
contract = Conexa::Contract.find(456)
contract.request_signature(
  contract_template_id: 1,
  company_signers:  [{ delivery_method: 'email', delivery_value: 'partner@company.com', role: 'sign' }],
  customer_signers: [{ delivery_method: 'whatsapp', delivery_value: '5511911223344',
                       role: 'sign', name: 'Maria Silva' }]
)
# or Conexa::Contract.request_signature(456, ...)  (one extra GET to find the contract)
```

`request_signature` answers `204` and returns the contract. It is not idempotent:
calling it twice sends two requests. Optional params: `contract_number`,
`require_photo`, `require_photo_with_selfie`, `require_in_person_signature`
(D4Sign only) and `cancel_pending_request_after_days` (Conexa Sign only; `0`
turns automatic cancellation off). Failures use `SIGNATURE_xx` codes, for
example `SIGNATURE_01` when the company has no active signature integration.

### Sale (One-time)

```ruby
# Create a one-time sale
sale = Conexa::Sale.create(
  customer_id: 450,
  requester_id: 458,
  product_id: 2521,
  quantity: 1,
  amount: 80.99,
  reference_date: '2024-09-24T17:24:00-03:00',
  notes: 'WhatsApp order'
)
puts sale.id  # => 188481

# Retrieve sale
sale = Conexa::Sale.find(188510)
sale.status         # => "notBilled"
sale.amount         # => 80.99
sale.discount_value # => 69.21

# List sales
sales = Conexa::Sale.all(
  customer_id: [450, 216],
  status: 'notBilled',
  date_from: '2024-01-01',
  date_to: '2024-12-31',
  limit: 20
)

# Update sale
sale = Conexa::Sale.find(188510)
sale.quantity = 2
sale.amount = 150.00
sale.save

# Delete sale (only if not billed)
Conexa::Sale.destroy(188510)
```

### Recurring Sale

```ruby
# Create recurring sale
recurring = Conexa::RecurringSale.create(
  customer_id: 127,
  product_id: 101,
  quantity: 1,
  start_date: '2024-01-01'
)

# List recurring sales for a contract
Conexa::RecurringSale.all(contract_id: 456)
```

### Charge

```ruby
# Retrieve charge
charge = Conexa::Charge.find(789)
charge.status     # => "paid"
charge.amount     # => 299.90
charge.due_date   # => "2024-02-10"

# List charges
charges = Conexa::Charge.all(
  customer_id: [127],
  status: 'unpaid',
  due_date_from: '2024-01-01',
  due_date_to: '2024-12-31'
)

# Settle a charge (PATCH /charge/:id/settle)
Conexa::Charge.settle(789,
  settlement_date: '2024-02-10',
  receiving_method: { id: 1, installments_quantity: 1 },
  account_id: 23
)

# Pix QR code (GET /charge/:id/pix)
Conexa::Charge.pix(789)
```

`Charge#cancel` and `Charge#send_email` were removed in 0.3.0: the API has no
such endpoints. See [docs/MIGRATING-0.3.0.md](docs/MIGRATING-0.3.0.md).

#### Billet (boleto)

```ruby
# Ask for a billet when creating the charge
charge = Conexa::Charge.create(
  sales_ids: [188510],
  due_date: '2024-03-10',
  generate_billet: true,
  max_credit_card_installments: 3   # 1 to 12
)

charge.billet.status          # one of Conexa::Charge::BILLET_STATUSES
charge.billet.url
charge.billet.digitable_line
```

`BILLET_STATUSES`: `notGenerated`, `processing`, `issued`, `failed`, `paid`,
`overdue`, `canceled`, `expired`, `protested`.

#### Pay with credit card (experimental)

```ruby
charge = Conexa::Charge.find(789)
charge.pay_with_credit_card(
  number: '4111111111111111',
  expiration_date: '12/30',   # MM/yy
  cvc: '123',                 # String
  name: 'JOAO SILVA',
  brand: 'visa',
  installments_quantity: 1    # 1 to 12
)
```

`POST /charge/:id/payWithCreditCard` is marked "Em Desenvolvimento" in Conexa's
documentation, so the gem treats it as **experimental**: the first call in a
process prints an `EXPERIMENTAL` warning, and the behaviour may change. It moves
money, answers `204` and returns the charge. Optional params: `save_card`,
`default`, `enable_recurring`. Card data is removed from any error the call
raises. Failures use `CREDIT_CARD_xx` codes; `CREDIT_CARD_16` means the payment
succeeded but only the card save failed.

### Bill (Invoice)

```ruby
# Retrieve bill
bill = Conexa::Bill.find(101)

# List bills
bills = Conexa::Bill.all(
  customer_id: [127],
  limit: 50
)

# Update a bill (PATCH /bill/:id, only the changed attributes are sent)
bill = Conexa::Bill.find(101)
bill.description = 'Office rent, March'
bill.save
# The API refuses status, payment_date, paid_amount and payment_method_id here,
# and a settled bill cannot change amount or account_id.

# Settle a bill (PATCH /bill/:id/settle) — moves money, do not retry blindly
result = bill.settle(
  settlement_date: '2024-03-10',
  payment_method: { id: 2, installments_quantity: 1 },
  account_id: 23
)
result.remainder_bill_id   # => Integer, or nil when nothing was left over
# or Conexa::Bill.settle(101, settlement_date: ..., ...)
```

`Bill#settle` returns a `ConexaObject`, not the bill. Only unpaid, scheduled or
received bills can be settled. Optional params: `paid_amount`, `is_partial`,
`update_amount_on_excess`.

### Plan

```ruby
# List plans
plans = Conexa::Plan.all(company_id: [3])

# Retrieve plan
plan = Conexa::Plan.find(5)
plan.name   # => "Plano Básico"
plan.price  # => 99.90
```

### Product

```ruby
# List products
products = Conexa::Product.all(company_id: [3], limit: 50)

# Retrieve product
product = Conexa::Product.find(101)

# Create product
product = Conexa::Product.create(name: 'Novo Produto', company_id: 3)

# Delete product
Conexa::Product.destroy(101)
```

### Receiving Method

```ruby
methods = Conexa::ReceivingMethod.all(limit: 50)
method = Conexa::ReceivingMethod.find(11)
method.name  # => "Cartão de Crédito"
```

### Payment Method

```ruby
methods = Conexa::PaymentMethod.all(limit: 50)
method = Conexa::PaymentMethod.find(2)
```

### Bill Category / Subcategory

```ruby
categories = Conexa::BillCategory.all(limit: 50)
subcategories = Conexa::BillSubcategory.all(limit: 50)
```

### Cost Center

```ruby
centers = Conexa::CostCenter.all(limit: 50)
center = Conexa::CostCenter.find(11)

# Create (name only). 422 COST_CENTER_01 when the name already exists
center = Conexa::CostCenter.create(name: 'Marketing')
```

### Account

```ruby
accounts = Conexa::Account.all(limit: 50)
account = Conexa::Account.find(23)

# Movements (GET /account/:id/movements) — a Conexa::Result, paginated like .all
movements = account.movements(
  movement_date_from: '2024-03-01',
  movement_date_to: '2024-03-31',
  direction: 'in'            # all | in | out
)
movements = movements.next_page if movements.has_next?
# or Conexa::Account.movements(23, limit: 50)
```

Other filters: `operation_date_from`, `operation_date_to`, `category` and
`reconciled`. The default is `limit: 100, offset: 0`.

### Service Category

```ruby
categories = Conexa::ServiceCategory.all(limit: 50)
category = Conexa::ServiceCategory.find(1)
```

### Room Booking

```ruby
# List bookings
bookings = Conexa::RoomBooking.all(limit: 20)

# Create booking
booking = Conexa::RoomBooking.create(room_id: 5, customer_id: 127)

# Cancel booking
Conexa::RoomBooking.cancel(143063)

# Checkin
Conexa::RoomBooking.checkin(room_id: 5, customer_id: 127)

# Simulate the price (POST /room/booking/simulate) — nothing is created
quote = Conexa::RoomBooking.simulate(customer_id: 127, room_id: 5,
                                     date: '2024-03-10', start_time: '14:00', final_time: '16:00')
quote.value            # price to charge
quote.original_value   # price before discounts
quote.discounts        # [{ type: FIXED_ROOM | HOUR_PACKAGE | CONTRACT, description:, value: }]
```

`simulate` writes nothing, but it is a `POST`, so [read-only mode](#read-only-mode)
blocks it.

### Extra Field

Custom fields for customers, plans and contracts. Full CRUD; the primary key is `id`.

```ruby
field = Conexa::ExtraField.create(name: 'Badge number', type: 'customer', show_customer_service: true)
# type: customer | plan | contract. show_customer_service is only valid for 'customer'

Conexa::ExtraField.find(field.id)
Conexa::ExtraField.all(type: 'customer', name: 'Badge', limit: 50)   # name is a partial match

field.name = 'Badge'
field.save                   # PATCH, only the changed attributes
Conexa::ExtraField.destroy(field.id)
```

`DELETE` is permanent and removes every value stored in that field.

### Potential Customer

Create only (`POST /potentialCustomer`). The API has no read endpoint, so `find`,
`all`, `where`, `save`, `destroy` and `fetch` raise `Conexa::RequestError`.

```ruby
lead = Conexa::PotentialCustomer.create(
  company_id: 3,
  partner_id: 12,
  contact_names: 'Maria Silva',
  name: 'Acme Ltda',
  emails: ['maria@acme.com']
)
lead.id
```

Required: `company_id`, `partner_id`, `contact_names`. Optional: `name`,
`field_of_activity_id`, `responsible_user_id`, `phones`, `emails`, `status_id`,
`contact_method_id`, `interest_services_ids`, `website`, `notes`,
`receive_informative_emails`.

### Room, Customer Service and Correspondence

Read-only. `create`, `save` and `destroy` raise `Conexa::RequestError` without
sending anything.

```ruby
# Rooms (GET /room/:id, /rooms)
Conexa::Room.all(is_active: true, capacity: 8, limit: 50)
Conexa::Room.find(5)

# Customer services — support requests (GET /customerService/:id, /customerServices)
Conexa::CustomerService.all(customer_id: [127],
                            created_at_from: '2024-03-01T00:00:00-03:00')

# Correspondence (GET /correspondence/:id, /correspondences)
Conexa::Correspondence.all(status: 'waitingPickup', receipt_date_from: '2024-03-01')
```

Filters that the API takes as arrays use the bracket key, comma-separated:
`Conexa::Room.all("company_id[]" => "3,4")` sends `companyId[]=3,4`.

- `Room`: `id[]`, `company_id[]`, `name`, `is_active`, `capacity`, `is_customer_bookable`.
- `CustomerService`: `id[]`, `user_id[]`, `customer_id[]`, `company_id[]`,
  `service_type`, `status_id`, `status`, `requester`, `created_at_from/to` (W3C
  date-time).
- `Correspondence`: `id[]`, `customer_id[]`, `company_id[]`, `status`
  (`waitingPickup`, `delivered`, `deliveredByEmail`, `forwarded`), `sender`,
  `tracking_code`, `shipping_method`, `receipt_date_from/to`,
  `delivery_date_from/to` (`yyyy-MM-dd`).

### Credit Card

```ruby
# Add credit card to customer
card = Conexa::CreditCard.create(
  customer_id: 127,
  card_number: '4111111111111111',
  cardholder_name: 'JOAO SILVA',
  expiration_month: '12',
  expiration_year: '2025',
  cvv: '123'
)

# List customer's cards
cards = Conexa::CreditCard.all(customer_id: 127)

# Delete card
Conexa::CreditCard.destroy(card_id)
```

### Company (Unit)

```ruby
# List companies/units
companies = Conexa::Company.all

# Retrieve company
company = Conexa::Company.find(3)
company.name      # => "Matriz"
company.document  # => "12.345.678/0001-90"
```

## Pagination

### `limit`/`offset`/`hasNext`

```ruby
result = Conexa::Customer.all(limit: 50)

result.data                    # Array of customers
result.pagination.limit        # => 50
result.pagination.offset       # => 0
result.has_next?               # => true/false

# Iterate through all pages using next_page
result = Conexa::Customer.all(limit: 50)
loop do
  result.data.each { |customer| process(customer) }
  break unless result.has_next?
  result = result.next_page
end

# Or manually with offset
offset = 0
loop do
  result = Conexa::Customer.all(limit: 50, offset: offset)
  result.data.each { |customer| process(customer) }
  break unless result.has_next?
  offset += 50
end
```

The legacy `page`/`size` parameters were removed in 0.3.0 and now raise
`Conexa::ParamError`. See [docs/MIGRATING-0.3.0.md](docs/MIGRATING-0.3.0.md).

## Error Handling

```ruby
begin
  customer = Conexa::Customer.create(name: '')
rescue Conexa::ValidationError => e
  # Field validation errors (400)
  puts e.message
rescue Conexa::NotFound => e
  # Resource not found (404)
  puts e.message
rescue Conexa::RateLimitError => e
  # Too many requests (429). Must come before ResponseError, its parent class
  puts "retry in #{e.retry_after} seconds"
rescue Conexa::ResponseError => e
  # API response error (4xx/5xx)
  puts e.message
rescue Conexa::RequestError => e
  # Request-level error (invalid params, etc.)
  puts e.message
rescue Conexa::ConnectionError => e
  # Network/connection error
  puts e.message
rescue Conexa::ConexaError => e
  # Generic Conexa error (catch-all)
  puts e.message
end
```

## Rate Limiting

The Conexa API allows **60 requests per minute** (it was 100 before 2026-04-27).
Response headers include:

- `X-Rate-Limit-Limit`: Maximum requests in 60s
- `X-Rate-Limit-Remaining`: Remaining requests in 60s
- `X-Rate-Limit-Reset`: Seconds until reset

An HTTP 429 raises `Conexa::RateLimitError`, a subclass of `Conexa::ResponseError`,
on any verb. It exposes `#limit`, `#remaining` and `#retry_after`, read from the
three headers above (Integer, or `nil` when the header is missing).

```ruby
begin
  Conexa::Charge.find(1)
rescue Conexa::RateLimitError => e
  sleep(e.retry_after || 60)
  retry
end
```

**The gem does not retry, sleep or throttle.** The `retry` above is yours to
write. Rescue `RateLimitError` before `ResponseError`, otherwise the broader
clause catches the 429 first. A 429 on a write means the write was not performed.
List endpoints return full objects, so fetch the index and join locally instead
of calling `find` once per row.

## Documentation

- [Conexa Website](https://conexa.app/)
- [API Documentation](docs/api-v2-reference.md) - vendored extraction of the published API v2 docs (2026-12-19, 95 operations)
- [Postman Collection](https://documenter.getpostman.com/view/25182821/2s93RZMpcB)
- [Discord Community](https://discord.gg/zW28sJh7Nz) - Conexa for Developers
- [Migrating to 0.3.0](docs/MIGRATING-0.3.0.md) - breaking changes and how to adapt (in Portuguese)
- [REFERENCE.md](REFERENCE.md) - Complete API reference for LLMs/AI agents

## Development

```bash
# Install dependencies
bundle install

# Run tests
bundle exec rspec

# Run linter
bundle exec rubocop
```

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -am 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Create a Pull Request

## License

MIT License. See [LICENSE](LICENSE) for details.

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for release history.
