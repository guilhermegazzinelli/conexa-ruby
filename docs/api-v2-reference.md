# API v2 Conexa — documentação extraída

Extraída em 19/12/2026 da documentação pública no Postman (coleção "API v2 Conexa", publicada em 12/03/2024, id 2s93RZMpcB).
Base URL: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2` · Autenticação: Bearer Token (token de aplicação ou JWT de `POST /auth`) · Limite: 60 requisições por minuto.

Notas da extração:
- Textos e tabelas mantidos no original em português; cabeçalhos HTTP de resposta e cookies foram omitidos.
- Tokens, senhas de exemplo e números de cartão aparecem como `<token>`, `<senha>` e `<número do cartão>`.
- Arrays longos nos exemplos de resposta mostram o primeiro item e um comentário com quantos itens foram omitidos; imagens base64 (QR Code do Pix) foram cortadas.
- Exemplos de requisição quase iguais ao corpo principal mostram só os campos que mudam.
- Alguns exemplos da própria coleção têm nome e código de status divergentes (ex.: "(422)" salvo como 200 OK); foram mantidos como estão na fonte.

## Índice (95 endpoints)

**Auth**

- `POST /auth`

**Sale**

- `POST /sale`
- `GET /sale/:id`
- `PATCH /sale/:id`
- `DELETE /sale/:id`
- `GET /sales`

**Customer**

- `POST /customer`
- `GET /customer/:id`
- `PATCH /customer/:id`
- `DELETE /customer/:id`
- `GET /customers`

**Person**

- `POST /person`
- `GET /person/:id`
- `PATCH /person/:id`
- `DELETE /person/:id`
- `GET /persons`

**Plan**

- `POST /plan`
- `GET /plan/:id`
- `PATCH /plan/:id`
- `DELETE /plan/:id`
- `GET /plans`

**Contract**

- `POST /contract`
- `GET /contract/:id`
- `PATCH /contract/:id/end`
- `PATCH /contract/:id`
- `DELETE /contract/:id`
- `GET /contracts`
- `POST /contract/:id/signature/request`

**Recurring Sale**

- `POST /recurringSale`
- `GET /recurringSale/:id`
- `PATCH /recurringSale/:id/end`
- `PATCH /recurringSale/:id`
- `DELETE /recurringSale/:id`
- `GET /recurringSales`

**Product**

- `POST /product`
- `GET /product/:id`
- `GET /products`
- `PATCH /product/:id`
- `DELETE /product/:id`

**Invoicing Method**

- `GET /invoicingMethod/:id`
- `GET /invoicingMethods`

**Receiving Method**

- `GET /receivingMethod/:id`
- `GET /receivingMethods`

**Payment Method**

- `GET /paymentMethod/:id`
- `GET /paymentMethods`

**Charge**

- `POST /charge`
- `GET /charge/:id`
- `GET /charges`
- `PATCH /charge/:id/settle`
- `GET /charge/:id/pix`
- `POST /charge/:id/payWithCreditCard` — /charge/:id/payWithCreditCard (Em Desenvolvimento)

**Credit Card**

- `POST /creditCard`

**Bill**

- `POST /bill`
- `GET /bill/:id`
- `GET /bills`
- `PATCH /bill/:id`
- `PATCH /bill/:id/settle`

**Bill Category**

- `GET /billCategory/:id`
- `GET /billCategories`

**Bill Subcategory**

- `GET /billSubcategory/:id`
- `GET /billSubcategories`

**Supplier**

- `POST /supplier`
- `GET /supplier/:id`
- `GET /suppliers`

**Extra Field**

- `POST /extraField`
- `GET /extraField/:id`
- `GET /extraFields`
- `PATCH /extraField/:id`
- `DELETE /extraField/:id`

**Cost Center**

- `POST /costCenter`
- `GET /costCenter/:id`
- `GET /costCenters`

**Account**

- `GET /account/:id`
- `GET /accounts`
- `GET /account/:id/movements`

**Company**

- `GET /company/:id`
- `GET /companies`

**Service Category**

- `GET /serviceCategory/:id`
- `GET /serviceCategories`

**Potential Customer**

- `POST /potentialCustomer`

**Conexa Coworking**


**Conexa Coworking › Room**

- `GET /room/:id`
- `GET /rooms`

**Conexa Coworking › Booking**

- `POST /room/booking`
- `GET /room/booking/:id`
- `PATCH /room/booking/:id`
- `PATCH /room/booking/:id/cancel`
- `GET /room/bookings`
- `POST /room/booking/simulate`

**Conexa Coworking › Check-in**

- `POST /checkin`

**Conexa Coworking › Check-out**

- `POST /checkout`
- `POST /room/booking/:id/checkout`

**Conexa Coworking › Customer Service**

- `GET /customerService/:id`
- `GET /customerServices`

**Conexa Coworking › Correspondence**

- `GET /correspondence/:id`
- `GET /correspondences`

---

# API v2 Conexa

## Introdução

#### Junte-se ao Discord *"Conexa for Developers"*!

Mantenha-se atualizado com todas as novidades da API Conexa, como novos endpoints, campos adicionais, possíveis breakchanges e outras notícias importantes. Entre em nossa comunidade no Discord e fique por dentro das atualizações em tempo real.

🔗 Acesse o Discord *Conexa for Developers*

Com a API do Conexa, diversas rotinas da sua empresa poderão ser expandidas e automatizadas. Abaixo, está toda a documentação necessária para te ajudar a construir coisas incríveis!

```
baseUrl : https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2
```

#### Error Response

#### *429 Too Many Request*

A API do Conexa possui uma política de limitação de requisições para garantir a estabilidade e o desempenho do serviço. Assim, o limite máximo é de **60 requisições por minuto**. Recomendamos que, qualquer aplicação que utilize a API, implemente as requisições considerando essa regra, garantindo que não ultrapasse essa quantidade de requisições dentro de um intervalo de 60 segundos.

Caso o limite seja excedido, a API retornará uma resposta de erro, apresentada abaixo, e as requisições subsequentes serão bloqueadas até que o período de um minuto seja reiniciado. Nos cabeçalhos da resposta haverá informações sobre o *rate limit* como a quantidade máxima de requisições em x tempo, a quantidade de requisições restantes em x tempo e o tempo restante até o desbloqueio.

#### Body:

```json
{
 "message": "Rate limit exceeded!"
}
```

#### Headers:

| **Key** | **Value** | **Description** |
|---|---|---|
| X-Rate-Limit-Limit | 60 | Quantidade máxima de requisições em 60s |
| X-Rate-Limit-Remaining | 59 | Quantidade de requisições restantes em 60s |
| X-Rate-Limit-Reset | 60 | Tempo em segundos restantes para o reset |
| ... | ... | ... |

#### Eventos de Webhook

Para acessar a documentação dos eventos dos webhooks, clique aqui.

---

## Auth

Há duas formas de se autenticar na API: **Token** ou **username** e **password**.

1. **Token:** declarado aqui no enviroment como "Application Token", é uma chave SHA256 criada pelo administrador do sistema Conexa para uma (ou todas) as unidades, que pode ou não possuir um tempo de expiração. Essa chave deve ser informada no cabeçalho de autorização, com o tipo **Bearer Token**, para qualquer requisição a ser realizada na API (exceto para a rota `/auth`). A criação desse token é realizado por dentro do sistema Conexa em **Config > Integrações > API / Token**;

2. **username** e **password:** é uma autentificação via as credenciais de um usuário existentes no sistema. Entende-se como usuário do sistema: **admin** e **funcionário**. Com isso, basta chamar a rota `/auth`, informando as credenciais no corpo da requisição, que um *Access Token* será retornado para ser adicionado, no cabeçalho de autorização com o tipo **Bearer Token**, nas requisições a serem realizadas na API (exceto para a própria rota `/auth`).

**Obs.:** Se o Token de Aplicação estiver expirado a seguinte mensagem de erro será retornada para qualquer rota a ser acessada (exceto para a rota `/auth`):

#### 401 Unauthorized:

```json
{
 "message": "The Application Token has expired in 2023-05-03"
}
```

### POST /auth
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/auth`

#### Body:

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| username | string | Login de acesso ao sistema Conexa | Sim |
| password | string | Senha de acesso ao sistema Conexa | Sim |

#### Response:

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| user | object | Objeto do usuário logado | Sim |
| user.id | integer | ID do usuário logado | Sim |
| user.type | string | Tipo de usuário, podendo ser: **admin** ou **employee** | Sim |
| user.name | string | Nome do usuário | Sim |
| tokenType | string | "Bearer" | Sim |
| accessToken | string | JWT | Sim |
| expiresIn | integer | Tempo de expiração do JWT em segundos | Sim |

O JWT deve ser armazenado em um cookie seguro ou local storage para evitar o seu roubo por meio de ataques de cross-site scripting (XSS), por exemplo.

**Body (raw json):**
```json
{
 "username": "admin",
 "password": "lorem.ipsun0"
}
```

**Script de teste (Postman):**
```javascript
var jsonData = pm.response.json();
pm.environment.set("accessToken", jsonData.accessToken);
```

**Exemplos de resposta:**

- **(200) Admin authentication successful** — 200 OK

Requisição do exemplo:
```json
{
 "username": "admin",
 "password": "eee0a8a64ab89bd6dfd33d"
}
```
```json
{
 "user": {
 "id": 1,
 "type": "admin",
 "name": "Luke Skywalker"
 },
 "tokenType": "Bearer",
 "accessToken": "<token>",
 "expiresIn": 28800
}
```

- **(200) Employee authentication successful** — 200 OK

Requisição do exemplo:
```json
{
 "username": "employee@company.com",
 "password": "eee0a8a64ab89bd6dfd33d"
}
```
```json
{
 "user": {
 "id": 534,
 "type": "employee",
 "name": "Han Solo"
 },
 "tokenType": "Bearer",
 "accessToken": "<token>",
 "expiresIn": 28800
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo:
```json
{
 "username": "fr11",
 "password": ""
}
```
```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "password",
 "messages": [
 "password does not exist or is empty"
 ]
 }
 ]
}
```

- **(401) Invalid password** — 401 Unauthorized

Requisição do exemplo:
```json
{
 "username": "admin",
 "password": "eee0a8a64ab89bd6dfd33d"
}
```
```json
{
 "message": "Invalid password for user \"admin\""
}
```

- **(401) Temporarily blocked to authenticate too many times** — 401 Unauthorized

Requisição do exemplo:
```json
{
 "username": "han.solo",
 "password": "eee0a8a64ab89bd6dfd33d-error"
}
```
```json
{
 "message": "User \"han.solo\" has tried to authenticate too many times. You are temporarily blocked. Try again later."
}
```

## Sale

Endpoints que correspondem a Venda, avulsa ou não, no sistema Conexa.

#### Códigos de Erro (422 - Unable to process)

| **Error Code** | **Description** |
|---|---|
| SALE_01 | Não é possível conceder desconto em uma venda faturada |
| SALE_02 | O desconto dado foi maior do que o limite de desconto permitido. Configure um limite maior editando o Perfil de Usuário |
| SALE_03 | {username} não tem permissão para acessar a unidade: {companies}. Verifique o acesso e tente novamente |
| SALE_04 | O solicitante da venda não pertence ao Cliente informado |
| SALE_05 | Este usuário não tem permissão de conceder desconto |
| SALE_06 | O usuário autenticado não tem permissão para {action} Vendas |
| SALE_07 | A Venda foi gerada por um... 👀 |
| SALE_08 | A Venda já foi faturada e o status da Cobrança não permite sua {action} |
| SALE_09 | A Venda pertence a um Pacote de Horas |
| SALE_10 | A Venda foi gerada através de uma Venda Recorrente |
| SALE_11 | Existem Impressões vinculadas a essa Venda |
| SALE_12 | O Produto que está vinculado à esta venda não permite a sua edição |
| SALE_13 | O produto \'{productId}\' não pode ser vendido para esse cliente. |

### POST /sale
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/sale`

Criação de uma venda avulsa no sistema Conexa.

#### Body:

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| customerId | integer | ID do cliente da venda | Sim |
| requesterId | integer | ID do solicitante da venda | Depende da configuração do sistema |
| sellerId | integer | ID do vendedor (usuário) que cadastrou a venda | Não (deve ser enviado em requisições que a autenticação é realizada pelo API Token) |
| productId | integer | ID do produto | Sim |
| quantity | integer | Quantidade de itens do produto. Deve ser um valor maior que zero | Sim |
| amount | decimal | Valor personalizado para a venda, tanto para aplicar desconto quanto para um valor diferente do preço do produto | Não (caso não informado, será calculado com base no preço unitário do produto) |
| referenceDate | string | Data de referência da venda. Formato W3C (**Y-m-d\TH:i:sP**) | Não (caso não informado, será preenchido com a data atual) |
| notes | string | Observações da venda | Não |

#### Response:

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID da venda criada |

**Body (raw json):**
```json
{
 "customerId": 450,
 "requesterId": 458,
 "productId": 2521,
 "sellerId": 534,
 "quantity": 1,
 "amount": 80.99,
 "referenceDate": "2024-09-24T17:24:00-03:00",
 "notes": "Solicitação pelo WhatsApp"
}
```

**Exemplos de resposta:**

- **(201) Success - Apenas com campos obrigatórios** — 201 Created

Requisição do exemplo:
```json
{
 "customerId": 450,
 "requesterId": 458,
 "productId": 2521,
 "quantity": 1
}
```
```json
{
 "id": 188481
}
```

- **(201) Success** — 201 Created

Requisição do exemplo (sem `sellerId`):
```json
{
 "customerId": 450,
 "requesterId": 458,
 "productId": 2521,
 "quantity": 1,
 "amount": 80.99,
 "referenceDate": "2024-09-24T17:24:00-03:00",
 "notes": "Solicitação pelo WhatsApp"
}
```
```json
{
 "id": 159997
}
```

- **(201) Success - Informando sellerId com Token de Aplicação** — 201 Created
```json
{
 "id": 188510
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo:
```json
{
 "requesterId": 458,
 "productId": 2521,
 "quantity": 1,
 "amount": 80.99,
 "referenceDate": "2024-09-24T17:24:00-03:00",
 "notes": "Solicitação pelo WhatsApp"
}
```
```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "customerId",
 "messages": [
 "Customer Id cannot be blank"
 ]
 },
 {
 "field": "referenceDate",
 "messages": [
 "The format of referenceDate should be Y-m-d\\TH:i:sP"
 ]
 }
 ]
}
```

- **(401) Unauthorized** — 401 Unauthorized
```json
{
 "message": "Authentication required"
}
```

- **(403) Not authorized** — 403 Forbidden
```json
{
 "message": "You are not authorized to perform this action."
}
```

- **(422) Unable to process** — 422 Unprocessable Entity

Requisição do exemplo:
```json
{
 "customerId": 572,
 "requesterId": 48,
 "productId": 4110,
 "quantity": 1,
 "amount": 80.99,
 "referenceDate": "2024-09-24T17:24:00-03:00",
 "notes": "Solicitação pelo WhatsApp"
}
```
```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "SALE_04",
 "message": "Requester is not related to Customer"
 },
 {
 "code": "SALE_03",
 "message": "Han Solo doesn't have permissions to access this company: 6. The access to this company is required to performed this action. Verify the access and try again"
 }
 ]
}
```

- **(500) Internal error** — 500 Internal Server Error
```json
{
 "message": "Something went wrong, but don't worry, our developers are fighting the computer in an epic battle."
}
```

### GET /sale/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/sale/:id`

Recuperação dos principais dados de uma venda, independente de ser avulsa ou recorrente.

#### Response:

| **Index** | **Type** | **Description** |
|---|---|---|
| status | string | Status da venda, podendo ser: **paid**, **billed**, **cancelled**, **notBilled**, **deductedFromQuota**, **billedCancelled**, **billedNegociated** ou **partiallyPaid** |
| saleId | integer | ID da venda |
| contractId | integer | ID do contrato quando a venda é originada de contrato |
| recurringSaleId | integer | ID da venda recorrente quando a venda é originada de venda recorrente |
| product | object | Objeto do produto |
| product.id | integer | ID do produto |
| product.name | string | Nome do produto |
| product.description | string / null | Descrição do produto |
| product.companyId | integer | ID da unidade do produto |
| customerId | integer | ID do cliente |
| requesterId | integer / null | ID do solicitante da venda |
| sellerId | integer | ID do vendedor (usuário) |
| quantity | integer | Quantidade de itens do produto na venda |
| referenceDate | string | Data de referência da venda. Formato W3C (**Y-m-d\TH:i:sP**) |
| amount | decimal | Valor final da venda |
| originalAmount | decimal | Valor original da venda |
| discountValue | decimal | Valor de desconto da venda |
| notes | string | Observações da venda |
| createdAt | string / null | Data de criação da venda. Formato W3C (**Y-m-d\TH:i:sP**) |
| updatedAt | string | Data de modificação da venda. Formato W3C (**Y-m-d\TH:i:sP**) |

**Path variables:**

| chave | exemplo | descrição |
|---|---|---|
| id | 189040 | |

**Exemplos de resposta:**

- **(200) Success** — 200 OK (exemplo com `id` = 188510)
```json
{
 "status": "notBilled",
 "discountValue": 0,
 "createdAt": "2024-10-16T12:38:59-03:00",
 "updatedAt": "2025-01-15T17:10:51-03:00",
 "product": {
 "id": 2521,
 "name": "Café15",
 "description": null,
 "companyId": 3
 },
 "contractId": null,
 "recurringSaleId": null,
 "saleId": 189040,
 "amount": 100,
 "sellerId": 2,
 "quantity": 1,
 "customerId": 627,
 "requesterId": null,
 "referenceDate": "2024-10-19T17:10:00-03:00",
 "originalAmount": 100,
 "notes": null
}
```

- **(404) Not Found** — 404 Not Found (exemplo com `id` = 160007)
```json
{
 "message": "This Sale does not exist or you have no permission to access it."
}
```

- **(401) Unauthorized** — 401 Unauthorized (exemplo com `id` = 160007)
```json
{
 "message": "Authentication required"
}
```

### PATCH /sale/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/sale/:id`

Edição de uma ou n informações de uma venda avulsa no sistema Conexa.

#### Body:

| **Index** | **Type** | **Description** |
|---|---|---|
| requesterId | integer | ID do solicitante da venda |
| sellerId | integer | ID do vendedor (usuário). Deve ser enviado em requisições que a autenticação é realizada pelo API Token |
| quantity | integer | Quantidade de itens do produto. Deve ser um valor inteiro maior que zero |
| amount | decimal | Valor da venda |
| referenceDate | string | Data de referência da venda. Formato W3C (**Y-m-d\TH:i:sP**) |
| notes | string | Observações da venda |

#### Response:

Mesmo conteúdo retornado em GET /sale/:id.

**Path variables:**

| chave | exemplo | descrição |
|---|---|---|
| id | 188510 | |

**Body (raw json):**
```json
{
 "requesterId": 458,
 "sellerId": 531,
 "quantity": 2,
 "amount": 500.99,
 "referenceDate": "2023-04-15T13:24:00-03:00",
 "notes": "Café morno"
}
```

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo (`PUT`, `id` = 160014):
```json
{
 "quantity": 2,
 "requesterId": 487,
 "referenceDate": "2023-04-15T13:24:00-03:00",
 "notes": "Café morno"
}
```
```json
{
 "status": "notBilled",
 "createdAt": "2023-05-08T16:57:04-03:00",
 "updatedAt": "2023-05-09T19:21:23-03:00",
 "saleId": 160014,
 "amount": 294.9,
 "quantity": 2,
 "productId": 4110,
 "customerId": 572,
 "requesterId": 487,
 "referenceDate": "2023-04-15T13:24:00-03:00",
 "discountValue": 5.5,
 "originalAmount": 300.4,
 "notes": "Café morno"
}
```

- **(200) Success - Alterado apenas o vendedor da venda** — 200 OK

Requisição do exemplo (`id` = 188510):
```json
{
 "sellerId": 531
}
```
```json
{
 "status": "notBilled",
 "createdAt": "2024-09-24T17:24:00-03:00",
 "updatedAt": "2024-09-26T22:06:33-03:00",
 "saleId": 188510,
 "amount": 294.9,
 "sellerId": 531,
 "quantity": 2,
 "productId": 2521,
 "customerId": 450,
 "requesterId": 458,
 "referenceDate": "2023-04-15T13:24:00-03:00",
 "discountValue": 5.5,
 "originalAmount": 300.4,
 "notes": "Café morno"
}
```

- **(200) Success - Alternado o valor de uma venda avulsa** — 200 OK

Requisição do exemplo (`id` = 189101):
```json
{
 "amount": 500.99
}
```
```json
{
 "status": "notBilled",
 "createdAt": "2024-11-05T19:15:12-03:00",
 "updatedAt": "2024-11-06T08:47:00-03:00",
 "saleId": 189101,
 "amount": 500.99,
 "sellerId": 1,
 "quantity": 1,
 "productId": 2521,
 "customerId": 617,
 "requesterId": null,
 "referenceDate": "2024-11-05T19:15:00-03:00",
 "discountValue": 0,
 "originalAmount": 500.99,
 "notes": null
}
```

- **(400) Field Validation Error** — 400 Bad Request

Requisição do exemplo (`PUT`, `id` = 155459):
```json
{
 "quantity": 2,
 "requesterId": 221,
 "referenceDate": "15/04/2023",
 "notes": "Café morno"
}
```
```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "referenceDate",
 "messages": [
 "Sale Reference Date isn't in valid format"
 ]
 }
 ]
}
```

- **(400) Field validation error - discount value exceed** — 400 Bad Request

Requisição do exemplo (`PUT`, `id` = 160014):
```json
{
 "quantity": 1,
 "requesterId": 487,
 "referenceDate": "2023-04-15T13:24:00-03:00",
 "notes": "Café morno"
}
```
```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "discountValue",
 "messages": [
 "Discount value cannot exceed the product value"
 ]
 }
 ]
}
```

- **(404) Not Found** — 404 Not Found

Requisição do exemplo (`PUT`, `id` = 164545):
```json
{
 "quantity": 2,
 "requesterId": 475,
 "referenceDate": "2023-04-15T13:24:00-03:00",
 "notes": "Café morno"
}
```
```json
{
 "message": "Sale \"164545\" not found"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity

Requisição do exemplo (`PUT`, `id` = 155459):
```json
{
 "quantity": 2,
 "requesterId": 221,
 "referenceDate": "2023-04-15T13:24:00-03:00",
 "notes": "Café morno"
}
```
```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "SALE_04",
 "message": "Requester is not related to Customer"
 }
 ]
}
```

- **(422) Unable to process - Alterando o ID do vendedor com autenticação por usuário e senha** — 422 Unprocessable Entity

Requisição do exemplo (`id` = 160014):
```json
{
 "quantity": 2,
 "requesterId": 487,
 "sellerId": 574,
 "referenceDate": "2023-04-15T13:24:00-03:00",
 "notes": "Café morno"
}
```
```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "SALE_12",
 "message": "The product that is linked to this sale does not allow its update"
 }
 ]
}
```

### DELETE /sale/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/sale/:id`

Exclusão de uma venda avulsa no Conexa não faturada.

**Path variables:**

| chave | exemplo | descrição |
|---|---|---|
| id | 137452 | |

**Exemplos de resposta:**

- **(204) Success** — 204 No Content (exemplo com `id` = 137453)

(sem corpo)

- **(404) Not found** — 404 Not Found (exemplo com `id` = 137453)
```json
{
 "message": "Sale \"137453\" not found"
}
```

- **(403) Unauthorized** — 403 Forbidden (exemplo com `id` = 137453)
```json
{
 "message": "You are not authorized to perform this action."
}
```

- **(422) Unable to process** — 422 Unprocessable Entity
```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "SALE_08",
 "message": "The Sale has already been invoiced and the Charge's status doesn't allow its deletion"
 },
 {
 "code": "SALE_09",
 "message": "The Sale belongs to a Hours Package Bundle"
 }
 ]
}
```

### GET /sales
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/sales?limit=20`

Listagem paginada de vendas, independente de ser avulsa ou recorrente.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula. Consultar exemplo: (200) Success filted by multiples IDs

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de vendas contendo o mesmo modelo de dados presente em GET /sale/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params:**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 189616,187524 | IDs das vendas | não |
| productId | 4174 | ID do produto da venda | não |
| customerId[] | 450,216 | IDs dos clientes | não |
| companyId[] | 3 | IDs das unidades | não |
| contractId | 1452 | ID do contrato | não |
| recurringSaleId | 1454 | ID da venda recorrente | não |
| sellerId[] | 534,533 | IDs dos vendedores (usuários) que cadastrou a venda | não |
| dateFrom | 2025-12-25 | Referência para vendas realizadas nessa data ou após. Formato: yyyy-MM-dd | não |
| dateTo | 2024-01-01 | Referência para vendas realizadas nessa data ou antes. Formato: yyyy-MM-dd | não |
| status | notBilled | Status da venda, podendo ser: paid, billed, cancelled, notBilled, deductedFromQuota, billedCancelled, billedNegociated ou partiallyPaid | não |
| createdAtFrom | 2024-04-01T12:00:00-03:00 | Data de criação: define a data a partir de quando as vendas serão buscadas. Formato: W3C (Y-m-d\TH:i:sP) | não |
| createdAtTo | 2024-05-01T12:00:00-03:00 | Data de criação: define a data até quando as vendas serão buscadas. Formato: W3C (Y-m-d\TH:i:sP) | não |
| limit | 20 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca<br>Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success default** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/sales`
```json
{
 "data": [
 {
 "status": "notBilled",
 "discountValue": 16.5,
 "createdAt": "2017-12-08T14:54:32-03:00",
 "updatedAt": "2024-01-11T17:18:04-03:00",
 "product": {
 "id": 2106,
 "name": "Serviço de Acessoria",
 "description": "Lorem ipsum nibh feugiat netus luctus phasellus aliquam consectetur ut justo dictum etiam cubilia",
 "companyId": 3
 },
 "contractId": null,
 "recurringSaleId": null,
 "saleId": 13,
 "amount": 148.5,
 "sellerId": 13,
 "quantity": 2.75,
 "customerId": 14,
 "requesterId": 1,
 "referenceDate": "2017-12-08T10:30:00-03:00",
 "originalAmount": 165,
 "notes": null
 }
 // ... mais 19 itens omitidos
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": true
 }
}
```

- **(200) Success filted by multiples IDs** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/sales?id[]=189616,187524&customerId[]=450,216&limit=20`
```json
{
 "data": [
 {
 "status": "paid",
 "discountValue": 0,
 "createdAt": "2024-08-19T12:35:05-03:00",
 "updatedAt": "2024-08-19T09:35:05-03:00",
 "product": {
 "id": 2631,
 "name": "DEV Conexa Mensal",
 "description": null,
 "companyId": 3
 },
 "contractId": 1198,
 "recurringSaleId": null,
 "saleId": 187524,
 "amount": 100,
 "sellerId": 2,
 "quantity": 1,
 "customerId": 216,
 "requesterId": null,
 "referenceDate": "2024-02-11T12:35:00-03:00",
 "originalAmount": 100,
 "notes": null
 },
 {
 "status": "billed",
 "discountValue": 0,
 "createdAt": "2025-12-21T22:13:14-03:00",
 "updatedAt": "2025-12-21T22:13:14-03:00",
 "product": {
 "id": 4140,
 "name": "AA Café Savóia",
 "description": null,
 "companyId": 3
 },
 "contractId": null,
 "recurringSaleId": null,
 "saleId": 189616,
 "amount": 500,
 "sellerId": 450,
 "quantity": 8,
 "customerId": 450,
 "requesterId": 458,
 "referenceDate": "2025-12-25T16:00:00-03:00",
 "originalAmount": 500,
 "notes": "Atualização observações"
 }
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(200) Success set pagination** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/sales?limit=5&offset=10` (offset: "Posição inicial da busca / Recomendação: 0 * limit, 1 * limit, ..., k * limit")
```json
{
 "data": [
 {
 "status": "billed",
 "discountValue": 0,
 "createdAt": "2017-12-12T11:39:28-03:00",
 "updatedAt": "2024-01-11T17:18:04-03:00",
 "product": {
 "id": 2108,
 "name": "Impressão P/B",
 "description": null,
 "companyId": 3
 },
 "contractId": null,
 "recurringSaleId": null,
 "saleId": 19,
 "amount": 0.7,
 "sellerId": null,
 "quantity": 1,
 "customerId": 17,
 "requesterId": 3,
 "referenceDate": "2017-12-12T11:39:00-03:00",
 "originalAmount": 0.7,
 "notes": null
 }
 // ... mais 4 itens omitidos
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Invalid data** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/sales?companyId[]=31&limit=20` (companyId[]: "ID da Unidade Inválida")
```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "companyId",
 "messages": [
 "This company is disabled, or admin doesn't have permission to access it. The company must be enabled, or admin must have access to perform this action. Verify the company's status and access, then try again"
 ]
 }
 ]
}
```

- **(403) Not authorized** — 403 Forbidden

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/sales?sellerId[]=534&limit=20`
```json
{
 "message": "You are not authorized to perform this action."
}
```

## Customer

Endpoints que correspondem a Cliente no sistema Conexa.

#### Códigos de Erro (422 - Unable to process)

| **Error Code** | **Description** |
|---|---|
| CUSTOMER_01 | O cliente não pode pertencer a mais de um grupo, ele só pode ser pessoa física, juridica ou estrangeira. |

### POST /customer
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/customer`

Criação de um cliente no sistema Conexa.

> ⚠ Fique atento ao produto do seu sistema. Há campos que não são necessários!

#### Body:

| **Index** | **Type** | **Description** | **Required** | **Conexa's Product** |
|---|---|---|---|---|
| companyId | integer | ID da unidade | Sim | Todos |
| name | string | Nome do cliente | Sim | Todos |
| tradeName | string / null | Nome fantasia | Não | Todos |
| pronunciation | string / null | Pronúncia | Não | Todos |
| fieldOfActivity | string / null | Ramo de atividade | Não | Todos |
| notes | string / null | Observações | Não | Todos |
| cellNumber | string / null | Celular | Não | Todos |
| website | string / null | Site | Não | Todos |
| hasLoginAccess | boolean | Tem acesso a área do cliente | Não | Todos |
| login | string / null | Login da área do cliente | Apenas se o campo **hasLoginAccess** for **true** | Todos |
| password | string / null | Senha da área do cliente | Apenas se o campo **hasLoginAccess** for **true** | Todos |
| automaticallyIssueNfse | string / null | Emitir NFS-e automaticamente. A opção deve ser uma das seguintes: **whenGeneratingBilling**, **afterPaymentBilling**, **notIssue** | Não | Todos |
| notesNfse | string / null | Observações da NFS-e | Não | Todos |
| taxDeductions | object | Retenção de Imposto Municipal e Federal | Não | Todos |
| taxDeductions.iss | boolean | Retém ISS (Imposto Municipal) | Não | - |
| taxDeductions.ir | boolean | Retém IR (Imposto Federal) | Não | - |
| taxDeductions.pis | boolean | Retém PIS (Imposto Federal) | Não | - |
| taxDeductions.inss | boolean | Retém INSS (Imposto Federal) | Não | - |
| taxDeductions.csll | boolean | Retém CSLL (Imposto Federal) | Não | - |
| taxDeductions.cofins | boolean | Retém COFINS (Imposto Federal) | Não | - |
| naturalPerson | object | Objeto com os dados referentes a um cliente **Pessoa Física** | Não | Todos |
| naturalPerson.cpf | string / null | CPF | Não | - |
| naturalPerson.rg | string / null | RG | Não | - |
| naturalPerson.birthDate | date | Data de aniversário. Formato: **yyyy-MM-dd** | Não | - |
| naturalPerson.issuingAuthority | string / null | Órgão expedidor | Não | - |
| naturalPerson.profession | string / null | Profissão | Não | - |
| naturalPerson.maritalStatus | string / null | O estado civil do cliente, sendo: "**married**", "**single**", "**divorced**", "**widowed**" ou "**not informed**" | Não | - |
| legalPerson | object | Objeto com os dados referentes a um cliente **Pessoa Jurídica** | Não | Todos |
| legalPerson.cnpj | string / null | CNPJ | Não | - |
| legalPerson.foundationDate | date | Data de fundação. Formato: **yyyy-MM-dd** | Não | - |
| legalPerson.stateInscription | string / null | Inscrição estadual | Não | - |
| legalPerson.municipalInscription | string / null | Inscrição municipal | Não | - |
| foreign | object | Objeto com os dados de estrangeiro | Não | Todos |
| foreign.document | string / null | Número do documento de identificação estrangeiro | Não | - |
| foreign.birthDate | date | Data de aniversário. Formato: **yyyy-MM-dd** | Não | - |
| foreign.profession | string / null | Profissão | Não | - |
| address | object | Objeto com o endereço do cliente | Não | Todos |
| address.zipCode | string / null | CEP | Não | - |
| address.countryCode | string / null | Código ISO do país de origem (apenas se for **estrangeiro**). Ex: "US" | Não | - |
| address.state | string / null | Sigla do estado (UF) | Não | - |
| address.city | string / null | Cidade | Não | - |
| address.street | string / null | Logradouro | Não | - |
| address.number | string / null | Número | Não | - |
| address.neighborhood | string / null | Bairro | Não | - |
| address.additionalDetails | string / null | Complemento | Não | - |
| phones | string[] | Array com os telefones de contato. Os telefones devem ter 10 ou 11 números. | Não | Todos |
| emailsMessage | string[] | Array com os e-mails para envio de recados | Não | Todos |
| emailsFinancialMessages | string[] | Array com os e-mails para envio de avisos financeiros | Não | Todos |
| tagsId | integer[] | Array com os IDs das Tags para associar ao cliente | Não | Todos |
| extraFields | array of objects | Array de objetos de Campos Extras | Não | Todos |
| extraFields[].id | integer | ID do Campo Extra | Sim | Todos |
| extraFields[].value | string | Valor para o Campo Extra | Não | Todos |
| isNetworkingProfileVisible | boolean | Exibir perfil do cliente na área de Networking da área do cliente | Não | Conexa Coworking |
| isBlockedBookingCustomerArea | boolean | Não permite que o cliente cadastre novas reservas pela área do cliente, caso hasLoginAccess seja true | Não | Conexa Coworking |
| isAllowedBookingOutsideBusinessHours | boolean | Permite reservar fora do horário de funcionamento padrão, caso hasLoginAccess seja true | Não | Conexa Coworking |
| internetPlan | string / null | Nome do plano de internet (Disponível apenas com o módulo Mikrotik ativo) | Não | Conexa Coworking |
| businessPresentation | string / null | Breve apresentação sobre o cliente | Não | Conexa Coworking |
| offeredServicesProducts | string / null | Serviços e produtos oferecidos | Não | Conexa Coworking |
| receptionOrientations | string / null | Orientações para atendimento | Não | Conexa Coworking |
| mailingOrientations | string / null | Orientações para correspondência | Não | Conexa Coworking |
| mailingAddress | object | Objeto com o endereço para correspondências | Não | Conexa Coworking |
| mailingAddress.zipCode | string / null | CEP | Não | - |
| mailingAddress.state | string / null | Sigla do estado (UF) | Não | - |
| mailingAddress.city | string / null | Cidade | Não | - |
| mailingAddress.street | string / null | Logradouro | Não | - |
| mailingAddress.number | string / null | Número | Não | - |
| mailingAddress.neighborhood | string / null | Bairro | Não | - |
| mailingAddress.additionalDetails | string / null | Complemento | Não | - |
| mailingAddress.landmark | string / null | Ponto de referência | Não | - |
| extensionNumbers | string[] | Array com os ramais | Não | Conexa Coworking |
| defaultDueDay | integer | Dia de vencimento padrão do cliente | Não | |

#### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID do cliente criado |

**Body (raw json):**
```json
{
 "companyId": 3,
 "name": "Julius Cris",
 "tradeName": "Fake ABC",
 "pronunciation": null,
 "fieldOfActivity": "Indústria",
 "notes": "Uma empresa que produz droides de batalha, incluindo os Droidekas",
 "cellNumber": "11988997766",
 "tagsId": [
 1,
 2
 ],
 "website": "fakeabc.app",
 "hasLoginAccess": false,
 "automaticallyIssueNfse": "notIssue",
 "notesNfse": "Teste observações na NFSe",
 "taxDeductions": {
 "iss": true,
 "ir": true,
 "pis": true,
 "inss": false,
 "csll": true,
 "cofins": true
 },
 "legalPerson": {
 "cnpj": "99.557.155/0001-90",
 "foundationDate": "2020-06-12",
 "stateInscription": "4569",
 "municipalInscription": "145263"
 },
 // "naturalPerson": {
 // "cpf": "516.079.209-05",
 // "rg": "30.340.779-7",
 // "birthDate": "1977-05-01",
 // "issuingAuthority": "SSP BA",
 // "profession": "Developer",
 // "maritalStatus": "single"
 // },
 // "foreign": {
 // "document": "7700225VH (Passaporte)",
 // "birthDate": "1977-05-01",
 // "profession": "Developer"
 // },
 "address": {
 "zipCode":"13058-111", 
 "state": "SP",
 "city": "Campinas",
 "street": "Rua Alziro Arten",
 "number": "443",
 "neighborhood": "Conjunto Habitacional Parque da Floresta",
 "additionalDetails": "Sala 4, Térreo"
 },
 "phones": ["(75) 2222-5455", "(75) 3885-3344"],
 "emailsMessage" : ["admin@fakeabc.com", "crm@fakeabc.com"],
 "emailsFinancialMessages": ["financeiro@fakeabc.com", "financeiro.fakeabc@gmail.com"],
 "extraFields": [
 {
 "id": 101,
 "value": "4qw79dsaoiqw"
 }
 ],
 "isNetworkingProfileVisible": true,
 "isBlockedBookingCustomerArea": true,
 "isAllowedBookingOutsideBusinessHours": false,
 // "internetPlan": "Plano 20MB",
 "businessPresentation": "Breve apresentação da empresa",
 "offeredServicesProducts": "Serviços e produtos oferecidos",
 "receptionOrientations": "Orientações de atendimento",
 "mailingOrientations": "Orientações de correspondência",
 "mailingAddress": {
 "zipCode":"13060-008", 
 "state": "SP",
 "city": "Campinas",
 "street": "Rua Antônio Menito",
 "number": "264",
 "neighborhood": "Jardim Anchieta",
 "additionalDetails": "Bloco A1",
 "landmark" : "Em frente a Praça da Ciências"
 },
 // "extensionNumbers": []
}
```

**Exemplos de resposta:**

- **(201) Success - PJ - Conexa Recorrência** — 201 Created

Requisição do exemplo:
```json
{
 "companyId": 3,
 "name": "Empresa Fake ABC Ltda",
 "tradeName": "Fake ABC",
 "pronunciation": null,
 "fieldOfActivity": "Indústria",
 "notes": "Uma empresa que produz droides de batalha, incluindo os Droidekas",
 "cellNumber": "11988997766",
 "website": "fakeabc.app",
 "hasLoginAccess": false,
 "login": null,
 "password": null,
 "automaticallyIssueNfse": "notIssue",
 "notesNfse": "Teste observações na NFSe",
 "taxDeductions": {
 "iss": true
 },
 "legalPerson": {
 "cnpj": "99.557.155/0001-90",
 "foundationDate": "2020-06-12",
 "stateInscription": "4569",
 "municipalInscription": "145263"
 },
 "address": {
 "zipCode":"13058-111", 
 "state": "SP",
 "city": "Campinas",
 "street": "Rua Alziro Arten",
 "number": "443",
 "neighborhood": "Conjunto Habitacional Parque da Floresta",
 "additionalDetails": "Sala 4, Térreo"
 },
 "phones": ["(75) 2222-5455", "(75) 3885-3344"],
 "emailsMessage" : ["admin@fakeabc.com", "crm@fakeabc.com"],
 "emailsFinancialMessages": ["financeiro@fakeabc.com", "financeiro.fakeabc@gmail.com"]
}
```
```json
{
 "id": 114
}
```

- **(201) Success - PF - Conexa Recorrências** — 201 Created

Requisição do exemplo:
```json
{
 "companyId": 3,
 "name": "Nathan Otávio Santos",
 "tradeName": "Dr Nathanzinho",
 "pronunciation": null,
 "fieldOfActivity": "Medicina",
 "notes": "Ortopedista",
 "cellNumber": "(71) 98748-7386",
 "website": "nathanmedico.com",
 "hasLoginAccess": true,
 "login": "nathanzinho",
 "password": "ePpg1g1bXXH0urkU#%",
 "automaticallyIssueNfse": "notIssue",
 "notesNfse": "Teste observações na NFSe",
 "taxDeductions": {
 "iss": false
 },
 "naturalPerson": {
 "cpf": "516.079.209-05",
 "rg": "30.340.779-7",
 "birthDate": "1977-05-01",
 "issuingAuthority": "SSP BA",
 "profession": "Developer",
 "maritalStatus": "single"
 },
 "address": {
 "zipCode":"41603-470", 
 "state": "BA",
 "city": "Salvador",
 "street": "Rua Engenheira Magnólia Teixeira",
 "number": "469",
 "neighborhood": "Praia do Flamengo",
 "additionalDetails": ""
 },
 "phones": ["(71) 3926-8956"],
 "emailsMessage" : ["nathanzinho@medico.com"],
 "emailsFinancialMessages": ["nathanzinho@medico.com", "nathanzinho@medico.com"]
}
```
```json
{
 "id": 116
}
```

- **(201) Success - Estrangeiro - Conexa Recorrência** — 201 Created

Requisição do exemplo:
```json
{
 "companyId": 3,
 "name": "Michael M Kingston",
 "tradeName": "Michael",
 "pronunciation": null,
 "cellNumber": "818-430-4849",
 "hasLoginAccess": false,
 "automaticallyIssueNfse": "notIssue",
 "notesNfse": "Teste observações na NFSe",
 "taxDeductions": {
 "iss": false
 },
 "foreign": {
 "document": "7700225VH (Passaporte)",
 "birthDate": "1977-05-01",
 "profession": "Developer"
 },
 "address": {
 "zipCode":"91505",
 "countryCode":"US",
 "city":"Burbank",
 "state":"California",
 "street":"Liberty Avenue",
 "number":"1967",
 "neighborhood":"Downtown",
 "additionalDetails":"3rd floor"
 },
 "phones": ["(75) 2222-5455", "(75) 3885-3344"],
 "emailsMessage" : ["michael@mike.com"],
 "emailsFinancialMessages": ["michael@mike.com"]
}
```
```json
{
 "id": 118
}
```

- **(201) Success - PJ - Conexa Coworking** — 201 Created

Requisição do exemplo:
```json
{
 "companyId": 3,
 "name": "Empresa Fake ABC Ltda",
 "tradeName": "Fake ABC",
 "pronunciation": null,
 "fieldOfActivity": "Indústria",
 "notes": "Uma empresa que produz droides de batalha, incluindo os Droidekas",
 "cellNumber": "11988997766",
 "website": "fakeabc.app",
 "hasLoginAccess": false,
 "login": null,
 "password": null,
 "automaticallyIssueNfse": "notIssue",
 "notesNfse": "Teste observações na NFSe",
 "taxDeductions": {
 "iss": true
 },
 "legalPerson": {
 "cnpj": "99.557.155/0001-90",
 "foundationDate": "2020-06-12",
 "stateInscription": "4569",
 "municipalInscription": "145263"
 },
 "address": {
 "zipCode":"13058-111", 
 "state": "SP",
 "city": "Campinas",
 "street": "Rua Alziro Arten",
 "number": "443",
 "neighborhood": "Conjunto Habitacional Parque da Floresta",
 "additionalDetails": "Sala 4, Térreo"
 },
 "phones": ["(75) 2222-5455", "(75) 3885-3344"],
 "emailsMessage" : ["admin@fakeabc.com", "crm@fakeabc.com"],
 "emailsFinancialMessages": ["financeiro@fakeabc.com", "financeiro.fakeabc@gmail.com"],
 "isNetworkingProfileVisible": true,
 "isBlockedBookingCustomerArea": true,
 "isAllowedBookingOutsideBusinessHours": false,
 "internetPlan": "Plano 20MB",
 "businessPresentation": "Breve apresentação da empresa",
 "offeredServicesProducts": "Serviços e produtos oferecidos",
 "receptionOrientations": "Orientações de atendimento",
 "mailingOrientations": "Orientações de correspondência",
 "mailingAddress": {
 "zipCode":"13060-008", 
 "state": "SP",
 "city": "Campinas",
 "street": "Rua Antônio Menito",
 "number": "264",
 "neighborhood": "Jardim Anchieta",
 "additionalDetails": "Bloco A1",
 "landmark" : "Em frente a Praça da Ciências"
 },
 "extensionNumbers": []
}
```
```json
{
 "id": 592
}
```

- **(201) Success - PJ - Conexa Coworking - Retenção de Impostos Federais** — 201 Created

Requisição do exemplo: igual ao exemplo "(201) Success - PJ - Conexa Coworking", sem `login`/`password` e com `taxDeductions`:
```json
{
 "taxDeductions": {
 "ir": true,
 "pis": true,
 "inss": true,
 "csll": true,
 "cofins": true
 }
}
```
```json
{
 "id": 622
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: igual ao exemplo "(201) Success - PJ - Conexa Coworking", com estas diferenças: `"companyId": "3"` (string), `"isForeign": false` adicionado após `tradeName`, e `legalPerson` como:
```json
{
 "legalPerson": {
 "cnpj": 99557155000190,
 "foundationDate": "2020-06-32",
 "stateInscription": "4569",
 "municipalInscription": "145263"
 }
}
```
```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "isForeign",
 "messages": [
 "Failed to set or not exists \"isForeign\" field"
 ]
 },
 {
 "field": "legalPerson.cnpj",
 "messages": [
 "CNPJ must be string"
 ]
 },
 {
 "field": "legalPerson.foundationDate",
 "messages": [
 "The format of Foundation Date is invalid"
 ]
 },
 {
 "field": "companyId",
 "messages": [
 "CompanyId must be integer"
 ]
 }
 ]
}
```

- **(400) Field validation error - Retenção de Impostos Federais não habilitado na unidade** — 400 Bad Request

Requisição do exemplo:
```json
{
 "companyId": 3,
 "name": "Empresa Fake ABC Ltda",
 "taxDeductions": {
 "ir": true,
 "pis": true,
 "inss": true,
 "csll": true,
 "cofins": true
 }
}
```
```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "taxDeductions.ir",
 "messages": [
 "The IR Federal Tax is not available for the customer's company"
 ]
 },
 {
 "field": "taxDeductions.pis",
 "messages": [
 "The PIS Federal Tax is not available for the customer's company"
 ]
 },
 {
 "field": "taxDeductions.inss",
 "messages": [
 "The INSS Federal Tax is not available for the customer's company"
 ]
 },
 {
 "field": "taxDeductions.csll",
 "messages": [
 "The CSLL Federal Tax is not available for the customer's company"
 ]
 },
 {
 "field": "taxDeductions.cofins",
 "messages": [
 "The COFINS Federal Tax is not available for the customer's company"
 ]
 }
 ]
}
```

- **(401) Unauthorized** — 401 Unauthorized

Requisição do exemplo: mesmo corpo do exemplo "(201) Success - PJ - Conexa Coworking".
```json
{
 "message": "Authentication required"
}
```

- **(403) Not authorized** — 403 Forbidden

Requisição do exemplo: mesmo corpo do exemplo "(201) Success - PJ - Conexa Coworking".
```json
{
 "message": "You are not authorized to perform this action."
}
```

- **(404) Company Not Found** — 404 Not Found

Requisição do exemplo: mesmo corpo do exemplo "(201) Success - PJ - Conexa Coworking".
```json
{
 "message": "This CompanyId does not exist or you have no permission to access it."
}
```

- **(422) Unable to process** — 422 Unprocessable Entity

Requisição do exemplo: igual ao exemplo "(201) Success - PJ - Conexa Coworking", mas enviando ao mesmo tempo `naturalPerson`, `legalPerson` e `foreign`:
```json
{
 "naturalPerson": {
 "cpf": "516.079.209-05",
 "rg": "30.340.779-7",
 "birthDate": "1977-05-01",
 "issuingAuthority": "SSP BA",
 "profession": "Developer",
 "maritalStatus": "single"
 },
 "legalPerson": {
 "cnpj": "99.557.155/0001-90",
 "foundationDate": "2020-06-12",
 "stateInscription": "4569",
 "municipalInscription": "145263"
 },
 "foreign": {
 "document": "7700225VH (Passaporte)",
 "birthDate": "1977-05-01",
 "profession": "Developer"
 }
}
```
```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "CUSTOMER_01",
 "message": "The customer cannot belong to more than one group, they can only be an natural or legal person or foreigner."
 }
 ]
}
```

- **(500) Internal error** — 500 Internal Server Error

Requisição do exemplo: igual ao exemplo "(201) Success - PJ - Conexa Coworking", com `"taxDeductions": { "iss": false }`.
```json
{
 "message": "Something went wrong, but don't worry, our developers are fighting the computer in an epic battle."
}
```

### GET /customer/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/customer/:id`

Recuperação dos dados dos clientes. Abaixo exibimos uma tabela do que será retornado dado o tipo de versão do software Conexa.

#### Response:

| **Index** | **Type** | **Description** | **Conexa's Product** |
|---|---|---|---|
| customerId | integer | ID do cliente | Todos |
| companyId | integer | ID da unidade | Todos |
| name | string | Nome do cliente | Todos |
| tradeName | string | Nome fantasia | Todos |
| firstName | string | Primeiro nome do cliente | Todos |
| pronunciation | string | Pronúncia | Todos |
| fieldOfActivity | string | Ramo de atividade | Todos |
| notes | string | Observações | Todos |
| cellNumber | string | Celular | Todos |
| website | string | Site | Todos |
| hasLoginAccess | boolean | Tem acesso a área do cliente | Todos |
| login | string | Login da área do cliente | Todos |
| automaticallyIssueNfse | string | Configuração automática da emissão de NFS-e. Podendo ser: **whenGeneratingBilling**, **afterPaymentBilling**, **notIssue** | Todos |
| notesNfse | string | Observações da NFS-e | Todos |
| taxDeductions | object | Retenção de Imposto Municipal e Federal | Todos |
| taxDeductions.iss | boolean | Flag se retém ISS (Imposto Municipal) | - |
| taxDeductions.ir | boolean | Flag se retém IR (Imposto Federal) | - |
| taxDeductions.pis | boolean | Flag se retém PIS (Imposto Federal) | - |
| taxDeductions.inss | boolean | Flag se retém INSS (Imposto Federal) | - |
| taxDeductions.csll | boolean | Flag se retém CSLL (Imposto Federal) | - |
| taxDeductions.cofins | boolean | Flag se retém COFINS (Imposto Federal) | - |
| isJuridicalPerson | boolean | Flag se é uma pessoa jurídica | Todos |
| isForeign | boolean | Flag se pessoa estrangeira | Todos |
| naturalPerson | object | Objeto com os dados referentes a um cliente **Pessoa Física** | Todos |
| naturalPerson.cpf | string | CPF | - |
| naturalPerson.rg | string | RG | - |
| naturalPerson.birthDate | date | Data de aniversário. Formato: **yyyy-MM-dd** | - |
| naturalPerson.issuingAuthority | string | Órgão expedidor | - |
| naturalPerson.maritalStatus | string | O estado civil do cliente, podendo ser: "**married**", "**single**", "**divorced**", "**widowed**" ou "**not informed**" | - |
| naturalPerson.profession | string | Profissão | - |
| legalPerson | object | Objeto com os dados referentes a um cliente **Pessoa Jurídica** | Todos |
| legalPerson.cnpj | string | CNPJ | - |
| legalPerson.foundationDate | date | Data de fundação. Formato: **yyyy-MM-dd** | - |
| legalPerson.stateInscription | string | Inscrição estadual | - |
| legalPerson.municipalInscription | string | Inscrição municipal | - |
| origin | string / null | Origem do cadastro, podendo ser: **API**, **ONLINE_CONTRACTING**, **IMPORT**, **PUBLIC_REGISTRATION** ou **BROKER**. Retorna **null** quando a origem não estiver registrada | Todos |
| foreign | object | Objeto com os dados de estrangeiro | Todos |
| foreign.document | string | Número do documento de identificação estrangeiro | - |
| foreign.birthDate | date | Data de aniversário. Formato: **yyyy-MM-dd** | - |
| foreign.profession | string | Profissão | - |
| address | object | Objeto com o endereço do cliente | Todos |
| address.zipCode | string | CEP | - |
| address.country | string | País de origem (apenas se for **estrangeiro**) | - |
| address.state | object | Informações do estado | - |
| address.state.id | integer | ID do estado | - |
| address.state.name | string | Nome do estado | - |
| address.state.abbreviation | string | UF do estado | - |
| address.city | string | Cidade | - |
| address.street | string | Logradouro | - |
| address.number | string | Número | - |
| address.neighborhood | string | Bairro | - |
| address.additionalDetails | string | Complemento | - |
| phones | string[] | Array com os telefones de contato | Todos |
| emailsMessage | string[] | Array com os e-mails para envio de recados | Todos |
| emailsFinancialMessages | string[] | Array com os e-mails para envio de avisos financeiros | Todos |
| tagsId | integer[] | Array com os IDs das Tags associadas | Todos |
| isBlocked | boolean | Está bloqueado ou não | Todos |
| isActive | boolean | Está ativa ou não | Todos |
| extraFields | array of objects | Array de objetos com os campos extras do cliente | Todos |
| extraFields.id | integer | ID do campo extra | - |
| extraFields.name | string | Nome do campo extra | - |
| extraFields.value | string | Valor do campo extra | - |
| createdAt | string | Data de cadastro. Formato W3C: (**Y-m-d\TH:i:sP**) | Todos |
| defaultDueDay | integer | Dia de vencimento padrão do cliente | Todos |
| isNetworkingProfileVisible | boolean | Exibe perfil do cliente na área de Networking da área do cliente? | Conexa Coworking |
| isBlockedBookingCustomerArea | boolean | Não permite que o cliente cadastre novas reservas pela área do cliente, caso hasLoginAccess seja true? | Conexa Coworking |
| isAllowedBookingOutsideBusinessHours | boolean | Permite reservar fora do horário de funcionamento padrão, caso hasLoginAccess seja true? | Conexa Coworking |
| internetPlan | string | Nome do plano de internet (Disponível apenas com o módulo Mikrotik ativo) | Conexa Coworking |
| businessPresentation | string | Breve apresentação sobre o cliente | Conexa Coworking |
| offeredServicesProducts | string | Serviços e produtos oferecidos | Conexa Coworking |
| receptionOrientations | string | Orientações para atendimento | Conexa Coworking |
| mailingOrientations | string | Orientações para correspondência | Conexa Coworking |
| mailingAddress | object | Objeto com o endereço para correspondências | Conexa Coworking |
| mailingAddress.zipCode | string | CEP | - |
| mailingAddress.state | object | Informações do estado | - |
| mailingAddress.state.id | integer | ID do estado | - |
| mailingAddress.state.name | string | Nome do estado | - |
| mailingAddress.state.abbreviation | string | UF do estado | - |
| mailingAddress.city | string | Cidade | - |
| mailingAddress.street | string | Logradouro | - |
| mailingAddress.number | string | Número | - |
| mailingAddress.neighborhood | string | Bairro | - |
| mailingAddress.additionalDetails | string | Complemento | - |
| mailingAddress.landmark | string | Ponto de referência | - |
| extensionNumbers | string[] | Array com os ramais (depende de configuração) | Conexa Coworking |
| dedicatedPhones | array of objects | Array de objetos com os telefones exclusivos (depende de configuração) | Conexa Coworking |
| dedicatedPhones.id | integer | ID do telefone exclusivo vinculado | - |
| dedicatedPhones.phone | string | Telefone exclusivo vinculado | - |
| mailboxes | string[] | Array com as caixas postais (depende de configuração) | Conexa Coworking |

**Path variables:**

| chave | exemplo | descrição |
|---|---|---|
| id | 541 | |

**Exemplos de resposta:**

- **(200) Success - PJ - Conexa Recorrências** — 200 OK

Requisição do exemplo: `http://localhost/cliente/index.php/api/v2/customer/:id` (`id` = 127)
```json
{
 "address": {
 "additionalDetails": "Sala 4, Térreo",
 "city": "Campinas",
 "neighborhood": "Conjunto Habitacional Parque da Floresta",
 "number": "443",
 "state": {
 "id": 26,
 "name": "São Paulo",
 "abbreviation": "SP"
 },
 "street": "Rua Alziro Arten",
 "zipCode": "13058-111"
 },
 "automaticallyIssueNfse": null,
 "cellNumber": "11988997766",
 "companyId": 3,
 "createdAt": "2023-05-29T17:33:22-03:00",
 "customerId": 127,
 "emails": null,
 "emailsFinancialMessages": [
 "financeiro@fakeabc.com",
 " financeiro.fakeabc@gmail.com"
 ],
 "emailsMessage": [
 "admin@fakeabc.com",
 "crm@fakeabc.com"
 ],
 "extraFields": [
 {
 "id": 1,
 "name": "UTM",
 "value": "Instagram"
 },
 {
 "id": 2,
 "name": "External ID",
 "value": "1001"
 }
 ],
 "fieldOfActivity": "Indústria",
 "defaultDueDay": 10,
 "firstName": "Fake",
 "hasLoginAccess": null,
 "isActive": true,
 "isBlocked": false,
 "isForeign": false,
 "isJuridicalPerson": true,
 "legalPerson": {
 "cnpj": "99.557.155/0001-90",
 "foundationDate": "2020-06-12",
 "municipalInscription": "145263",
 "stateInscription": "4569"
 },
 "login": null,
 "name": "Empresa Fake ABC Ltda",
 "notes": "Uma empresa que produz droides de batalha, incluindo os Droidekas",
 "notesNfse": null,
 "phones": [
 "7522225455",
 "7538853344"
 ],
 "pronunciation": null,
 "tagsId": [
 3
 ],
 "taxDeductions": {
 "iss": false
 },
 "tradeName": "Fake ABC",
 "website": "fakeabc.app",
 "origin": "API"
}
```

- **(200) Success - PF - Conexa Recorrências** — 200 OK (exemplo com `id` = 128)
```json
{
 "address": {
 "additionalDetails": null,
 "city": "Salvador",
 "neighborhood": "Praia do Flamengo",
 "number": "469",
 "state": {
 "id": 5,
 "name": "Bahia",
 "abbreviation": "BA"
 },
 "street": "Rua Engenheira Magnólia Teixeira",
 "zipCode": "41603-470"
 },
 "automaticallyIssueNfse": null,
 "cellNumber": "71987487386",
 "companyId": 3,
 "createdAt": "2023-05-29T17:43:10-03:00",
 "customerId": 128,
 "emails": null,
 "emailsFinancialMessages": [
 "nathanzinho@medico.com",
 " nathanzinho@medico.com"
 ],
 "emailsMessage": [
 "nathanzinho@medico.com"
 ],
 "extraFields": [
 {
 "id": 1,
 "name": "UTM",
 "value": "Instagram"
 },
 {
 "id": 2,
 "name": "External ID",
 "value": "1001"
 }
 ],
 "fieldOfActivity": "Medicina",
 "defaultDueDay": 10,
 "firstName": "Dr",
 "hasLoginAccess": null,
 "isActive": true,
 "isBlocked": false,
 "isForeign": false,
 "isJuridicalPerson": false,
 "login": "nathanzinho",
 "name": "Nathan Otávio Santos",
 "naturalPerson": {
 "birthDate": "1977-05-01",
 "cpf": "516.079.209-05",
 "issuingAuthority": "SSP BA",
 "maritalStatus": "single",
 "profession": "Developer",
 "rg": "303407797"
 },
 "notes": "Ortopedista",
 "notesNfse": null,
 "phones": [
 "7139268956"
 ],
 "pronunciation": null,
 "tagsId": [
 3
 ],
 "taxDeductions": {
 "iss": false
 },
 "tradeName": "Dr Nathanzinho",
 "website": "nathanmedico.com",
 "origin": "ONLINE_CONTRACTING"
}
```

- **(200) Success - Estrangeiro - Conexa Recorrências** — 200 OK (exemplo com `id` = 129)
```json
{
 "address": {
 "additionalDetails": "3rd floor",
 "city": "Burbank",
 "country": "United States",
 "neighborhood": "Downtown",
 "number": "1967",
 "state": "California",
 "street": "Liberty Avenue",
 "zipCode": null
 },
 "automaticallyIssueNfse": null,
 "cellNumber": "8184304849",
 "companyId": 3,
 "createdAt": "2023-05-29T17:44:33-03:00",
 "customerId": 129,
 "emails": null,
 "emailsFinancialMessages": [
 "michael@mike.com"
 ],
 "emailsMessage": [
 "michael@mike.com"
 ],
 "extraFields": [
 {
 "id": 1,
 "name": "UTM",
 "value": "Instagram"
 },
 {
 "id": 2,
 "name": "External ID",
 "value": "1001"
 }
 ],
 "fieldOfActivity": null,
 "defaultDueDay": 10,
 "firstName": "Michael",
 "foreign": {
 "birthDate": "1977-05-01",
 "document": "7700225VH (Passaporte)",
 "profession": "Developer"
 },
 "hasLoginAccess": null,
 "isActive": true,
 "isBlocked": false,
 "isForeign": true,
 "isJuridicalPerson": null,
 "login": null,
 "name": "Michael M Kingston",
 "notes": null,
 "notesNfse": null,
 "phones": [
 "7522225455",
 "7538853344"
 ],
 "pronunciation": null,
 "tagsId": [
 3
 ],
 "taxDeductions": {
 "iss": false
 },
 "tradeName": "Michael",
 "website": null,
 "origin": null
}
```

- **(200) Success - PJ - Conexa Coworking** — 200 OK (exemplo com `id` = 723)
```json
{
 "address": {
 "additionalDetails": "Sala 4, Térreo",
 "city": "Campinas",
 "neighborhood": "Conjunto Habitacional Parque da Floresta",
 "number": "443",
 "state": {
 "id": 26,
 "name": "São Paulo",
 "abbreviation": "SP"
 },
 "street": "Rua Alziro Arten",
 "zipCode": "13058-111"
 },
 "automaticallyIssueNfse": null,
 "businessPresentation": "Breve apresentação da empresa",
 "cellNumber": "11988997766",
 "companyId": 6,
 "createdAt": "2023-05-29T17:49:18-03:00",
 "customerId": 723,
 "dedicatedPhones": [
 {
 "id": 9,
 "phone": "(75) 92011-8042"
 }
 ],
 "emails": null,
 "emailsFinancialMessages": [
 "financeiro@fakeabc.com",
 " financeiro.fakeabc@gmail.com"
 ],
 "emailsMessage": [
 "admin@fakeabc.com",
 "crm@fakeabc.com"
 ],
 "extraFields": [
 {
 "id": 1,
 "name": "UTM",
 "value": "Instagram"
 },
 {
 "id": 2,
 "name": "External ID",
 "value": "1001"
 }
 ],
 "extensionNumbers": null,
 "fieldOfActivity": "Indústria",
 "defaultDueDay": 10,
 "firstName": "Fake",
 "hasLoginAccess": null,
 "internetPlan": null,
 "isActive": true,
 "isAllowedBookingOutsideBusinessHours": null,
 "isBlocked": false,
 "isBlockedBookingCustomerArea": null,
 "isForeign": false,
 "isJuridicalPerson": true,
 "isNetworkingProfileVisible": null,
 "legalPerson": {
 "cnpj": "99.557.155/0001-90",
 "foundationDate": "2020-06-12",
 "municipalInscription": "145263",
 "stateInscription": "4569"
 },
 "login": null,
 "mailboxes": null,
 "mailingAddress": {
 "additionalDetails": "Bloco A1. Ponto de referência: Em frente a Praça da Ciências",
 "city": "Campinas",
 "landmark": null,
 "neighborhood": "Jardim Anchieta",
 "number": "264",
 "state": {
 "id": 26,
 "name": "São Paulo",
 "abbreviation": "SP"
 },
 "street": "Rua Antônio Menito",
 "zipCode": "13060-008"
 },
 "mailingOrientations": "Orientações de correspondência",
 "name": "Empresa Fake ABC Ltda",
 "notes": "Uma empresa que produz droides de batalha, incluindo os Droidekas",
 "notesNfse": null,
 "offeredServicesProducts": "Serviços e produtos oferecidos",
 "phones": [
 "7522225455",
 "7538853344"
 ],
 "pronunciation": null,
 "receptionOrientations": "Orientações de atendimento",
 "tagsId": [
 3
 ],
 "taxDeductions": {
 "iss": true
 },
 "tradeName": "Fake ABC",
 "website": "fakeabc.app",
 "origin": "BROKER"
}
```

- **(200) Success - PJ - Conexa Coworking - Retém Impostos Federais** — 200 OK (exemplo com `id` = 622)
```json
{
 "address": {
 "additionalDetails": "Sala 4, Térreo",
 "city": "Campinas",
 "neighborhood": "Conjunto Habitacional Parque da Floresta",
 "number": "443",
 "state": {
 "id": 26,
 "name": "São Paulo",
 "abbreviation": "SP"
 },
 "street": "Rua Alziro Arten",
 "zipCode": "13058-111"
 },
 "automaticallyIssueNfse": "notIssue",
 "businessPresentation": "Breve apresentação da empresa",
 "cellNumber": "11988997766",
 "companyId": 3,
 "createdAt": "2024-10-01T08:52:43-03:00",
 "customerId": 622,
 "dedicatedPhones": null,
 "emailsFinancialMessages": [
 "financeiro@fakeabc.com",
 " financeiro.fakeabc@gmail.com"
 ],
 "emailsMessage": [
 "admin@fakeabc.com",
 "crm@fakeabc.com"
 ],
 "extraFields": [
 {
 "id": 1,
 "name": "UTM",
 "value": "Instagram"
 },
 {
 "id": 2,
 "name": "External ID",
 "value": "1001"
 }
 ],
 "extensionNumbers": null,
 "fieldOfActivity": "Indústria",
 "defaultDueDay": 10,
 "firstName": "Fake",
 "hasIssRetention": false,
 "hasLoginAccess": false,
 "internetPlan": "default",
 "isActive": true,
 "isAllowedBookingOutsideBusinessHours": false,
 "isBlocked": false,
 "isBlockedBookingCustomerArea": false,
 "isForeign": false,
 "isJuridicalPerson": true,
 "isNetworkingProfileVisible": true,
 "legalPerson": {
 "cnpj": "99.557.155/0001-90",
 "foundationDate": "2020-06-12",
 "municipalInscription": "145263",
 "stateInscription": "4569"
 },
 "login": null,
 "mailboxes": null,
 "mailingAddress": {
 "additionalDetails": "Bloco A1",
 "city": "Campinas",
 "landmark": "Em frente a Praça da Ciências",
 "neighborhood": "Jardim Anchieta",
 "number": "264",
 "state": {
 "id": 26,
 "name": "São Paulo",
 "abbreviation": "SP"
 },
 "street": "Rua Antônio Menito",
 "zipCode": "13060-008"
 },
 "mailingOrientations": "Orientações de correspondência",
 "name": "Empresa Fake ABC Ltda",
 "notes": "Uma empresa que produz droides de batalha, incluindo os Droidekas",
 "notesNfse": "Teste observações na NFSe",
 "offeredServicesProducts": "Serviços e produtos oferecidos",
 "phones": [
 "7522225455",
 "7538853344"
 ],
 "pronunciation": null,
 "receptionOrientations": "Orientações de atendimento",
 "tagsId": [
 3
 ],
 "taxDeductions": {
 "cofins": true,
 "csll": false,
 "inss": false,
 "ir": true,
 "iss": false,
 "pis": true
 },
 "tradeName": "Fake ABC",
 "website": "fakeabc.app",
 "origin": "PUBLIC_REGISTRATION"
}
```

- **(403) Unauthorized** — 403 Forbidden (exemplo com `id` = 546)
```json
{
 "message": "You are not authorized to perform this action."
}
```

- **(403) Unauthorized** — 401 Unauthorized (exemplo com `id` = 546; o nome do exemplo diz 403, mas o código salvo é 401)
```json
{
 "message": "You don't have permission to access this Customer"
}
```

- **(404) Not found** — 404 Not Found (exemplo com `id` = 546)
```json
{
 "message": "This Customer does not exist or you have no permission to access it."
}
```

### PATCH /customer/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/customer/:id`

Edição de uma ou n informações de um cliente no sistema Conexa.

#### Body:

| **Index** | **Type** | **Description** | **Conexa's Product** |
|---|---|---|---|
| companyId | integer | Id da unidade | Todos |
| name | string | Nome do cliente | Todos |
| tradeName | string | Nome fantasia | Todos |
| pronunciation | string | Pronúncia | Todos |
| fieldOfActivity | string | Ramo de atividade | Todos |
| notes | string | Observações | Todos |
| cellNumber | string | Celular | Todos |
| phones | string[] | Array com os telefones de contato. Os telefones devem ter 10 ou 11 números. | Todos |
| website | string | Site | Todos |
| hasLoginAccess | boolean | Tem acesso a área do cliente | Todos |
| login | string | Login da área do cliente | Todos |
| password | string | Senha da área do cliente | Todos |
| automaticallyIssueNfse | string | Emitir NFS-e automaticamente (depende de configuração). A opção deve ser uma das seguintes: **whenGeneratingBilling**, **afterPaymentBilling**, **notIssue** | Todos |
| notesNfse | string | Observações da NFS-e (depende de configuração) | Todos |
| taxDeductions | object | Retenção de Imposto Municipal e Federal | Todos |
| taxDeductions.iss | boolean | Retém ISS (Imposto Municipal) | - |
| taxDeductions.ir | boolean | Retém IR (Imposto Federal) | - |
| taxDeductions.pis | boolean | Retém PIS (Imposto Federal) | - |
| taxDeductions.inss | boolean | Retém INSS (Imposto Federal) | - |
| taxDeductions.csll | boolean | Retém CSLL (Imposto Federal) | - |
| taxDeductions.cofins | boolean | Retém COFINS (Imposto Federal) | - |
| naturalPerson | object | Objeto com os dados referentes a um cliente **Pessoa Física** | Todos |
| naturalPerson.cpf | string | CPF | - |
| naturalPerson.rg | string | RG | - |
| naturalPerson.birthDate | date | Data de aniversário. Formato: **yyyy-MM-dd** | - |
| naturalPerson.issuingAuthority | string | Órgão expedidor | - |
| naturalPerson.profession | string | Profissão | - |
| naturalPerson.maritalStatus | string | O estado civil do cliente, sendo: "**married**", "**single**", "**divorced**", "**widowed**" ou "**not informed**" | - |
| legalPerson | object | Objeto com os dados referentes a um cliente **Pessoa Jurídica** | Todos |
| legalPerson.cnpj | string | CNPJ | - |
| legalPerson.foundationDate | date | Data de fundação. Formato: **yyyy-MM-dd** | - |
| legalPerson.stateInscription | string | Inscrição estadual | - |
| legalPerson.municipalInscription | string | Inscrição municipal | - |
| foreign | object | Objeto com os dados de estrangeiro | Todos |
| foreign.document | string | Número do documento de identificação estrangeiro | - |
| foreign.birthDate | date | Data de aniversário. Formato: **yyyy-MM-dd** | - |
| foreign.profession | string | Profissão | - |
| address | object | Objeto com o endereço do cliente | Todos |
| address.zipCode | string | CEP | - |
| address.country | string | País de origem (apenas se for **estrangeiro**) | - |
| address.state | string | Sigla do estado (UF) | - |
| address.city | string | Cidade | - |
| address.street | string | Logradouro | - |
| address.number | string | Número | - |
| address.neighborhood | string | Bairro | - |
| address.additionalDetails | string | Complemento | - |
| emailsMessage | string[] | Array com os e-mails para envio de recados | Todos |
| emailsFinancialMessages | string[] | Array com os e-mails para envio de avisos financeiros | Todos |
| tagsId | integer[] | Array com os IDs das Tags para associar ao cliente | Todos |
| extraFields | array of objects | Array de objetos de Campos Extras | Não |
| extraFields[].id | integer | ID do Campo Extra | Sim |
| extraFields[].value | string | Valor para o Campo Extra | Não |
| isNetworkingProfileVisible | boolean | Exibir perfil do cliente na área de Networking da área do cliente | Conexa Coworking |
| isBlockedBookingCustomerArea | boolean | Não permite que o cliente cadastre novas reservas pela área do cliente, caso hasLoginAccess seja true | Conexa Coworking |
| isAllowedBookingOutsideBusinessHours | boolean | Permite reservar fora do horário de funcionamento padrão, caso hasLoginAccess seja true | Conexa Coworking |
| internetPlan | string | Nome do plano de internet (Disponível apenas com o módulo Mikrotik ativo) | Conexa Coworking |
| businessPresentation | string | Breve apresentação sobre o cliente | Conexa Coworking |
| offeredServicesProducts | string | Serviços e produtos oferecidos | Conexa Coworking |
| receptionOrientations | string | Orientações para atendimento | Conexa Coworking |
| mailingOrientations | string | Orientações para correspondência | Conexa Coworking |
| mailingAddress | object | Objeto com o endereço para correspondências | Conexa Coworking |
| mailingAddress.zipCode | string | CEP | - |
| mailingAddress.state | string | Sigla do estado (UF) | - |
| mailingAddress.city | string | Cidade | - |
| mailingAddress.street | string | Logradouro | - |
| mailingAddress.number | string | Número | - |
| mailingAddress.neighborhood | string | Bairro | - |
| mailingAddress.additionalDetails | string | Complemento | - |
| mailingAddress.landmark | string | Ponto de referência | - |
| extensionNumbers | string[] | Array com os ramais | Conexa Coworking |
| defaultDueDay | integer | Dia de vencimento padrão do cliente |  |

#### Response:

Mesmo modelo de dados retornado em GET /customer/:id

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 661 | |

**Body (raw, json)**

```json
{
 "companyId": 3,
 "name": "Empresa Fake ABC Ltda",
 "tradeName": "Fake ABC",
 "pronunciation": null,
 "fieldOfActivity": "Indústria",
 "notes": "Uma empresa que produz droides de batalha, incluindo os Droidekas",
 "cellNumber": "11988997766",
 "phones": ["(11) 2222-2222", "(75) 4444-5555"],
 "website": "fakeabc.app",
 "hasLoginAccess": true,
 "login": "clienteteste",
 "password": "<senha>",
 "automaticallyIssueNfse": "notIssue",
 "notesNfse": "Teste observações na NFSe",
 "taxDeductions": {
 "iss": true
 // "ir": true,
 // "pis": true,
 // "inss": false,
 // "csll": true,
 // "cofins": true
 },
 "naturalPerson": {
 "cpf": "516.079.209-05",
 "rg": "30.340.779-7",
 "birthDate": "1977-05-01",
 "issuingAuthority": "SSP BA",
 "profession": "Full Stack Developer",
 "maritalStatus": "single"
 },
 /*"legalPerson": {
 "cnpj": "99.557.155/0001-90",
 "foundationDate": "1980-01-02",
 "stateInscription": "4569",
 "municipalInscription": "145263"
 },*/
 /*"foreign": {
 "document": "7700225VH (Passaporte)",
 "birthDate": "1977-05-01",
 "profession": "Full Stack Developer"
 },*/
 "address": {
 "zipCode":"13058-111", 
 //"country": "United States",
 "state": "SP",
 "city": "São Paulo",
 "street": "Rua ABC",
 "number": "432",
 "neighborhood": "Conjunto Habitacional Parque da Floresta 4",
 "additionalDetails": "Sala 4, Térreo 1"
 },
 "emailsMessage" : ["testfghje@gmail.com", "testoiuygfe5@gmail.com"],
 "emailsFinancialMessages": ["financeiro@fakeabc.com", "financeiro.fakeabc@gmail.com"],
 "tagsId": [1],
 "extraFields": [
 {
 "id": 101,
 "value": "1234"
 },
 {
 "id": 1,
 "value": "Salvador"
 }
 ],
 "isNetworkingProfileVisible": true,
 "isBlockedBookingCustomerArea": true,
 "isAllowedBookingOutsideBusinessHours": false,
 "internetPlan": "Plano 20MB",
 "businessPresentation": "Breve apresentação da empresa",
 "offeredServicesProducts": "Serviços e produtos oferecidos",
 "receptionOrientations": "Orientações de atendimento",
 "mailingOrientations": "",
 "mailingAddress": {
 "zipCode":"13060-008", 
 "state": "SP",
 "city": "São Paulo",
 "street": "Rua xyz 5",
 "number": "24",
 "neighborhood": "Jardim Anchieta 2",
 "additionalDetails": "Bloco A1 3",
 "landmark" : "Em frente a Praça da Ciências"
 },
 "extensionNumbers": ["7598698525"]
}
```

**Exemplos de resposta:**

- **(200) Success - Conexa Recorrência com todos os campos** — 200 OK

Requisição do exemplo: `PATCH .../customer/:id` com id = 32. Body igual ao principal até `emailsFinancialMessages`, sem os campos `automaticallyIssueNfse`, `notesNfse`, `taxDeductions`, `tagsId`, `extraFields` e os campos de Coworking (o objeto `address` também não tem a linha comentada `country`).

```json
{
 "address": {
 "additionalDetails": "Sala 4, Térreo 1",
 "city": "Sao Paulo",
 "neighborhood": "Conjunto Habitacional Parque da Floresta 4",
 "number": "432",
 "state": {
 "id": 26,
 "name": "São Paulo",
 "abbreviation": "SP"
 },
 "street": "Rua ABC",
 "zipCode": "13058-111"
 },
 "cellNumber": "11988997766",
 "companyId": 3,
 "createdAt": "2024-04-22T08:48:36-03:00",
 "customerId": 32,
 "emailsFinancialMessages": [
 "financeiro@fakeabc.com",
 "financeiro.fakeabc@gmail.com"
 ],
 "emailsMessage": [
 "testfghje@gmail.com",
 "testoiuygfe5@gmail.com"
 ],
 "fieldOfActivity": "Indústria",
 "firstName": "Fake",
 "hasLoginAccess": true,
 "isActive": true,
 "isBlocked": false,
 "isForeign": false,
 "isJuridicalPerson": false,
 "login": "clienteteste",
 "name": "Empresa Fake ABC Ltda",
 "naturalPerson": {
 "birthDate": "1977-05-01",
 "cpf": "51607920905",
 "issuingAuthority": "SSP BA",
 "maritalStatus": "single",
 "profession": "Full Stack Developer",
 "rg": "303407797"
 },
 "notes": "Uma empresa que produz droides de batalha, incluindo os Droidekas",
 "phones": [
 "1122222222",
 "7544445555"
 ],
 "pronunciation": null,
 "taxDeductions": {
 "iss": false
 },
 "tradeName": "Fake ABC",
 "website": "fakeabc.app"
}
```

- **(200) Success - Conexa Recorrência alterando CNPJ** — 200 OK

Requisição do exemplo: id = 32

```json
{
 "legalPerson": {
 "cnpj": "76.851.604/0001-03"
 }
}
```

```json
{
 "address": {
 "additionalDetails": "Sala 4, Térreo 1",
 "city": "Sao Paulo",
 "neighborhood": "Conjunto Habitacional Parque da Floresta 4",
 "number": "432",
 "state": {
 "id": 26,
 "name": "São Paulo",
 "abbreviation": "SP"
 },
 "street": "Rua ABC",
 "zipCode": "13058-111"
 },
 "cellNumber": "11988997766",
 "companyId": 3,
 "createdAt": "2024-04-22T08:48:36-03:00",
 "customerId": 32,
 "emailsFinancialMessages": [
 "financeiro@fakeabc.com",
 " financeiro.fakeabc@gmail.com"
 ],
 "emailsMessage": [
 "testfghje@gmail.com",
 "testoiuygfe5@gmail.com"
 ],
 "fieldOfActivity": "Indústria",
 "firstName": "Fake",
 "hasLoginAccess": true,
 "isActive": true,
 "isBlocked": false,
 "isForeign": false,
 "isJuridicalPerson": true,
 "legalPerson": {
 "cnpj": "76851604000103",
 "foundationDate": "1980-01-02",
 "municipalInscription": "145263",
 "stateInscription": "4569"
 },
 "login": "clienteteste",
 "name": "Empresa Fake ABC Ltda",
 "notes": "Uma empresa que produz droides de batalha, incluindo os Droidekas",
 "phones": [
 "1122222222",
 "7544445555"
 ],
 "pronunciation": null,
 "taxDeductions": {
 "iss": true
 },
 "tradeName": "Fake ABC",
 "website": "fakeabc.app"
}
```

- **(200) Success - Conexa Coworking com todos os campos** — 200 OK

Requisição do exemplo: id = 614

```json
{
 "companyId": 3,
 "name": "Empresa Fake ABC UP Ltda",
 "tradeName": "Fake ABC UP",
 "pronunciation": "Feiqui abêcê ãmpi",
 "fieldOfActivity": "Varejo",
 "notes": "Uma empresa que vende droides de batalha, incluindo os Droidekas",
 "cellNumber": "11988997766",
 "website": "venda.fakeabc.app",
 "hasLoginAccess": true,
 "login": "vendafakeup",
 "password": "<senha>",
 "automaticallyIssueNfse": "whenGeneratingBilling",
 "notesNfse": "Novo Teste observações na NFSe",
 "taxDeductions": {
 "iss": false
 },
 "isNetworkingProfileVisible": false,
 "isBlockedBookingCustomerArea": false,
 "isAllowedBookingOutsideBusinessHours": true,
 "internetPlan": "Plano 200MB",
 "businessPresentation": "Lorem Breve apresentação da empresa",
 "offeredServicesProducts": "Ipsum Serviços e produtos oferecidos",
 "receptionOrientations": "Dolor Orientações de atendimento",
 "mailingOrientations": "Enviar apenas para os respresentantes legais da empresa",
 "naturalPerson": {
 "cpf": "516.079.209-05",
 "rg": "30.340.779-7",
 "birthDate": "1978-06-01",
 "issuingAuthority": "Serasa BA",
 "profession": "Full Stack Developer",
 "maritalStatus": "married"
 }, 
 /* "legalPerson": {
 "cnpj": "99.557.155/0001-90",
 "foundationDate": "1980-01-02",
 "stateInscription": "4569",
 "municipalInscription": "145263"
 },
 "foreign": {
 "document": "7700225VH (Passaporte)",
 "birthDate": "1977-05-01",
 "profession": "Full Stack Developer"
 }, */
 "address": {
 "zipCode":"13058-111", 
 "state": "SP",
 "city": "São Paulo",
 "street": "Rua ABC",
 "number": "432",
 "neighborhood": "Conjunto Habitacional Parque da Floresta 4",
 "additionalDetails": "Sala 4, Térreo 1",
 //"country": "United States"
 },
 "mailingAddress": {
 "zipCode":"13060-008", 
 "state": "SP",
 "city": "São Paulo",
 "street": "Rua XYZ 5",
 "number": "24",
 "neighborhood": "Jardim Anchieta 2",
 "additionalDetails": "Bloco A1 3",
 "landmark" : "Em frente a Praça da Ciências"
 },
 "phones": ["(11) 2222-2222", "(75) 4444-5555", "75988136412"],
 "emailsMessage" : ["testfghje@gmail.com", "testoiuygfe5@gmail.com"],
 "emailsFinancialMessages": ["financeiro@fakeabc.com", "financeiro.fakeabc@gmail.com"],
 "extensionNumbers": ["2030"]
}
```

```json
{
 "address": {
 "additionalDetails": "Sala 4, Térreo 1",
 "city": "Sao Paulo",
 "neighborhood": "Conjunto Habitacional Parque da Floresta 4",
 "number": "432",
 "state": {
 "id": 26,
 "name": "São Paulo",
 "abbreviation": "SP"
 },
 "street": "Rua ABC",
 "zipCode": "13058-111"
 },
 "automaticallyIssueNfse": "whenGeneratingBilling",
 "businessPresentation": "Lorem Breve apresentação da empresa",
 "cellNumber": "11988997766",
 "companyId": 3,
 "createdAt": "2024-02-21T19:45:21-03:00",
 "customerId": 614,
 "dedicatedPhones": [
 {
 "id": 14,
 "phone": "(75) 93921-4422"
 }
 ],
 "emailsFinancialMessages": [
 "financeiro@fakeabc.com",
 "financeiro.fakeabc@gmail.com"
 ],
 "emailsMessage": [
 "testfghje@gmail.com",
 "testoiuygfe5@gmail.com"
 ],
 "extensionNumbers": [
 "2030"
 ],
 "fieldOfActivity": "Varejo",
 "firstName": "Fake",
 "hasLoginAccess": true,
 "internetPlan": "default",
 "isActive": true,
 "isAllowedBookingOutsideBusinessHours": true,
 "isBlocked": false,
 "isBlockedBookingCustomerArea": false,
 "isForeign": false,
 "isJuridicalPerson": false,
 "isNetworkingProfileVisible": false,
 "login": "vendafakeup",
 "mailboxes": null,
 "mailingAddress": {
 "additionalDetails": "Bloco A1 3",
 "city": "Sao Paulo",
 "landmark": "Em frente a Praça da Ciências",
 "neighborhood": "Jardim Anchieta 2",
 "number": "24",
 "state": {
 "id": 26,
 "name": "São Paulo",
 "abbreviation": "SP"
 },
 "street": "Rua XYZ 5",
 "zipCode": "13060-008"
 },
 "mailingOrientations": "Enviar apenas para os respresentantes legais da empresa",
 "name": "Empresa Fake ABC UP Ltda",
 "naturalPerson": {
 "birthDate": "1978-06-01",
 "cpf": "51607920905",
 "issuingAuthority": "Serasa BA",
 "maritalStatus": "married",
 "profession": "Full Stack Developer",
 "rg": "303407797"
 },
 "notes": "Uma empresa que vende droides de batalha, incluindo os Droidekas",
 "notesNfse": "Novo Teste observações na NFSe",
 "offeredServicesProducts": "Ipsum Serviços e produtos oferecidos",
 "phones": [
 "1122222222",
 "7544445555",
 "75988136412"
 ],
 "pronunciation": "Feiqui abêcê ãmpi",
 "receptionOrientations": "Dolor Orientações de atendimento",
 "taxDeductions": {
 "iss": false
 },
 "tradeName": "Fake ABC UP",
 "website": "venda.fakeabc.app"
}
```

- **(200) Success - Conexa Coworking alterando apenas o e-mail de avisos financeiros** — 200 OK

Requisição do exemplo: id = 614

```json
{
 "emailsFinancialMessages": ["financeiro@fakeabc.com"]
}
```

Resposta idêntica à do exemplo anterior ("Conexa Coworking com todos os campos"), exceto pelos campos:

```json
{
 "dedicatedPhones": null,
 "emailsFinancialMessages": [
 "financeiro@fakeabc.com"
 ]
}
```

- **(200) Success - Conexa Coworking - Retém Impostos Federais** — 200 OK

Requisição do exemplo: id = 622

```json
{
 "taxDeductions": {
 "iss": false,
 "ir": true,
 "pis": true,
 "inss": false,
 "csll": true,
 "cofins": true
 }
}
```

```json
{
 "address": {
 "additionalDetails": "Sala 4, Térreo",
 "city": "Campinas",
 "neighborhood": "Conjunto Habitacional Parque da Floresta",
 "number": "443",
 "state": {
 "id": 26,
 "name": "São Paulo",
 "abbreviation": "SP"
 },
 "street": "Rua Alziro Arten",
 "zipCode": "13058-111"
 },
 "automaticallyIssueNfse": "notIssue",
 "businessPresentation": "Breve apresentação da empresa",
 "cellNumber": "11988997766",
 "companyId": 3,
 "createdAt": "2024-10-01T08:52:43-03:00",
 "customerId": 622,
 "dedicatedPhones": null,
 "emailsFinancialMessages": [
 "financeiro@fakeabc.com",
 " financeiro.fakeabc@gmail.com"
 ],
 "emailsMessage": [
 "admin@fakeabc.com",
 "crm@fakeabc.com"
 ],
 "extensionNumbers": null,
 "fieldOfActivity": "Indústria",
 "firstName": "Fake",
 "hasIssRetention": false,
 "hasLoginAccess": false,
 "internetPlan": "default",
 "isActive": true,
 "isAllowedBookingOutsideBusinessHours": false,
 "isBlocked": false,
 "isBlockedBookingCustomerArea": false,
 "isForeign": false,
 "isJuridicalPerson": true,
 "isNetworkingProfileVisible": true,
 "legalPerson": {
 "cnpj": "99557155000190",
 "foundationDate": "2020-06-12",
 "municipalInscription": "145263",
 "stateInscription": "4569"
 },
 "login": null,
 "mailboxes": null,
 "mailingAddress": {
 "additionalDetails": "Bloco A1",
 "city": "Campinas",
 "landmark": "Em frente a Praça da Ciências",
 "neighborhood": "Jardim Anchieta",
 "number": "264",
 "state": {
 "id": 26,
 "name": "São Paulo",
 "abbreviation": "SP"
 },
 "street": "Rua Antônio Menito",
 "zipCode": "13060-008"
 },
 "mailingOrientations": "Orientações de correspondência",
 "name": "Empresa Fake ABC Ltda",
 "notes": "Uma empresa que produz droides de batalha, incluindo os Droidekas",
 "notesNfse": "Teste observações na NFSe",
 "offeredServicesProducts": "Serviços e produtos oferecidos",
 "phones": [
 "7522225455",
 "7538853344"
 ],
 "pronunciation": null,
 "receptionOrientations": "Orientações de atendimento",
 "taxDeductions": {
 "cofins": true,
 "csll": true,
 "inss": false,
 "ir": true,
 "iss": false,
 "pis": true
 },
 "tradeName": "Fake ABC",
 "website": "fakeabc.app"
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: id = 31. Body igual ao principal, sem os campos `tagsId` e `extraFields` e sem as linhas comentadas em `taxDeductions`.

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "automaticallyIssueNfse",
 "messages": [
 "Failed to set, \"automaticallyIssueNfse\" field does not exist or is not available in the company"
 ]
 },
 {
 "field": "notesNfse",
 "messages": [
 "Failed to set, \"notesNfse\" field does not exist or is not available in the company"
 ]
 },
 {
 "field": "taxDeductions",
 "messages": [
 "Failed to set, \"taxDeductions\" field does not exist or is not available in the company"
 ]
 },
 {
 "field": "isNetworkingProfileVisible",
 "messages": [
 "Failed to set, \"isNetworkingProfileVisible\" field does not exist or is not available in the company"
 ]
 },
 {
 "field": "isBlockedBookingCustomerArea",
 "messages": [
 "Failed to set, \"isBlockedBookingCustomerArea\" field does not exist or is not available in the company"
 ]
 },
 {
 "field": "isAllowedBookingOutsideBusinessHours",
 "messages": [
 "Failed to set, \"isAllowedBookingOutsideBusinessHours\" field does not exist or is not available in the company"
 ]
 },
 {
 "field": "internetPlan",
 "messages": [
 "Failed to set, \"internetPlan\" field does not exist or is not available in the company"
 ]
 },
 {
 "field": "businessPresentation",
 "messages": [
 "Failed to set, \"businessPresentation\" field does not exist or is not available in the company"
 ]
 },
 {
 "field": "offeredServicesProducts",
 "messages": [
 "Failed to set, \"offeredServicesProducts\" field does not exist or is not available in the company"
 ]
 },
 {
 "field": "receptionOrientations",
 "messages": [
 "Failed to set, \"receptionOrientations\" field does not exist or is not available in the company"
 ]
 },
 {
 "field": "mailingOrientations",
 "messages": [
 "Failed to set, \"mailingOrientations\" field does not exist or is not available in the company"
 ]
 },
 {
 "field": "mailingAddress",
 "messages": [
 "Failed to set, \"mailingAddress\" field does not exist or is not available in the company"
 ]
 },
 {
 "field": "extensionNumbers",
 "messages": [
 "Failed to set, \"extensionNumbers\" field does not exist or is not available in the company"
 ]
 }
 ]
}
```

- **(400) Optional feature unavailable error** — 400 Bad Request

Requisição do exemplo: id = 32. Body igual ao principal até `emailsFinancialMessages` (com `automaticallyIssueNfse`, `notesNfse` e `taxDeductions: {"iss": true}`), sem `tagsId`, `extraFields` e os campos de Coworking.

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "automaticallyIssueNfse",
 "messages": [
 "Failed to set, \"automaticallyIssueNfse\" field does not exist or is not available in the company"
 ]
 },
 {
 "field": "notesNfse",
 "messages": [
 "Failed to set, \"notesNfse\" field does not exist or is not available in the company"
 ]
 },
 {
 "field": "taxDeductions",
 "messages": [
 "Failed to set, \"taxDeductions\" field does not exist or is not available in the company"
 ]
 }
 ]
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: id = 33. Body igual ao do exemplo "(200) Success - Conexa Recorrência com todos os campos".

```json
{
 "message": "This Customer does not exist or you have no permission to access it."
}
```

- **(422) Unable to process** — 422 Unprocessable Entity

Requisição do exemplo: id = 32. Body igual ao do exemplo "(200) Success - Conexa Recorrência com todos os campos", mas com `naturalPerson` **e** `legalPerson` preenchidos (sem comentário):

```json
 "legalPerson": {
 "cnpj": "99.557.155/0001-90",
 "foundationDate": "1980-01-02",
 "stateInscription": "4569",
 "municipalInscription": "145263"
 },
```

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "CUSTOMER_01",
 "message": "The Customer cannot belong to more than one group, they can only be an natural or legal person or foreigner."
 }
 ]
}
```

### DELETE /customer/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/customer/:id`

Exclusão de um cliente no Conexa, quando não há registros (vendas, cobranças e etc) vinculada ao cliente.

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 615 | |

**Exemplos de resposta:**

- **(204) Success** — 204 No Content

Requisição do exemplo: id = 616

(sem corpo)

- **(404) Not found** — 404 Not Found

Requisição do exemplo: id = 616

```json
{
 "message": "This Customer does not exist or you have no permission to access it."
}
```

- **(422) Unable to process** — 422 Unprocessable Entity

Requisição do exemplo: id = 450

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "CUSTOMER_04",
 "message": "The Customer could not be deleted because there are Sales linked to it."
 },
 {
 "code": "CUSTOMER_05",
 "message": "The Customer could not be deleted because there are Charges linked to it."
 }
 ]
}
```

### GET /customers
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/customers?limit=10`

Listagem paginada de clientes.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula. Consultar exemplo: (200) Success - Conexa Recorrência.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de clientes contendo o mesmo modelo de dados presente em GET /customer/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 102,103 | IDs de clientes | não |
| companyId[] | 5 | IDs de unidade | não |
| name | Theo | Razão social ou nome do cliente (pode ser uma pesquisa parcial do nome) | não |
| tradeName | Neto | Nome fantasia (pode ser uma pesquisa parcial da fantasia) | não |
| cpf | 111.111.111-11 | CPF (pode ser formatado ou apenas números) | não |
| cnpj | 11.111.111/0001-11 | CNPJ (pode ser formatado ou apenas números) | não |
| isActive | 0 | Filtra por usuários ativos ou não ( 1 para ativos e 0 para inativos) | não |
| tagId[] | 3 | IDs de tags | não |
| cellNumber | (99) 99999-9999 | Celular (pode ser uma pesquisa parcial) | não |
| createdAtFrom | 2024-04-01T12:00:00-03:00 | Data de criação: define a data a partir de quando os clientes serão buscados. Formato: W3C (Y-m-d\TH:i:sP) | não |
| createdAtTo | 2024-05-01T12:00:00-03:00 | Data de criação: define a data até quando os clientes serão buscados. Formato: W3C (Y-m-d\TH:i:sP) | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca<br>Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success - Conexa Recorrência** — 200 OK

Requisição do exemplo: `http://localhost/cliente/index.php/api/v2/customers?id[]=102,103&limit=10`

```json
{
 "data": [
 {
 "address": {
 "additionalDetails": "Sala 4, Térreo -1",
 "city": "Sao Paulo",
 "neighborhood": "Conjunto Habitacional Parque da Floresta 4",
 "number": "432A",
 "state": {
 "id": 26,
 "name": "São Paulo",
 "abbreviation": "SP"
 },
 "street": "Rua ABCDEF",
 "zipCode": "13058-112"
 },
 "automaticallyIssueNfse": "notIssue",
 "cellNumber": "75999999999",
 "companyId": 3,
 "createdAt": "2023-11-24T18:21:54-03:00",
 "customerId": 102,
 "emailsFinancialMessages": [
 "lorem.ipsum@mauris.com"
 ],
 "emailsMessage": [
 "lorem.ipsum@mauris.com"
 ],
 "extraFields": [
 {
 "id": 1,
 "name": "UTM",
 "value": "Instagram"
 },
 {
 "id": 2,
 "name": "External ID",
 "value": "1001"
 }
 ],
 "fieldOfActivity": "Indústria de Software",
 "defaultDueDay": 10,
 "firstName": "Caleb",
 "hasIssRetention": true,
 "hasLoginAccess": false,
 "isActive": true,
 "isBlocked": false,
 "isForeign": false,
 "isJuridicalPerson": false,
 "login": null,
 "name": "Thiago Miguel Calebe Carvalho Sertanejo",
 "naturalPerson": {
 "birthDate": "1977-05-01",
 "cpf": "111.111.111-11",
 "issuingAuthority": "SSP BA",
 "maritalStatus": "single",
 "profession": "Developer",
 "rg": "789456123"
 },
 "notes": "Stack: Node.js, Go, Ruby, Java, PHP e Python",
 "notesNfse": "Serviço Intelectual",
 "origin": "ONLINE_CONTRACTING",
 "phones": [
 "11987654321",
 "75999999999"
 ],
 "pronunciation": null,
 "tradeName": "Caleb",
 "website": "caleb.app"
 },
 {
 "address": {
 "additionalDetails": null,
 "city": "Cangucu",
 "neighborhood": "Prado Redondo",
 "number": "424",
 "state": {
 "id": 23,
 "name": "Rio Grande do Sul",
 "abbreviation": "RS"
 },
 "street": "Rua Machado Brasil",
 "zipCode": "96700-001"
 },
 "automaticallyIssueNfse": "notIssue",
 "cellNumber": "75999999999",
 "companyId": 3,
 "createdAt": "2023-11-30T14:29:26-03:00",
 "customerId": 103,
 "emailsFinancialMessages": [
 "lorem.ipsum@mauris.com"
 ],
 "emailsMessage": [
 "lorem.ipsum@mauris.com"
 ],
 "extraFields": [
 {
 "id": 1,
 "name": "UTM",
 "value": "Instagram"
 },
 {
 "id": 2,
 "name": "External ID",
 "value": "1002"
 }
 ],
 "fieldOfActivity": "Comércio atacadista de solda",
 "defaultDueDay": 10,
 "firstName": "DISTRIBUIDORA",
 "hasIssRetention": false,
 "hasLoginAccess": false,
 "isActive": true,
 "isBlocked": false,
 "isForeign": false,
 "isJuridicalPerson": true,
 "legalPerson": {
 "cnpj": "11.111.111/0001-11",
 "foundationDate": "2011-11-10",
 "municipalInscription": null,
 "stateInscription": null
 },
 "login": null,
 "name": "RENBERG XOTE LUNAR LTDA - TEF",
 "notes": null,
 "notesNfse": null,
 "origin": "IMPORT",
 "phones": null,
 "pronunciation": null,
 "tradeName": "DISTRIBUIDORA AVANTI",
 "website": null
 }
 ],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(200) Success - Conexa Coworking** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/customers?name=Theo&limit=10`

```json
{
 "data": [
 {
 "address": {
 "additionalDetails": null,
 "city": null,
 "neighborhood": null,
 "number": null,
 "state": null,
 "street": null,
 "zipCode": null
 },
 "automaticallyIssueNfse": "notIssue",
 "businessPresentation": null,
 "cellNumber": "75999999999",
 "companyId": 3,
 "createdAt": "2020-04-01T17:23:23-03:00",
 "customerId": 357,
 "dedicatedPhones": [
 {
 "id": 9,
 "phone": "(75) 92011-8042"
 }
 ],
 "emailsFinancialMessages": [
 "lorem.ipsum@mauris.com"
 ],
 "emailsMessage": [
 "lorem.ipsum@mauris.com"
 ],
 "extraFields": [
 {
 "id": 1,
 "name": "UTM",
 "value": "Instagram"
 },
 {
 "id": 2,
 "name": "External ID",
 "value": "1001"
 }
 ],
 "extensionNumbers": null,
 "fieldOfActivity": null,
 "defaultDueDay": 10,
 "firstName": "Theo",
 "hasIssRetention": false,
 "hasLoginAccess": false,
 "internetPlan": "default",
 "isActive": true,
 "isAllowedBookingOutsideBusinessHours": false,
 "isBlocked": false,
 "isBlockedBookingCustomerArea": false,
 "isForeign": false,
 "isJuridicalPerson": false,
 "isNetworkingProfileVisible": true,
 "login": null,
 "mailboxes": null,
 "mailingAddress": {
 "additionalDetails": null,
 "city": null,
 "landmark": null,
 "neighborhood": null,
 "number": null,
 "state": null,
 "street": null,
 "zipCode": null
 },
 "mailingOrientations": null,
 "name": "Theo Henrique Cochilar",
 "naturalPerson": {
 "birthDate": null,
 "cpf": "111.111.111-11",
 "issuingAuthority": null,
 "maritalStatus": "not informed",
 "profession": "Developer",
 "rg": null
 },
 "notes": null,
 "notesNfse": null,
 "offeredServicesProducts": null,
 "origin": "API",
 "phones": null,
 "pronunciation": null,
 "receptionOrientations": null,
 "tradeName": null,
 "website": null
 }
 // ... mais 1 item omitido (customerId 450, "Senhor dos Pastéis ME", pessoa jurídica, origin "PUBLIC_REGISTRATION")
 ],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/customers?companyId[]=5`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "companyId",
 "messages": [
 "hiagoww doesn't have permissions to access this company: 5. The access to this company is required to perform this action. Verify the access and try again"
 ]
 }
 ]
}
```

## Person

Endpoints que correspondem a Pessoa, vinculada a um cliente, no sistema Conexa.

### POST /person
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/person`

Criação de uma pessoa, associada a um cliente, no sistema Conexa.

> ⚠ Fique atento ao produto do seu sistema. Há campos que não são necessários!

| **Index** | **Type** | **Description** | **Required** | **Conexa's Product** |
|---|---|---|---|---|
| customerId | integer | ID do cliente ao qual a pessoa será associada | Sim | Todos |
| name | string | Nome da pessoa | Sim | Todos |
| nationality | string | Define a nacionalidade da pessoa | Não | Todos |
| placeOfBirth | string | Define a naturalidade da pessoa | Não | Todos |
| maritalStatus | string | Define o estado civil da pessoa. Seu valor deve estar entre os seguintes: '**married', 'single', 'divorced', 'widowed', 'not informed'** | Não | Todos |
| isForeign | boolean | Define se a pessoa é estrangeira | Não | Todos |
| foreignData | object | Objeto contendo os dados estrangeiros da pessoa, serão considerados se **isForeign** for **true** | Não | Todos |
| foreignData.zipCode | string | Código postal estrangeiro da pessoa | Não | - |
| foreignData.contry | string | País da pessoa estrangeira | Não | - |
| foreignData.city | string | Cidade da pessoa estrangeira | Não | - |
| foreignData.state | string | Estado ou Unidade Administrativa da pessoa estrangeira | Não | - |
| foreignData.street | string | Rua da pessoa estrangeira | Não | - |
| foreignData.number | string | Número da residência estrangeira da pessoa | Não | - |
| foreignData.neighborhood | string | Bairro da pessoa estrangeira | Não | - |
| foreignData.additionalDetails | string | Complementos para o endereço estrangeiro da pessoa | Não | - |
| foreignData.document | string | Número de documento estrangeiro de identificação da pessoa | Não | - |
| isCompanyPartner | boolean | Sinaliza se a pessoa pode assinar documentos em nome do cliente a qual é associada | Não | Todos |
| isGuarantor | boolean | Sinaliza se a pessoa é fiadora do cliente a qual está associada | Não | Todos |
| cpf | string | Número de CPF da pessoa, será considerado se **isForeign** for **false** | Não | Todos |
| rg | string | Número de RG da pessoa, será considerado se **isForeign** for **false** | Não | Todos |
| issuinAutohrity | string | Órgão expedidor do documento de RG da pessoa, será considerado se **isForeign** for **false** | Não | Todos |
| birthDate | string | Data de nascimento da pessoa. Formato: **yyyy-MM-dd** | Não | Todos |
| cellNumber | string | Número de celular da pessoa, deve possuir 10 ou 11 dígitos | Não | Todos |
| phones | string[] | Array contendo os números de telefone da pessoa. Deve possuir 11 dígitos e números estrangeiros deve inicia com o símbolo +. | Não | Todos |
| emails | string[] | Array contendo os emails da pessoa. | Não | Todos |
| sex | string | Indica o sexo da pessoa, deve ser uma das seguintes iniciais: **'M'** => **'Masculine'**, **'F'** => **'Feminine'**, **'U'** => **'Not informed'**, um valor diferente dos informados será identificado como **Not** **informed** | Não | Todos |
| jobTitle | string | Nome do cargo da pessoa | Não | Todos |
| profession | string | Profissão da pessoa | Não | Todos |
| resume | string | Breve currículo da pessoa | Não | Todos |
| notes | string | Observações da pessoa | Não | Todos |
| address | object | Objeto contendo os dados de endereço da pessoa. Válido para pessoas não estrangeiras | Não | Todos |
| address.zipCode | string | CEP da pessoa | Não | - |
| address.state | string | Sigla do estado em que a pessoa reside | Não | - |
| address.city | string | Nome da cidade em que a pessoa reside | Não | - |
| address.street | string | Nome da rua em que a pessoa reside | Não | - |
| address.number | integer | Número da residênica da pessoa | Não | - |
| address.neighborhood | string | Bairro em que a pessoa reside | Não | - |
| address.additionalDetails | string | Complemento do endereço da pessoa | Não | - |
| hasLoginAccess | boolean | Indica se a pessoa terá acesso à **Área do Clliente** | Não | Conexa Coworking |
| login | string | Define o login da pessoa caso esta tenha acesso à **Área do Cliente.** O login deve conter: Somente **letras**, **números**, **@ . - +** ou **_** | Sim, se **hasLoginAccess** for **true** | Conexa Coworking |
| password | string | Define a senha da pessoa caso esta tenha acesso. Deve conter pelo menos 6 caracteres, compostos por letras e números | Sim, se **hasLoginAccess** for **true** | Conexa Coworking |
| permissions | string[] | Array contendo as permissões que a pessoa terá no sistema. Os valores válidos são: **'finance'**, **'orders'**, **'rooms'**, **'sharedSpaces'**, **'assistance'**, **'correspondences'** e **'printing'** | Não | Conexa Coworking |
| accessId | string | Identificador da pessoa (id, nº do cartão e etc) no dispositivo de controle de acesso (catracas, biometria, etc) | Não | Conexa Coworking |
| canReceiveMail | boolean | Sinaliza se a pessoa pode receber correspondências para o cliente ao qual é associada | Não | Conexa Coworking |
| color | string | Código de cor hexadecimal que será associado ao perfil da pessoa | Não | Conexa Coworking |
| printFeeId | string | Valor utilizado unicamente para identificar o cliente durante a importação do arquivo com as tarifações de impressão. Só pode ser cadastrado por usuários do tipo **admin** | Não | Conexa Coworking |
| extensionNumbers | string[] | Array contendo os números de ramal ou extensões da pessoa | Não | Conexa Coworking |
| urlLinkedin | string | Endereço perfil da pessoa no **LinkedIn** | Não | Conexa Coworking |
| urlInstagram | string | Endereço do perfil da pessoa no **Instagram** | Não | Conexa Coworking |
| urlFacebook | string | Endereço do perfil da pessoa no **Facebook** | Não | Conexa Coworking |
| urlTwitter | string | Endereço do perfil da pessoa no **Twitter** | Não | Conexa Coworking |
| devices | array of objects | Array contendo os objetos que representam os dispositivos da pessoa que serão cadastrados | Não | Conexa Coworking |
| devices[].nickname | string | Apelido do dispositivo | Sim. Cada dispositivo deve possuir um apelido para ser cadastrado | - |
| devices[].macAddress | string | Endereço de mac do dispositivo | Sim. Cada dispositivo precisa fornecer seu endereço de mac para ser cadastrado | - |

#### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID da pessoa criada |

**Body (raw, json)**

```json
{
 "customerId": 31,
 "name": "John Doe Sete",
 "nationality": "brasileiro",
 "placeOfBirth": "Feira de Santana",
 "maritalStatus": "married",
 "isForeign": false,
 /*"foreignData": {
 "zipCode": "30058",
 "country": "United States",
 "city": "Panola",
 "state": "Georgia",
 "street": "Lakeland",
 "number": "93",
 "neighborhood": "Park Drive",
 "additionalDetails": "",
 "document": "22225555522"
 },*/
 "isCompanyPartner": true,
 "isGuarantor": true,
 "cpf": "245.679.031-61",
 "rg": "33.892.656-2",
 "issuingAuthority": "SSP-BA",
 "birthDate": "1994-05-01",
 "cellNumber": "(95) 98126-1744",
 "phones": [
 "(61) 3746-3590",
 "(61) 3746-3590"
 ],
 "emails": [
 "teste@gmail.com",
 "teste2@gmail.com"
 ],
 "sex": "M",
 "jobTitle": "",
 "profession": "",
 "resume": "",
 "notes": "",
 "address": {
 "zipCode": "44380000",
 "state": "BA",
 "city": "Cruz das Almas",
 "street": "Rua Silvestre Mendes",
 "number": "935",
 "neighborhood": "Centro",
 "additionalDetails": "Apt. 02"
 },
 "hasLoginAccess": true,
 "login": "johndoesete",
 "password": "<senha>",
 "permissions": [
 "finance",
 "orders",
 "rooms",
 "sharedSpaces",
 "assistance",
 "correspondences",
 "printing"
 ],
 "accessId": "",
 "canReceiveMail": true,
 "color": "",
 // "printFeeId": "",
 "extensionNumbers": [],
 "urlLinkedin": "www.linkedin.com.br",
 "urlInstagram": "www.instagram.com.br",
 "urlFacebook": "www.facebook.com.br",
 "urlTwitter": "www.twitter.com.br",
 // "devices": [
 // {
 // "nickname": "primeiro dispositivo",
 // "macAddress": "E2-4A-01-94-EA-9C"
 // },
 // {
 // "nickname": "segundo dispositivo",
 // "macAddress": "FB-80-D0-DA-AE-42"
 // }
 // ]
}
```

**Exemplos de resposta:**

- **(201) Success - Conexa Recorrência** — 201 Created

Requisição do exemplo:

```json
{
 "customerId": 101,
 "name": "John Doe Sete",
 "nationality": "brasileiro",
 "placeOfBirth": "Feira de Santana",
 "maritalStatus": "married",
 "isCompanyPartner": true,
 "isGuarantor": true,
 "cpf": "245.679.031-61",
 "rg": "33.892.656-2",
 "birthDate": "1994-05-01",
 "issuingAuthority": "SSP-BA",
 "sex": "M",
 "cellNumber": "(95) 98126-1744",
 "jobTitle": "",
 "profession": "",
 "resume": "",
 "notes": "",
 "accessId": "",
 "isForeign": false,
 /*"foreignData": { ...mesmo bloco comentado do body principal... },*/
 "emails": [
 "teste@gmail.com",
 "teste2@gmail.com"
 ],
 "address": {
 "zipCode": "44380000",
 "state": "BA",
 "city": "Cruz das Almas",
 "street": "Rua Silvestre Mendes",
 "number": "935",
 "neighborhood": "Centro",
 "additionalDetails": "Apt. 02"
 },
 "phones": [
 "(61) 3746-3590",
 "(61) 3746-3590"
 ]
}
```

```json
{
 "id": 2
}
```

- **(201) Success - Conexa Coworking** — 201 Created

Requisição do exemplo: mesmos campos do body principal, com estas diferenças: `"customerId": 450`, `"login": "johndoesa"`, `"password": "<senha>"`, `"printFeeId": ""` (não comentado), ordem de `permissions` = `["finance", "rooms", "sharedSpaces", "assistance", "correspondences", "orders", "printing"]` e `devices` ativo:

```json
 "devices": [
 {
 "nickname": "primeiro dispositivo",
 "macAddress": "E2-4A-01-94-EA-9C"
 },
 {
 "nickname": "segundo dispositivo",
 "macAddress": "FB-80-D0-DA-AE-42"
 }
 ]
```

```json
{
 "id": 502
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: igual à do exemplo "(201) Success - Conexa Coworking", mas com uma senha curta (8 caracteres, sem símbolos) e o login `johndoesa` já em uso.

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "login",
 "messages": [
 "The login entered is already in use . Please change"
 ]
 },
 {
 "field": "password",
 "messages": [
 "The password must have at least 8 characters, with letters, symbols and numbers"
 ]
 }
 ]
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: mesmos campos do body principal, com `"customerId": 31154`, `"printFeeId": ""` e `devices` ativo (os mesmos dois dispositivos do exemplo anterior).

```json
{
 "message": "This Customer does not exist or you have no permission to access it."
}
```

### GET /person/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/person/:id`

Recuperação dos dados de uma pessoa.

> ⚠ Alguns campos podem não estar presentes a depender de módulos opcionais ou tipo de sistema contratado.

#### Response

| **Index** | **Type** | **Description** | **Conexa's Product** |
|---|---|---|---|
| personId | integer | ID da pessoa | Todos |
| address | object | Objeto contendo os dados de endereço da pessoa | Todos |
| address.zipCode | string | Código postal da pessoa | - |
| address.city | string | Cidade da pessoa | - |
| address.state | object | Objeto contendo os dados da UF da pessoa | - |
| address.state.id | integer | Id do estado da pessoa | - |
| address.state.name | string | Nome do estado da pessoa | - |
| address.state.abbreviation | string | Sigla do estado da pessoa | - |
| address.street | string | Rua da pessoa | - |
| address.number | string | Número residencial da pessoa | - |
| address.neighborhood | string | Bairro da pessoa | - |
| address.additionalDetails | string | Complemento adicionado ao endereço da pessoa | - |
| isForeign | boolean | Indica se a pessoal é estrangeira ou não | Todos |
| name | string | Nome da pessoa | Todos |
| rg | string | Número de RG da pessoa | Todos |
| issuingAutority | string | Órgão responsável pela emissão do RG (Ex.: SSP) | Todos |
| cpf | string | Número de CPF da pessoa | Todos |
| birthDate | string | Data de nascimento da pessoa no formato: **yyyy-mm-dd** | Todos |
| maritalStatus | string | Estado civil da pessoa. O estado civil pode ser representado por: **"single"**, **"married"**, **"divorced"**, **"widowed"** e **"not informed"** | Todos |
| sex | string | Sexo da pessoa. O sexo pode ser representado por: I => **Não Informado**, M => **Masculino** e F => **Feminino** | Todos |
| nationality | string | Nacionalidade da pessoa | Todos |
| placeOfBirth | string | Naturalidade da pessoa | Todos |
| notes | string | Observações relacionadas à pessoa | Todos |
| isCompanyPartner | boolean | Indica se a pessoa assina ou não pela empresa que está associada | Todos |
| isGuarantor | boolean | Indica se a pessoa é fiadora da empresa | Todos |
| profession | string | Profissão da pessoa | Todos |
| cellNumber | string | Número de celular da pessoa | Todos |
| phones | Array | Contém os números de telefone da pessoa | Todos |
| emails | Array | Contém os endereços de email da pessoa | Todos |
| jobTitle | string | Cargo da pessoa | Todos |
| photo | string | URL para a foto da pessoa | Todos |
| resume | string | Breve descrição curricular da pessoa | Todos |
| isIndividualCustomer | boolean | Indica se o cliente é pessoa física | Todos |
| hasLoginAccess | boolean | Indica se a pessoa tem acesso à área do cliente | Todos |
| isActive | boolean | Indica se a pessoa está ativa | Todos |
| customerId | integer | ID do cliente ao qual a pessoa está associada | Todos |
| companyId | integer | ID da unidade a qual a pessoa está associada | Todos |
| canReceiveMail | boolean | Indica se a pessoa pode receber correspondências em nome da empresa | Conexa Coworking |
| urlLinkedin | string | URL para o perfil do LinkedIn da pessoa | Conexa Coworking |
| urlInstagram | string | URL para o perfil do Instagram da pessoa | Conexa Coworking |
| urlFacebook | string | URL para o perfil do Facebook da pessoa | Conexa Coworking |
| urlTwitter | string | URL para o perfil do Twitter da pessoa | Conexa Coworking |
| printFeeId | string | Valor utilizado para identificar o cliente durante a importação de arquivos de tarifação de impressão (depende te configuração do sistema) | Conexa Coworking |
| accessId | string | Valor utilizado para verificar o acesso da pessoa em dispositivos de controle de acesso (depende te configuração do sistema) | Conexa Coworking |
| useFacialRecognitionPhoto | boolean | Se a foto da pessoa deve ser utilizada em dispositivos de reconhecimento facial (depende te configuração do sistema) | Conexa Coworking |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 566 | |

**Exemplos de resposta:**

- **(201) Success - Conexa Recorrência** — 200 OK

Requisição do exemplo: `id` = 1

```json
{
 "personId": 1,
 "address": {
 "zipCode": "44380000",
 "city": "Cruz das Almas",
 "state": {
 "id": 5,
 "name": "Bahia",
 "abbreviation": "BA"
 },
 "street": "Rua Silvestre Mendes",
 "number": "935",
 "neighborhood": "Centro",
 "additionalDetails": "Apt. 02"
 },
 "isForeign": false,
 "name": "John Doe Sete",
 "rg": "338926562",
 "issuingAuthority": "SSP-BA",
 "cpf": "24567903161",
 "birthDate": "1994-05-01",
 "maritalStatus": "married",
 "sex": "M",
 "nationality": "brasileiro",
 "placeOfBirth": "Feira de Santana",
 "notes": null,
 "isCompanyPartner": true,
 "isGuarantor": true,
 "profession": null,
 "cellNumber": "95981261744",
 "phones": [
 "6137463590"
 ],
 "emails": [
 "teste@gmail.com",
 "teste2@gmail.com"
 ],
 "jobTitle": "",
 "photo": null,
 "resume": null,
 "isIndividualCustomer": false,
 "hasLoginAccess": false,
 "isActive": true,
 "customerId": 31,
 "companyId": 3
}
```

- **(201) Success - Conexa Coworking** — 200 OK

Requisição do exemplo: `id` = 458

```json
{
 "personId": 458,
 "address": {
 "zipCode": "45655-242",
 "city": "Ilheus",
 "state": {
 "id": 5,
 "name": "Bahia",
 "abbreviation": "BA"
 },
 "street": "Rua F",
 "number": "147",
 "neighborhood": "São Miguel",
 "additionalDetails": null
 },
 "isForeign": false,
 "name": "Benício Tomás Miguel Castro",
 "rg": "789456123",
 "issuingAuthority": "SSP BA",
 "cpf": "76553651051",
 "birthDate": "1993-02-09",
 "maritalStatus": "single",
 "sex": "M",
 "nationality": "Brasileiro(a)",
 "placeOfBirth": "Ilhéus",
 "notes": "Trabalha com Node.js, Vue.js e MongoDB",
 "isCompanyPartner": true,
 "isGuarantor": false,
 "profession": "Analista de Sistemas",
 "cellNumber": "75999999999",
 "phones": null,
 "emails": [
 "lorem@ipsun.dolor"
 ],
 "jobTitle": "Dev Full Stack",
 "canReceiveMail": true,
 "photo": null,
 "urlLinkedin": "",
 "urlInstagram": "",
 "urlFacebook": "",
 "urlTwitter": "",
 "resume": "Sou um desenvolvedor full stack apaixonado por tecnologia, com experiência sólida em Node.js, Vue.js e MongoDB. Ao longo da minha carreira, venho trabalhando na criação e manutenção de aplicações web robustas e escaláveis, tanto no lado do servidor quanto no lado do cliente.\r\n\r\nNo backend, sou especializado em Node.js, utilizando-o para desenvolver APIs RESTful eficientes e sistemas escaláveis. Tenho ampla experiência na integração de diferentes sistemas e serviços de terceiros, garantindo a interoperabilidade e o bom funcionamento das aplicações.\r\n\r\nNo frontend, sou um entusiasta do Vue.js, criando interfaces de usuário modernas e responsivas que oferecem uma experiência excepcional aos usuários. Minha paixão pela interface do usuário se reflete na minha capacidade de traduzir requisitos de design em interfaces interativas e visualmente atraentes.\r\n\r\nAlém disso, possuo um sólido conhecimento em MongoDB, utilizando-o para modelar dados de forma eficiente e realizar operações complexas no banco de dados. Minha experiência em trabalhar com bancos de dados NoSQL me permite lidar com grandes volumes de dados de forma eficaz, garantindo o desempenho e a escalabilidade das aplicações.\r\n\r\nEstou sempre em busca de novos desafios e oportunidades para aprimorar minhas habilidades técnicas. Sou um colaborador proativo e comprometido, capaz de trabalhar em equipe para alcançar os objetivos do projeto. Se você está procurando um desenvolvedor full stack versátil e experiente para impulsionar o seu projeto, estou pronto para contribuir com o meu conhecimento e experiência. Vamos construir algo incrível juntos!",
 "isIndividualCustomer": false,
 "hasLoginAccess": true,
 "isActive": true,
 "printFeeIdentifier": null,
 "accessIdentifier": "",
 "useFacialRecognitionPhoto": false,
 "customerId": 450,
 "companyId": 3
}
```

- **(401) Unauthorized** — 401 Unauthorized

```json
{
 "message": "Authentication required"
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: `id` = 2

```json
{
 "message": "This Person does not exist or you have no permission to access it."
}
```

### PATCH /person/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/person/:id`

Edição de uma ou n informações de uma pessoa no sistema Conexa.

> ⚠ Fique atento ao produto do seu sistema. Há campos que não são necessários!

#### Body:

| **Index** | **Type** | **Description** | **Conexa's Product** |
|---|---|---|---|
| name | string | Nome da pessoa | Todos |
| nationality | string | Define a nacionalidade da pessoa | Todos |
| placeOfBirth | string | Define a naturalidade da pessoa | Todos |
| maritalStatus | string | Define o estado civil da pessoa. Seu valor deve estar entre os seguintes: '**married', 'single', 'divorced', 'widowed', 'not informed'** | Todos |
| isForeign | boolean | Define se a pessoa é estrangeira | Todos |
| foreignData | object | Objeto contendo os dados estrangeiros da pessoa, serão considerados se **isForeign** for **true** | Todos |
| foreignData.zipCode | string | Código postal estrangeiro da pessoa | - |
| foreignData.contry | string | País da pessoa estrangeira | - |
| foreignData.city | string | Cidade da pessoa estrangeira | - |
| foreignData.state | string | Estado ou Unidade Administrativa da pessoa estrangeira | - |
| foreignData.street | string | Rua da pessoa estrangeira | - |
| foreignData.number | string | Número da residência estrangeira da pessoa | - |
| foreignData.neighborhood | string | Bairro da pessoa estrangeira | - |
| foreignData.additionalDetails | string | Complementos para o endereço estrangeiro da pessoa | - |
| foreignData.document | string | Número de documento estrangeiro de identificação da pessoa | - |
| isCompanyPartner | boolean | Sinaliza se a pessoa pode assinar documentos em nome do cliente a qual é associada | Todos |
| isGuarantor | boolean | Sinaliza se a pessoa é fiadora do cliente a qual está associada | Todos |
| cpf | string | Número de CPF da pessoa, será considerado se **isForeign** for **false** | Todos |
| rg | string | Número de RG da pessoa, será considerado se **isForeign** for **false** | Todos |
| issuinAutohrity | string | Órgão expedidor do documento de RG da pessoa, será considerado se **isForeign** for **false** | Todos |
| birthDate | string | Data de nascimento da pessoa. Formato: **yyyy-MM-dd** | Todos |
| cellNumber | string | Número de celular da pessoa, deve possuir 10 ou 11 dígitos | Todos |
| phones | string[] | Array contendo os números de telefone da pessoa. Deve possuir 11 dígitos e números estrangeiros deve inicia com o símbolo +. | Todos |
| emails | string[] | Array contendo os emails da pessoa. | Todos |
| sex | string | Indica o sexo da pessoa, deve ser uma das seguintes iniciais: **'M'** => **'Masculine'**, **'F'** => **'Feminine'**, **'U'** => **'Not informed'**, um valor diferente dos informados será identificado como **Not** **informed** | Todos |
| jobTitle | string | Nome do cargo da pessoa | Todos |
| profession | string | Profissão da pessoa | Todos |
| resume | string | Breve currículo da pessoa | Todos |
| notes | string | Observações da pessoa | Todos |
| address | object | Objeto contendo os dados de endereço da pessoa. Válido para pessoas não estrangeiras | Todos |
| address.zipCode | string | CEP da pessoa | - |
| address.state | string | Sigla do estado em que a pessoa reside | - |
| address.city | string | Nome da cidade em que a pessoa reside | - |
| address.street | string | Nome da rua em que a pessoa reside | - |
| address.number | integer | Número da residênica da pessoa | - |
| address.neighborhood | string | Bairro em que a pessoa reside | - |
| address.additionalDetails | string | Complemento do endereço da pessoa | - |
| hasLoginAccess | boolean | Indica se a pessoa terá acesso à **Área do Clliente** | Conexa Coworking |
| login | string | Define o login da pessoa caso esta tenha acesso à **Área do Cliente.** O login deve conter: Somente **letras**, **números**, **@ . - +** ou **_** | Conexa Coworking |
| password | string | Define a senha da pessoa caso esta tenha acesso. Deve conter pelo menos 6 caracteres, compostos por letras e números | Conexa Coworking |
| permissions | string[] | Array contendo as permissões que a pessoa terá no sistema. Os valores válidos são: **'finance'**, **'orders'**, **'rooms'**, **'sharedSpaces'**, **'assistance'**, **'correspondences'** e **'printing'** | Conexa Coworking |
| accessId | string | Identificador da pessoa (id, nº do cartão e etc) no dispositivo de controle de acesso (catracas, biometria, etc) | Conexa Coworking |
| canReceiveMail | boolean | Sinaliza se a pessoa pode receber correspondências para o cliente ao qual é associada | Conexa Coworking |
| color | string | Código de cor hexadecimal que será associado ao perfil da pessoa | Conexa Coworking |
| printFeeId | string | Valor utilizado unicamente para identificar o cliente durante a importação do arquivo com as tarifações de impressão. Só pode ser cadastrado por usuários do tipo **admin** | Conexa Coworking |
| extensionNumbers | string[] | Array contendo os números de ramal ou extensões da pessoa | Conexa Coworking |
| urlLinkedin | string | Endereço perfil da pessoa no **LinkedIn** | Conexa Coworking |
| urlInstagram | string | Endereço do perfil da pessoa no **Instagram** | Conexa Coworking |
| urlFacebook | string | Endereço do perfil da pessoa no **Facebook** | Conexa Coworking |
| urlTwitter | string | Endereço do perfil da pessoa no **Twitter** | Conexa Coworking |
| useFacialRecognitionPhoto | boolean | Define se a imagem da pessoa deve ser utilizada para o reconhecimento facial. Depende de configurações e equipamento específico | Conexa Coworking |
| devices | array of objects | Array contendo os objetos que representam os dispositivos da pessoa que serão cadastrados | Conexa Coworking |
| devices[].nickname | string | Apelido do dispositivo | - |
| devices[].macAddress | string | Endereço de mac do dispositivo | - |

#### Response

Mesmo modelo de dados retornado em GET /person/:id

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 2 | |

**Body (raw)**

```json
{
 "name": "Kevin Enrico Doe Sete",
 "nationality": "brasileiro",
 "placeOfBirth": "Feira de Santana",
 "maritalStatus": "single",
 "isForeign": false,
 /*"foreignData": {
 "zipCode": "30058",
 "country": "United States",
 "city": "Panola",
 "state": "Georgia",
 "street": "Lakeland",
 "number": "93",
 "neighborhood": "Park Drive",
 "additionalDetails": "",
 "document": "22225555522"
 },*/
 "isCompanyPartner": false,
 "isGuarantor": false,
 "cpf": "519.058.165-96",
 "rg": "42.453.520-8",
 "issuingAuthority": "SSP-BA",
 "birthDate": "1967-03-17",
 "cellNumber": "(95) 98111-1111",
 "phones": [
 "(69) 3772-4710"
 ],
 "emails": [
 "kevin@gmail.google.com"
 ],
 "sex": "M",
 "jobTitle": "Funcionário",
 "profession": "Vendedor",
 "resume": "",
 "notes": "",
 "address": {
 "zipCode": "76873186",
 "state": "RO",
 "city": "Ariquemes",
 "street": "Rua Jandaias Mendes",
 "number": "935",
 "neighborhood": "Setor 02",
 "additionalDetails": "Apt. 02"
 },
 "hasLoginAccess": true,
 "login": "kevindoesete",
 "password": "<senha>",
 "permissions": [
 "finance",
 "orders",
 "rooms",
 "sharedSpaces",
 "assistance",
 "correspondences",
 "printing"
 ],
 "accessId": "",
 "canReceiveMail": true,
 "color": "",
 "printFeeId": "",
 "extensionNumbers": [],
 "urlLinkedin": "www.linkedin.com.br",
 "urlInstagram": "www.instagram.com.br",
 "urlFacebook": "www.facebook.com.br",
 "urlTwitter": "www.twitter.com.br",
 "useFacialRecognitionPhoto": false,
 "devices": [
 {
 "nickname": "iPhone Pro Max",
 "macAddress": "E2-4A-01-94-EA-9C"
 }
 ]
}
```

**Exemplos de resposta:**

- **(200) Success - Conexa Recorrência pessoa estrangeira** — 200 OK

Requisição do exemplo (`id` = 2):

```json
{
 "name": "Elizabeth E Elias",
 "nationality": "American",
 "placeOfBirth": "Georgia",
 "maritalStatus": "single",
 "isForeign": true,
 "foreignData": {
 "zipCode": "30058",
 "country": "United States",
 "city": "Panola",
 "state": "Georgia",
 "street": "Lakeland",
 "number": "93",
 "neighborhood": "Park Drive",
 "additionalDetails": "",
 "document": "22225555522"
 },
 "isCompanyPartner": false,
 "isGuarantor": false,
 "birthDate": "1992-11-09",
 "cellNumber": "404-436-0587",
 "phones": [
 "770-593-8031"
 ],
 "emails": [
 "angela.gutma@yahoo.com"
 ],
 "sex": "F",
 "jobTitle": "Transportation Planner",
 "profession": "",
 "resume": "Company Service Merchandise",
 "notes": ""
}
```

```json
{
 "personId": 2,
 "foreignData": {
 "document": "22225555522",
 "country": "United States",
 "zipCode": "30058",
 "state": "Georgia",
 "city": "Panola",
 "street": "Lakeland",
 "number": "93",
 "neighborhood": "Park Drive",
 "additionalDetails": null
 },
 "isForeign": true,
 "name": "Elizabeth E Elias",
 "birthDate": "1992-11-09",
 "maritalStatus": "single",
 "sex": "F",
 "nationality": "American",
 "placeOfBirth": "Georgia",
 "notes": null,
 "isCompanyPartner": false,
 "isGuarantor": false,
 "profession": null,
 "cellNumber": "4044360587",
 "phones": [
 "7705938031"
 ],
 "emails": [
 "angela.gutma@yahoo.com"
 ],
 "jobTitle": "Transportation Planner",
 "canReceiveMail": null,
 "photo": "",
 "resume": "Company Service Merchandise",
 "isIndividualCustomer": false,
 "hasLoginAccess": false,
 "isActive": true,
 "customerId": 31,
 "companyId": 3
}
```

- **(200) Success - Conexa Recorrência alterando informações de fiador e representante legal da empresa** — 200 OK

Requisição do exemplo (`id` = 2):

```json
{
 "isCompanyPartner": true,
 "isGuarantor": true
}
```

Resposta igual à do exemplo anterior, exceto por:

```json
{
 "isCompanyPartner": true,
 "isGuarantor": true
}
```

- **(200) Success - Conexa Coworking** — 200 OK

Requisição do exemplo (`id` = 508) — semelhante ao body principal, com as diferenças: `permissions` = `["finance", "orders", "rooms", "sharedSpaces"]`, `"color": "#62b5ed"`, `// "accessId": ""` comentado, sem `useFacialRecognitionPhoto` e sem `devices`.

```json
{
 "personId": 508,
 "address": {
 "zipCode": "76873186",
 "city": "Ariquemes",
 "state": {
 "id": 21,
 "name": "Rondônia",
 "abbreviation": "RO"
 },
 "street": "Rua Jandaias Mendes",
 "number": "935",
 "neighborhood": "Setor 02",
 "additionalDetails": "Apt. 02"
 },
 "isForeign": false,
 "name": "Kevin Enrico Doe Sete",
 "rg": "424535208",
 "issuingAuthority": "SSP-BA",
 "cpf": "51905816596",
 "birthDate": "1967-03-17",
 "maritalStatus": "single",
 "sex": "M",
 "nationality": "brasileiro",
 "placeOfBirth": "Feira de Santana",
 "notes": null,
 "isCompanyPartner": false,
 "isGuarantor": false,
 "profession": "Vendedor",
 "cellNumber": "95981111111",
 "phones": [
 "6937724710"
 ],
 "emails": [
 "kevin@gmail.google.com"
 ],
 "jobTitle": "Funcionário",
 "canReceiveMail": true,
 "photo": "",
 "urlLinkedin": "www.linkedin.com.br",
 "urlInstagram": "www.instagram.com.br",
 "urlFacebook": "www.facebook.com.br",
 "urlTwitter": "www.twitter.com.br",
 "resume": null,
 "isIndividualCustomer": false,
 "hasLoginAccess": true,
 "isActive": true,
 "printFeeId": null,
 "accessId": "",
 "customerId": 450,
 "companyId": 3
}
```

- **(200) Success - Conexa Coworking alterando permissões** — 200 OK

Requisição do exemplo (`id` = 508):

```json
{
 "permissions": [
 "rooms",
 "sharedSpaces"
 ]
}
```

Resposta idêntica à do exemplo "(200) Success - Conexa Coworking".

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo (`id` = 3):

```json
{
 "citizenship": "brasileiro"
}
```

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "citizenship",
 "messages": [
 "Failed to set, \"citizenship\" field does not exist or is not available in the company"
 ]
 }
 ]
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo (`id` = 508) — body semelhante ao do exemplo "pessoa estrangeira", com `"nationality": "american"`, `"hasLoginAccess": true`, `"login": "ellza"`, `"password": "<senha>"` e `permissions` = `["finance", "orders"]`.

```json
{
 "message": "Person \"508\" not found"
}
```

- **(422) Unable to process - Conexa Coworking** — 422 Unprocessable Entity

Requisição do exemplo (`id` = 508) — igual à do exemplo "(200) Success - Conexa Coworking", mas com `"color": ""` e com `devices`:

```json
{
 "devices": [
 {
 "nickname": "iPhone pro Max",
 "macAddress": "E2-4A-01-94-EA-9C"
 }
 ]
}
```

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "PERSON_04",
 "message": "There is no active Mikrotik on the company the customer belongs to"
 }
 ]
}
```

### DELETE /person/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/person/:id`

Exclusão de uma pessoa (associada a um cliente) no sistema Conexa.

É necessário que a pessoa não tenha vínculo com vendas, impressões e/ou correspondências para que a exclusão seja realizada!

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 62 | |

**Exemplos de resposta:**

- **(204) Success** — 204 No Content

Requisição do exemplo: `id` = 502. Sem corpo de resposta.

- **(401) Unauthorized** — 401 Unauthorized

Requisição do exemplo: `id` = 502

```json
{
 "message": "Authentication required"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "PERSON_01",
 "message": "Cannot delete this person as there are sales, prints or mail related to it"
 }
 ]
}
```

### GET /persons
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/persons?limit=20`

Listagem paginada de pessoas.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula. Consultar exemplo: (200) Success - Conexa Recorrência/Contabilidade.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de pessoas contendo o mesmo modelo de dados presente em GET /person/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 512,508,347 | IDs de pessoas | não |
| companyId[] | 8 | IDs de unidades | não |
| customerId[] | 450,216 | IDs de clientes | não |
| name | Tomás Miguel | Nome da pessoa | não |
| active | 1 | Situação da pessoa, sendo: 0 = inativo e 1 = ativo | não |
| rg | 439535864 | RG da pessoa | não |
| cpf | 93726775315 | CPF da pessoa | não |
| cellNumber | (99) 99999-9999 | Celular da pessoa (pode ser uma pesquisa parcial) | não |
| limit | 20 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca<br>Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success - Conexa Recorrência/Contabilidade** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/persons?id[]=10,15&limit=20` (o exemplo traz um body raw com `username`/`password` de exemplo, sem efeito em GET).

```json
{
 "data": [
 {
 "personId": 10,
 "address": {
 "zipCode": "11674771",
 "city": "Ribeirão Preto",
 "state": {
 "id": 26,
 "name": "São Paulo",
 "abbreviation": "SP"
 },
 "street": "Trecho Ana Júlia Rocha",
 "number": "63",
 "neighborhood": "Engenho Nogueira",
 "additionalDetails": "Bloco B"
 },
 "isForeign": false,
 "name": "Sophie Peixoto",
 "rg": "602458316",
 "issuingAuthority": "IFP",
 "cpf": "61573942855",
 "birthDate": "1984-01-14",
 "maritalStatus": "not informed",
 "sex": "I",
 "nationality": null,
 "placeOfBirth": null,
 "notes": null,
 "isCompanyPartner": false,
 "isGuarantor": false,
 "profession": "Mensageiro",
 "cellNumber": "4199493167",
 "phones": null,
 "emails": [
 "lorem@ipsum.dolor"
 ],
 "jobTitle": "Administrador de banco de dados DBA",
 "canReceiveMail": null,
 "photo": "",
 "resume": null,
 "isIndividualCustomer": false,
 "hasLoginAccess": false,
 "isActive": true,
 "customerId": 13,
 "companyId": 3
 }
 // ... mais 1 item omitido (personId 15, "Davi Lucca Cunha", customerId 8)
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(200) Success - Conexa Coworking** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/persons?cpf=93726775315&limit=20&offset=0`

```json
{
 "data": [
 {
 "personId": 408,
 "address": {
 "zipCode": null,
 "city": null,
 "state": null,
 "street": null,
 "number": null,
 "neighborhood": null,
 "additionalDetails": null
 },
 "isForeign": false,
 "name": "Theo Diego Igor Nascimento",
 "rg": "789456123",
 "issuingAuthority": "SSP BA",
 "cpf": "93726775315",
 "birthDate": "1994-01-16",
 "maritalStatus": "not informed",
 "sex": "M",
 "nationality": "Brasileiro(a)",
 "placeOfBirth": null,
 "notes": null,
 "isCompanyPartner": false,
 "isGuarantor": false,
 "profession": null,
 "cellNumber": "75999999999",
 "phones": null,
 "emails": null,
 "jobTitle": "Técnico em informática",
 "canReceiveMail": true,
 "photo": "",
 "resume": null,
 "isIndividualCustomer": false,
 "hasLoginAccess": false,
 "isActive": true,
 "printFeeId": null,
 "accessId": "",
 "urlLinkedin": "",
 "urlInstagram": "",
 "urlFacebook": "",
 "urlTwitter": "",
 "customerId": 450,
 "companyId": 3
 }
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/persons?companyId[]=8&cpf=93726775315`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "companyId",
 "messages": [
 "This company is disabled, or admin doesn't have permission to access it. The company must be enabled, or admin must have access to perform this action. Verify the company's status and access, then try again"
 ]
 }
 ]
}
```

## Plan

Endpoints que correspondem a Plano no sistema Conexa.

### POST /plan
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/plan`

Criação de um plano, utilizado no cadastro de contrato, no sistema Conexa.

#### Body

| **Index** | **Type** | **Description** | **Required** | **Conexa's Product** |
|---|---|---|---|---|
| companyId | integer | ID da unidade | Sim | Todos |
| name | string | Nome do plano (**deve ser único**) | Sim | Todos |
| serviceCategoryId | integer | ID da categoria de serviço | Sim | Todos |
| costCenterId | integer | ID do centro custo | Sim | Todos |
| description | string | Descrição do plano | Não | Todos |
| paymentPeriodicities | array of objects | Opções de periodicidade de pagamento | Não | Todos |
| paymentPeriodicities[].periodicity | string | Periodicidade de pagamento, podendo ser: **monthly**, **bimonthly**, **quarterly**, **semester** ou **yearly** | Sim, se existir um objeto de paymentPeriodicities | - |
| paymentPeriodicities[].amount | decimal | Valor do plano em determinada periodicidade | Sim, se existir um objeto de paymentPeriodicities | - |
| membershipFee | decimal | Taxa de adesão | Não | Todos |
| refundValue | decimal | Valor de deposito retornavel | Não | Todos |
| fidelityMonths | integer | Meses de fidelidade | Não | Todos |
| productQuotas | array of objects | Cotas de serviços/itens (produtos) que vão estar associadas ao plano | Não | Todos |
| productQuotas[].productId | integer | ID do serviço/item | Sim, se um objeto dentro de productQuotas for definido | - |
| productQuotas[].quantity | integer | Quantidade de cotas | Sim, se um objeto dentro de productQuotas for definido | - |
| nfseDescription | string | Descrição da nota fiscal | Não | Todos |
| descriptionReceipt | string | Descrição do recibo (depende de configuração) | Não | Conexa Coworking |
| discountOnRooms | decimal | Valor em percentual de desconto em salas | Não | Conexa Coworking |
| discountOnWorkstation | decimal | Valor em percentual de desconto em ambientes compartilhados | Não | Conexa Coworking |
| isSmsEnabled | boolean | Flag para verificar se envia SMS. Padrão: `false` | Não | Conexa Coworking |
| serviceCorrespondenceQuotas | object | Configura as cotas de atendimentos e correspondências (depende de configuração) | Não | Conexa Coworking |
| serviceCorrespondenceQuotas.limited | boolean | Define se a quantidade de atendimentos e correspondências é ou não limitada | Não | - |
| serviceCorrespondenceQuotas.messagesLimit | integer | Define o limite de atendimentos e correspondências. Definir como 0 para não adicionar cotas ao contrato | Sim, se serviceCorrespondenceQuotas.limited for `true` | - |
| serviceCorrespondenceQuotas.priceAdditionalMessage | decimal | Define o valor a ser pago caso o limite de atendimentos e correspondências seja ultrapassado | Sim, se serviceCorrespondenceQuotas.limited for `true` | - |
| bookingModels | array of objects | Lista de Modelos de Reserva (Estações de Trabalho do Ambiente Compartilhado) | Não | Conexa Coworking |
| bookingModels[].id | integer | ID do Modelo de reserva | Sim, se um objeto dentro de bookingModels for definido | - |
| bookingModels[].stations | integer | Quantidade de estações | Sim, se um objeto dentro de bookingModels for definido | - |
| privateSpaceIds | array | IDs de espaços privativos que o plano contempla | Não | Conexa Coworking |
| hourQuotas | array of objects | Pacotes de horas | Não | Conexa Coworking |
| hourQuotas[].hours | integer | Quantidade de horas da cota | Sim, se existir um objeto de hourQuotas | - |
| hourQuotas[].periodicity | string | Frequência de disponibilidade de cota, podendo ser: **daily**, **weekly** ou **monthly** | Sim, se existir um objeto de hourQuotas | - |
| hourQuotas[].spaceId | integer | ID do espaço | Sim, se existir um objeto de hourQuotas e groupId for vazio | - |
| hourQuotas[].groupId | integer | ID do grupo | Sim, se existir um objeto de hourQuotas e spaceId for vazio | - |

#### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID do plano criado |

**Body (raw)**
```json
{
    "companyId": 3,
    "name": "Gold Global",
    "serviceCategoryId": 1,
    "costCenterId": 1,
    "description": "<p>Gold Global.</p>\n<p>Contrate j&aacute;!</p>",
    "paymentPeriodicities": [
        {
            "periodicity": "monthly",
            "amount": 99.99
        }
    ],
    "membershipFee": 9.99,
    "refundValue": 5.25,
    "fidelityMonths": 12,
    "productQuotas": [
        {
            "quantity": 2,
            "productId": 2521
        }
    ],
    "nfseDescription": "Lorem ipsum dolor",
    "receiptDescription": "Lorem ipsum dolor sit amet",
    "discountOnRooms": 25,
    "discountOnWorkstation": 50,
    "isSmsEnabled": true,
    "serviceCorrespondenceQuotas": {
        "limited": true,
        "messagesLimit": 10,
        "priceAdditionalMessage": 1.50
    },
    "bookingModels": [
        {
            "id": 9,
            "stations": 1
        }
    ],
    "privateSpaceIds": [
        2128
    ],
    "hourQuotas": [
        {
            "hours": 4,
            "periodicity": "monthly",
            "groupId": 8
        },
        {
            "hours": 2,
            "periodicity": "monthly",
            "spaceId": 	4145
        }
    ]
}
```

**Exemplos de resposta:**

- **(201) Success - Conexa Recorrência todos os campos** — 201 Created

  Requisição do exemplo (body):
  ```json
  {
      "companyId": 3,
      "name": "Plus Horizon",
      "serviceCategoryId": 1,
      "costCenterId": 1,
      "description": "<p>Plano Horizon para 2 pessoas.</p>\n<p>Contrate j&aacute;!</p>",
      "paymentPeriodicities": [
          {
              "periodicity": "monthly",
              "amount": 99.99
          }
      ],
      "membershipFee": 9.99,
      "refundValue": 5.25,
      "fidelityMonths": 12,
      "productQuotas": [
          {
              "quantity": 2,
              "productId": 2119
          }
      ],
      "nfseDescription": "Lorem ipsum dolor"
  }
  ```
```json
{
    "id": 15
}
```

- **(201) Success - Conexa Coworking** — 201 Created

  Requisição do exemplo: igual ao body principal, sem `receiptDescription` e com a ordem dos campos de `hourQuotas` alterada (`groupId`/`spaceId` primeiro).
```json
{
    "id": 494
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo (body):
  ```json
  {
      "companyId": 3,
      "name": "Plus Horizon",
      "serviceCategoryId": 1,
      "costCenterId": 1,
      "description": "<p>Plano Horizon para 2 pessoas.</p>\n<p>Contrate j&aacute;!</p>",
      "paymentPeriodicities": [
          {
              "periodicity": "monthly",
              "amount": 99.99
          }
      ],
      "membershipFee": "$ 9.99",
      "refundValue": 5.25,
      "fidelityMonths": 12,
      "productQuotas": [
          {
              "quantity": 2,
              "productId": 2119
          }
      ],
      "nfseDescription": "Lorem ipsum dolor",
      // "receiptDescription": "Descrição recibo",
      // "discountOnRooms": 100,
      // "discountOnWorkstation": 20,
      // "isSmsEnabled": true,
      // Disponível caso o serviço de Correspodência ou atendimento esteja ativo
      // "serviceCorrespondenceQuotas": {
      //     "limited": true,
      //     "messagesLimit": 10,
      //     "priceAdditionalMessage": 1.50
      // },
      // Disponível caso Ambiente Compartilhado esteja ativo
      // "bookingModels": [
      //     {
      //         "stations": 1,
      //         "id": 1
      //     }
      // ],
      // Disponível caso Agenda de Salas esteja ativo
      // "privateSpaceIds": [
      //     2116
      // ],
      // Se Agenda de Salas ou Ambiente Compartilhado estiveram ativos
      // "hourQuotas": [
      //     {
      //         "hours": 4,
      //         "periodicity": "monthly",
      //         "groupId": 1
      //     },
      //     {
      //         "hours": 4,
      //         "periodicity": "monthly",
      //         "spaceId": 	2109
      //     }
      // ]
  }
  ```
```json
{
    "message": "Field validation error",
    "errors": [
        {
            "field": "membershipFee",
            "messages": [
                "Membership Fee must be float"
            ]
        }
    ]
}
```

- **(422) Unable to process** — 422 Unprocessable Entity

  Requisição do exemplo: igual ao body principal, porém com `productQuotas[].productId` = 2119, `receiptDescription` comentado (`// "receiptDescription": ...`) e comentários indicando disponibilidade ("Disponível caso o serviço de Correspodência ou atendimento esteja ativo", "Disponível caso Ambiente Compartilhado esteja ativo", "Disponível caso Agenda de Salas esteja ativo", "Se Agenda de Salas ou Ambiente Compartilhado estiveram ativos").
```json
{
    "message": "It was not possible to process your request",
    "errors": [
        {
            "code": "QUOTA_01",
            "message": "The product 2119 is not valid for quota"
        }
    ]
}
```

### GET /plan/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/plan/:id`

Recuperação dos dados de um Plano no Conexa.

> ⚠ Fique atento ao produto do seu sistema. Há campos que não serão retornados!

#### Response:

| **Index** | **Type** | **Description** | **Conexa's Product** |
|---|---|---|---|
| planId | integer | ID do plano | Todos |
| isActive | boolean | Status de ativo | Todos |
| isCustom | boolean | Flag se o plano foi criado de forma personalizada (através do cadastro de um contrato) | Todos |
| companyId | integer | ID da unidade | Todos |
| name | string | Nome do plano | Todos |
| description | string | Descrição do plano | Todos |
| serviceCategoryId | integer | ID da categoria de serviço | Todos |
| costCenterId | integer | ID do centro de custo | Todos |
| refundValue | decimal | Valor do depósito retornável | Todos |
| membershipFee | decimal | Taxa de adesão | Todos |
| fidelityMonths | integer | Quantidade de meses da fidelidade | Todos |
| nfseDescription | string | Descrição da NFS-e (depende de configuração) | Todos |
| paymentPeriodicities | object | Objeto com os valores de periodicidade. O objeto só terá as periodicidades presente no plano | Todos |
| paymentPeriodicities.monthly | decimal | Valor mensal | - |
| paymentPeriodicities.bimonthly | decimal | Valor bimestral | - |
| paymentPeriodicities.quarterly | decimal | Valor trimestral | - |
| paymentPeriodicities.semester | decimal | Valor semestral | - |
| paymentPeriodicities.yearly | decimal | Valor anual | - |
| productQuotas | array of objects | Lista de Cotas de Serviços/Itens | Todos |
| productQuotas[].id | integer | ID da cota de serviços/itens | - |
| productQuotas[].productId | integer | ID do serviço/item | - |
| productQuotas[].quota | integer | Quantidade de cotas para o serviço/item | - |
| createdAt | string | Data de criação. Formato: W3C (**Y-m-d\TH:i:sP**) | Todos |
| updatedAt | string | Data de atualização. Formato: W3C (**Y-m-d\TH:i:sP**) | Todos |
| receiptDescription | string | Descrição que aparecerá no recibo de locação (dependente de configuração) | Conexa Coworking |
| isSmsEnabled | boolean | Flag de envio de SMS | Conexa Coworking |
| privateSpaceIds | array of integer | Lista de IDs de espaços privativos | Conexa Coworking |
| discountOnRooms | decimal | Percentual de desconto em sala de reunião | Conexa Coworking |
| discountOnWorkstation | decimal | Percentual de desconto em ambiente compartilhado | Conexa Coworking |
| receiptDescription | string | Descrição da Fatura/Recibo (depende de configuração) | Conexa Coworking |
| serviceCorrespondenceQuotas | object | Cotas de atendimento e correspondência (depende de configuração) | Conexa Coworking |
| serviceCorrespondenceQuotas.limited | boolean | Flag se a quantidade de atendimentos e correspondências são limitadas | - |
| serviceCorrespondenceQuotas.messagesLimit | integer | Limite de atendimentos e correspondências | - |
| serviceCorrespondenceQuotas.priceAdditionalMessage | decimal | Valor a ser pago caso o limite de atendimentos e correspondências seja ultrapassado | - |
| bookingModels | array of objects | Lista de Modelos de Reserva (Estações de Trabalho do Ambiente Compartilhado) | Conexa Coworking |
| bookingModels[].id | integer | ID do modelo de reserva | - |
| bookingModels[].name | string | Nome do modelo de reserva | - |
| bookingModels[].shareSpaceId | integer | ID do ambinete compartilhado da reserva | - |
| bookingModels[].frequency | string | Frequência da reserva. Podendo ser: **weekly** ou **monthly** | - |
| bookingModels[].isActive | boolean | Flag se o modelo de reserva está ativo | - |
| bookingModels[].startHour | string | Horário de início da reserva. Formato: **hh:mm** | - |
| bookingModels[].endHour | string | Horário de término da reserva. Formato: **hh:mm** | - |
| bookingModels[].resume | string | Resumo, em linguagem natural, do modelo de reserva | - |
| bookingModels[].daysOfWeek | array of string | Lista de dias da semana do modelo de reserva | - |
| bookingModels[].monthlyType | string | Informação se a reserva é em um dia ou data específica caso a frequência seja **monthly**. Podendo ser: **day** ou **date** | - |
| bookingModels[].createdAt | string | Data de criação do modelo de reserva. Formato: W3C (**Y-m-d\TH:i:sP**) | - |
| bookingModels[].updatedAt | string | Data de atualização do modelo de reserva. Formato: W3C (**Y-m-d\TH:i:sP**) | - |
| hourQuotas | array of objects | Lista de Cotas de Horas em Salas de Reunião, Ambientes Compartilhados ou Grupos de Salas | Conexa Coworking |
| hourQuotas[].id | integer | ID do pacote de horas definida na cota de horas | - |
| hourQuotas[].name | string | Nome do pacote de horas definida na cota de horas | - |
| hourQuotas[].spaceId | integer | Espaço de trabalho definido na cota de horas | - |
| hourQuotas[].groupId | integer | Grupo de Salas definida na cota de horas | - |
| hourQuotas[].quantity | integer | Quantidade de horas definida na cota de horas | - |
| hourQuotas[].validityType | string | Período de validade da cota. Podendo ser: **Daily**, **Weekly** ou **Monthly** | - |
| hourQuotas[].createdAt | string | Data de criação. Formato: W3C (**Y-m-d\TH:i:sP**) | - |
| hourQuotas[].updatedAt | string | Data de atualização. Formato: W3C (**Y-m-d\TH:i:sP**) | - |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 15 | |

**Exemplos de resposta:**

- **(200) Success - Conexa Coworking** — 200 OK

  Requisição do exemplo: `id` = 555
```json
{
    "companyId": 3,
    "serviceCategoryId": 1,
    "costCenterId": 1,
    "fidelityMonths": 3,
    "refundValue": 20,
    "membershipFee": 200.02,
    "name": "Contrato com Horas",
    "description": null,
    "productQuotas": [
        {
            "id": 41,
            "productId": 2366,
            "quota": 6
        }
        // ... mais 6 itens omitidos
    ],
    "paymentPeriodicities": {
        "monthly": 300,
        "bimonthly": 550,
        "quarterly": 800,
        "semester": 1550,
        "yearly": 3000
    },
    "hourQuotas": [
        {
            "id": 78,
            "name": "Horas do Plano Contratado (160h)",
            "spaceId": 2591,
            "groupId": null,
            "quantity": 160,
            "validityType": "Monthly",
            "createdAt": null,
            "updatedAt": "2024-03-13T18:00:42-03:00"
        }
        // ... mais 2 itens omitidos
    ],
    "discountOnRooms": 50,
    "privateSpaceIds": [
        4119,
        4123
    ],
    "bookingModels": [
        {
            "id": 1,
            "name": "Full Time (24 Horas x 7 dias da semana)",
            "shareSpaceId": 2104,
            "frequency": "Weekly",
            "isActive": true,
            "startHour": "00:00",
            "endHour": "23:59",
            "resume": "Toda semana, domingo, segunda-feira, terça-feira, quarta-feira, quinta-feira, sexta-feira, sábado, das 00:00 às 23:59",
            "daysOfWeek": [
                "Sunday",
                "Monday",
                "Tuesday",
                "Wednesday",
                "Thursday",
                "Friday",
                "Saturday"
            ],
            "monthlyType": null,
            "createdAt": "2017-09-28T20:42:42-03:00",
            "updatedAt": "2018-10-15T20:40:44-03:00"
        }
    ],
    "discountOnWorkstation": 50,
    "isSmsEnabled": false,
    "nfseDescription": null,
    "receiptDescription": null,
    "serviceCorrespondenceQuotas": {
        "limited": true,
        "messagesLimit": 30,
        "priceAdditionalMessage": 20
    },
    "planId": 555,
    "isActive": true,
    "createdAt": "2024-03-13T18:00:42-03:00",
    "updatedAt": "2024-04-10T21:51:16-03:00",
    "isCustom": false,
    "isOnlineContractingEnabled": false
}
```

- **(200) Success - Conexa Recorrência** — 200 OK

  Requisição do exemplo: `id` = 146
```json
{
    "companyId": 3,
    "serviceCategoryId": 45,
    "costCenterId": 1,
    "fidelityMonths": 0,
    "refundValue": 0,
    "membershipFee": 0,
    "name": "Clube Fogo",
    "description": null,
    "productQuotas": null,
    "paymentPeriodicities": {
        "monthly": 300
    },
    "planId": 146,
    "isActive": true,
    "createdAt": "2024-06-05T14:25:04-03:00",
    "updatedAt": "2024-06-05T14:25:04-03:00",
    "isCustom": false,
    "isOnlineContractingEnabled": false
}
```

- **(404) Not found** — 404 Not Found

  Requisição do exemplo: `id` = 442
```json
{
    "message": "This Plan does not exist or you have no permission to access it."
}
```

### PATCH /plan/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/plan/:id`

Atualiza um plano, utilizado no cadastro de contrato, no sistema Conexa.

#### Body

| **Index** | **Type** | **Description** | **Required** | **Conexa's Product** |
|---|---|---|---|---|
| companyId | integer | ID da unidade | Não | Todos |
| name | string | Nome do plano (**deve ser único**) | Não | Todos |
| serviceCategoryId | integer | ID da categoria de serviço | Não | Todos |
| costCenterId | integer | ID do centro custo | Não | Todos |
| description | string | Descrição do plano | Não | Todos |
| paymentPeriodicities | array of objects | Opções de periodicidade de pagamento | Não | Todos |
| paymentPeriodicities[].periodicity | string | Periodicidade de pagamento, podendo ser: **monthly**, **bimonthly**, **quarterly**, **semester** ou **yearly** | Sim, se existir um objeto de paymentPeriodicities | - |
| paymentPeriodicities[].amount | decimal | Valor do plano para a periodicidade | Sim, se existir um objeto de paymentPeriodicities | - |
| membershipFee | decimal | Taxa de adesão | Não | Todos |
| refundValue | decimal | Valor de depósito retornável | Não | Todos |
| fidelityMonths | integer | Quantidade de meses de fidelidade | Não | Todos |
| productQuotas | array of objects | Lista de cotas de serviços/itens (produtos) vinculadas ao plano | Não | Todos |
| productQuotas[].productId | integer | ID do serviço/item | Sim, se um objeto dentro de productQuotas for definido | - |
| productQuotas[].quantity | integer | Quantidade de cotas | Sim, se um objeto dentro de productQuotas for definido | - |
| dueDay | integer | Dia do vencimento do plano "Cliente Avulso" | Não | Todos |
| nfseDescription | string | Descrição da nota fiscal | Não | Todos |
| receiptDescription | string | Descrição do recibo (depende de configuração) | Não | Conexa Coworking |
| discountOnRooms | decimal | Valor em percentual de desconto para reserva em salas | Não | Conexa Coworking |
| discountOnWorkstation | decimal | Valor em percentual de desconto para reserva em ambientes compartilhados | Não | Conexa Coworking |
| isSmsEnabled | boolean | Flag de envio de SMS | Não | Conexa Coworking |
| serviceCorrespondenceQuotas | object | Configura as cotas de atendimentos e correspondências (depende de configuração) | Não | Conexa Coworking |
| serviceCorrespondenceQuotas.limited | boolean | Define se a quantidade de atendimentos e correspondências é ou não limitada | Não | - |
| serviceCorrespondenceQuotas.messagesLimit | integer | Define o limite de atendimentos e correspondências. Definir como 0 para não adicionar cotas ao contrato | Sim, se serviceCorrespondenceQuotas.limited for `true` | - |
| serviceCorrespondenceQuotas.priceAdditionalMessage | decimal | Define o valor adicional por atendimentos e correspondências, caso seja ultrapassado | Sim, se serviceCorrespondenceQuotas.limited for `true` | - |
| bookingModels | array of objects | Lista de modelos de reserva (Estações de Trabalho do Ambiente Compartilhado) | Não | Conexa Coworking |
| bookingModels[].id | integer | ID do modelo de reserva | Sim, se um objeto dentro de bookingModels for definido | - |
| bookingModels[].stations | integer | Quantidade de estações | Sim, se um objeto dentro de bookingModels for definido | - |
| privateSpaceIds | array | Lista de IDs de espaços privativos associados ao plano | Não | Conexa Coworking |
| hourQuotas | array of objects | Lista de cotas de horas para uso de salas ou ambientes compartilhados | Não | Conexa Coworking |
| hourQuotas[].hours | integer | Quantidade de horas inclusas | Sim, se existir um objeto de hourQuotas | - |
| hourQuotas[].periodicity | string | Frequência de disponibilidade de cota, podendo ser: **daily**, **weekly** ou **monthly** | Sim, se existir um objeto de hourQuotas | - |
| hourQuotas[].spaceId | integer | ID do espaço | Sim, se existir um objeto de hourQuotas e groupId for vazio | - |
| hourQuotas[].groupId | integer | ID do grupo | Sim, se existir um objeto de hourQuotas e spaceId for vazio | - |

#### Response

Mesmo modelo de dados retornado em GET /plan/:id

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 500 | |

**Body (raw)**
```json
{
    "companyId": 3,
    "name": "4AllDevs Global",
    "serviceCategoryId": 1,
    "costCenterId": 1,
    "description": "<p>4AllDevs Global.</p>\n<p>Contrate j&aacute;!</p>",
    "paymentPeriodicities": [
        {
            "periodicity": "monthly",
            "amount": 99.99
        }
    ],
    "membershipFee": 9.99,
    "refundValue": 5.25,
    "fidelityMonths": 12,
    "productQuotas": [
        {
            "quantity": 2,
            "productId": 2521
        }
    ],
    // "dueDay": 5,
    "nfseDescription": "Lorem ipsum dolor",
    "receiptDescription": "Lorem ipsum dolor sit amet",
    "discountOnRooms": 25,
    "discountOnWorkstation": 50,
    "isSmsEnabled": true,
    "serviceCorrespondenceQuotas": {
        "limited": false,
        "messagesLimit": 10,
        "priceAdditionalMessage": 1.50
    },
    "bookingModels": [
        {
            "id": 9,
            "stations": 1
        }
    ],
    "privateSpaceIds": [
        2128
    ],
    "hourQuotas": [
        {
            "hours": 4,
            "periodicity": "monthly",
            "groupId": 8
        },
        {
            "hours": 2,
            "periodicity": "monthly",
            "spaceId": 	4145
        }
    ]
}
```

**Exemplos de resposta:**

- **(200) Success - Change only payment periodicity** — 200 OK

  Requisição do exemplo: `id` = 23; body:
  ```json
  {
      "paymentPeriodicities": [
          {
              "periodicity": "monthly",
              "amount": 159.99
          },
          {
              "periodicity": "bimonthly",
              "amount": 299.99
          }
      ]
  }
  ```
```json
{
    "companyId": 3,
    "serviceCategoryId": 1,
    "costCenterId": 1,
    "fidelityMonths": 12,
    "refundValue": 5.25,
    "membershipFee": 9.99,
    "name": "[Prime] Gestão de Postagens",
    "description": "Fazemos a gest&atilde;o de postagens nas plataformas:&nbsp;\n\n\nWhatsApp Status\nInstagram\nFacebook\nTiktok\nYoutube Shorts\nLinkedin\n",
    "productQuotas": [
        {
            "id": 58,
            "productId": 2153,
            "quota": 2
        }
    ],
    "paymentPeriodicities": {
        "monthly": 159.99,
        "bimonthly": 299.99
    },
    "nfseDescription": "Lorem ipsum dolor",
    "planId": 23,
    "isActive": true,
    "createdAt": "2025-08-09T12:12:29-03:00",
    "updatedAt": "2025-10-23T10:21:29-03:00",
    "isCustom": false,
    "isOnlineContractingEnabled": false
}
```

- **(200) Success - Conexa Recorrência/Contabilidade** — 200 OK

  Requisição do exemplo: `id` = 23; body:
  ```json
  {
      "name": "[Prime] Gestão de Postagens",
      "serviceCategoryId": 1,
      "costCenterId": 1,
      "description": "<p>Fazemos a gest&atilde;o de postagens nas plataformas:&nbsp;</p>\n\n<ul>\n<li>WhatsApp Status</li>\n<li>Instagram</li>\n<li>Facebook</li>\n<li>Tiktok</li>\n<li>Youtube Shorts</li>\n<li>Linkedin</li>\n</ul>",
      "paymentPeriodicities": [
          {
              "periodicity": "monthly",
              "amount": 159.99
          }
      ],
      "membershipFee": 9.99,
      "refundValue": 5.25,
      "fidelityMonths": 12,
      "productQuotas": [
          {
              "quantity": 2,
              "productId": 2153
          }
      ],
      // "dueDay": 5,
      "nfseDescription": "Lorem ipsum dolor"
  }
  ```
```json
{
    "companyId": 3,
    "serviceCategoryId": 1,
    "costCenterId": 1,
    "fidelityMonths": 12,
    "refundValue": 5.25,
    "membershipFee": 9.99,
    "name": "[Prime] Gestão de Postagens",
    "description": "Fazemos a gest&atilde;o de postagens nas plataformas:&nbsp;\n\n\nWhatsApp Status\nInstagram\nFacebook\nTiktok\nYoutube Shorts\nLinkedin\n",
    "productQuotas": [
        {
            "id": 58,
            "productId": 2153,
            "quota": 2
        }
    ],
    "paymentPeriodicities": {
        "monthly": 159.99
    },
    "nfseDescription": "Lorem ipsum dolor",
    "planId": 23,
    "isActive": true,
    "createdAt": "2025-08-09T12:12:29-03:00",
    "updatedAt": "2025-08-09T12:28:09-03:00",
    "isCustom": false,
    "isOnlineContractingEnabled": false
}
```

- **(200) Success - Conexa Coworking** — 200 OK

  Requisição do exemplo: igual ao body principal, sem a linha `// "dueDay": 5` e com `serviceCorrespondenceQuotas.limited` = `true`.
```json
{
    "companyId": 3,
    "serviceCategoryId": 1,
    "costCenterId": 1,
    "fidelityMonths": 12,
    "refundValue": 5.25,
    "membershipFee": 9.99,
    "name": "4AllDevs Global",
    "description": "4AllDevs Global.\nContrate j&aacute;!",
    "productQuotas": [
        {
            "id": 42,
            "productId": 2521,
            "quota": 2
        }
    ],
    "paymentPeriodicities": {
        "monthly": 99.99
    },
    "hourQuotas": [
        {
            "id": 80,
            "name": "Horas do Plano Contratado (4h)",
            "spaceId": null,
            "groupId": 8,
            "quantity": 4,
            "validityType": "Monthly",
            "createdAt": null,
            "updatedAt": "2025-10-23T09:15:54-03:00"
        },
        {
            "id": 81,
            "name": "Horas do Plano Contratado (2h)",
            "spaceId": 4145,
            "groupId": null,
            "quantity": 2,
            "validityType": "Monthly",
            "createdAt": null,
            "updatedAt": "2025-10-23T09:15:54-03:00"
        }
    ],
    "discountOnRooms": 25,
    "privateSpaceIds": [
        2128
    ],
    "bookingModels": [
        {
            "id": 9,
            "name": "DEV Full Time",
            "shareSpaceId": 2582,
            "frequency": "Weekly",
            "isActive": true,
            "startHour": "07:00",
            "endHour": "19:00",
            "resume": "Toda semana, segunda-feira, terça-feira, quarta-feira, quinta-feira, sexta-feira, sábado das 07:00 às 19:00",
            "daysOfWeek": [
                "Monday",
                "Tuesday",
                "Wednesday",
                "Thursday",
                "Friday",
                "Saturday"
            ],
            "monthlyType": null,
            "createdAt": "2020-03-03T11:14:53-03:00",
            "updatedAt": "2020-03-03T11:14:53-03:00"
        }
    ],
    "discountOnWorkstation": 50,
    "isSmsEnabled": true,
    "nfseDescription": "Lorem ipsum dolor",
    "receiptDescription": "Lorem ipsum dolor sit amet",
    "serviceCorrespondenceQuotas": {
        "limited": true,
        "messagesLimit": 10,
        "priceAdditionalMessage": 1.5
    },
    "planId": 500,
    "isActive": true,
    "createdAt": "2025-07-03T09:20:07-03:00",
    "updatedAt": "2025-09-18T11:51:58-03:00",
    "isCustom": false,
    "isOnlineContractingEnabled": false
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo: igual ao body principal, com `serviceCorrespondenceQuotas.limited` = `true` e `paymentPeriodicities` sem o valor:
  ```json
  "paymentPeriodicities": [
      {
          "periodicity": "monthly",
          // "amount": 99.99
      }
  ],
  ```
```json
{
    "message": "Field validation error",
    "errors": [
        {
            "field": "paymentPeriodicities.amount",
            "messages": [
                "Amount cannot be blank"
            ]
        }
    ]
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

  Requisição do exemplo: `name` = "Gold Global", com `"dueDay": 5, // verificar se é condicionado ao F.A.` (logo após `costCenterId`), `description` = "<p>Gold Global.</p>\n<p>Contrate j&aacute;!</p>", `serviceCorrespondenceQuotas.limited` = `true`; demais campos iguais ao body principal.
```json
{
    "message": "It was not possible to process your request",
    "errors": [
        {
            "code": "PLAN_15",
            "message": "The due day can only be updated for the \"Cliente Avulso\" plan."
        }
    ]
}
```

### DELETE /plan/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/plan/:id`

Exclusão de um plano no Conexa.

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 502 | |

**Exemplos de resposta:**

- **(204) Success** — 204 No Content

  (sem corpo)

- **(404) Not found** — 404 Not Found

  Requisição do exemplo: `id` = 5021
```json
{
    "message": "This Plan does not exist or you have no permission to access it"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

  Requisição do exemplo: `id` = 500
```json
{
    "message": "It was not possible to process your request",
    "errors": [
        {
            "code": "PLAN_08",
            "message": "Unable to delete this plan. There are contracts linked to it, or it is the “Cliente Avulso” plan, which cannot be removed."
        }
    ]
}
```

### GET /plans
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/plans?limit=10`

Listagem paginada de Planos.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Planos contendo o mesmo modelo de dados presente em GET /plan/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 465 | IDs dos planos que desejamos obter | não |
| companyId[] | 3 | IDs das unidades as quais os planos estão associados | não |
| name | Plano Alpha | Nome do plano que estamos buscando | não |
| isActive | 1 | Indica se os planos buscados estão ativos ou não | não |
| isOnlineContractingEnabled | 1 | Se os planos devem ter a contratação online ativa | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca<br>Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success - Conexa Coworking** — 200 OK

  Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/plans?limit=10&offset=0`
```json
{
    "data": [
        {
            "companyId": 3,
            "serviceCategoryId": 1,
            "costCenterId": 1,
            "fidelityMonths": 0,
            "refundValue": 0,
            "membershipFee": 0,
            "name": "bri",
            "description": null,
            "productQuotas": null,
            "paymentPeriodicities": {
                "monthly": 345.43
            },
            "hourQuotas": null,
            "discountOnRooms": 0,
            "privateSpaceIds": null,
            "bookingModels": null,
            "discountOnWorkstation": null,
            "isSmsEnabled": false,
            "nfseDescription": null,
            "receiptDescription": null,
            "serviceCorrespondenceQuotas": null,
            "planId": 465,
            "isActive": true,
            "createdAt": "2022-03-28T13:25:01-03:00",
            "updatedAt": "2022-03-28T13:25:01-03:00",
            "isCustom": false,
            "isOnlineContractingEnabled": true
        }
        // ... mais 4 itens omitidos
    ],
    "pagination": {
        "limit": 10,
        "offset": 0,
        "hasNext": false
    }
}
```

- **(200) Success - Conexa Recorrência** — 200 OK
```json
{
    "data": [
        {
            "companyId": 3,
            "serviceCategoryId": 1,
            "costCenterId": 1,
            "fidelityMonths": 24,
            "refundValue": 0,
            "membershipFee": 0,
            "name": "Aluguel Residencial - Apartamento/ Casa/Sobrado",
            "description": null,
            "productQuotas": null,
            "paymentPeriodicities": {
                "monthly": 0
            },
            "planId": 44,
            "isActive": true,
            "createdAt": "2022-07-14T18:30:34-03:00",
            "updatedAt": "2023-08-15T16:26:04-03:00",
            "isCustom": false,
            "isOnlineContractingEnabled": false
        }
        // ... mais 4 itens omitidos
    ],
    "pagination": {
        "limit": 10,
        "offset": 0,
        "hasNext": false
    }
}
```

- **(400) - Field validation error** — 400 Bad Request

  Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/plans?companyId[]=6`
```json
{
    "message": "Field validation error",
    "errors": [
        {
            "field": "companyId",
            "messages": [
                "This company is disabled, or taison doesn't have permission to access it. The company must be enabled, or taison must have access to perform this action. Verify the company's status and access, then try again"
            ]
        }
    ]
}
```

## Contract

Endpoints que correspondem a Contrato no sistema Conexa.

### POST /contract
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/contract`

Cadastro de um contrato para um Cliente no sistema Conexa.

#### Body:

| **Index** | **Type** | **Description** | **Required** | **Conexa's Product** |
|---|---|---|---|---|
| planId | integer | ID do plano | Sim | Todos |
| customerId | integer | ID do cliente | Sim | Todos |
| paymentFrequency | integer | Periodicidade do pagamendo do contrato conforme o plano, podendo ser: **monthly**, **bimonthly**, **quarterly**, **semester** e **yearly** | Sim | Todos |
| startDate | string | Data de início. Formato: **yyyy-MM-dd** | Sim | Todos |
| endDate | string | Data de encerramento. Formato: **yyyy-MM-dd** | Não | Todos |
| firstDueDate | string | Determina a data de vencimento da primeira parcela. Formato **yyyy-mm-dd** | Sim (caso o cliente utilize faturamento automático) | Todos |
| dueDay | integer | Dia de vencimento do contrato | Sim (caso seja o primeiro contrato do cliente, ou caso o cliente utilize faturamento automático) | Todos |
| fidelityDate | string | Data de fidelidade. Formato: **yyyy-MM-dd** | Não | Todos |
| amount | decimal | Valor do contrato¹ | Não | Todos |
| discountValue | decimal | Valor do desconto aplicado ao valor do contrato (em reais) | Não (0 por padrão) | Todos |
| sellerId | integer | ID do vendedor (usuário) | Não (deve ser enviado em requisições que a autenticação é realizada pelo API Token) | Todos |
| contractSummary | string | Descrição resumida do contrato | Não | Todos |
| notes | string | Observações | Não | Todos |
| membershipFee | decimal | Taxa de adesão do contrato | Não | Todos |
| generateSales | string | Define a partir de quando deve gerar as vendas, podendo ser: **firstOccurrence**, **currentOccurrence, nextOccurrence** ou **firstOccurrenceSettleRetroactive** | Não (**firstOccurrence** por padrão) | Todos |
| expenseSettlement | object | Configura informações necessárias para quitar as cobranças retroativas, caso generateSales for **firstOccurrenceSettleRetroactive**. | Somente se generateSales for **firstOccurrenceSettleRetroactive** | Todos |
| expenseSettlement.receivingMethodId | integer | ID do meio de recebimento a ser utilizado para quitar as vendas retroativas | Somente se generateSales for **firstOccurrenceSettleRetroactive** | Todos |
| expenseSettlement.accountId | integer | ID da conta bancária a ser utilizada para quitar as vendas retroativas | Somente se generateSales for **firstOccurrenceSettleRetroactive** | Todos |
| prorataType | string | Define a forma como a prorata dese ser cálculada. Podendo ser: **startOfMonth**, **notCalculate** ou **perDueDate** (está última depende da configuração do sistema) | Não (configuração do sistema por padrão) | Todos |
| nfseDescription | string | Descrição utilizada na NFSe | Não | Todos |
| refund | object / null | Configura os dados do depósito retornável. Informe **null** para não gerar, mesmo que esteja configurado no plano | Não | Todos |
| refund.amount | decimal | Valor do depósito retornável | Não | - |
| refund.dateLimit | string | Data de vencimento do depósito retornável | Sim, se refund.amount for preenchido com um valor diferente de zero | - |
| refund.isToGenerateRefundBillet | boolean | Define se deve ser gerado um boleto do depósito retornável | Sim, se refund.amount for preenchido com um valor diferente de zero | - |
| complementaryServices | array of objects | Define os serviços complementares que serão adicionados ao contrato | Não | Todos |
| complementaryServices[].productOrServiceId | integer | Id do produto ou serviço | Sim | - |
| complementaryServices[].quantity | integer | Quantidade do produto ou serviço | Sim | - |
| complementaryServices[].amount | decimal | Valor final do serviço | Não. Informe caso queira um valor personalizado | - |
| complementaryServices[].notes | string | Observações | Não | - |
| extraFields | array of objects / null | Lista de campos extras do contrato. Enviar **null** ou omitir para não alterar. Os campos extras devem ser do tipo **contract** | Não | Todos |
| extraFields[].id | integer | ID do campo extra | Sim | - |
| extraFields[].value | string | Valor do campo extra | Sim | - |
| discountOnRooms | decimal | Desconto (%) aplicado às reservas de salas realizadas pelo contratante | Não | Conexa Coworking |
| discountOnWorkstation | decimal | Desconto (%) aplicado às reservas de ambientes compartilhados realizadas pelo contratante | Não | Conexa Coworking |
| privateSpaceId | integer | ID do Escritório Privativo vinculado ao Contrato | Não | Conexa Coworking |
| isSmsEnabled | boolean | Indica se o envio de recados via SMS está habilitado no contrato | Não | Conexa Coworking |
| calculateProrataHourPackage | boolean | Define se deve ser realizado o cálculo do prorata nos pacotes de horas | Não (false por padrão) | Conexa Coworking |
| serviceCorrespondeceQuotas | object | Configura as cotas de Atendimento e Correpondência | Não | Conexa Coworking |
| serviceCorrespondeceQuotas.limited | boolean | Define se a quantidade de atendimentos ou correspondências é ou não limitada | Não | - |
| serviceCorrespondeceQuotas.messagesLimit | integer | Define o limite de atendimentos ou correspondências. Definir como 0 para não adicionar cotas ao contrato | Sim, se serviceCorrespondeceQuotas.limited for *true* | - |
| serviceCorrespondeceQuotas.priceAdditionalMessage | decimal | Define o valor a ser pago por atendimentos ou correspondências caso o limite seja ultrapassado | Sim, se serviceCorrespondeceQuotas.limited for *true* | - |

¹ Se o campo `complementaryServices` for utilizado, o valor final do contrato será a soma do campo `amount` com os campos `complementaryServices[].amount` de cada objeto. Na requisição de exemplo **(201) Success - Cadastro de contrato com serviços complementares** de POST /contract, temos: R$ 1.500,00 (valor do contrato) + R$ 200,00 (produto/serviço complementar 1) + R$ 250,00 (produto/serviço complementar 2), totalizando: R$ 1.950,00 sendo este o valor final do contrato!

#### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID do contrato criado |

**Body (raw)**
```json
{
    "planId": 12,
    "customerId": 42,
    "paymentFrequency": "monthly",
    "startDate": "2024-10-01",
    "endDate": "2025-09-30",
    "dueDay": 11,
    "fidelityDate": "2024-07-01",
    "amount": 1500,
    "discountValue": 100,
    "sellerId": 531,
    "contractSummary": "Contrato de locação de espaço",
    "notes": "O cliente realizou o pagamento antecipadamente",
    "membershipFee": 59.99,
    "generateSales": "firstOccurrence",
    "prorataType": "startOfMonth",
    "nfseDescription": "Lorem ipsun dolor",
    "refund": {
        "amount": 59.99,
        "dateLimit": "2024-04-30",
        "isToGenerateRefundBillet": false
    },
    "complementaryServices": [
        {
            "productOrServiceId": 2113,
            "quantity":3,
            "amount": 200,
            "notes": "Lorem ipsun dolor 1"
        },
        {
            "productOrServiceId": 2521,
            "quantity": 2,
            "amount": 250,
            "notes": "Lorem ipsun dolor 2"
        }
    ],
    "discountOnRooms": 5,
    "discountOnWorkstation": 10,
    "privateSpaceId": 2590,
    "isSmsEnabled": true,
    "calculateProrataHourPackage": true,
    "serviceCorrespondenceQuotas": {
        "limited": true,
        "messagesLimit": 61,
        "priceAdditionalMessage": 101
    },
    "extraFields": [
        {
            "id": 1,
            "value": "Valor do campo extra 1"
        },
        {
            "id": 2,
            "value": "Valor do campo extra 2"
        }
    ]
}
```

**Exemplos de resposta:**

- **(201) Success - Conexa Recorrência: cadastro simples do primeiro contrato** — 201 Created

  Requisição do exemplo (body):
  ```json
  {
      "planId": 13,
      "customerId": 31,
      "startDate": "2023-06-01",
      "paymentFrequency": "monthly",
      "dueDay": 5
  }
  ```
```json
{
    "id": 2
}
```

- **(201) Success - Conexa Recorrência: cadastro simples** — 201 Created

  Requisição do exemplo (body):
  ```json
  {
      "planId": 11,
      "customerId": 31,
      "startDate": "2023-06-01",
      "paymentFrequency": "bimonthly"
  }
  ```
```json
{
    "id": 4
}
```

- **(201) Success - Conexa Recorrência** — 201 Created

  Requisição do exemplo (body):
  ```json
  {
      "planId": 13,
      "customerId": 31,
      "startDate": "2023-06-01",
      "endDate": "2024-06-02",
      "paymentFrequency": "monthly",
      "dueDay": 5,
      "fidelityDate": "2024-01-01",
      "amount": 1500,
      "discountValue": 100,
      "contractSummary": "Contrato de locação de espaço",
      "notes": "O cliente realizou o pagamento antecipadamente",
      "membershipFee": 59.99,
      "generateSales": "nextOccurrence",
      "prorataType": "notCalculate",
      "nfseDescription": "Lorem ipsun dolor"
  }
  ```
```json
{
    "id": 5
}
```

- **(201) Success - Conexa Coworking** — 201 Created

  Requisição do exemplo (body):
  ```json
  {
      "planId": 442,
      "customerId": 609,
      "startDate": "2024-03-11",
      "endDate": "2024-10-31",
      "paymentFrequency": "monthly",
      "dueDay": 5,
      "fidelityDate": "2024-07-01",
      "amount": 1500,
      "discountValue": 100,
      "contractSummary": "Contrato de locação de espaço",
      "notes": "O cliente realizou o pagamento antecipadamente",
      "membershipFee": 59.99,
      "generateSales": "firstOccurrence",
      "prorataType": "startOfMonth",
      "nfseDescription": "Lorem ipsun dolor",
      "discountOnRooms": 5,
      "discountOnWorkstation": 10,
      "privateSpaceId": 2590,
      "isSmsEnabled": true,
      "calculateProrataHourPackage": true,
      "serviceCorrespondenceQuotas": {
          "limited": true,
          "messagesLimit": 61,
          "priceAdditionalMessage": 101
      }
  }
  ```
```json
{
    "id": 1271
}
```

- **(201) Success - Cadastro de contrato informando um vendedor específico** — 201 Created

  Requisição do exemplo (body):
  ```json
  {
      "planId": 248,
      "customerId": 31,
      "sellerId":531,
      "startDate": "2024-06-01",
      "paymentFrequency": "monthly"
  }
  ```
```json
{
    "id": 1326
}
```

- **(201) Success - Cadastro de contrato informando serviços/produtos complementares** — 201 Created

  Requisição do exemplo (body):
  ```json
  {
      "planId": 12,
      "customerId": 42,
      "startDate": "2024-10-01",
      "endDate": "2025-09-30",
      "paymentFrequency": "monthly",
      "dueDay": 11,
      "amount": 1500,
      "complementaryServices": [
          {
              "productOrServiceId": 2113,
              "quantity":3,
              "amount": 200,
              "notes": "Lorem ipsun dolor 1"
          },
          {
              "productOrServiceId": 2124,
              "quantity": 2,
              "amount": 250,
              "notes": "Lorem ipsun dolor 2"
          }
      ]
  }
  ```
```json
{
    "id": 29
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo (body):
  ```json
  {
      "planId": 13,
      "customerId": 31,
      "startDate": "2023-06-01",
      "endDate": "2024-06-02",
      "paymentFrequency": "monthly",
      "dueDay": 5,
      "amount": 1500,
      "discountValue": 100,
      "contractSummary": "Contrato de locação de espaço",
      "notes": "O cliente realizou o pagamento antecipadamente",
      "membershipFee": 59.99,
      "generateSales": "nextOccurrence",
      "prorataType": "notCalculate",
      "nfseDescription": "Lorem ipsun dolor",
      "discountOnRooms": 2,
      "discountOnWorkstation": 1,
      "isSmsEnabled": false,
      "serviceCorrespondenceQuotas": {
          "limited": true,
          "messagesLimit": 100,
          "priceAdditionalMessage": 10
      }
  }
  ```
```json
{
    "message": "Field validation error",
    "errors": [
        {
            "field": "prorataType",
            "messages": [
                "Failed to set, \"prorataType\" field does not exist or is not available in the company"
            ]
        },
        {
            "field": "nfseDescription",
            "messages": [
                "Failed to set, \"nfseDescription\" field does not exist or is not available in the company"
            ]
        },
        {
            "field": "discountOnRooms",
            "messages": [
                "Failed to set, \"discountOnRooms\" field does not exist or is not available in the company"
            ]
        },
        {
            "field": "discountOnWorkstation",
            "messages": [
                "Failed to set, \"discountOnWorkstation\" field does not exist or is not available in the company"
            ]
        },
        {
            "field": "isSmsEnabled",
            "messages": [
                "Failed to set, \"isSmsEnabled\" field does not exist or is not available in the company"
            ]
        },
        {
            "field": "serviceCorrespondenceQuotas",
            "messages": [
                "Failed to set, \"serviceCorrespondenceQuotas\" field does not exist or is not available in the company"
            ]
        }
    ]
}
```

- **(400) Field validation error - ID do produto/serviço informado não é válido** — 400 Bad Request

  Requisição do exemplo (body):
  ```json
  {
      "planId": 12,
      "customerId": 42,
      "startDate": "2024-10-01",
      "endDate": "2025-09-30",
      "paymentFrequency": "monthly",
      "complementaryServices": [
          {
              "productOrServiceId": 2113,
              "quantity":3,
              "amount": 200,
              "notes": "Lorem ipsun dolor 1"
          },
          {
              "productOrServiceId": 21243,
              "quantity": 2
          }
      ]
  }
  ```
```json
{
    "message": "Field validation error",
    "errors": [
        {
            "field": "complementaryServices.productOrServiceId",
            "messages": [
                "The product or service 21243 is not valid for complementary service"
            ]
        }
    ]
}
```

- **(403) Not authorized** — 403 Forbidden

  Requisição do exemplo: mesmo body do exemplo "(400) Field validation error".
```json
{
    "message": "You are not authorized to perform this action."
}
```

- **(404) Not found** — 404 Not Found

  Requisição do exemplo: mesmo body do exemplo "(400) Field validation error", porém com `planId` = 10.
```json
{
    "message": "This Plan does not exist or you have no permission to access it."
}
```

- **(422) Unable to process** — 422 Unprocessable Entity

  Requisição do exemplo (body):
  ```json
  {
      "planId": 13,
      "customerId": 31,
      "startDate": "2023-06-01",
      "endDate": "2024-06-02",
      "paymentFrequency": "monthly",
      "dueDay": 5
  }
  ```
```json
{
    "message": "It was not possible to process your request",
    "errors": [
        {
            "code": "CONTRACT_RECURRING_SALE_10",
            "message": "The due day can not be informed for customers who already have a contract"
        }
    ]
}
```

### GET /contract/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/contract/:id`

Recupera as informações de um Contrato a partir do ID.

#### Response

| **Index** | **Type** | **Description** | **Conexa's Product** |
|---|---|---|---|
| id | integer | ID do Contrato | Todos |
| sellerId | integer | ID do vendedor (usuário) | Todos |
| customerId | integer | ID do Cliente | Todos |
| planId | integer | ID do Plano | Todos |
| costCenterId | integer | ID do Centro de Custo | Todos |
| paymentFrequency | integer | Periodicidade do pagamendo do Contrato, podendo ser: **Monthly**, **Bimonthly**, **Quarterly**, **Semester**, **Yearly** | Todos |
| contractSummary | string | Descrição Resumida do Contrato | Todos |
| startDate | string | Data de Início | Todos |
| endDate | string | Data de Encerramento | Todos |
| endReasonId | integer | ID do Motivo de Cancelamento | Todos |
| hadProrata | boolean | Indicador se houve ou não prorata | Todos |
| isActive | boolean | Está ativo ou não | Todos |
| salesQuantity | string | Quantidade de vendas geradas | Todos |
| amount | decimal | Valor final do Contrato | Todos |
| refundAmount | decimal | Valor do depósito retornável | Todos |
| notes | string | Observações | Todos |
| dateSalesGeneration | string | Data de início de geração das vendas | Todos |
| createdAt | string | Data de criação do contrato | Todos |
| updatedAt | string | Data da última modificação do contrato | Todos |
| dueDay | integer | Dia de vencimento do contrato | Todos |
| fidelityDate | string | Data de fidelidade | Todos |
| lastContractualReadjustment | object | Objeto contendo informações do último reajust | Todos |
| lastContractualReadjustment.index | string | Ídice informado no momento do reajust | - |
| lastContractualReadjustment.date | string | Data no formato **yyyy-mm-dd** em que o reajuste foi realizado | - |
| lastContractualReadjustment.percentage | decimal | Porcentagem de reajuste aplicado | - |
| complementaryServices | array of objects | Serviços complementares do contrato | Todos |
| complementaryServices[].productOrServiceId | integer | Id do produto ou serviço | - |
| complementaryServices[].startDate | string | Data de início do serviço | - |
| complementaryServices[].endDate | string | Data de encerramento do serviço | - |
| complementaryServices[].isActive | boolean | Serviço ativo ou não | - |
| complementaryServices[].quantity | integer | Quantidade do produto ou serviço | - |
| complementaryServices[].amount | decimal | Valor final do serviço | - |
| complementaryServices[].notes | string | Observações | - |
| productQuotas | array of objects | Cotas de produtos (**Serviços/Itens**) que não serão cobrados caso o cliente consuma | Todos |
| productQuotas[].quantity | integer | Quantidade de Serviços/Itens | - |
| productQuotas[].productId | integer | ID do Serviço/Item | - |
| extraFields | array of objects / null | Lista de campos extras do contrato. Enviar **null** ou omitir para não alterar. Os campos extras devem ser do tipo **contract** | Não |
| extraFields[].id | integer | ID do campo extra | Sim |
| extraFields[].value | string | Valor do campo extra | Sim |
| discountOnRooms | decimal | Desconto aplicado às reservas de Salas realizadas para o contratante (valor percentual) | Conexa Coworking |
| discountOnWorkstation | decimal | Desconto aplicado às reservas de Ambientes Compartilhados realizadas para o contratante (valor percentual) | Conexa Coworking |
| isSmsEnabled | boolean | Indica se o envio de recados por SMS está ativado | Conexa Coworking |
| privateSpaceId | integer | ID do Escritório Privativo ou Sala Privativa vinculada ao contrato | Conexa Coworking |
| bookingModels | array of objects | Cotas em faixa de dias e horário pré-definidos (apenas para estações de trabalho) em um plano. | Conexa Coworking |
| bookingModels[].personId | integer | ID da pessoa vinculada à cota em faixa de dias e horário pré-definido. Se ausente, a cota fica livre pra qualquer pessoa | - |
| bookingModels[].hourPlanId | integer | ID do plano de horas. se isCustom for false, apenas IDs de Planos de Horas vinculados ao Plano selecionado | - |
| hourPlanQuota | array of objects | Lista de pacotes de horas relacionados ao contrato | Conexa Coworking |
| hourPlanQuota[].quantity | integer | Quantidade de horas contratadas | - |
| hourPlanQuota[].spaceId | integer | ID da Sala ou Ambiente Compartilhado ao qual está vinculada a cota (`null` se existir `groupId`) | - |
| hourPlanQuota[].groupId | integer | ID da grupo ao qual está vinculada a cota (`null` se existir `spaceId`) | - |
| serviceCorrespondenceQuotas | object | Cotas de Atendimento e Correpondência | Conexa Coworking |
| serviceCorrespondenceQuotas.limited | boolean | Quantidade de atendimentos é ou não limitada | - |
| serviceCorrespondenceQuotas.limit | integer | Limite de Correspondências ou Atendimentos | - |
| serviceCorrespondenceQuotas.aditionalValue | decimal | Valor a ser pago caso o limite de Correspondências e Atendimentos seja ultrapassado. | - |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 1364 | |

**Exemplos de resposta:**

- **(200) Success - Conexa Recorrência** — 200 OK

Requisição do exemplo: `id` = `234`

```json
{
 "contractId": 234,
 "productQuotas": null,
 "createdAt": "2023-08-15T16:39:00-03:00",
 "updatedAt": "2024-04-29T21:45:08-03:00",
 "customerId": 64,
 "paymentFrequency": "Monthly",
 "sellerId": 21,
 "endDate": "2024-04-08",
 "endReasonId": null,
 "planId": 87,
 "hadProrata": false,
 "lastContractualReadjustment": null,
 "salesQuantity": 18,
 "refundAmount": 0,
 "costCenterId": 1,
 "dateSalesGeneration": "2023-08-15",
 "startDate": "2023-01-01",
 "dueDay": 15,
 "contractSummary": "Assessoria Contábil Mensal",
 "notes": null,
 "amount": 550,
 "fidelityDate": null,
 "complementaryServices": [
 {
 "productOrServiceId": 2113,
 "startDate": "2023-01-01",
 "endDate": "2024-04-08",
 "isActive": false,
 "quantity": 3,
 "amount": 280,
 "notes": "Lorem ipsun dolor 1"
 }
 ]
}
```

- **(200) Success - Conexa Coworking** — 200 OK

Requisição do exemplo: `id` = `10631`

```json
{
 "contractId": 10631,
 "productQuotas": [
 {
 "quantity": 10,
 "productId": 2366
 }
 ],
 "complementaryServices": [
 {
 "productOrServiceId": 2113,
 "startDate": "2024-05-28",
 "endDate": null,
 "isActive": true,
 "quantity": 3,
 "amount": 280,
 "notes": "Lorem ipsun dolor 1"
 }
 ],
 "serviceCorrespondenceQuotas": {
 "limited": true,
 "messagesLimit": 2,
 "priceAdditionalMessage": 2.05
 },
 "createdAt": "2024-05-28T15:56:54-03:00",
 "updatedAt": "2024-05-28T15:56:54-03:00",
 "customerId": 512,
 "paymentFrequency": "Monthly",
 "sellerId": 486,
 "endDate": null,
 "endReasonId": null,
 "planId": 617,
 "hadProrata": false,
 "lastContractualReadjustment": null,
 "hourPlanQuota": [
 {
 "quantity": 10,
 "spaceId": 2106,
 "groupId": null
 },
 {
 "quantity": 10,
 "spaceId": null,
 "groupId": 1
 }
 ],
 "bookingModels": [
 {
 "personId": null,
 "hourPlanId": 1
 }
 ],
 "salesQuantity": 4,
 "refundAmount": 200.05,
 "costCenterId": 1,
 "dateSalesGeneration": "2024-05-28",
 "startDate": "2024-05-28",
 "dueDay": 2,
 "contractSummary": "1Plano com tudo Mensal",
 "notes": null,
 "amount": 20.05,
 "fidelityDate": "2025-05-27",
 "privateSpaceId": null,
 "isSmsEnabled": false,
 "discountOnWorkstation": 2.39,
 "discountOnRooms": 1.5
}
```

- **(404) Not Found** — 404 Not Found

Requisição do exemplo: `id` = `222`

```json
{
 "message": "This Contract does not exist or you have no permission to access it."
}
```

- **(401) Unauthorized** — 401 Unauthorized

Requisição do exemplo: `id` = `234`

```json
{
 "message": "Authentication required"
}
```

### PATCH /contract/:id/end
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/contract/:id/end`

Encerra um contrato ativo ou atualiza a data de encerramento de um contrato no sistema Conexa.

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| date | string | Data de encerramento do contrato. Formato: **yyyy-MM-dd** | Sim |
| reasonId | integer | ID relacionado ao motivo do encerramento¹ | Não |
| unlinkCustomer | boolean | Desvincula o cliente de **DDRs**, **Caixas Postais**, **Ramais** e **Vendas Recorrentes²**. Para que o cliente possa ser desvinculado, a data informada deve ser anterior ou igual a atual e o cliente não deve possuir demais contratos ativos. | Não |

¹ Os IDs dos Motivos de Encerramento podem ser encontrados, dentro do sistema Conexa, em: **Listagem de Contratos > Outros Cadastros > Motivo de Encerramento de Contrato**.

**² Todas as Vendas Recorrentes do cliente, mesmo sem vínculo com o contrato, serão encerradas para a data atual e suas vendas não faturadas serão canceladas.**

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 12 | |

**Body (raw)**

```json
{
 "date":"2024-05-01",
 "reasonId": 2,
 "unlinkCustomer": true
}
```

**Exemplos de resposta:**

- **(204) Success** — 204 No Content

Requisição do exemplo: `id` = `6`

```json
{
 "date":"2024-04-11"
}
```

(sem corpo de resposta)

- **(204) Success - Todos os campos** — 204 No Content

Requisição do exemplo: `id` = `1161`

```json
{
 "date":"2024-05-01",
 "reasonId": 1,
 "unlinkCustomer": true
}
```

(sem corpo de resposta)

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `id` = `1161`

```json
{
 "date":"01/05/2024",
 "reasonId": 1,
 "unlinkCustomer": true
}
```

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "date",
 "messages": [
 "The format of Date is invalid"
 ]
 }
 ]
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: `id` = `11660`

```json
{
 "date":"2020-04-11"
}
```

```json
{
 "message": "This Contract does not exist or you have no permission to access it."
}
```

- **(422) Unable to process** — 422 Unprocessable Entity

Requisição do exemplo: `id` = `1166`

```json
{
 "date":"2020-04-11"
}
```

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "CONTRACT_RECURRING_SALE_23",
 "message": "It was not possible to set a closing date before 2020-04-11, as there are already one or more sales invoiced on that day."
 }
 ]
}
```

### PATCH /contract/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/contract/:id`

Edição de um contrato no sistema Conexa.

#### Body:

| **Index** | **Type** | **Description** | **Conexa's Product** |
|---|---|---|---|
| startDate | date | Data de início do contrato | Todos |
| dueDay | integer | Dia de vencimento (caso só exista um contrato ativo no cliente) | Todos |
| fidelityDate | date | Data de fidelidade | Todos |
| contractSummary | string | Descrição resumida do contrato | Todos |
| amount | decimal | Valor do contrato | Todos |
| discountValue | decimal | Desconto de contrato | Todos |
| notes | string | Observações | Todos |
| lastAdjustmentDate | date | Último reajuste do contrato | Todos |
| sellerId | integer | ID do vendedor (usuário). Deve ser enviado em requisições que a autenticação é realizada pelo API Token | Todos |
| productQuotas | array of objects | Lista de cotas de serviços/itens | Todos |
| productQuotas[].quantity | integer | Quantidade de cotas | - |
| productQuotas[].productId | integer | ID do serviço/item | - |
| complementaryServices | array of objects | Define os serviços complementares que serão adicionados ao contrato | Todos |
| complementaryServices[].productOrServiceId | integer | Id do produto ou serviço | - |
| complementaryServices[].quantity | integer | Quantidade do produto ou serviço | - |
| complementaryServices[].amount | decimal | Valor final do serviço | - |
| complementaryServices[].notes | string | Observações | - |
| extraFields | array of objects / null | Lista de campos extras do contrato. Enviar **null** ou omitir para não alterar. Enviar **[]** para remover todos. Os campos extras devem ser do tipo **contract** | Não |
| extraFields[].id | integer | ID do campo extra | Sim |
| extraFields[].value | string | Valor do campo extra | Sim |
| plan | object | Plano (apenas para planos personalizados) | Todos |
| plan.serviceCategoryId | integer | ID da categoria de serviço | - |
| plan.costCenterId | integer | ID do centro de custo | - |
| plan.nfseDescription | string | Descrição do serviço na NFS-e | - |
| discountOnRooms | decimal | Descontos em salas | Conexa Coworking |
| discountOnWorkstation | decimal | Descontos em ambientes compartilhados | Conexa Coworking |
| privateSpaceId | integer | ID de um espaço privativo que será vinculado ao contrato | Conexa Coworking |
| isSmsEnabled | boolean | Habilitar envios de atendimento e correspondência por SMS | Conexa Coworking |
| serviceCorrespondenceQuotas | object | Cotas de atendimento e correspondência | Conexa Coworking |
| serviceCorrespondenceQuotas.limited | boolean | Define se a quantidade de atendimentos ou correspondências é ou não limitada | - |
| serviceCorrespondenceQuotas.messagesLimit | integer | Define o limite de atendimentos ou correspondências. Definir como 0 para não adicionar cotas ao contrato | - |
| serviceCorrespondenceQuotas.priceAdditionalMessage | decimal | Define o valor a ser pago por atendimentos ou correspondências caso o limite seja ultrapassado | - |

#### Response:

Mesmo modelo de dados retornado em GET /contract/:id

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 29 | |

**Body (raw)**

```json
{
 "startDate": "2023-02-12",
 "dueDay" : 3,
 "fidelityDate": "2024-06-02",
 "contractSummary": "Contrato de Plus Horizon AA",
 "amount": 5000.50,
 "discountValue": 1000,
 "notes": "O cliente tem condição especial nas cotas",
 "lastAdjustmentDate": "2024-01-04",
 "sellerId": 532,
 "productQuotas": [
 {
 "quantity": 10,
 "productId": 2521
 },
 {
 "quantity": 2,
 "productId": 2154
 }
 ],
 "complementaryServices": [
 {
 "productOrServiceId": 2113,
 "quantity":3,
 "amount": 280,
 "notes": "Lorem ipsun dolor 1"
 }
 ],
 /*"plan": {
 "serviceCategoryId": 9,
 "costCenterId": 1,
 "nfseDescription": "Descrição Nfse 3"
 },*/
 "discountOnRooms": 10,
 "discountOnWorkstation": 5,
 "privateSpaceId": 2151,
 "isSmsEnabled": true,
 "serviceCorrespondenceQuotas": {
 "limited": true,
 "messagesLimit": 10,
 "priceAdditionalMessage": 5.99
 },
 "extraFields": [
 {
 "id": 1,
 "value": "Valor do campo extra 1"
 },
 {
 "id": 2,
 "value": "Valor do campo extra 2"
 }
 ]
}
```

**Exemplos de resposta:**

- **(200) Success - Conexa Recorrência** — 200 OK

Requisição do exemplo: `id` = `376`; body com todos os campos comentados (`//`) exceto:

```json
{
 "amount": 500.50
}
```

```json
{
 "contractId": 376,
 "productQuotas": null,
 "createdAt": "2024-03-26T14:40:25-03:00",
 "updatedAt": "2024-06-01T08:23:07-03:00",
 "customerId": 109,
 "paymentFrequency": "Monthly",
 "sellerId": 34,
 "endDate": null,
 "endReasonId": null,
 "planId": 44,
 "hadProrata": false,
 "lastContractualReadjustment": null,
 "salesQuantity": 6,
 "refundAmount": 0,
 "costCenterId": 1,
 "dateSalesGeneration": "2024-03-26",
 "startDate": "2024-03-26",
 "dueDay": 1,
 "contractSummary": "Aluguel Residencial - Apartamento/ Casa/Sobrado Mensal",
 "notes": null,
 "amount": 500.5,
 "fidelityDate": "2026-03-25"
}
```

- **(200) Success - Conexa Coworking** — 200 OK

Requisição do exemplo: `id` = `10506`; body com os demais campos comentados (`//`), ativos apenas:

```json
{
 "contractSummary": "Contrato principal do cliente",
 "amount": 500,
 "notes": "O cliente tem condição especial nas cotas"
}
```

```json
{
 "contractId": 10506,
 "productQuotas": null,
 "serviceCorrespondenceQuotas": {
 "limited": false,
 "messagesLimit": null,
 "priceAdditionalMessage": null
 },
 "createdAt": "2024-05-02T12:41:12-03:00",
 "updatedAt": "2024-05-02T12:41:12-03:00",
 "customerId": 15002,
 "paymentFrequency": "Monthly",
 "sellerId": 486,
 "endDate": "2024-10-31",
 "endReasonId": null,
 "planId": 601,
 "hadProrata": false,
 "lastContractualReadjustment": null,
 "hourPlanQuota": null,
 "bookingModels": null,
 "salesQuantity": 8,
 "refundAmount": 0,
 "costCenterId": 1,
 "dateSalesGeneration": "2024-05-02",
 "startDate": "2024-03-01",
 "dueDay": 15,
 "contractSummary": "Contrato principal do cliente",
 "notes": "O cliente tem condição especial nas cotas",
 "amount": 500,
 "fidelityDate": null,
 "privateSpaceId": null,
 "isSmsEnabled": false,
 "discountOnWorkstation": null,
 "discountOnRooms": 0
}
```

- **(200) Success - Alterando vendedor de um contrato existente** — 200 OK

Requisição do exemplo: `id` = `1326`

```json
{
 "sellerId": 532
}
```

```json
{
 "contractId": 1326,
 "productQuotas": [
 {
 "quantity": 4,
 "productId": 2521
 }
 ],
 "serviceCorrespondenceQuotas": {
 "limited": false,
 "messagesLimit": null,
 "priceAdditionalMessage": null
 },
 "createdAt": "2024-09-27T01:45:56-03:00",
 "updatedAt": "2024-09-26T22:45:56-03:00",
 "customerId": 31,
 "paymentFrequency": "Monthly",
 "endDate": null,
 "endReasonId": null,
 "planId": 248,
 "hadProrata": false,
 "lastContractualReadjustment": null,
 "hourPlanQuota": [
 {
 "quantity": 2,
 "spaceId": 2106,
 "groupId": null
 }
 ],
 "bookingModels": null,
 "salesQuantity": 6,
 "refundAmount": 0,
 "costCenterId": 6,
 "dateSalesGeneration": "2024-09-27",
 "isActive": true,
 "startDate": "2024-06-01",
 "dueDay": 0,
 "contractSummary": "DEV Conexa Mensal",
 "notes": null,
 "amount": 100,
 "fidelityDate": "2024-06-01",
 "privateSpaceId": null,
 "isSmsEnabled": false,
 "sellerId": 532,
 "discountOnWorkstation": null,
 "discountOnRooms": 0
}
```

- **(200) Success - Alterando serviços complementares vinculado ao contrato** — 200 OK

Requisição do exemplo: `id` = `29`

```json
{
 "complementaryServices": [
 {
 "productOrServiceId": 2113,
 "quantity":3,
 "amount": 280,
 "notes": "Lorem ipsun dolor 1"
 }
 ]
}
```

```json
{
 "contractId": 29,
 "productQuotas": [
 {
 "quantity": 3,
 "productId": 2113
 }
 ],
 "serviceCorrespondenceQuotas": {
 "limited": true,
 "messagesLimit": 2,
 "priceAdditionalMessage": 5
 },
 "complementaryServices": [
 {
 "productOrServiceId": 2113,
 "quantity": 3,
 "amount": 280,
 "notes": "Lorem ipsun dolor 1"
 }
 ],
 "createdAt": "2024-10-29T15:47:43-03:00",
 "updatedAt": "2024-10-29T15:47:44-03:00",
 "customerId": 42,
 "paymentFrequency": "Monthly",
 "creatorUserId": 34,
 "endDate": "2025-09-30",
 "endReasonId": null,
 "planId": 12,
 "hadProrata": false,
 "lastContractualReadjustment": null,
 "hourPlanQuota": [
 {
 "quantity": 2,
 "spaceId": 2105,
 "groupId": null
 }
 ],
 "bookingModels": null,
 "salesQuantity": 12,
 "refundAmount": 0,
 "costCenterId": 1,
 "dateSalesGeneration": "2024-10-29",
 "isActive": true,
 "startDate": "2024-10-01",
 "dueDay": 11,
 "contractSummary": "Ethereum Mensal",
 "notes": null,
 "amount": 150,
 "fidelityDate": "2025-03-01",
 "privateSpaceId": null,
 "isSmsEnabled": false,
 "sellerId": 34,
 "discountOnWorkstation": 5,
 "discountOnRooms": 10,
 "firstDueDate": null
}
```

- **(422) Unable to process** — 422 Unprocessable Entity

Requisição do exemplo: `id` = `1272`; mesmo body da requisição principal, sem `sellerId`, `complementaryServices` e `extraFields`, e com `plan` ativo (não comentado):

```json
{
 "plan": {
 "serviceCategoryId": 9,
 "costCenterId": 1,
 "nfseDescription": "Descrição Nfse 3"
 }
}
```

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "CONTRACT_RECURRING_SALE_28",
 "message": "The field Plan is exclusive to custom plans"
 }
 ]
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `id` = `1272`; mesmo body do exemplo 422, mas com `plan` comentado e `serviceCorrespondenceQuotas` apenas com:

```json
{
 "serviceCorrespondenceQuotas": {
 "limited": true
 }
}
```

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "serviceCorrespondenceQuotas.messagesLimit",
 "messages": [
 "Messages limit cannot be blank"
 ]
 },
 {
 "field": "serviceCorrespondenceQuotas.priceAdditionalMessage",
 "messages": [
 "Price additional message cannot be blank"
 ]
 }
 ]
}
```

### DELETE /contract/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/contract/:id`

Exclusão de um contrato no Conexa.

#### Error Response

##### *422 Unable to process*

Abaixo apresentamos alguns erros que podem ser retornados ao tentar excluir um contrato no Conexa.

| **Code** | **Message** |
|---|---|
| CONTRACT_RECURRING_SALE_40 | It is not possible to delete this contract as it already has invoiced sales. If desired, you can still terminate the contract for a specific date. |
| CONTRACT_RECURRING_SALE_41 | It is not possible to delete this contract as the customer has already paid the refundable deposit. Charge ID: {chargeId} |
| CONTRACT_RECURRING_SALE_42 | Error when deleting the refundable deposit invoice. |
| CONTRACT_RECURRING_SALE_43 | Error when canceling the invoice in the integrator bank. |
| CONTRACT_RECURRING_SALE_44 | Error when deleting recurring reservations linked. |
| CONTRACT_RECURRING_SALE_45 | Error when removing links for due date changes. |
| ... | ... |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 1366 | |

**Exemplos de resposta:**

- **(204) Success** — 204 No Content

(sem corpo de resposta)

- **(401) Unauthorized** — 401 Unauthorized

Requisição do exemplo: `id` = `635`

```json
{
 "message": "Authentication required"
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: `id` = `6353`

```json
{
 "message": "This Contract does not exist or you have no permission to access it"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

Requisição do exemplo: `id` = `635`

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "CONTRACT_RECURRING_SALE_40",
 "message": "It is not possible to delete this contract as it already has invoiced sales. If desired, you can still terminate the contract for a specific date."
 }
 ]
}
```

### GET /contracts
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/contracts?limit=10`

Listagem paginada de Contratos.

Os itens definidos como array podem ter múltiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Contratos contendo o mesmo modelo de dados presente em GET /contract/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 80,81,91 | IDs dos Contratos | não |
| companyId[] | 3 | IDs das Unidades | não |
| customerId[] | 516, 489 | IDs dos Clientes | não |
| planId[] | 15 | IDs dos Planos | não |
| sellerId[] | 1 | IDs dos vendedores (usuários) que cadastrou a venda | não |
| startDateFrom | 2024-01-05 | Data inicial para o período da data de início, deve estar no formato 'Y-m-d' | não |
| startDateTo | 2024-01-10 | Data final para o período da data de início, deve estar no formato 'Y-m-d' | não |
| endDateFrom | 2024-03-01 | Data inicial para o período da data de encerramento, deve estar no formato 'Y-m-d' | não |
| endDateTo | 2024-03-09 | Data final para o período da data de encerramento, deve estar no formato 'Y-m-d' | não |
| lastReadjustmentDateFrom | 2024-02-04 | Data inicial para o período da data de último reajuste, deve estar no formato 'Y-m-d' | não |
| lastReadjustmentDateTo | 2024-02-08 | Data final para o período da data de último reajuste, deve estar no formato 'Y-m-d' | não |
| isActive | 1 | Se o contrato está ativo, deve ser 1 para ativo e 0 para inativo | não |
| frequency | monthly | Frequência do Contrato (Valores aceitos: monthly, bimonthly, quarterly, semester, yearly). | não |
| tagId[] | 2 | IDs de tags dos clientes relacionados aos contratos | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success - Conexa Recorrência** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/contracts?limit=10&ofset=0`

```json
{
 "data": [
 {
 "contractId": 254,
 "productQuotas": null,
 "createdAt": "2023-10-16T09:26:09-03:00",
 "updatedAt": "2024-06-01T05:23:06-03:00",
 "customerId": 89,
 "paymentFrequency": "Monthly",
 "creatorUserId": 65,
 "endDate": null,
 "endReasonId": null,
 "planId": 87,
 "hadProrata": false,
 "lastContractualReadjustment": null,
 "salesQuantity": 12,
 "refundAmount": 0,
 "costCenterId": 1,
 "dateSalesGeneration": "2023-10-16",
 "isActive": true,
 "startDate": "2023-09-01",
 "dueDay": 15,
 "contractSummary": "Assessoria Contábil Mensal",
 "notes": null,
 "amount": 250,
 "fidelityDate": null
 }
 // ... mais 4 itens omitidos (contractId 274, 292, 314, 232)
 ],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(200) Success - Conexa Coworking** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/contracts?id[]=80,81,91&limit=10`

```json
{
 "data": [
 {
 "contractId": 80,
 "productQuotas": null,
 "serviceCorrespondenceQuotas": {
 "limited": false,
 "messagesLimit": null,
 "priceAdditionalMessage": null
 },
 "createdAt": "2018-05-07T11:04:24-03:00",
 "updatedAt": "2024-02-27T11:20:10-03:00",
 "customerId": 46,
 "paymentFrequency": "Monthly",
 "creatorUserId": 33,
 "endDate": "2018-05-10",
 "endReasonId": null,
 "planId": 13,
 "hadProrata": false,
 "lastContractualReadjustment": null,
 "hourPlanQuota": null,
 "bookingModels": [
 {
 "personId": null,
 "hourPlanId": 1
 },
 {
 "personId": null,
 "hourPlanId": 1
 },
 {
 "personId": null,
 "hourPlanId": 1
 }
 ],
 "salesQuantity": 3,
 "refundAmount": 0,
 "costCenterId": 3,
 "dateSalesGeneration": "2018-05-07",
 "isActive": false,
 "startDate": "2018-05-07",
 "dueDay": 10,
 "contractSummary": "Plano Master Mensal",
 "notes": null,
 "amount": 0,
 "fidelityDate": null,
 "privateSpaceId": null,
 "isSmsEnabled": false,
 "discountOnWorkstation": 15,
 "discountOnRooms": 25
 }
 // ... mais 2 itens omitidos (contractId 81, 91)
 ],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/contracts?companyId[]=540&limit=10&offset=0`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "companyId",
 "messages": [
 "This company is disabled, or suporte doesn't have permission to access it. The company must be enabled, or suporte must have access to perform this action. Verify the company's status and access, then try again"
 ]
 }
 ]
}
```

### POST /contract/:id/signature/request
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/contract/:id/signature/request`

Envia uma solicitação de assinatura digital de contrato pela integração de assinatura eletrônica ativa na unidade do cliente: **Conexa Sign** ou **D4Sign**.

**Provedor de assinatura:**

- Os requisitos de identidade (`requirePhoto`, `requirePhotoWithSelfie`, `requireDigitalCertificate`) não informados seguem a configuração da integração da unidade.
- No **Conexa Sign**, o lembrete automático e o cancelamento automático configurados na integração da unidade também são aplicados. O cancelamento automático pode ser sobrescrito por solicitação com `cancelPendingRequestAfterDays`.
- `requireInPersonSignature` é suportado somente pela **D4Sign** e `cancelPendingRequestAfterDays` somente pelo **Conexa Sign**. No outro provedor, o campo é aceito e ignorado.

**Pré-requisitos:**

- Uma integração de assinatura digital (Conexa Sign ou D4Sign) deve estar ativa para a unidade do cliente.
- No Conexa Sign, os dados do responsável pela assinatura eletrônica da unidade devem estar completos.
- O contrato (Venda Recorrente) informado no parâmetro `:id` deve existir e estar acessível.
- O sócio da empresa com o email ou telefone informado em `companySigners.deliveryValue` deve existir no cadastro.

##### Path Params

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| id | integer | ID do Contrato | Sim |

#### Body:

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| contractTemplateId | integer | ID do modelo de contrato a ser utilizado para gerar o PDF | Sim |
| contractNumber | string/null | Número do contrato (id) para ser substituído no parametro do modelo | Não |
| companySigners | array of objects | Dados do signatário da empresa (sócio) | Sim |
| companySigners[].deliveryValue | string | Valor de entrega conforme o método escolhido (e-mail ou número de celular do sócio) | Sim |
| companySigners[].deliveryMethod | string | Método de envio da solicitação de assinatura para o sócio. Valores aceitos: **email**, **whatsapp** | Sim |
| companySigners[].role | string | Papel/função do signatário da empresa no contrato | Sim |
| customerSigners | array of objects | Dados do signatário do cliente | Sim |
| customerSigners[].deliveryMethod | string | Método de envio da solicitação de assinatura para o cliente. Valores aceitos: **email**, **whatsapp** | Sim |
| customerSigners[].deliveryValue | string | Valor de entrega conforme o método escolhido (e-mail ou número de celular do cliente) | Sim |
| customerSigners[].role | string | Papel/função do signatário do cliente no contrato | Sim |
| customerSigners[].name | string | Nome do signatário do cliente no contrato | Sim |
| requirePhoto | boolean/null | Exige foto do documento do signatário para autenticação | Não |
| requirePhotoWithSelfie | boolean/null | Exige foto do documento com selfie para autenticação | Não |
| requireInPersonSignature | boolean | Exige assinatura presencial. **Somente D4Sign**; ignorado no Conexa Sign. Se omitido, segue a configuração da integração | Não |
| cancelPendingRequestAfterDays | integer | Quantidade de dias (mínimo 0) que a solicitação pode ficar pendente antes de ser cancelada automaticamente. `0` desativa o cancelamento automático nesta solicitação. Se omitido, segue a configuração da integração. **Somente Conexa Sign**; ignorado na D4Sign | Não |

#### Códigos de Erro (422 - Unable to process)

| **Error Code** | **Message** |
|---|---|
| SIGNATURE_01 | Digital signature integration is invalid or not configured for the company. |
| SIGNATURE_02 | (D4Sign) Sending through WhatsApp is not activated for this account. |
| SIGNATURE_03 | (D4Sign) This account does not have limit to send documents in this safe. |
| SIGNATURE_04 | (D4Sign) The limit of sign solitacions has been reached in this account. |
| SIGNATURE_05 | Company signer partner not found. Verify the delivery value provided: {deliveryValue} |
| SIGNATURE_06 | The signature request could not be sent. Please try again later. |
| SIGNATURE_07 | (D4Sign) The integration does not have access to the selected safe. |
| SIGNATURE_08 | (D4Sign) Signer not found in your D4Sign account. |
| SIGNATURE_09 | It is not possible to sign an inactive contract. |
| SIGNATURE_10 | (D4Sign) The document generated for signature is not a valid PDF. |
| SIGNATURE_11 | (D4Sign) D4Sign is configured with an initial authentication point that differs from the identity requirements set in Conexa. Go to Settings > Companies > Edit > Electronic Signature and adjust the identity requirements to match the initial authentication point configured in your D4Sign account. |
| SIGNATURE_12 | (D4Sign) It is not possible to enable more than one identity requirement at the same time for the signer. Go to Settings > Companies > Edit > Electronic Signature and keep only one identity requirement enabled. |
| SIGNATURE_13 | (Conexa Sign) The responsible person data for the electronic signature is incomplete. Update the responsible person data before requesting the signature. |
| SIGNATURE_14 | (D4Sign) D4Sign requires a digital certificate (Type 2 or 3) because the requirement for the sender to provide an e-CNPJ/e-CPF is enabled on your account. Access the D4Sign dashboard, click on the vault you are using, then go to Vault Options > Settings > Authentication and disable the following option: "Make e-CNPJ and e-CPF completion mandatory for the sender", then try again. |

##### Roles

`SIGN` (Assinar), `APPROVE` (Aprovar), `ACKNOWLEDGE` (Reconhecer), `SIGN_AS_PARTY` (Assinar como parte), `SIGN_AS_WITNESS` (Assinar como testemunha), `SIGN_AS_INTERVENING_PARTY` (Assinar como interveniente), `ACKNOWLEDGE_RECEIPT` (Acusar recebimento), `SIGN_AS_ISSUER_ENDORSER_GUARANTOR` (Assinar como Emissor, Endossante e Avalista), `SIGN_AS_ISSUER_ENDORSER_GUARANTOR_SURETY` (Assinar como Emissor, Endossante, Avalista, Fiador), `SIGN_AS_SURETY` (Assinar como fiador), `SIGN_AS_PARTY_AND_SURETY` (Assinar como parte e fiador), `SIGN_AS_JOINT_DEBTOR` (Assinar como responsável solidário), `SIGN_AS_PARTY_AND_JOINT_DEBTOR` (Assinar como parte e responsável solidário).
Os valores de `role` e `deliveryMethod` não diferenciam maiúsculas de minúsculas.

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 1153 | |

**Body (raw)**

```json
{
 "contractTemplateId": 1,
 "contractNumber": "",
 "companySigners": [
 {
 "deliveryValue": "lorem@ipsum.dolor",
 "deliveryMethod": "email",
 "role": "sign"
 },
 {
 "deliveryValue": "citius.dolor@ipsun.lorem",
 "deliveryMethod": "email",
 "role": "acknowledge"
 }
 ],
 "customerSigners": [
 {
 "deliveryMethod": "email",
 "deliveryValue": "customer@email.com",
 "role": "sign",
 "name": "Natália Kamilly Assis"
 },
 {
 "deliveryMethod": "whatsapp",
 "deliveryValue": "5511911223344",
 "role": "sign",
 "name": "Sérgio Kauê Leonardo Peixoto"
 }
 ],
 "requirePhoto": false,
 "requirePhotoWithSelfie": false,
 "requireDigitalCertificate": false,
 "requireInPersonSignature": false,
 "cancelPendingRequestAfterDays": 7
}
```

**Exemplos de resposta:**

- **(204) Success** — 204 No Content

  Requisição do exemplo: `customerSigners` contém apenas o primeiro signatário (Natália Kamilly Assis, email); demais campos iguais.

  (sem corpo)

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo: `"companySigners": []` e o segundo `customerSigners[].deliveryValue` = `"+5511911223344"`.

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "companySigners",
 "messages": [
 "Company Signers cannot be blank"
 ]
 }
 ]
}
```

- **(404) Not found** — 404 Not Found

  Requisição do exemplo: id = `1153451`; `companySigners` com apenas `lorem@ipsum.dolor` (sign); `customerSigners` com apenas `{"deliveryMethod": "email", "deliveryValue": "cliente@email.com", "role": "sign", "name": "Cliente Nome"}`.

```json
{
 "message": "This Contract does not exist or you have no permission to access it"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

  Requisição do exemplo: mesmo corpo do exemplo 404, com id = `1153`.

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "SIGNATURE_05",
 "message": "Company signer partner not found. Verify the delivery value provided. (lorem@ipsum.dolor)"
 }
 ]
}
```

## Recurring Sale

Endpoints que correspondem a Venda Recorrente no sistema Conexa.

### POST /recurringSale
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/recurringSale`

Criação de uma **Venda Recorrente**, cujo produto pode ser **Serviço/Item** ou **Pacote de Horas** (apenas Conexa Coworking) no sistema Conexa.

> ⚠ Fique atento ao produto do seu sistema. Há campos que não são necessários!

#### Body

| **Index** | **Type** | **Description** | **Required** | **Conexa's Product** |
|---|---|---|---|---|
| customerId | integer | ID do cliente | Sim | Todos |
| type | string | **'product'** para venda de Serviço/Item. <br>**'package'** para venda de Pacotes de Horas. | Sim | Todos |
| referenceId | integer | ID do Serviço/Item ou do Pacote de Horas | Sim | Todos |
| requesterId | integer | ID do solicitante | Depende da configuração do sistema | Todos |
| sellerId | integer | ID do vendedor (usuário) | Não (deve ser enviado em requisições que a autenticação é realizada pelo API Token) | Todos |
| frequency | string | Frequência da Venda Recorrente, podendo ser: **'daily'**, **'weekly'**, **'monthly'**, **'bimonthly'**, **'quarterly'**, **'semester'**, **'yearly'** | Sim | Todos |
| isRepeat | boolean | Repetir a venda conforme a periodicidade (`frequency`) | Não | Todos |
| occurrenceQuantity | integer | Quantidade de ocorrências | Sim, se `isRepeat` for `false` | Todos |
| startDate | string | Data de início | Sim | Todos |
| lastAdjustmentDate | string | Data do último reajuste | Não | Todos |
| quantity | integer | Quantidade (não disponível para o tipo **'package'**) | Apenas para Serviço/Item | Todos |
| amount | decimal | Valor da venda recorrente | Sim | Todos |
| notes | string | Observações | Não | Todos |
| isDiscountPreviousReservations | boolean | Aplicar desconto do Pacote de Horas em reservas anteriores | Apenas para Pacote de Horas | Conexa Coworking |
| isCalculateProRata | boolean | Calcular Pro Rata proporcional ao mês de início da venda recorrente | Apenas para Pacote de Horas | Conexa Coworking |

#### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID da venda recorrente criada |

**Body (raw)**

```json
{
 "customerId": 450,
 // "type": "package",
 // "referenceId": 73,
 "type": "product",
 "referenceId": 2109,
 "requesterId": 458,
 "sellerId": 13,
 "isRepeat": false,
 "occurrenceQuantity": 2,
 "frequency": "monthly",
 "startDate": "2024-03-15",
 "lastAdjustmentDate": "2023-03-15",
 "quantity": 1,
 "amount": 75.99,
 "notes": "Solicitação via WhatsApp"
 // "isDiscountPreviousReservations": false,
 // "isCalculateProRata": false
}
```

**Exemplos de resposta:**

- **(201) Success** — 201 Created

  Requisição do exemplo: mesmo corpo, sem as linhas comentadas e sem `sellerId`.

```json
{
 "id": 1250
}
```

- **(201) Success - Cadastrando uma venda recorrente para um vendedor específico** — 201 Created

  Requisição do exemplo: mesmo corpo, sem as linhas comentadas (com `"sellerId": 13`).

```json
{
 "id": 1319
}
```

- **(201) Success - Sem data de encerramento** — 201 Created

  Requisição do exemplo:

```json
{
 "customerId": 101,
 "type": "product",
 "referenceId": 2105,
 "requesterId": 2,
 "isRepeat": true,
 "frequency": "monthly",
 "startDate": "2024-03-15",
 "lastAdjustmentDate": "2023-03-15",
 "quantity": 1,
 "amount": 185,
 "notes": "Solicitação via WhatsApp"
}
```

```json
{
 "id": 290
}
```

- **(201) Success - Conexa Coworking (Pacote de Horas)** — 201 Created

  Requisição do exemplo:

```json
{
 "customerId": 450,
 "type": "package",
 "referenceId": 73,
 "requesterId": 458,
 "isRepeat": false,
 "occurrenceQuantity": 2,
 "startDate": "2024-02-15",
 "lastAdjustmentDate": "2023-03-15",
 "amount": 75.99,
 "notes": "Solicitação via WhatsApp",
 "isDiscountPreviousReservations": true,
 "isCalculateProRata": true
}
```

```json
{
 "id": 1251
}
```

- **(201) Success - Conexa Coworking (encerra após 11 repetições)** — 201 Created

  Requisição do exemplo: igual ao exemplo "Conexa Coworking (Pacote de Horas)", com `"occurrenceQuantity": 11`.

```json
{
 "id": 1252
}
```

- **(201) Success - Conexa Coworking (sem encerramento)** — 201 Created

  Requisição do exemplo: igual ao exemplo "Conexa Coworking (Pacote de Horas)", com `"isRepeat": true` e sem `occurrenceQuantity`.

```json
{
 "id": 1253
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo: tipo `package` (referenceId 73) enviando também `"isRepeat": true`, `"occurrenceQuantity": 2`, `"frequency": "monthly"` e `"quantity": 1`, além de `isDiscountPreviousReservations`/`isCalculateProRata` = true.

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "frequency",
 "messages": [
 "Field must be blank"
 ]
 },
 {
 "field": "quantity",
 "messages": [
 "Field must be blank"
 ]
 },
 {
 "field": "occurrenceQuantity",
 "messages": [
 "Maximum Quantity to be Generated must be blank"
 ]
 }
 ]
}
```

- **(404) Product not found** — 404 Not Found

  Requisição do exemplo: `"type": "product"`, `"referenceId": 2567`, sem `sellerId`.

```json
{
 "message": "This Product does not exist or you have no permission to access it."
}
```

### GET /recurringSale/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/recurringSale/:id`

Recuperação das informações de uma Venda Recorrente, a partir do ID, no sistema Conexa.

> ⚠ Fique atento ao produto do seu sistema. Há campos que não serão retornados!

#### Response

| **Index** | **Type** | **Description** | **Conexa's Product** |
|---|---|---|---|
| recurringSaleId | integer | ID da venda recorrente | Todos |
| sellerId | integer | ID do vendedor (usuário) | Todos |
| customerId | integer | ID do cliente | Todos |
| requesterId | integer | Id do solicitante (pessoa) | Todos |
| productId | integer | ID do Serviço/Item (`null` se existir um `packageId`) | Todos |
| packageId | integer | ID do Pacote de Horas (`null` se existir um `productId`) | Conexa Coworking |
| occurrenceQuantity | integer | Quantidade de ocorrências | Todos |
| frequency | string | Frequência da venda recorrente, podendo ser: **daily**, **weekly**, **monthly**, **bimonthly**, **quarterly**, **semester** ou **yearly** | Todos |
| startDate | string | Data de início (primeira ocorrência) | Todos |
| endDate | string | Data de encerramento (última ocorrência) | Todos |
| quantity | integer | Quantidade do produto | Todos |
| amount | decimal | Valor da venda recorrente | Todos |
| notes | string | Observações | Todos |
| lastAdjustmentDate | string | Data do último reajuste | Todos |
| recurringSaleContractId | integer | Id do contrato que gerou a venda recorrente | Todos |
| generatedQuantity | integer | Quantidade de vendas gerada | Todos |
| isActive | boolean | Está ativa ou não | Todos |
| isCalculateProRata | boolean | Calcula pró rata | Conexa Coworking |
| createdAt | string | Data de criação | Todos |
| modifiedAt | string | Data da última edição | Todos |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 1177 | |

**Exemplos de resposta:**

- **(200) Success - Conexa Recorrência** — 200 OK

  Requisição do exemplo: id = `10`.

```json
{
 "recurringSaleId": 10,
 "sellerId": 13,
 "customerId": 31,
 "productId": 2119,
 "requesterId": 1,
 "recurringSaleContractId": null,
 "occurrenceQuantity": null,
 "generatedQuantity": 3,
 "frequency": "bimonthly",
 "startDate": "2024-04-01",
 "endDate": null,
 "lastAdjustmentDate": null,
 "quantity": 1,
 "amount": 500,
 "notes": "Auditoria in loco",
 "isActive": true,
 "createdAt": "2024-05-27T12:44:12-03:00",
 "updatedAt": "2024-05-27T09:44:12-03:00"
}
```

- **(200) Success - Conexa Coworking - Venda Recorrente de Pacote de Horas sem vínculo com contrato** — 200 OK

  Requisição do exemplo: id = `987`.

```json
{
 "recurringSaleId": 987,
 "sellerId": 413,
 "customerId": 477,
 "productId": null,
 "packageId": 34,
 "requesterId": null,
 "recurringSaleContractId": null,
 "occurrenceQuantity": null,
 "generatedQuantity": 24,
 "frequency": "monthly",
 "startDate": "2021-10-15",
 "endDate": null,
 "lastAdjustmentDate": null,
 "quantity": 80,
 "amount": 1000,
 "notes": null,
 "isActive": true,
 "isCalculateProRata": true,
 "createdAt": "2021-10-15T18:07:38-03:00",
 "updatedAt": "2024-04-26T16:06:40-03:00"
}
```

- **(200) Success - Conexa Coworking - Venda Recorrente de Pacote de Horas com vínculo ao contrato** — 200 OK

  Requisição do exemplo: id = `1155`.

```json
{
 "recurringSaleId": 1155,
 "sellerId": 413,
 "customerId": 579,
 "productId": null,
 "packageId": 69,
 "requesterId": null,
 "recurringSaleContractId": 1153,
 "occurrenceQuantity": null,
 "generatedQuantity": 17,
 "frequency": "monthly",
 "startDate": "2023-04-01",
 "endDate": null,
 "lastAdjustmentDate": null,
 "quantity": 1,
 "amount": 0,
 "notes": null,
 "isActive": true,
 "isCalculateProRata": false,
 "createdAt": null,
 "updatedAt": "2024-05-27T09:13:51-03:00"
}
```

- **(401) Unauthorized** — 401 Unauthorized

  Requisição do exemplo: id = `1155`.

```json
{
 "message": "Authentication required"
}
```

- **(404) Not found** — 404 Not Found

  Requisição do exemplo: id = `101`.

```json
{
 "message": "This RecurringSale does not exist or you have no permission to access it."
}
```

### PATCH /recurringSale/:id/end
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/recurringSale/:id/end`

Encerra uma venda recorrente ativa ou atualiza a data de encerramento de uma venda recorrente no sistema Conexa.

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| date | string | Data de encerramento do contrato. Formato: **yyyy-MM-dd** | Sim |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 45 | |

**Body (raw)**

```json
{
 "date":"2024-10-31"
}
```

**Exemplos de resposta:**

- **(204) Success** — 204 No Content

  Requisição do exemplo: `{"date":"2024-01-31"}`.

  (sem corpo)

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo: `{"date":"2024-01-32"}`.

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "date",
 "messages": [
 "The format of Date is invalid"
 ]
 }
 ]
}
```

- **(401) Unauthorized** — 401 Unauthorized

  Requisição do exemplo: `{"date":"2024-01-31"}`.

```json
{
 "message": "Authentication required"
}
```

- **(403) Not authorized** — 403 Forbidden

  Requisição do exemplo: `{"date":"2024-01-31"}`.

```json
{
 "message": "You are not authorized to perform this action."
}
```

- **(422) Unable to process** — 422 Unprocessable Entity

  Requisição do exemplo: `{"date":"2024-01-31"}`.

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "RECURRING_SALE_07",
 "message": "It was not possible to set a closing date before 2024-01-31, as there are already one or more sales invoiced on that day."
 }
 ]
}
```

### PATCH /recurringSale/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/recurringSale/:id`

Edição de campos de uma **Venda Recorrente** no sistema Conexa.

#### Body

| **Index** | **Type** | **Description** |
|---|---|---|
| requesterId | integer | ID do solicitante |
| amount | decimal | Valor da venda recorrente |
| quantity | integer | Quantidade |
| lastAdjustmentDate | string | Data do último reajuste |
| notes | string | Observações |

#### Response

Mesmo modelo de dados retornado em GET /recurringSale/:id

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 980 | |

**Body (raw)**

```json
{
 "requesterId": 3,
 "amount": 190.00,
 "quantity": 2,
 "lastAdjustmentDate": "2023-03-15",
 "notes": "via API"
}
```

**Exemplos de resposta:**

- **(201) Success - Conexa Recorrência/Contabilidade** — 200 OK

  Requisição do exemplo: id = `45`; mesmo corpo, com `"notes": "Via API"`.

```json
{
 "recurringSaleId": 45,
 "customerId": 4,
 "productId": 2114,
 "requesterId": 3,
 "recurringSaleContractId": null,
 "occurrenceQuantity": null,
 "generatedQuantity": 4,
 "frequency": "monthly",
 "startDate": "2025-09-01",
 "endDate": null,
 "lastAdjustmentDate": "2023-03-15",
 "quantity": 2,
 "amount": 190,
 "notes": "via API",
 "isActive": true,
 "createdAt": "2025-10-09T20:00:36-03:00",
 "updatedAt": "2025-10-09T20:00:36-03:00",
 "sellerId": 1
}
```

- **(200) Success - Conexa Coworking** — 200 OK

  Requisição do exemplo: id = `1177`; corpo `{"amount": 75.99, "quantity": 1, "lastAdjustmentDate": "2023-03-15", "notes": "via API"}`.

```json
{
 "recurringSaleId": 1177,
 "customerId": 541,
 "productId": null,
 "packageId": 5,
 "requesterId": 468,
 "recurringSaleContractId": null,
 "occurrenceQuantity": 10,
 "generatedQuantity": 5,
 "frequency": "monthly",
 "startDate": "2023-09-11",
 "endDate": null,
 "lastAdjustmentDate": "2023-03-15",
 "quantity": 1,
 "amount": 75.99,
 "notes": "via API",
 "isActive": true,
 "isCalculateProRata": false,
 "createdAt": "2023-09-11T10:30:27-03:00",
 "updatedAt": "2024-04-26T16:06:40-03:00",
 "sellerId": 2
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo: id = `1177`; `"lastAdjustmentDate": "2023-15-15"`.

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "lastAdjustmentDate",
 "messages": [
 "The format of Last Adjustment Date is invalid"
 ]
 }
 ]
}
```

- **(404) Requester not found** — 404 Not Found

  Requisição do exemplo: id = `1177`; corpo com `"requesterId": 239`.

```json
{
 "message": "Requester \"239\" not found"
}
```

- **(404) Not found** — 404 Not Found

  Requisição do exemplo: id = `11774`; corpo com `"requesterId": 239`.

```json
{
 "message": "This RecurringSale does not exist or you have no permission to access it"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

  Requisição do exemplo: id = `1220`; corpo `{"amount": 75.99, "quantity": 1, "lastAdjustmentDate": "2023-03-15", "notes": "via API"}`.

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "RECURRING_SALE_11",
 "message": "It is not possible to edit a recurring sale linked to a contract."
 }
 ]
}
```

### DELETE /recurringSale/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/recurringSale/:id`

Exclusão de uma venda recorrente no Conexa.

#### Error Response

#### *422 Unable to process*

Abaixo apresentamos alguns erros que podem ser retornados ao tentar excluir uma Venda Recorrente no Conexa.

| **Code** | **Message** | **Conexa's Product** |
|---|---|---|
| RECURRING_SALE_02 | The id {id} does not correspond to a recurring sale. | Todos |
| RECURRING_SALE_08 | It is not possible to delete a recurring sale linked to a contract. | Todos |
| RECURRING_SALE_09 | It is not possible to delete a recurring sale that has invoiced sales. | Todos |
| RECURRING_SALE_10 | It is not possible to delete a recurring sale that has usages in bookings. | Conexa Coworking |
| ... | ... | ... |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 1368 | |

**Exemplos de resposta:**

- **(204) Success** — 204 No Content

  (sem corpo)

- **(404) Not found** — 404 Not Found

  Requisição do exemplo: id = `735`.

```json
{
 "message": "This RecurringSale does not exist or you have no permission to access it"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity

  Requisição do exemplo: id = `1155`.

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "RECURRING_SALE_09",
 "message": "It is not possible to delete a recurring sale that has invoiced sales."
 },
 {
 "code": "RECURRING_SALE_08",
 "message": "It is not possible to delete a recurring sale linked to a contract."
 }
 ]
}
```

### GET /recurringSales
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/recurringSales?limit=10`

Listagem paginada de Vendas Recorrentes.

Os itens definidos como array podem ter múltiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Venda Recorrente contendo o mesmo modelo de dados presente em GET /recurringSale/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 45,48,1275 | IDs das Vendas Recorrentes | não |
| companyId[] | 3 | IDs das Unidades | não |
| customerId[] | 23, 623 | IDs dos Clientes | não |
| productId[] | 2145, 2154 | IDs dos Serviços/Itens | não |
| packageId[] | 9,5 | IDs dos Pacotes de Horas | não |
| sellerId[] | 534 | IDs dos vendedores (usuários) que cadastrou a venda | não |
| startDateFrom | 2022-01-01 | Data inicial para o período da primeira ocorrência, deve estar no formato 'Y-m-d' | não |
| startDateTo | 2023-12-12 | Data final para o período da primeira ocorrência, deve estar no formato 'Y-m-d' | não |
| endDateFrom | 2018-01-01 | Data inicial para o período da data de encerramento, deve estar no formato 'Y-m-d' | não |
| endDateTo | 2023-12-31 | Data final para o período da data de encerramento, deve estar no formato 'Y-m-d' | não |
| lastAdjustmentDateFrom | 2022-01-01 | Data inicial para o período da data de último reajuste, deve estar no formato 'Y-m-d' | não |
| lastAdjustmentDateTo | 2024-12-31 | Data final para o período da data de último reajuste, deve estar no formato 'Y-m-d' | não |
| isActive | 0 | Se a Venda Recorrente está ativa, deve ser 1 para ativo e 0 para desativado | não |
| frequency | weekly | Frequência da Venda Recorrente (Valores aceitos: daily, weekly, monthly, bimonthly, quarterly, semester, yearly). Não disponível para Conexa Recorrência. | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success - Conexa Coworking** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/recurringSales?limit=5&offset=15`

```json
{
  "data": [
    {
      "recurringSaleId": 10363,
      "creatorUserId": 486,
      "customerId": 588,
      "productId": null,
      "packageId": 78,
      "requesterId": null,
      "recurringSaleContractId": 10362,
      "occurrenceQuantity": null,
      "generatedQuantity": 4,
      "frequency": "monthly",
      "startDate": "2024-02-21",
      "endDate": "2024-03-31",
      "lastAdjustmentDate": null,
      "quantity": 1,
      "amount": 0,
      "notes": null,
      "isActive": false,
      "isCalculateProRata": false,
      "createdAt": "2024-03-21T22:07:28-03:00",
      "updatedAt": "2024-05-28T15:58:18-03:00"
    }
    // ... mais 4 itens omitidos
  ],
  "pagination": {
    "limit": 5,
    "offset": 15,
    "hasNext": true
  }
}
```

- **(200) Success - Conexa Recorrência** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/recurringSales?limit=5&offset=20`

```json
{
  "data": [
    {
      "recurringSaleId": 328,
      "creatorUserId": 34,
      "customerId": 92,
      "productId": 2433,
      "requesterId": null,
      "recurringSaleContractId": null,
      "occurrenceQuantity": null,
      "generatedQuantity": 7,
      "frequency": "monthly",
      "startDate": "2024-02-15",
      "endDate": null,
      "lastAdjustmentDate": null,
      "quantity": 1,
      "amount": 0,
      "notes": null,
      "isActive": true,
      "createdAt": "2024-02-15T13:49:59-03:00",
      "updatedAt": "2024-06-01T08:23:08-03:00"
    }
    // ... mais 4 itens omitidos
  ],
  "pagination": {
    "limit": 5,
    "offset": 20,
    "hasNext": true
  }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/recurringSales?isActive=3&limit=5&offset=0`

```json
{
  "message": "Field validation error",
  "errors": [
    {
      "field": "isActive",
      "messages": [
        "Is Active must be either 1 or 0"
      ]
    }
  ]
}
```

## Product

Endpoints que correspondem a Serviços/Itens no sistema Conexa.

#### Error Response

#### 422 Unable to process

Abaixo apresentamos os erros que podem ser retornados nestes endpoints.

| **Code** | **Message** |
|---|---|
| PRODUCT_01 | The product is not deactivated |
| PRODUCT_02 | The product is not a service/item |
| PRODUCT_03 | The product has linked sales |
| PRODUCT_04 | The product has recurring sales linked to it |
| PRODUCT_05 | There is already a product with that name in this company |
| PRODUCT_06 | The {attribute} of an internal product cannot be modified |
| PRODUCT_07 | The product company cannot be changed if the product is associated with any plan |
| ... | ... |

### POST /product
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/product`

Criação de um Item/Serviço no sistema Conexa.

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| name | string | Nome | Sim |
| price | decimal | Valor | Sim |
| companyId | integer | ID da unidade | Sim |
| serviceCategoryId | integer | ID da categoria de serviço | Sim |
| costCenterId | integer | ID do centro de custo | Sim |
| description | string | Descrição detalhada | Não |
| isCustomerConsumable | boolean | Define se o produto pode ser consumido pela Área do Cliente | Não |
| notificationsEmails | array of string | Lista de e-mails para notificação de venda | Não |
| nfseDescription | string | Descrição para NFSe. Depende de configuração, módulo ou versão do sistema | Não |
| receiptDescription | string | Descrição para recibo. Depende de configuração, módulo ou versão do sistema | Não |

##### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID do item/serviço criado |

**Body (raw)**

```json
{
  "name": "Serviço de Motoboy",
  "description": "Serviço de entrega de correspondências",
  "price": 10.9,
  "companyId": 3,
  "serviceCategoryId": 1,
  "costCenterId": 7,
  "isCustomerConsumable": false,
  "notificationsEmails": ["lorem.ipsun@dolor.cirius", "ipsun@dolor.cirius"],
  "nfseDescription": null,
  "receiptDescription": null
}
```

**Exemplos de resposta:**

- **(201) Success** — 201 Created

```json
{
  "id": 4299
}
```

- **(401) Token has expired** — 401 Unauthorized

Requisição do exemplo (campos diferentes): `"categoryId": 1` no lugar de `"serviceCategoryId": 1`

```json
{
  "message": "The Bearer Token has expired"
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo (campos diferentes): `"price": "10.9"`, `"companyId": 3.1`, `"categoryId": 1` no lugar de `"serviceCategoryId"`

```json
{
  "message": "Field validation error",
  "errors": [
    {
      "field": "companyId",
      "messages": [
        "Company Id must be integer"
      ]
    },
    {
      "field": "price",
      "messages": [
        "Price must be float"
      ]
    }
  ]
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

```json
{
  "message": "It was not possible to process your request",
  "errors": [
    {
      "code": "PRODUCT_05",
      "message": "There is already a product with that name in this company"
    }
  ]
}
```

### GET /product/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/product/:id`

Recuperação dos dados de Itens/Serviços (produtos). Abaixo exibimos uma tabela do que será retornado dado o tipo de versão do software Conexa.

> ⚠ Fique atento ao produto do seu sistema. Há campos que não serão retornados!

#### Response:

| **Index** | **Type** | **Description** | **Conexa's Product** |
|---|---|---|---|
| productId | integer | ID do produto | Todos |
| name | string | Nome do Serviço/Item | Todos |
| description | string | Descrição do Serviço/Item | Todos |
| price | decimal | Preço | Todos |
| active | boolean | Ativo | Todos |
| isCustomerConsumable | boolean | Consumível na Área do Cliente | Todos |
| isDefaultProduct | boolean | Item/Serviço padrão do sistema | Todos |
| companyId | integer | ID da unidade | Todos |
| costCenterId | integer | ID do centro de custo | Todos |
| notificationsEmails | array/null | E-mail de notificação quando uma venda desse produto é realizada | Todos |
| serviceCategoryId | integer | ID da categoria de serviço | Todos |
| nfseDescription | string | Descrição que aparecerá na nota fiscal | Todos (dependente de módulo opcional) |
| receiptDescription | string | Descrição que aparecerá no recibo de locação | Conexa Coworking (dependente de configuração) |
| createdAt | string | Data de criação. Formato: W3C (**Y-m-d\TH:i:sP**) | Todos |
| updatedAt | string | Data de atualização. Formato: W3C (**Y-m-d\TH:i:sP**) | Todos |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 4174 | |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: id = 2493

```json
{
  "productId": 4174,
  "name": "H2O",
  "description": "Serviço de Copa",
  "price": 4.99,
  "active": true,
  "isCustomerConsumable": true,
  "createdAt": "2025-03-24T17:18:47-03:00",
  "updatedAt": "2026-06-09T08:48:24-03:00",
  "companyId": 4,
  "costCenterId": 7,
  "notificationsEmails": [
    "lorem.ipsun@dolor.cirius",
    "ipsun@dolor.cirius"
  ],
  "isDefaultProduct": false,
  "serviceCategoryId": 37,
  "nfseDescription": "Serviços de Copa/Cozinha",
  "receiptDescription": null
}
```

- **(401) Unauthorized** — 401 Unauthorized

Requisição do exemplo: id = 2493

```json
{
  "message": "Authentication required"
}
```

- **(404) Not Found or Forbidden** — 404 Not Found

Requisição do exemplo: id = 3968

```json
{
  "message": "This Product does not exist or you have no permission to access it."
}
```

### GET /products
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/products?limit=10`

Listagem paginada de Serviços/Itens.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Serviços/Itens contendo o mesmo modelo de dados presente em GET /product/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 2493,2521 | IDs dos produtos | não |
| companyId[] | 3 | IDs das unidades as quais os produtos estão associados | não |
| name | Café | Nome do produto | não |
| price | 0 | Preço do produto (formato moeda internacional) | não |
| isActive | 1 | Deve ser 1 para ativo e 0 para inativo | não |
| isCustomerConsumable | 0 | Se o produto é consumível pela área do cliente (1 para consumível e 0 para não consumível) | não |
| createdAtFrom | 2024-04-01T12:00:00-03:00 | Data de criação: define a data a partir de quando os itens/serviços serão buscadas. Formato: W3C (Y-m-d\TH:i:sP) | não |
| createdAtTo | 2025-04-01T12:00:00-03:00 | Data de criação: define a data até quando os itens/serviços serão buscadas. Formato: W3C (Y-m-d\TH:i:sP) | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success - Conexa Recorrência** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/products?companyId[]=3&isActive=1&limit=5`

```json
{
  "data": [
    {
      "productId": 1,
      "name": "Auditoria",
      "description": null,
      "price": 500,
      "active": true,
      "isCustomerConsumable": false,
      "createdAt": "2015-08-22T11:34:51-03:00",
      "updatedAt": "2025-12-17T11:06:27-03:00",
      "companyId": 3,
      "costCenterId": 1,
      "notificationsEmails": null,
      "isDefaultProduct": true,
      "serviceCategoryId": 1,
      "nfseDescription": null,
      "receiptDescription": null
    },
    {
      "productId": 180,
      "name": "Taxa de Adesão",
      "description": null,
      "price": 59.90,
      "active": true,
      "isCustomerConsumable": false,
      "createdAt": "2015-12-02T12:32:35-03:00",
      "updatedAt": "2025-12-17T11:06:27-03:00",
      "companyId": 3,
      "costCenterId": 1,
      "notificationsEmails": null,
      "isDefaultProduct": true,
      "serviceCategoryId": 1,
      "nfseDescription": null,
      "receiptDescription": null
    }
  ],
  "pagination": {
    "limit": 10,
    "offset": 0,
    "hasNext": true
  }
}
```

- **(200) Success - Conexa Coworking** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/products?isActive=1&limit=5`

```json
{
  "data": [
    {
      "productId": 1,
      "name": "Pré-Venda Pacote de Horas",
      "description": null,
      "price": 0,
      "active": true,
      "isCustomerConsumable": false,
      "createdAt": "2015-08-22T11:34:51-03:00",
      "updatedAt": "2025-12-17T11:06:27-03:00",
      "companyId": 3,
      "costCenterId": 1,
      "notificationsEmails": null,
      "isDefaultProduct": true,
      "serviceCategoryId": 1,
      "nfseDescription": null,
      "receiptDescription": null
    }
    // ... mais 4 itens omitidos
  ],
  "pagination": {
    "limit": 5,
    "offset": 0,
    "hasNext": true
  }
}
```

- **(400) Invalid data** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/products?companyId[]=4&limit=5`

```json
{
  "message": "Field validation error",
  "errors": [
    {
      "field": "companyId",
      "messages": [
        "admin doesn't have permissions to access this company: 4. The access to this company is required to perform this action. Verify the access and try again"
      ]
    }
  ]
}
```

### PATCH /product/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/product/:id`

Edição de campos de um **Item/Serviço** no sistema Conexa.

##### Body

| **Index** | **Type** | **Description** |
|---|---|---|
| name | string | Nome |
| price | decimal | Valor |
| companyId | integer | ID da unidade |
| serviceCategoryId | integer | ID da categoria de serviço |
| costCenterId | integer | ID do centro de custo |
| active | boolean | Define se o produto está ativo ou não |
| description | string | Descrição detalhada |
| isCustomerConsumable | boolean | Define se o produto pode ser consumido pela Área do Cliente |
| notificationsEmails | array of string | Lista de e-mails para notificação de venda |
| nfseDescription | string | Descrição para NFSe. Depende de configuração, módulo ou versão do sistema |
| receiptDescription | string | Descrição para recibo. Depende de configuração, módulo ou versão do sistema |

##### Response

Mesmo modelo de dados retornado em GET /product/:id

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 4174 | |

**Body (raw)**

```json
{
  "name": "Capsula de Café",
  "price": 4.99,
  "companyId": 4,
  "serviceCategoryId": 5,
  "costCenterId": 7,
  "active": true,
  "description": "Serviço de Copa",
  "isCustomerConsumable": true,
  "notificationsEmails": ["lorem.ipsun@dolor.cirius", "ipsun@dolor.cirius"],
  "nfseDescription": "Serviços de Copa/Cozinha",
  "receiptDescription": null
}
```

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo:

```json
{
  "name": "H2O",
  "description": "Serviço de Copa",
  "price": 4.99,
  "companyId": 3,
  "serviceCategoryId": 5,
  "costCenterId": 7,
  "isCustomerConsumable": true,
  "notificationsEmails": ["lorem.ipsun@dolor.cirius", "ipsun@dolor.cirius"],
  "nfseDescription": "Serviços de Copa/Cozinha",
  "receiptDescription": null
}
```

```json
{
  "productId": 4174,
  "name": "H2O",
  "description": "Serviço de Copa",
  "price": 4.99,
  "active": true,
  "isCustomerConsumable": true,
  "createdAt": "2025-03-24T17:18:47-03:00",
  "updatedAt": "2025-03-24T17:18:47-03:00",
  "companyId": 3,
  "costCenterId": 7,
  "notificationsEmails": [
    "lorem.ipsun@dolor.cirius",
    "ipsun@dolor.cirius"
  ],
  "isDefaultProduct": false,
  "serviceCategoryId": 5,
  "nfseDescription": "Serviços de Copa/Cozinha",
  "receiptDescription": null,
  "categoryId": 5
}
```

- **(200) Success - internal service/item** — 200 OK

Requisição do exemplo: id = 2100

```json
{
  "name": "Atendimento Extra",
  "serviceCategoryId": 5,
  "costCenterId": 7,
  "nfseDescription": "Serviços combinatórios",
  "receiptDescription": null
}
```

```json
{
  "productId": 2100,
  "name": "Atendimento Extra",
  "description": "Atendimento Adicional",
  "price": 0,
  "active": true,
  "isCustomerConsumable": false,
  "createdAt": "2016-06-30T15:35:39-03:00",
  "updatedAt": "2026-05-08T18:17:50-03:00",
  "companyId": 3,
  "costCenterId": 7,
  "notificationsEmails": null,
  "isDefaultProduct": true,
  "serviceCategoryId": 5,
  "nfseDescription": "Serviços combinatórios",
  "receiptDescription": null,
  "categoryId": 5
}
```

- **(401) Unauthorized** — 401 Unauthorized

Requisição do exemplo: id = 2100, sem body

```json
{
  "message": "The Bearer Token has expired"
}
```

- **(400) Empty body** — 400 Bad Request

Requisição do exemplo: id = 2100, sem body

```json
{
  "message": "Request body cannot be empty"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

Requisição do exemplo: id = 2100

```json
{
  "name": "Capsula de Café"
}
```

```json
{
  "message": "It was not possible to process your request",
  "errors": [
    {
      "code": "PRODUCT_05",
      "message": "There is already a product with that name in this company"
    }
  ]
}
```

### DELETE /product/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/product/:id`

Exclusão de um serviço/item no Conexa.

> Obs.: É necessário que o serviço/item esteja desativado para poder ser excluído!

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 2408 | |

**Exemplos de resposta:**

- **(204) Success** — 204 No Content

Requisição do exemplo: id = 4299

(sem corpo)

- **(404) Not found** — 404 Not Found

Requisição do exemplo: id = 42990

```json
{
  "message": "This Product does not exist or you have no permission to access it"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

Requisição do exemplo: id = 4299

```json
{
  "message": "It was not possible to process your request",
  "errors": [
    {
      "code": "PRODUCT_01",
      "message": "The product is not deactivated"
    }
  ]
}
```

## Invoicing Method

### GET /invoicingMethod/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/invoicingMethod/:id`

Recuperação dos dados de um Meio de Faturamento na Conexa.

#### Response:

| **Index** | **Type** | **Description** | **Conexa's Product** |
|---|---|---|---|
| invoicingMethodId | integer | ID do meio de faturamento | Todos |
| companyId | integer | ID da unidade | Todos |
| name | string | Nome do meio de faturamento | Todos |
| type | string | Tipo do meio de faturamento, podendo ser: **others** ou **billet** | Todos |
| isActive | boolean | Flag se o meio de faturamento está ativo | Todos |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 2 | |

**Exemplos de resposta:**

- **(200) Success - Meio de Faturamento Outros (Cartão, Pix, Dinheiro)** — 200 OK

Requisição do exemplo: id = 1

```json
{
  "isActive": true,
  "type": "others",
  "invoicingMethodId": 1,
  "name": "Outros",
  "companyId": 3
}
```

- **(200) Success - Meio de Faturamento Boleto** — 200 OK

```json
{
  "isActive": true,
  "type": "billet",
  "invoicingMethodId": 2,
  "name": "Itaú",
  "companyId": 3
}
```

- **(401) Unauthorized** — 401 Unauthorized

```json
{
  "message": "Authentication required"
}
```

- **(404) Not Found or Forbidden** — 404 Not Found

Requisição do exemplo: id = 255

```json
{
  "message": "This Invoicing Method does not exist or you have no permission to access it."
}
```

### GET /invoicingMethods
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/invoicingMethods?limit=10`

Listagem paginada de Meios de Faturamento.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Meios de Faturamento contendo o mesmo modelo de dados presente em GET /invoicingMethod/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 1,2,3 | IDs dos meios de faturamento | não |
| companyId[] | 3 | IDs das unidades as quais os meios d faturamento estão associados | não |
| isActive | 1 | Deve ser 1 para ativo e 0 para inativo | não |
| type | others | Tipo de faturamento, podendo ser: billet ou others | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/invoicingMethods?id[]=1,2&companyId[]=3&isActive=1&type=billet&limit=10&offset=0`

```json
{
  "data": [
    {
      "isActive": true,
      "type": "billet",
      "invoicingMethodId": 2,
      "name": "Itaú",
      "companyId": 3
    }
  ],
  "pagination": {
    "limit": 10,
    "offset": 0,
    "hasNext": false
  }
}
```

- **(200) Success - Todos os meios de faturamento ativos da unidade** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/invoicingMethods?companyId[]=3&isActive=1&limit=10`

```json
{
  "data": [
    {
      "isActive": true,
      "type": "others",
      "invoicingMethodId": 1,
      "name": "Outros",
      "companyId": 3
    },
    {
      "isActive": true,
      "type": "billet",
      "invoicingMethodId": 2,
      "name": "Itaú",
      "companyId": 3
    },
    {
      "isActive": true,
      "type": "billet",
      "invoicingMethodId": 4,
      "name": "Itaú",
      "companyId": 3
    },
    {
      "isActive": true,
      "type": "billet",
      "invoicingMethodId": 7,
      "name": "Caixa",
      "companyId": 3
    },
    {
      "isActive": true,
      "type": "billet",
      "invoicingMethodId": 9,
      "name": "Banco do Brasil",
      "companyId": 3
    },
    {
      "isActive": true,
      "type": "billet",
      "invoicingMethodId": 10,
      "name": "Sicoob",
      "companyId": 3
    },
    {
      "isActive": true,
      "type": "billet",
      "invoicingMethodId": 11,
      "name": "Bradesco",
      "companyId": 3
    },
    {
      "isActive": true,
      "type": "billet",
      "invoicingMethodId": 13,
      "name": "Sicredi",
      "companyId": 3
    },
    {
      "isActive": true,
      "type": "billet",
      "invoicingMethodId": 31,
      "name": "Boleto Inter",
      "companyId": 3
    },
    {
      "isActive": true,
      "type": "billet",
      "invoicingMethodId": 32,
      "name": "Boleto Gerencianet",
      "companyId": 3
    }
  ],
  "pagination": {
    "limit": 10,
    "offset": 0,
    "hasNext": true
  }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/invoicingMethods?companyId[]=3&isActive=true&limit=10`

```json
{
  "message": "Field validation error",
  "errors": [
    {
      "field": "isActive",
      "messages": [
        "Is Active must be either 1 or 0"
      ]
    }
  ]
}
```

- **(400) Invalid set pagination** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/sales?limit=200&offset=0`

```json
{
  "message": "Field validation error",
  "errors": [
    {
      "field": "limit",
      "messages": [
        "Limit is too big (maximum is 100)"
      ]
    }
  ]
}
```

## Receiving Method

### GET /receivingMethod/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/receivingMethod/:id`

Recuperação dos dados do Meio de Recebimento.

#### Response:

| **Index** | **Type** | **Description** |
|---|---|---|
| receivingMethodId | integer | ID do meio de recebimento |
| name | string | Nome do meio de recebimento |
| maxInstallments | integer | Número máximo de parcelas |
| creditDays | integer | Tempo para crédito em dias |
| isInstallmentFee | boolean | Se a tarifa é parcelada |
| transactionFee | decimal | Tarifa por transação |
| transactionRate | decimal | Taxa percentual sobre o valor da transação |
| accountId | integer | ID da conta atribuída |
| costCenterId | integer | ID do centro de custo da despesa |
| billCategoryId | integer | ID da categoria da despesa |
| billSubcategoryId | integer | ID da subcategoria da despesa |
| paymentMethodId | integer | ID do meio de pagamento |
| supplierId | integer | ID do fornecedor |
| isActive | boolean | Se o meio de recebimento está ativo |
| createdAt | string | Data de criação do meio de recebimento. Padrão ISO 8601 (Y-m-dTH:i:sP) |
| updatedAt | string/null | Data de criação do meio de recebimento. Padrão ISO 8601 (Y-m-dTH:i:sP) |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 11 | |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

```json
{
 "receivingMethodId": 11,
 "maxInstallments": 6,
 "creditDays": 2,
 "accountId": 23,
 "costCenterId": 11,
 "billCategoryId": 4,
 "billSubcategoryId": 29,
 "paymentMethodId": 2,
 "supplierId": 10,
 "transactionFee": 0,
 "transactionRate": 2.99,
 "name": "Cartão de Crédito",
 "createdAt": "2018-06-07T17:53:33-03:00",
 "updatedAt": "2018-09-18T14:17:51-03:00",
 "isInstallmentFee": false,
 "isActive": true
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: `id` = 100

```json
{
 "message": "ReceivingMethod \"100\" not found"
}
```

### GET /receivingMethods
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/receivingMethods?limit=10`

Listagem paginada de Meios de Recebimento.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Meios de Recebimento contendo o mesmo modelo de dados presente em GET /receivingMethod/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 10,68,69 | IDs dos meios de recebimento | não |
| accountId[] | 15 | IDs das contas atribuídas | não |
| costCenterId[] | 11 | IDs dos centros de custo da despesa | não |
| paymentMethodId[] | 2 | IDs dos meios de pagamento da despesa | não |
| name | pix | Nome do meio de recebimento | não |
| maxInstallments | 6 | Número máximo de parcelas | não |
| creditDays | 0 | Tempo para crédito (em dias) | não |
| isInstallmentFee | 1 | Tarifa parcelada (1 = sim, 0 = não) | não |
| transactionFee | 2.99 | Tarifa por transação (aceita decimal) | não |
| transactionRate | 0.5 | Taxa percentual sobre o valor da transação (aceita decimal) | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/receivingMethods?id[]=10,68,69&limit=10`

```json
{
 "data": [
 {
 "receivingMethodId": 10,
 "maxInstallments": 1,
 "creditDays": 0,
 "accountId": 1,
 "costCenterId": null,
 "billCategoryId": null,
 "billSubcategoryId": null,
 "paymentMethodId": null,
 "supplierId": null,
 "transactionFee": 0,
 "transactionRate": 0,
 "name": "Dinheiro",
 "createdAt": "2018-06-04T16:31:15-03:00",
 "updatedAt": "2018-08-24T16:18:41-03:00",
 "isInstallmentFee": false,
 "isActive": true
 },
 {
 "receivingMethodId": 68,
 "maxInstallments": 6,
 "creditDays": 15,
 "accountId": 23,
 "costCenterId": 11,
 "billCategoryId": 6,
 "billSubcategoryId": 38,
 "paymentMethodId": 20,
 "supplierId": 3,
 "transactionFee": 0.49,
 "transactionRate": 1.39,
 "name": "Rede",
 "createdAt": "2026-02-04T11:52:55-03:00",
 "updatedAt": null,
 "isInstallmentFee": true,
 "isActive": true
 },
 {
 "receivingMethodId": 69,
 "maxInstallments": 1,
 "creditDays": 30,
 "accountId": 15,
 "costCenterId": null,
 "billCategoryId": null,
 "billSubcategoryId": null,
 "paymentMethodId": null,
 "supplierId": null,
 "transactionFee": 0,
 "transactionRate": 0,
 "name": "Cheque",
 "createdAt": "2026-02-04T11:52:50-03:00",
 "updatedAt": null,
 "isInstallmentFee": false,
 "isActive": true
 }
 ],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Filter field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/receivingMethods?isInstallmentFee=5&limit=20`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "isInstallmentFee",
 "messages": [
 "Is Installment Fee must be either 1 or 0"
 ]
 }
 ]
}
```

## Payment Method

### GET /paymentMethod/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/paymentMethod/:id`

Recuperação dos dados do Meio de Recebimento.

#### Response:

| **Index** | **Type** | **Description** |
|---|---|---|
| paymentMethodId | integer | ID do meio de pagamento |
| name | string | Nome do meio de pagamento |
| maxInstallments | integer | Número máximo de parcelas |
| accountId | integer/null | ID da conta atribuída ao meio de pagamento |
| isActive | boolean | Indica se o meio de pagamento está ativo |
| createdAt | string | Data-hora de criação. Padrão ISO 8601 (Y-m-d\TH:i:sP) |
| updatedAt | string/null | Data-hora da última atualização. Padrão ISO 8601 (Y-m-d\TH:i:sP) |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 4 | |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: `id` = 2

```json
{
 "maxInstallments": 1,
 "accountId": null,
 "name": "Débito em Conta",
 "isActive": true,
 "paymentMethodId": 2,
 "createdAt": "2017-03-10T17:26:20-03:00",
 "updatedAt": null
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: `id` = 48

```json
{
 "message": "Payment Method \"48\" not found"
}
```

### GET /paymentMethods
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/paymentMethods?limit=10`

Listagem paginada de Meios de Pagamento.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Meios de Pagamento contendo o mesmo modelo de dados presente em GET /paymentMethod/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 1,2,3 | IDs dos meios de pagamento | não |
| accountId[] | 28 | IDs das contas atribuídas | não |
| name | pix | Nome do meio de pagamento | não |
| maxInstallments | 12 | Número máximo de parcelas | não |
| isActive | 1 | Status de ativação (1 = ativo, 0 = inativo) | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/paymentMethods?limit=20&offset=0`

```json
{
 "data": [
 {
 "maxInstallments": 12,
 "accountId": null,
 "name": "Dinheiro",
 "isActive": true,
 "paymentMethodId": 1,
 "createdAt": "2015-08-27T16:39:29-03:00",
 "updatedAt": "2018-08-24T16:20:23-03:00"
 },
 {
 "maxInstallments": 1,
 "accountId": null,
 "name": "Débito em Conta",
 "isActive": true,
 "paymentMethodId": 2,
 "createdAt": "2017-03-10T17:26:20-03:00",
 "updatedAt": null
 },
 {
 "maxInstallments": 1,
 "accountId": 3,
 "name": "Cheque",
 "isActive": true,
 "paymentMethodId": 3,
 "createdAt": "2018-03-27T14:30:21-03:00",
 "updatedAt": null
 },
 {
 "maxInstallments": 1,
 "accountId": null,
 "name": "Transferência Bancária",
 "isActive": true,
 "paymentMethodId": 4,
 "createdAt": "2018-04-17T09:16:05-03:00",
 "updatedAt": null
 },
 {
 "maxInstallments": 1,
 "accountId": 28,
 "name": "Boleto Bancário",
 "isActive": true,
 "paymentMethodId": 5,
 "createdAt": "2018-04-17T09:16:30-03:00",
 "updatedAt": null
 },
 {
 "maxInstallments": 1,
 "accountId": null,
 "name": "Boleto Inter",
 "isActive": true,
 "paymentMethodId": 19,
 "createdAt": "2026-02-05T22:20:08-03:00",
 "updatedAt": null
 },
 {
 "maxInstallments": 1,
 "accountId": null,
 "name": "Pix",
 "isActive": true,
 "paymentMethodId": 25,
 "createdAt": "2026-02-05T12:20:13-03:00",
 "updatedAt": null
 },
 {
 "maxInstallments": 3,
 "accountId": null,
 "name": "No Fio do Bigode",
 "isActive": false,
 "paymentMethodId": 20,
 "createdAt": "2019-08-19T19:16:30-03:00",
 "updatedAt": "2026-02-04T10:12:30-03:00"
 }
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/paymentMethods?name=pix🔥&limit=10`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "name",
 "messages": [
 "Name contains invalid characters"
 ]
 }
 ]
}
```

## Charge

Endpoints que correspondem a Cobrança no sistema Conexa.

#### Códigos de Erro (422 - Unable to process)

| **Error Code** | **Description** |
|---|---|
| CHARGE_00 | An unexpected error occurred while saving the charge. Please try again later, and if the error persists, contact us |
| CHARGE_01 | You must report sales that belong to a single customer |
| CHARGE_02 | The following sales are already invoiced: [{idsSales}] |
| CHARGE_03 | The following sale does not exist or is currently not available for invoicing: {idSale} |
| CHARGE_04 | The charge value (R$ {value}) is differente from the raw value (R$ {rawValue}) minus the discount value (R$ {discountValue}) |
| CHARGE_05 | The sum of value from the selected sales (R$ {sumSales}) is not equal to the raw value of the charge (R$ {rawValue}). |
| CHARGE_06 | The selected number of installments exceeds the maximum allowed for the configured payment method ({maxInstallments}). |
| CHARGE_07 | There is a discrepancy between the amount paid (R$ {paidAmount}) and the sum of the installments (R$ {installmentsSum}). Please try again. |
| CHARGE_08 | Unable to cancel the charge in the integrated bank. Please try again later. |
| CHARGE_09 | Error generating transaction. The credit date falls within the transaction blocking period. |
| CHARGE_10 | Error sending settlement confirmation email. Please try again later. |
| CHARGE_11 | Only charges with an open status can be settled. |
| CHARGE_12 | Unable to settle charge (error generating receiving transaction). Please try again. |
| CHARGE_13 | Error saving charge. Please try again later. |
| CHARGE_14 | The field {field} should be fulfilled. |
| CHARGE_15 | An error occurred while saving the credit card installment settings. |
| CHARGE_16 | This charge is already being processed. Please try again in a few moments. |
| CHARGE_17 | The charge could not be settled after the credit card payment was processed. A refund will be issued. |

### POST /charge
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/charge`

Criação de uma cobrança avulsa no sistema Conexa.

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| salesIds | array of integer | IDs das Vendas a serem faturadas. Informe apenas vendas pertencentes a um único cliente. | Sim |
| invoicingMethodId | integer | ID do Meio de Faturamento a ser utilizado | Não, meio de faturamento do cliente por padrão |
| dueDate | string | Data de vencimento da cobrança. Formato: **yyyy-MM-dd** | Não, data atual por padrão |
| generateBillet | boolean | Determina se essa cobrança deve ter boleto gerado ou não. | Não, false por padrão. |
| maxCreditCardInstallments | integer | Limite de parcelas permitidas no cartão de crédito, de 1 a 12. O valor 1 desabilita o parcelamento. | Não, 1 por padrão |
| notes | string | Observações da cobrança | Não |

#### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID da cobrança criada |

**Body (raw)**

```json
{
 "salesIds": [188087, 188088],
 "invoicingMethodId": 2,
 "dueDate": "2024-12-01",
 "generateBillet": false,
 "maxCreditCardInstallments": 1,
 "notes": "Lorem ipsum eget morbi"
}
```

**Exemplos de resposta:**

- **(201) Success** — 201 Created

Requisição do exemplo:

```json
{
 "salesIds": [188089],
 "invoicingMethodId": 1,
 "dueDate": "2024-12-02",
 "notes": "Lorem ipsum eget morbi"
}
```

```json
{
 "id": 300496
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo:

```json
{
 "salesIds": [],
 "invoicingMethodId": 1,
 "dueDate": "2024-12-01",
 "notes": "Lorem ipsun dolor"
}
```

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "salesIds",
 "messages": [
 "Sales IDs cannot be blank"
 ]
 }
 ]
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo:

```json
{
 "salesIds": [188085, 188085],
 "invoicingMethodId": 2,
 "dueDate": "2024-12-01",
 "notes": "Lorem ipsum eget morbi a est platea sapien netus justo, sapien donec pharetra enim purus ipsum purus viverra tincidunt pharetra, a vestibulum pulvinar etiam bibendum aliquam commodo hac. scelerisque placerat et conubia cursus volutpat ligula fermentum nisl auctor netus dolor mi mattis, quisque libero faucibus nostra feugiat pretium turpis ac feugiat at fermentum. consequat sapien vulputate nisi mollis conubia eget hendrerit turpis, porttitor urna vulputate nisi pharetra commodo lacus quam, eu nulla nam ligula metus aptent nam. sagittis sodales odio potenti ante varius semper primis torquent, mollis rutrum fringilla hendrerit nibh mattis in iaculis cras, vivamus porttitor non et netus volutpat ultricies.\nInteger varius dolor pulvinar commodo et dictumst ornare vivamus, etiam inceptos imperdiet aliquam aenean duis urna ac, orci lobortis curae eros convallis elementum scelerisque. primis aliquam nostra vulputate dapibus vivamus quam turpis molestie leo, quisque velit nam iaculis enim tristique turpis morbi, nulla cubilia litora convallis posuere nec donec auctor. vitae ut lobortis cras orci etiam quis, netus curabitur tincidunt aliquam donec fusce, faucibus quis scelerisque sodales cubilia. consectetur suspendisse aenean himenaeos fermentum erat iaculis et feugiat potenti posuere nunc elementum tincidunt bibendum aenean cras tortor fusce, dictum aptent luctus torquent lectus dictum cubilia urna taciti habitasse congue aptent tempor lacinia dictum imperdiet hendrerit.\nVehicula senectus adipiscing congue rhoncus viverra habitasse mollis vehicula posuere, enim venenatis quis placerat fames egestas sem dolor. tristique pretium aptent tempus, vehicula potenti."
}
```

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "salesIds",
 "messages": [
 "Duplicate values are not allowed"
 ]
 }
 ]
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo:

```json
{
 "salesIds": [188513, 188512, 1],
 "invoicingMethodId": 1,
 "dueDate": "2024-12-01",
 "notes": "Lorem ipsun dolor"
}
```

```json
{
 "message": "These Sales does not exist or you have no permission to access them: [1]"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity

Requisição do exemplo:

```json
{
 "salesIds": [188513, 188512, 187524],
 "invoicingMethodId": 1,
 "dueDate": "2024-12-01",
 "notes": "Lorem ipsun dolor"
}
```

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "CHARGE_01",
 "message": "You must report sales that belong to a single customer"
 }
 ]
}
```

- **(422) Unable to process** — 422 Unprocessable Entity

Requisição do exemplo:

```json
{
 "salesIds": [188513, 188512],
 "invoicingMethodId": 2,
 "dueDate": "2024-12-01",
 "notes": "Lorem ipsun dolor"
}
```

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "CHARGE_02",
 "message": "The following sales are already invoiced: [188512, 188513]"
 }
 ]
}
```

### GET /charge/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/charge/:id`

Recuperação da cobrança dado o seu ID. Abaixo exibimos uma tabela dos possíveis valores que será retornado nos campos.

> ⚠ Fique atento ao produto do seu sistema. Há campos que não serão retornados!

#### Response:

| **Index** | **Type** | **Description** | **Conexa's Product** |
|---|---|---|---|
| chargeId | integer | ID da cobrança | Todos |
| companyId | integer | ID da unidade | Todos |
| customerId | integer | ID do cliente | Todos |
| accountId | integer | ID da conta | Todos |
| receivingMethod | string/null | Nome do meio de recebimento configurado | Todos |
| type | string | Tipo. Podendo ser: **loose**, **contractual**, **returnableDeposit**, **contractualPlan** ou **contractualServices** | Todos |
| status | string | Status. Podendo ser: **unpaid**, **paid**, **negotiated**, **generatedByNegotiation**, **cancelled**, **denied**, **thirdPartyCompany**, **protested**, **juridical** ou **excluded** | Todos |
| origin | string | Origem do faturamento. Podendo ser: **default**, **onlineHiring** ou **invoicing** | Todos |
| amount | decimal | Valor | Todos |
| currentAmount | deciaml | Valor atual considerando juros e multa | Todos |
| rawAmount | decimal | Valor bruto | Todos |
| paidAmount | decimal | Valor pago | Todos |
| installmentNumber | integer | Número da parcela (caso a cobrança seja parcelada) | Todos |
| totalInstallmentsAmount | integer | Total da quantidade de parcelas (caso a cobrança seja parcelada) | Todos |
| fatherChargeId | integer | Id da cobrança pai | Todos |
| originalChargeId | integer | Id da cobrança original | Todos |
| dueDate | string | Data de vencimento. Formato: **yyyy-MM-dd** | Todos |
| paymentDate | string | Data de quitação. Formato: **yyyy-MM-dd** | Todos |
| competenceDate | string | Data de competência. Formato: **yyyy-MM-dd** | Todos |
| customerViews | integer | Número visualizações da cobrança pelo cliente | Todos |
| hasISSRetention | boolean | Identificação se o cliente retém ISS | Todos |
| ISSAmount | decimal | Valor correspondente da retenção de ISS do cliente | Todos |
| notes | string | Observações | Todos |
| taxInvoiceNumber | integer/null | Número da Nota Fiscal de Serviço emitada (caso exista) | Todos |
| chargeUrl | string | URL da fatura | Todos |
| billetDigitableLine | string | Linha digitável do boleto (caso a cobrança foi faturada por um boleto) | Todos |
| billetUrl | string | URL do PDF do boleto | Todos |
| billet | object | Informações referentes ao boleto (caso exista). | Todos |
| billet.status | string | Status do boleto. Podendo ser: notGenerated, processing, issued, failed, paid, overdue, canceled, expired, protested | - |
| billet.url | string | URL do PDF do boleto | - |
| billet.digitableLine | string | Linha digitável do boleto | - |
| salesIds | array | Ids das vendas faturadas | Todos |
| createdAt | string | Data de emissão. Formato W3C (**Y-m-d\TH:i:sP**) | Todos |
| updatedAt | string | Data da última atualização. Formato W3C (**Y-m-d\TH:i:sP**) | Todos |
| discountAmount | decimal | Valor de desconto na cobrança | Todos |
| paymentDiscountAmount | decimal | Valor de desconto na quitação | Todos |
| conditionalDiscount | string | Resumo do desconto condicional configurado | Todos |
| conditionalDiscountFixedAmount | decimal | Valor fixado do desconto condicional | Todos |
| conditionalDiscountPercentage | decimal | Porcentagem do desconto condicional | Todos |
| conditionalDiscountType | string | Tipo de desconto condicional. Podendo ser: **fixed** ou **percentage** | Todos |
| conditionalDiscountDate | string | Data limite para o desconto condicional. Formato: **yyyy-MM-dd** | Todos |
| cancelDate | string | Data de cancelamento da cobrança. Formato: **yyyy-MM-dd** | Todos |
| receiptAmount | decimal | Valor da Fatura/Recibo | Conexa Coworking |
| rawReceiptAmount | decimal | Valor bruto da Fatura/Recibo | Conexa Coworking |
| receiptDescription | string | Descrição adicional a Fatura/Recibo | Conexa Coworking |
| receiptCode | string | Código da Fatura/Recibo | Conexa Coworking |

- Caso deseje obter o valor de desconto concedida à cobrança, basta subtrair o valor bruto (`rawAmount`) pelo valor da cobrança (`amount`);
- Caso deseje obter o valor de desconto concedido na quitação da cobrança, basta subtrair o valor pago (`paidAmount`) pelo valor da cobrança (`amount`) ou pelo valor atual da cobrança (`currentAmount`) se existir juros e multa.

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 300459 | |

**Exemplos de resposta:**

- **(200) Success - Conexa Recorrência - Cobrança de depósito retornável em aberto** — 200 OK

Requisição do exemplo: `id` = 2

```json
{
 "chargeId": 2,
 "receivingMethod": null,
 "type": "returnableDeposit",
 "status": "unpaid",
 "origin": "default",
 "amount": 5.25,
 "currentAmount": 5.25,
 "rawAmount": 5.25,
 "paidAmount": null,
 "installmentNumber": 1,
 "totalInstallmentsAmount": 1,
 "fatherChargeId": 0,
 "originalChargeId": 0,
 "dueDate": "2024-05-25",
 "paymentDate": null,
 "competenceDate": null,
 "customerViews": 0,
 "createdAt": "2024-05-24T19:03:33-03:00",
 "hasISSRetention": false,
 "ISSAmount": 0,
 "notes": "",
 "taxInvoiceNumber": null,
 "chargeUrl": "https://stating.conexa.app/index.php?r=cobranca/fatura&id=a4fb31e0374a8c22ec4e875b47091a28",
 "billetDigitableLine": null,
 "billetUrl": null,
 "billet": {
 "status": "issued",
 "digitableLine": "7569944379001228308050000050415413270002000000",
 "url": "https://exemplo.conexa.app/cobranca/boleto/{id}"
 },
 "salesIds": null,
 "companyId": 3,
 "customerId": 32,
 "accountId": null,
 "discountAmount": 0,
 "paymentDiscountAmount": null,
 "conditionalDiscount": null,
 "conditionalDiscountFixedAmount": 0,
 "conditionalDiscountPercentage": 0,
 "conditionalDiscountType": null,
 "conditionalDiscountDate": null,
 "cancelDate": null,
 "updatedAt": "2024-05-24T19:03:33-03:00"
}
```

- **(200) Success - Conexa Recorrência - Cobrança contratual em aberto** — 200 OK

Requisição do exemplo: `id` = 3

```json
{
 "chargeId": 3,
 "receivingMethod": null,
 "type": "contractual",
 "status": "unpaid",
 "origin": "default",
 "amount": 2099.72,
 "currentAmount": 2177.75,
 "rawAmount": 2099.72,
 "paidAmount": null,
 "installmentNumber": 1,
 "totalInstallmentsAmount": 1,
 "fatherChargeId": 0,
 "originalChargeId": 0,
 "dueDate": "2024-04-05",
 "paymentDate": null,
 "competenceDate": "2024-04-01",
 "customerViews": 0,
 "createdAt": "2024-05-27T17:46:38-03:00",
 "hasISSRetention": false,
 "ISSAmount": 0,
 "notes": "",
 "taxInvoiceNumber": null,
 "chargeUrl": "https://staging.conexa.app/index.php?r=cobranca/fatura&id=918cfd5a74f61c95a527fe6e51434871",
 "billetDigitableLine": null,
 "billetUrl": null,
 "billet": {
 "status": "issued",
 "digitableLine": "7569944379001228308050000050415413270002000000",
 "url": "https://exemplo.conexa.app/cobranca/boleto/{id}"
 },
 "salesIds": [
 39,
 40,
 41,
 42,
 43,
 44,
 45,
 46,
 47,
 48,
 49,
 60
 ],
 "companyId": 3,
 "customerId": 31,
 "accountId": null,
 "discountAmount": 0,
 "paymentDiscountAmount": null,
 "conditionalDiscount": null,
 "conditionalDiscountFixedAmount": 0,
 "conditionalDiscountPercentage": 0,
 "conditionalDiscountType": null,
 "conditionalDiscountDate": null,
 "cancelDate": null,
 "updatedAt": "2024-05-27T17:46:38-03:00"
}
```

- **(200) Success - Conexa Recorrência - Cobrança avulsa quitada manualmente com desconto no faturamento** — 200 OK

Requisição do exemplo: `id` = 4

```json
{
 "chargeId": 4,
 "receivingMethod": "Transferência Bancária",
 "type": "loose",
 "status": "paid",
 "origin": "default",
 "amount": 350,
 "currentAmount": 350,
 "rawAmount": 500,
 "paidAmount": 350,
 "installmentNumber": 1,
 "totalInstallmentsAmount": 1,
 "fatherChargeId": 0,
 "originalChargeId": 0,
 "dueDate": "2024-05-27",
 "paymentDate": "2024-05-27",
 "competenceDate": "2024-05-27",
 "customerViews": 0,
 "createdAt": "2024-05-27T20:52:42-03:00",
 "hasISSRetention": false,
 "ISSAmount": 0,
 "notes": "",
 "taxInvoiceNumber": null,
 "chargeUrl": "https://staging.conexa.app/index.php?r=cobranca/fatura&id=d123099b2096cd69ee56747892d30c92",
 "billetDigitableLine": null,
 "billetUrl": null,
 "billet": {
 "status": "issued",
 "digitableLine": "7569944379001228308050000050415413270002000000",
 "url": "https://exemplo.conexa.app/cobranca/boleto/{id}"
 },
 "salesIds": [
 61
 ],
 "companyId": 3,
 "customerId": 31,
 "accountId": 2,
 "discountAmount": 150,
 "paymentDiscountAmount": null,
 "conditionalDiscount": null,
 "conditionalDiscountFixedAmount": 0,
 "conditionalDiscountPercentage": 0,
 "conditionalDiscountType": null,
 "conditionalDiscountDate": null,
 "cancelDate": null,
 "updatedAt": "2024-05-27T17:52:55-03:00"
}
```

- **(200) Success - Conexa Coworking - Cobrança negociada** — 200 OK

Requisição do exemplo: `id` = 300445

```json
{
 "chargeId": 300445,
 "receivingMethod": null,
 "type": "loose",
 "status": "negotiated",
 "origin": "default",
 "amount": 1236.78,
 "currentAmount": 2089.33,
 "rawAmount": 1236.78,
 "paidAmount": null,
 "installmentNumber": 1,
 "totalInstallmentsAmount": 1,
 "fatherChargeId": 0,
 "originalChargeId": 0,
 "dueDate": "2023-11-09",
 "paymentDate": null,
 "competenceDate": null,
 "customerViews": 0,
 "createdAt": "2023-10-25T10:31:37-03:00",
 "hasISSRetention": false,
 "ISSAmount": 0,
 "notes": "Parcela 1 de 2 da negociação das seguintes cobranças:\r\n# ID: 300436 | Vencimento: 20/10/2023 | Valor: 2.386,10",
 "taxInvoiceNumber": null,
 "chargeUrl": "https://staging.conexa.app/index.php?r=cobranca/fatura&id=4f8ca76104912ca53d3169b948ef4db3",
 "billetDigitableLine": null,
 "billetUrl": "https://staging.conexa.app/index.php?r=cobranca/boleto&id=4f8ca76104912ca53d3169b948ef4db3",
 "billet": {
 "status": "issued",
 "digitableLine": "7569944379001228308050000050415413270002000000",
 "url": "https://exemplo.conexa.app/cobranca/boleto/{id}"
 },
 "salesIds": null,
 "companyId": 3,
 "customerId": 245,
 "accountId": null,
 "discountAmount": 0,
 "paymentDiscountAmount": null,
 "conditionalDiscount": null,
 "conditionalDiscountFixedAmount": 0,
 "conditionalDiscountPercentage": 0,
 "conditionalDiscountType": null,
 "conditionalDiscountDate": null,
 "cancelDate": null,
 "updatedAt": "2024-04-30T11:30:10-03:00",
 "receiptAmount": 0,
 "rawReceiptAmount": 0,
 "receiptDescription": null,
 "receiptCode": null
}
```

- **(200) Success - Conexa Coworking - Cobrança em aberto gerada por negociação** — 200 OK

Requisição do exemplo: `id` = 300459

```json
{
 "chargeId": 300459,
 "receivingMethod": null,
 "type": "loose",
 "status": "unpaid",
 "origin": "default",
 "amount": 1974.01,
 "currentAmount": 2184.4,
 "rawAmount": 1974.01,
 "paidAmount": null,
 "installmentNumber": 1,
 "totalInstallmentsAmount": 1,
 "fatherChargeId": 0,
 "originalChargeId": 0,
 "dueDate": "2024-05-01",
 "paymentDate": null,
 "competenceDate": null,
 "customerViews": 0,
 "createdAt": "2024-04-30T11:29:59-03:00",
 "hasISSRetention": false,
 "ISSAmount": 0,
 "notes": "Parcela 1 de 1 da negociação das seguintes cobranças:\r\n# ID: 300445 | Vencimento: 09/11/2023 | Valor: 1.236,78",
 "taxInvoiceNumber": null,
 "chargeUrl": "https://staging.conexa.app/index.php?r=cobranca/fatura&id=3e6dae15090e092e5eb38d9b691d8670",
 "billetDigitableLine": null,
 "billetUrl": "https://staging.conexa.app/index.php?r=cobranca/boleto&id=3e6dae15090e092e5eb38d9b691d8670",
 "billet": {
 "status": "issued",
 "digitableLine": "7569944379001228308050000050415413270002000000",
 "url": "https://exemplo.conexa.app/cobranca/boleto/{id}"
 },
 "salesIds": null,
 "companyId": 3,
 "customerId": 245,
 "accountId": null,
 "discountAmount": 0,
 "paymentDiscountAmount": null,
 "conditionalDiscount": "R$ 5,00 se pago até o dia 16/04/2024 ",
 "conditionalDiscountFixedAmount": 5,
 "conditionalDiscountPercentage": 0,
 "conditionalDiscountType": "fixed",
 "conditionalDiscountDate": "2024-04-16",
 "cancelDate": null,
 "updatedAt": "2024-04-30T11:29:59-03:00",
 "receiptAmount": 0,
 "rawReceiptAmount": 0,
 "receiptDescription": null,
 "receiptCode": null
}
```

- **(403) Forbidden** — 403 Forbidden

```json
{
 "message": "You are not authorized to perform this action."
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: `id` = 300439

```json
{
 "message": "This Charge does not exist or you have no permission to access it."
}
```

### GET /charges
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/charges?limit=10`

Listagem paginada de Cobranças.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Cobranças contendo o mesmo modelo de dados presente em GET /charge/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 300461,300456 | IDs das cobranças | não |
| companyId[] | 3,5 | IDs das unidades as quais as cobranças pertencem | não |
| customerId[] | 450,216 | ID de cliente | não |
| status | unpaid | Status | não |
| dueDateFrom | 2024-01-11 | Data de vencimento para cobranças realizadas nessa data ou após. Formato: yyyy-MM-dd | não |
| dueDateTo | 2024-05-31 | Data de vencimento para cobranças realizadas nessa data ou antes. Formato: yyyy-MM-dd | não |
| competenceDateFrom | 2024-05-27 | Data de competência para cobranças realizadas nessa data ou após. Formato: yyyy-MM-dd | não |
| competenceDateTo | 2024-05-27 | Data de competência para cobranças realizadas nessa data ou antes. Formato: yyyy-MM-dd | não |
| paymentDateFrom | 2024-05-01 | Data de quitação para cobranças realizadas nessa data ou após. Formato: yyyy-MM-dd | não |
| paymentDateTo | 2024-05-27 | Data de quitação para cobranças realizadas nessa data ou antes. Formato: yyyy-MM-dd | não |
| tagId[] | 3 | IDs de tags dos clientes relacionados às cobranças | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success - Conexa Recorrência - Filtro de status em aberto** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/charges?status=unpaid&limit=10`

```json
{
 "data": [
 {
 "chargeId": 3,
 "receivingMethod": null,
 "type": "contractual",
 "status": "unpaid",
 "origin": "default",
 "amount": 2099.72,
 "currentAmount": 2178.44,
 "rawAmount": 2099.72,
 "paidAmount": null,
 "installmentNumber": 1,
 "totalInstallmentsAmount": 1,
 "fatherChargeId": 0,
 "originalChargeId": 0,
 "dueDate": "2024-04-05",
 "paymentDate": null,
 "competenceDate": "2024-04-01",
 "customerViews": 0,
 "createdAt": "2024-05-27T17:46:38-03:00",
 "hasISSRetention": false,
 "ISSAmount": 0,
 "notes": "",
 "taxInvoiceNumber": null,
 "chargeUrl": "https://stating.conexa.app/index.php?r=cobranca/fatura&id=918cfd5a74f61c95a527fe6e51434871",
 "billetDigitableLine": null,
 "billetUrl": null,
 "billet": {
 "status": "issued",
 "digitableLine": "7569944379001228308050000050415413270002000000",
 "url": "https://exemplo.conexa.app/cobranca/boleto/{id}"
 },
 "salesIds": [
 39,
 40,
 41,
 42,
 43,
 44,
 45,
 46,
 47,
 48,
 49,
 60
 ],
 "companyId": 3,
 "customerId": 31,
 "accountId": null,
 "discountAmount": 0,
 "paymentDiscountAmount": null,
 "conditionalDiscount": null,
 "conditionalDiscountFixedAmount": 0,
 "conditionalDiscountPercentage": 0,
 "conditionalDiscountType": null,
 "conditionalDiscountDate": null,
 "cancelDate": null,
 "updatedAt": "2024-05-27T17:46:38-03:00"
 }
 // ... mais 1 item omitido (chargeId 2, returnableDeposit)
 ],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(200) Success - Conexa Recorrência - Filtro de data de competência (intervalo)** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/charges?competenceDateFrom=2024-05-01&competenceDateTo=2024-05-31&limit=10`

```json
{
 "data": [
 {
 "chargeId": 4,
 "receivingMethod": "Transferência Bancária",
 "type": "loose",
 "status": "paid",
 "origin": "default",
 "amount": 350,
 "currentAmount": 350,
 "rawAmount": 500,
 "paidAmount": 350,
 "installmentNumber": 1,
 "totalInstallmentsAmount": 1,
 "fatherChargeId": 0,
 "originalChargeId": 0,
 "dueDate": "2024-05-27",
 "paymentDate": "2024-05-27",
 "competenceDate": "2024-05-27",
 "customerViews": 0,
 "createdAt": "2024-05-27T20:52:42-03:00",
 "hasISSRetention": false,
 "ISSAmount": 0,
 "notes": "",
 "taxInvoiceNumber": null,
 "chargeUrl": "https://stating.conexa.app/index.php?r=cobranca/fatura&id=d123099b2096cd69ee56747892d30c92",
 "billetDigitableLine": null,
 "billetUrl": null,
 "billet": {
 "status": "issued",
 "digitableLine": "7569944379001228308050000050415413270002000000",
 "url": "https://exemplo.conexa.app/cobranca/boleto/{id}"
 },
 "salesIds": [
 61
 ],
 "companyId": 3,
 "customerId": 31,
 "accountId": 2,
 "discountAmount": 150,
 "paymentDiscountAmount": null,
 "conditionalDiscount": null,
 "conditionalDiscountFixedAmount": 0,
 "conditionalDiscountPercentage": 0,
 "conditionalDiscountType": null,
 "conditionalDiscountDate": null,
 "cancelDate": null,
 "updatedAt": "2024-05-27T17:52:55-03:00"
 }
 ],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(200) Success - Conexa Recorrência - Filtro de data de competência em dia específico** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/charges?competenceDateFrom=2024-05-27&competenceDateTo=2024-05-27&limit=10`

Corpo idêntico ao exemplo anterior (mesma cobrança `chargeId` 4, `pagination` limit 10, offset 0, hasNext false).

- **(200) Success - Conexa Coworking - Filtro de clientes e data de vencimento** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/charges?customerId[]=450,216&dueDateFrom=2024-01-11&limit=10`

```json
{
 "data": [
 {
 "chargeId": 300451,
 "receivingMethod": "Dinheiro",
 "type": "loose",
 "status": "paid",
 "origin": "default",
 "amount": 150,
 "currentAmount": 150,
 "rawAmount": 150.2,
 "paidAmount": 150,
 "installmentNumber": 1,
 "totalInstallmentsAmount": 1,
 "fatherChargeId": 0,
 "originalChargeId": 0,
 "dueDate": "2024-01-25",
 "paymentDate": "2024-01-25",
 "competenceDate": "2024-01-25",
 "customerViews": 0,
 "createdAt": "2024-01-25T11:10:29-03:00",
 "hasISSRetention": false,
 "ISSAmount": 0,
 "notes": "",
 "taxInvoiceNumber": null,
 "chargeUrl": "https://stating.conexa.app/index.php?r=cobranca/fatura&id=682b6dcf3b1a8a62fa18f911d191734d",
 "billetDigitableLine": null,
 "billetUrl": "https://stating.conexa.app/index.php?r=cobranca/boleto&id=682b6dcf3b1a8a62fa18f911d191734d",
 "billet": {
 "status": "issued",
 "digitableLine": "7569944379001228308050000050415413270002000000",
 "url": "https://exemplo.conexa.app/cobranca/boleto/{id}"
 },
 "salesIds": [
 187183
 ],
 "companyId": 3,
 "customerId": 450,
 "accountId": 1,
 "discountAmount": 0.2,
 "paymentDiscountAmount": null,
 "conditionalDiscount": null,
 "conditionalDiscountFixedAmount": 0,
 "conditionalDiscountPercentage": 0,
 "conditionalDiscountType": null,
 "conditionalDiscountDate": null,
 "cancelDate": null,
 "updatedAt": "2024-02-20T07:59:03-03:00",
 "receiptAmount": 0,
 "rawReceiptAmount": 0,
 "receiptDescription": null,
 "receiptCode": null
 }
 // ... mais 4 itens omitidos (chargeId 300452, 300453, 300454, 300455)
 ],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/charges?id=300461,300456&companyId=3,5&customerId=450,216&status=unpaid&dueDateFrom=2024-01-11&dueDateTo=2024-05-31&competenceDateFrom=2024-05-27&competenceDateTo=2024-05-27&paymentDateFrom=2024-05-01&paymentDateTo=2024-05-27&tagId[]=3&limit=10&offset=0`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "id",
 "messages": [
 "id field must be array or object"
 ]
 },
 {
 "field": "companyId",
 "messages": [
 "companyId field must be array or object"
 ]
 },
 {
 "field": "customerId",
 "messages": [
 "customerId field must be array or object"
 ]
 }
 ]
}
```

### PATCH /charge/:id/settle
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/charge/:id/settle`

Quitação manual de uma cobrança no sistema Conexa.

|  | **Type** | **Description** | **Required** |
|---|---|---|---|
| settlementDate | string | Data de quitação da Cobrança. Formato: **yyyy-MM-dd** | Sim |
| receivingMethod | object | Objeto contendo os detalhes relacionados ao Meio de Recebimento da quitação | Sim |
| receivingMethod.id | integer | ID do Meio de Recebimento | Sim |
| receivingMethod.installmentsQuantity | integer | Quantidade de parcelas da quitação | Sim |
| accountId | integer | ID da Conta de recebimento vinculada a Cobrança | Sim |
| paidAmount | decimal | Valor pago | Não, valor da cobrança (sem juros) por padrão |
| sendEmail | boolean | Se deve ser enviado um email de confirmação de quitação ao cliente | Não, falso por padrão |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 300497 | |

**Body (raw)**

```json
{
 "settlementDate": "2024-11-28",
 "receivingMethod": {
 "id": 53,
 "installmentsQuantity": 3
 },
 "accountId": 1,
 "paidAmount": 40,
 "sendEmail": false
}
```

**Exemplos de resposta:**

- **(204) Success** — 204 No Content

Requisição do exemplo (id = 170):

```json
{
 "settlementDate": "2024-11-28",
 "receivingMethod": {
 "id": 5,
 "installmentsQuantity": 2
 },
 "accountId": 1
}
```

(sem corpo de resposta)

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo (id = 170):

```json
{
 "settlementDate": "2024-11-28",
 "receivingMethod": {
 "id": 5,
 "installmentsQuantity": 2
 }
}
```

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "accountId",
 "messages": [
 "Account ID cannot be blank"
 ]
 }
 ]
}
```

- **(404) Not Found** — 404 Not Found

Requisição do exemplo (id = 170): igual ao exemplo 204, com `"accountId": 200`.

```json
{
 "message": "This Account does not exist or you have no permission to access it"
}
```

- **(422) Unable to process - Status não permite quitar** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

Requisição do exemplo (id = 170): igual ao exemplo 204 (`receivingMethod.id` 5, `installmentsQuantity` 2, `accountId` 1).

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "CHARGE_11",
 "message": "Only charges with an open status can be settled."
 }
 ]
}
```

- **(422) Unable to process - Quantidade de parcelas não aceita pelo meio de recebimento** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

Requisição do exemplo (id = 170): igual ao exemplo 204, com `"installmentsQuantity": 6`.

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "CHARGE_06",
 "message": "The selected number of installments exceeds the maximum allowed for the configured payment method (4)."
 }
 ]
}
```

### GET /charge/:id/pix
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/charge/:id/pix`

Retorna o Pix gerado no Conexa para o ID da cobrança informado.

#### Response:

| **Index** | **Type** | **Description** |
|---|---|---|
| copyPasteCode | string | Código "copia e cola" do Pix para pagamento |
| qrCode | string | Imagem em base64 do QR Code para pagamento |

> A validade do Pix corresponde ao dia de vencimento da cobrança, até às 23:59:59. Caso o endpoint seja consultado após essa data, o sistema atualizará automaticamente o Pix — em conjunto com a plataforma integradora — e retornará uma nova versão, com os valores atualizados (incluindo eventuais juros e multa) e validade estendida até o final do dia atual (23:59:59). Dessa forma, é recomendado que a aplicação consumidora sempre consulte a API antes de exibir, garantindo que os dados do Pix estejam sempre atualizados.

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 300504 | |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

```json
[
 {
 "copyPasteCode": "00020101021226850014BR.GOV.BCB.PIX2563qrcodespix-h.sejaefi.com.br/v2/beaf2715dfaa44f6a855dbe269b6ee925204000053039865802BR5905EFISA6008SAOPAULO62070503***6304E3F4",
 "qrCode": "data:image/png;base64, iVBORw0KGgoAAAANSUhEUgAAANQAAADUCAIAAABrvJpPAAAACXBIWXMAAA7EAAAOxAGVKw4bAAAgAElEQVQ... (imagem PNG em base64 muito longa, omitida)"
 }
]
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: id = 3004921.

```json
{
 "message": "This Charge does not exist or you have no permission to access it"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

Requisição do exemplo: id = 300525.

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "PIX_01",
 "message": "The Pix integration for the company the customer belongs to is inactive."
 }
 ]
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

Requisição do exemplo: id = 300492.

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "PIX_23",
 "message": "Cannot generate the Pix QR Code for a paid charge."
 }
 ]
}
```

<!-- part_09: faixa 889240–978395 -->
<!-- Toda esta faixa está dentro de um único bloco de dados base64 (imagem embutida) que pertence a um item iniciado antes de 889240. Nenhuma requisição, pasta ou descrição de pasta começa nesta faixa. -->

### POST /charge/:id/payWithCreditCard — /charge/:id/payWithCreditCard (Em Desenvolvimento)
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/charge/:id/payWithCreditCard`

Quitar cobrança em aberto pelo cartão de crédito informado na requisição.

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| number | string | Número do cartão de crédito | Sim |
| expirationDate | string | Validade no formato MM/yy | Sim |
| cvc | string | Código de segurança, preservando zeros à esquerda | Sim |
| name | string | Nome impresso no cartão | Sim |
| brand | string/null | Bandeira; identificada automaticamente quando nula ou omitida | Não |
| installmentsQuantity | integer/null | Quantidade de parcelas, de 1 a 12; padrão 1 quando omitida ou nula | Não |
| saveCard | boolean/null | Salva o cartão tokenizado e habilita seu uso pelo cliente; padrão false | Não |
| default | boolean/null | Com `saveCard` true, define o cartão salvo como principal | Não |
| enableRecurring | boolean/null | Com `saveCard` true, habilita (true) ou desabilita (false) a recorrência; omissão ou null mantém a configuração atual | Não |

**Obs.:**

1. `default` e `enableRecurring` são ignorados quando `saveCard` é false, null ou omitido. Para salvar o cartão como principal e habilitar a recorrência, envie `saveCard: true`, `default: true` e `enableRecurring: true`. O primeiro cartão cadastrado é definido como principal automaticamente.
2. O recurso de cartão deve estar habilitado, a cobrança deve estar em aberto e seu valor deve respeitar o limite da unidade.
3. O cliente deve estar habilitado para usar cartão ou possuir configuração de parcelamento na cobrança.

#### Response

Retorna `204 No Content` em caso de sucesso.

#### Códigos de Erro (422 - Unable to process)

Este endpoint pode retornar erros durante o processamento da requisição. Para identificar cada erro e saber como tratá-lo, consulte a tabela de erros na documentação do endpoint Credit Card.

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 300690 | |

**Body (raw)**

```json
{
  "number": "<número do cartão>",
  "expirationDate": "12/30",
  "cvc": "123",
  "name": "Fernando Noah Leonardo Gomes",
  "brand": null,
  "saveCard": false,
  "default": false,
  "enableRecurring": false,
  "installmentsQuantity": 3
}
```

**Exemplos de resposta:**

- **(204) Success** — 204 No Content

  (corpo vazio)

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo (campos que diferem): `"number": "5168"`, `"expirationDate": "18/30"`, `"saveCard": "yes"`

```json
{
  "message": "Field validation error",
  "errors": [
    {
      "field": "expirationDate",
      "messages": [
        "The format of Expiration Date is invalid"
      ]
    },
    {
      "field": "saveCard",
      "messages": [
        "Save Card must be boolean"
      ]
    }
  ]
}
```

- **(422) Unable to process** — 200 OK

```json
{
  "message": "It was not possible to process your request",
  "errors": [
    {
      "code": "CREDIT_CARD_17",
      "message": "The number of installments exceeds the limit allowed for this charge. Limit: 1x"
    }
  ]
}
```

## Credit Card

Endpoints que correspondem ao Cartão de Crédito do Cliente no sistema Conexa.

#### Códigos de Erro (422 - Unable to process)

| **Error Code** | **Description** |
|---|---|
| CP990 | Could not validate your credit card with the Payment Gateway: invalid card number. Please check if the card information corresponds to a valid card |
| CODE_128 | Invalid card number. The provided card number exceeds the allowed number of digits. |
| CREDIT_CARD_01 | The Cielo integration for company {companyId} is disabled or does not exist |
| CREDIT_CARD_02 | Unable to identify the card brand for the provided credit card number. Please check the number or specify the brand |
| CREDIT_CARD_04 | Failed to establish communication with the payment gateway. |
| CREDIT_CARD_05 | Failed to establish communication with the payment gateway. |
| CREDIT_CARD_06 | You must contact Cielo and request the activation of the Cartão Protegido service. While this service is not enabled for your company, the integration with Conexa will not work |
| CREDIT_CARD_07 | Debit card payments are only allowed for Visa or MasterCard brands. |
| CREDIT_CARD_08 | The card brand is not currently accepted by the system. |
| CREDIT_CARD_09 | Unable to identify the card brand. Please check the entered card number. |
| CREDIT_CARD_10 | Security code (CVC) cannot be empty. |
| CREDIT_CARD_11 | Expiration month must be between 01 and 12. |
| CREDIT_CARD_12 | The provided card is expired. |
| CREDIT_CARD_13 | Invalid card expiration date format. The expected format is MM/YY. Example: {exampleDate}. |
| CREDIT_CARD_14 | The customer is not authorized to pay by credit card. |
| CREDIT_CARD_15 | The charge amount exceeds the limit for card payments. |
| CREDIT_CARD_16 | The card was saved successfully, but an error occurred during payment and/or settlement of the charge. |
| CREDIT_CARD_17 | The number of installments exceeds the limit allowed for this charge. Limit: {installment}x |

### POST /creditCard
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/creditCard`

Cadastro do cartão de crédito do cliente no sistema Conexa, através da Cielo.

**Obs.: os dados importantes do cartão (número e CVC) ficam armazenados somente na Cielo de forma criptografada.**

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| customerId | integer | ID do cliente | Sim |
| number | string | Número do cartão de crédito | Sim |
| expirationDate | string | Data de expiração do cartão. Formato: **MM/yy** | Sim |
| cvc | string | Card Verification Code ou Card Verification Value (CVV) | Sim |
| name | string | Nome impresso no cartão | Sim |
| brand | string/null | Nome da bandeira do cartão | Não |
| default | boolean/null | Flag indicadora do cartão principal de pagamento do cliente [1] | Não |
| enableRecurring | boolean/null | Flag indicadora de recorrência automática ativa [2] | Não |

[1] Se for informado `true` em um novo cadastro do mesmo cliente, esse novo cartão passará a ser o padrão.
[2] Se for informado `false` em um novo cadastro do mesmo cliente, a recorrência automática será desativada para o cliente.

#### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID do cartão regsitrado |

**Body (raw)**

```json
{
  "customerId": 450,
  "number": "<número do cartão>",
  "name": "Luke Skywalker",
  "expirationDate": "04/25",
  "cvc": "4692",
  "brand": null,
  "default": true,
  "enableRecurring": true
}
```

**Exemplos de resposta:**

- **(201) Success** — 201 Created

  Requisição do exemplo (campo que difere): `"expirationDate": "04/27"`

```json
{
  "id": 5
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo (campos que diferem): `"expirationDate": "50/25"`, `"cvc": "1234"`, `"default": null`, `"enableRecurring": null`

```json
{
  "message": "Field validation error",
  "errors": [
    {
      "field": "expirationDate",
      "messages": [
        "The format of Expiration Date is invalid"
      ]
    }
  ]
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo (campos que diferem): `"expirationDate": "05/25"`, `"cvc": "1234"`, `"default": null`, `"enableRecurring": null`

```json
{
  "message": "Field validation error",
  "errors": [
    {
      "field": "name",
      "messages": [
        "Nome Impresso no Cartão cannot be blank"
      ]
    },
    {
      "field": "expirationDate",
      "messages": [
        "O cartão informado está vencido. Por favor informe um novo"
      ]
    },
    {
      "field": "cvc",
      "messages": [
        "A 4-digit Security Code is valid only for American Express cards"
      ]
    }
  ]
}
```

- **(403) Not authorized** — 403 Forbidden

  Requisição do exemplo (campo que difere): `"customerId": 216`

```json
{
  "message": "You are not authorized to perform this action."
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

  Requisição do exemplo (campos que diferem): `"number": "<número do cartão de teste>"`, `"expirationDate": "05/27"`, `"cvc": "123"`, `"brand": "Mastercard"`, `"default": null`, `"enableRecurring": null`

```json
{
  "message": "It was not possible to process your request",
  "errors": [
    {
      "code": "CREDIT_CARD_06",
      "message": "You must contact Cielo and request the activation of the Cartão Protegido service. While this service is not enabled for your company, the integration with Conexa will not work"
    }
  ]
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

  Requisição do exemplo: igual à anterior.

```json
{
  "message": "It was not possible to process your request",
  "errors": [
    {
      "code": "CP990",
      "message": "Could not validate your credit card with the Payment Gateway: invalid card number. Please check if the card information corresponds to a valid card"
    }
  ]
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

  Requisição do exemplo (campos que diferem): `"number": "<número de cartão inválido>"`, `"expirationDate": "05/27"`, `"cvc": "123"`, `"brand": null`, `"default": null`, `"enableRecurring": null`

```json
{
  "message": "It was not possible to process your request",
  "errors": [
    {
      "code": "CREDIT_CARD_02",
      "message": "Unable to identify the card brand for the provided credit card number. Please check the number or specify the brand"
    }
  ]
}
```

## Bill

Endpoints que correspondem a Despesa no sistema Conexa.

#### Códigos de Erro (422 - Unable to process)

| **Error Code** | **Description** |
| --- | --- |
| BILL_01 | It is only possible to assign one cost center to the Bill |
| BILL_02 | The sum of the Bill Cost Center percentages must be 100 |
| BILL_03 | It was not possible to register the payment of the Bill |
| BILL_04 | It is only possible to settle a Bill that is open |
| BILL_05 | The maximum number of installments for this Payment Method is &lt;integer&gt; |
| BILL_06 | The sum of the installments cannot be different from the Bill amount |
| BILL_07 | It was not possible to assign the Cost Centers to the Bill |
| BILL_08 | It is not possible to change the amount or account of a Bill that is already paid |

### POST /bill
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/bill`

Criação de uma despesa avulsa no sistema Conexa.

| **Index** | **Type** | **Description** | **Required** | **Conexa's Product** |
|---|---|---|---|---|
| companyId | integer | ID da unidade | Sim | Todos |
| subcategoryId | integer | ID da subcategoria da despesa | Sim | Todos |
| accountId | integer | ID da conta a qual a despesa será associada | Sim | Todos |
| dueDate | string | Data de vencimento da despesa. Formato: **yyyy-MM-dd** | Sim | Todos |
| amount | decimal | Valor da despesa | Sim | Todos |
| costCenters | array of objects | Centros de custo vinculados a despesa. | Sim | Todos |
| costCenters[].id | integer | ID do centro de custo | Sim | - |
| costCenters[].percentage | decimal | Percentual do centro de custo relativo à despesa | Sim | - |
| cac | object | Detalhes da inclusão da despesa no CAC. | Sim | Todos |
| cac.isIncluded | boolean | Define se a despesa será considerada no CAC | Sim | - |
| cac.percentage | decimal | Percentual a ser considerado no CAC relativo ao valor da despesa | Sim (caso a despesa seja inclusa no CAC) | - |
| supplierId | integer | ID do fornecedor que a despesa será associada | Não | Todos |
| description | string | Descrição da despesa | Não | Todos |
| documentDate | string | Data de emissão do documento. Formato: **yyyy-MM-dd** | Não | Todos |
| competenceDate | string | Data de competência do documento (utilizada no relatório DRE). Formato: **yyyy-MM-dd** | Não | Todos |
| documentNumber | string | Número do documento | Não | Todos |
| digitableLine | string | Linha digitável do boleto | Não | Todos |
| status | string | Status da despesa, podendo ser: **unpaid**, **cancelled**, **paid**, **received** ou **scheduled**. Caso não informado o padrão é **unpaid** | Não | Todos |
| paymentDate | string | Data de quitação da despesa¹. Caso não informado, o padrão é a data de vencimento (**dueDate**). Formato **yyyy-MM-dd** | Não | Todos |
| paidAmount | decimal | Valor pago da despesa¹. Caso não informado, o padrão é o valor da despesa (**amount**) | Não | Todos |
| paymentMethodId | integer/null | ID do meio de pagamento utilizado na quitação¹ | Não | Todos |

¹ Aceito apenas quando o status for **paid**.

#### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID da despesa criada |

**Body (raw)**

```json
{
  "companyId": 3,
  "dueDate": "2026-10-01",
  "amount": 15.99,
  "costCenters": [
    {
      "id": 1,
      "percentage": 100
    }
  ],
  "subcategoryId": 1,
  "supplierId": 1,
  "description": "Lorem ipsum dolor sit amet, consectetuer adipiscing elit.",
  "accountId": 15,
  "documentDate": "2024-09-15",
  "competenceDate": "2024-10-01",
  "documentNumber": "155687841324849214",
  "digitableLine": "00199.48603 17567.967470 29953.503918 4 26130000466464",
  "cac": {
    "isIncluded": true,
    "percentage": 30
  },
  "status": "paid",
  "paymentDate": "2026-08-03",
  "paidAmount": 451.11,
  "paymentMethodId": 3
}
```

**Exemplos de resposta:**

- **(201) Success** — 201 Created

  Requisição do exemplo:

```json
{
  "companyId": 3,
  "dueDate": "2024-10-01",
  "amount": 15.99,
  "costCenters": [
    {
      "id": 1,
      "percentage": 100
    }
  ],
  "subcategoryId": 1,
  "supplierId": 1,
  "description": "Comissão vendedor Johnny Cage",
  "accountId": 15,
  "documentDate": "2024-09-15",
  "competenceDate": "2024-10-01",
  "documentNumber": "155687841324849214",
  "digitableLine": "00000.00000 00000.000000 00000.000000 0 00000000000000",
  "cac": {
    "isIncluded": false,
    "percentage": null
  }
}
```

```json
{
  "id": 1239
}
```

- **(201) Success - bill paid** — 201 Created

  Requisição do exemplo (campo que difere do principal): `"digitableLine": "00000.00000 00000.000000 00000.000000 0 00000000000000"`

```json
{
  "id": 1352
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo (campos que diferem do exemplo (201) Success): `"dueDate": "01/10/2024"`, `"documentDate": "15/09/2024"`, `"competenceDate": "01/10/2024"`, `"description": "Lorem ipsum dolor sit amet, consectetuer adipiscing elit. Aenean commodo ligula eget dolor. Aenean massa. Cum sociis natoque penatibus et magnis dis parturient montes, nascetur ridiculus mus. Donec quam felis, ultricies nec, pellentesque eu, pretium quis, sem. Nulla consequat massa quis enim. Donec."`

```json
{
  "message": "Field validation error",
  "errors": [
    {
      "field": "description",
      "messages": [
        "Description is too long (maximum is 255 characters)"
      ]
    },
    {
      "field": "dueDate",
      "messages": [
        "The format of Due Date is invalid"
      ]
    },
    {
      "field": "documentDate",
      "messages": [
        "The format of Document Date is invalid"
      ]
    },
    {
      "field": "competenceDate",
      "messages": [
        "The format of Competence Date is invalid"
      ]
    }
  ]
}
```

- **(403) Not authorized** — 403 Forbidden

  Requisição do exemplo (campo que difere do exemplo (201) Success): `"description": "Lorem ipsum dolor sit amet, consectetuer adipiscing elit."`

```json
{
  "message": "You are not authorized to perform this action."
}
```

- **(404) Not found Subcategory ID** — 404 Not Found

  Requisição do exemplo (campo que difere do exemplo (201) Success): `"subcategoryId": 1156`

```json
{
  "message": "Subcategory \"1156\" not found"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity

  Requisição do exemplo (campos que diferem do exemplo (201) Success): `"costCenters": [{"id": 1, "percentage": 80}, {"id": 2, "percentage": 10}]`, `"description": "Lorem ipsum dolor sit amet, consectetuer adipiscing elit."`

```json
{
  "message": "It was not possible to process your request",
  "errors": [
    {
      "code": "BILL_01",
      "message": "It is only possible to assign one cost center to the Bill"
    },
    {
      "code": "BILL_02",
      "message": "The sum of the Bill Cost Center percentages must be 100"
    }
  ]
}
```

### GET /bill/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/bill/:id`

Recuperação dos dados de Despesa. Abaixo exibimos uma tabela do que será retornado dado o tipo de versão do software Conexa.

#### Response:

| **Index** | **Type** | **Description** | **Conexa's Product** |
|---|---|---|---|
| billId | integer | ID da despesa | Todos |
| parentBillId | integer | ID da despesa pai (caso de quitação parcial) | Todos |
| originalBillId | integer | ID da despesa original (caso de quitação parcial) | Todos |
| chargeId | integer | ID da cobrança que gerou a despesa | Todos |
| amount | decimal | Valor da despesa | Todos |
| paidAmount | decimal | Valor da despesa quitada | Todos |
| dueDate | string | Data de vencimento. Formato: **Y-m-d** | Todos |
| competenceDate | string | Data de competência. Formato: **Y-m-d** | Todos |
| paymentDate | string | Data da quitação. Formato: **Y-m-d** | Todos |
| documentDate | string | Data da emissão. Formato: **Y-m-d** | Todos |
| status | string | Status, podendo ser: **unpaid**, **cancelled**, **paid**, **received** ou **scheduled** | Todos |
| type | string | Tipo da despesa, podendo ser: **fixed** ou **loose** | Todos |
| description | string | Descrição da despesa | Todos |
| digitableLine | string | Linha digital do boleto da despesa | Todos |
| documentNumber | string | Número do documento da despesa | Todos |
| installmentId | integer | ID da parcela (caso seja uma despesa parcelada) | Todos |
| installmentNumber | integer | Número da parcela (caso seja uma despesa parcelada) | Todos |
| cac | object | Objeto referente ao CAC | Todos |
| cac.isIncluded | boolean | Flag se a despesa foi incluída no CAC | - |
| cac.percentage | decimal | Valor cheio da porcentagem | - |
| isReconciled | boolean | Flag se a despesa está conciliada | Todos |
| recurrentBillId | integer | ID da despesa fixa ou recorrente | Todos |
| paymentMethodId | integer | ID do meio de pagamento | Todos |
| companyId | integer | ID da unidade | Todos |
| supplierId | integer | ID do fornecedor | Todos |
| accountId | integer | ID da conta | Todos |
| categoryId | integer | ID da categoria | Todos |
| subcategoryId | integer | ID da subcategoria | Todos |
| costCenters | array of objects | lorem_ipsun_dolor | Todos |
| costCenters[].id | integer | ID do centro de custo | - |
| costCenters[].percentage | decimal | Valor cheio da porcentagem | - |
| createdAt | string | Data de cadastro. Formato: W3C (**Y-m-d\TH:i:sP**) | Todos |
| updatedAt | string | Data da última modificação. Formato: W3C (**Y-m-d\TH:i:sP**) | Todos |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 1230 | |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

```json
{
 "billId": 1230,
 "parentBillId": null,
 "originalBillId": null,
 "chargeId": null,
 "paidAmount": 750,
 "paymentDate": "2025-10-22",
 "status": "paid",
 "type": "loose",
 "installmentId": null,
 "installmentNumber": 1,
 "isReconciled": false,
 "categoryId": 1,
 "recurrentBillId": null,
 "paymentMethodId": 5,
 "createdAt": "2024-08-24T16:35:21-03:00",
 "updatedAt": "2025-10-22T16:00:15-03:00",
 "amount": 750,
 "dueDate": "2024-09-10",
 "competenceDate": "2024-09-01",
 "documentDate": "2024-08-28",
 "description": "Mensalidade do melhor sistema financeiro para empresas de serviços recorrentes: Conexa!",
 "digitableLine": null,
 "documentNumber": "20240901159",
 "cac": {
 "isIncluded": true,
 "percentage": 49
 },
 "companyId": 3,
 "supplierId": 1,
 "accountId": 15,
 "subcategoryId": 4,
 "costCenters": [
 {
 "id": 6,
 "percentage": 100
 }
 ]
}
```

- **(200) Success - Despesa quitada parcialmente** — 200 OK

Requisição do exemplo: `id` = 1234

```json
{
 "billId": 1234,
 "parentBillId": 1233,
 "originalBillId": 1233,
 "chargeId": null,
 "paidAmount": 39.99,
 "paymentDate": "2024-08-29",
 "status": "paid",
 "type": "loose",
 "installmentId": 6,
 "installmentNumber": 3,
 "isReconciled": false,
 "categoryId": 1,
 "recurrentBillId": null,
 "paymentMethodId": 2,
 "createdAt": "2024-10-30T00:00:00-03:00",
 "updatedAt": null,
 "amount": 39.99,
 "dueDate": "2024-10-30",
 "competenceDate": null,
 "documentDate": null,
 "description": "( 3 / 3 ) - O valor original desta despesa era de R$ 50,00 e passou a ser de R$ 39,99 devido a uma quitação parcial, gerando a despesa de nº 1235 no valor de R$ 10,01.",
 "digitableLine": null,
 "documentNumber": null,
 "cac": {
 "isIncluded": false,
 "percentage": 0
 },
 "companyId": 3,
 "supplierId": 3,
 "accountId": 15,
 "subcategoryId": 1,
 "costCenters": []
}
```

- **(403) Forbidden** — 403 Forbidden

Requisição do exemplo: `id` = 1231

```json
{
 "message": "You are not authorized to perform this action."
}
```

- **(404) Not Found or Forbidden** — 404 Not Found

Requisição do exemplo: `id` = 1231

```json
{
 "message": "This Bill does not exist or you have no permission to access it."
}
```

### GET /bills
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/bills?limit=10`

Listagem paginada de Despesas.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Despesas contendo o mesmo modelo de dados presente em GET /bill/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 1220,1221,1222 | IDs das despesas | não |
| companyId[] | 3 | IDs das unidades | não |
| supplierId | null | ID do fornecedor (informe "null" caso queria filtrar por despesas sem fornecedor) | não |
| categoryId | 2 | ID da categoria da despesa | não |
| subcategoryId | 50 | ID da subcategoria da despesa | não |
| status | paid | Status da despesa. Podendo ser: paid, unpaid, cancelled, received ou scheduled | não |
| dueDateFrom | 2024-10-01 | Data de vencimento: define a data a partir de quando as despesas serão buscadas. Formato: yyyy-MM-dd | não |
| dueDateTo | 2024-10-31 | Data de vencimento: define a data até quando as despesas serão buscadas. Formato: yyyy-MM-dd | não |
| issueDateFrom | 2024-08-31 | Data de emissão: define a data a partir de quando as despesas serão buscadas. Formato: yyyy-MM-dd | não |
| issueDateTo | 2024-08-31 | Data de emissão: define a data até quando as despesas serão buscadas. Formato: yyyy-MM-dd | não |
| competenceDateFrom | 2024-09-01 | Data de competência: define a data a partir de quando as despesas serão buscadas. Formato: yyyy-MM-dd | não |
| competenceDateTo | 2024-09-30 | Data de competência: define a data até quando as despesas serão buscadas. Formato: yyyy-MM-dd | não |
| paymentDateFrom | 2024-07-20 | Data de quitação: define a data a partir de quando as despesas serão buscadas. Formato: yyyy-MM-dd | não |
| paymentDateTo | 2024-07-30 | Data de quitação: define a data até quando as despesas serão buscadas. Formato: yyyy-MM-dd | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success - Sem filtro** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/bills?limit=20` (no exemplo, `subcategoryId` desativado = 50,24)

```json
{
 "data": [
 {
 "billId": 1267,
 "parentBillId": null,
 "originalBillId": null,
 "chargeId": null,
 "paidAmount": null,
 "paymentDate": null,
 "status": "unpaid",
 "type": "fixed",
 "installmentId": null,
 "installmentNumber": 1,
 "isReconciled": false,
 "categoryId": 1,
 "recurrentBillId": 2,
 "paymentMethodId": null,
 "createdAt": "2025-07-23T18:14:46-03:00",
 "updatedAt": null,
 "amount": 1000,
 "dueDate": "2025-06-01",
 "competenceDate": null,
 "documentDate": null,
 "description": "Sistema top, top, top",
 "digitableLine": null,
 "documentNumber": null,
 "cac": {
 "isIncluded": false,
 "percentage": 0
 },
 "companyId": 3,
 "supplierId": 1,
 "accountId": 15,
 "subcategoryId": 4,
 "costCenters": [
 {
 "id": 9,
 "percentage": 100
 }
 ]
 }
 // ... mais 19 itens omitidos
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(200) Success - Filtro de paginação** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/bills?limit=10&offset=10` (limit e offset ativos)

```json
{
 "data": [
 {
 "billId": 1277,
 "parentBillId": null,
 "originalBillId": null,
 "chargeId": null,
 "paidAmount": null,
 "paymentDate": null,
 "status": "unpaid",
 "type": "fixed",
 "installmentId": null,
 "installmentNumber": 1,
 "isReconciled": false,
 "categoryId": 1,
 "recurrentBillId": 2,
 "paymentMethodId": null,
 "createdAt": "2025-07-23T18:14:46-03:00",
 "updatedAt": null,
 "amount": 1000,
 "dueDate": "2026-04-01",
 "competenceDate": null,
 "documentDate": null,
 "description": "Sistema top, top, top",
 "digitableLine": null,
 "documentNumber": null,
 "cac": {
 "isIncluded": false,
 "percentage": 0
 },
 "companyId": 3,
 "supplierId": 1,
 "accountId": 15,
 "subcategoryId": 4,
 "costCenters": [
 {
 "id": 9,
 "percentage": 100
 }
 ]
 }
 // ... mais 9 itens omitidos
 ],
 "pagination": {
 "limit": 10,
 "offset": 10,
 "hasNext": false
 }
}
```

- **(200) Success - Filtro de despesas quitadas com vencimento a partir de** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/bills?status=paid&dueDateFrom=2024-10-01&limit=20`

```json
{
 "data": [
 {
 "billId": 1233,
 "parentBillId": null,
 "originalBillId": null,
 "chargeId": null,
 "paidAmount": 950,
 "paymentDate": "2024-08-29",
 "status": "paid",
 "type": "loose",
 "installmentId": 6,
 "installmentNumber": 3,
 "isReconciled": false,
 "categoryId": 1,
 "recurrentBillId": null,
 "paymentMethodId": 2,
 "createdAt": "2024-10-30T00:00:00-03:00",
 "updatedAt": null,
 "amount": 950,
 "dueDate": "2024-10-30",
 "competenceDate": null,
 "documentDate": null,
 "description": "( 3 / 3 ) - O valor original desta despesa era de R$ 1.000,00 e passou a ser de R$ 950,00 devido a uma quitação parcial, gerando a despesa de nº 1234 no valor de R$ 50,00.",
 "digitableLine": null,
 "documentNumber": null,
 "cac": {
 "isIncluded": false,
 "percentage": 0
 },
 "companyId": 3,
 "supplierId": 3,
 "accountId": 15,
 "subcategoryId": 1,
 "costCenters": []
 }
 // ... mais 19 itens omitidos
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(200) Success - Filtro de despesas que não possuem fornecedor** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/bills?supplierId=null&limit=20`

```json
{
 "data": [
 {
 "billId": 1219,
 "parentBillId": null,
 "originalBillId": null,
 "chargeId": 300111,
 "paidAmount": 0.89,
 "paymentDate": "2023-08-03",
 "status": "paid",
 "type": "loose",
 "installmentId": null,
 "installmentNumber": 1,
 "isReconciled": false,
 "categoryId": 6,
 "recurrentBillId": null,
 "paymentMethodId": 2,
 "createdAt": "2023-08-03T00:00:00-03:00",
 "updatedAt": null,
 "amount": 0.89,
 "dueDate": "2023-08-03",
 "competenceDate": null,
 "documentDate": "2023-08-03",
 "description": "Taxa do Pix Gerencianet - ref. quitação da cobrança: 300111, transação: c3cad4b1ce445916c381ea1a65abfc3a",
 "digitableLine": null,
 "documentNumber": null,
 "cac": {
 "isIncluded": false,
 "percentage": 0
 },
 "companyId": 3,
 "supplierId": null,
 "accountId": 14,
 "subcategoryId": 38,
 "costCenters": []
 }
 // ... mais 19 itens omitidos
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/bills?id[]=1220,1221,1222&categoryId=2&subcategoryId=50,24&limit=10`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "subcategoryId",
 "messages": [
 "Subcategory Id must be a number"
 ]
 }
 ]
}
```

### PATCH /bill/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/bill/:id`

Edição de uma ou n informações de uma Despesa no sistema Conexa.

| **Index** | **Type** | **Description** | **Required** |
| --- | --- | --- | --- |
| companyId | integer | ID da unidade | Não |
| subcategoryId | integer | ID da subcategoria da despesa | Não |
| accountId | integer | ID da conta associada | Não |
| dueDate | string | Data de vencimento da despesa. Formato: **yyyy-MM-dd** | Não |
| amount | decimal | Valor da despesa | Não |
| costCenters | array of objects | Centros de custo vinculados a despesa. | Não |
| costCenters[].id | integer | ID do centro de custo | Sim |
| costCenters[].percentage | decimal | Percentual do centro de custo relativo à despesa | Sim |
| cac | object | Detalhes da inclusão da despesa no CAC. | Não |
| cac.isIncluded | boolean | Define se a despesa será considerada no CAC | Sim |
| cac.percentage | decimal | Percentual a ser considerado no CAC relativo ao valor da despesa | Sim, quando `cac.isIncluded = true` |
| supplierId | integer | ID do fornecedor | Não |
| description | string | Descrição da despesa. Máximo: 255 caracteres | Não |
| documentDate | string | Data de emissão do documento. Formato: **yyyy-MM-dd** | Não |
| competenceDate | string | Data de competência do documento (utilizada no relatório DRE). Formato: **yyyy-MM-dd** | Não |
| documentNumber | string | Número do documento | Não |
| digitableLine | string | Linha digitável do boleto | Não |

#### Response

Mesmo modelo de dados retornado em GET /bill/:id

**Observações:**

- `status`, `paymentDate`, `paidAmount` e `paymentMethodId` não podem ser alterados por esse endpoint.
- Alterações relacionadas à quitação são realizadas exclusivamente pelo endpoint PATCH /bill/:id/settle.
- Uma Despesa já quitada não pode ter seu `amount` ou `accountId` alterados.

**Path variables**

| chave | exemplo | descrição |
| --- | --- | --- |
| id | 1356 | |

**Body (raw)**

```json
{
 "companyId": 14,
 "subcategoryId": 3,
 "accountId": 30,
 "dueDate": "2026-09-15",
 "amount": 149.99,
 "costCenters": [
 {
 "id": 1,
 "percentage": 90
 },
 {
 "id": 7,
 "percentage": 10
 }
 ],
 "cac": {
 "isIncluded": false,
 "percentage": 30
 },
 "supplierId": 5,
 "description": "Ducimus atque ad natus. Omnis excepturi earum soluta itaque repellendus.",
 "documentDate": "2026-09-15",
 "competenceDate": "2026-10-01",
 "documentNumber": "451",
 "digitableLine": "00199.48603 17567.967470 29953.503918 4 26130000466464"
}
```

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: `id` = 1337; no body, `"accountId": 29` (demais campos iguais ao body principal).

```json
{
 "companyId": 14,
 "dueDate": "2026-09-15",
 "amount": 149.99,
 "supplierId": 5,
 "description": "Ducimus atque ad natus. Omnis excepturi earum soluta itaque repellendus.",
 "accountId": 29,
 "subcategoryId": 3,
 "documentDate": "2026-09-15",
 "competenceDate": "2026-10-01",
 "costCenters": [
 {
 "id": 1,
 "percentage": 90
 },
 {
 "id": 7,
 "percentage": 10
 }
 ],
 "digitableLine": "00199.48603 17567.967470 29953.503918 4 26130000466464",
 "documentNumber": "451",
 "status": "unpaid",
 "paymentDate": null,
 "paidAmount": null,
 "paymentMethodId": null,
 "cac": {
 "isIncluded": false,
 "percentage": 0
 },
 "billId": 1337,
 "parentBillId": null,
 "originalBillId": null,
 "chargeId": null,
 "type": "loose",
 "installmentId": null,
 "installmentNumber": 1,
 "isReconciled": false,
 "categoryId": 1,
 "recurrentBillId": null,
 "createdAt": "2025-11-27T18:36:23-03:00",
 "updatedAt": "2026-09-15T07:30:15-03:00"
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo (`id` = 1337):

```json
{
 "companyId": 3,
 "subcategoryId": 1,
 "accountId": 15,
 "dueDate": "20/09/2026",
 "amount": 15.99,
 "costCenters": [
 {
 "id": 1,
 "percentage": 100
 }
 ],
 "cac": {
 "isIncluded": true,
 "percentage": 30
 },
 "supplierId": 1,
 "description": "Praesentium expedita ex nihil sequi.
Vero ratione sed fugit voluptatem omnis nobis.
Iusto veniam rerum earum distinctio harum alias voluptas excepturi numquam.
Molestias excepturi voluptatem voluptatibus ut.",
 "documentDate": "2024-09-15",
 "competenceDate": "2024-10-01",
 "documentNumber": "155687841324849214",
 "digitableLine": "00000.00000 00000.000000 00000.000000 0 00000000000000",

 "status": "paid"
}
```

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "status",
 "messages": [
 "Failed to set, \"status\" field does not exist or is not available in the company"
 ]
 },
 {
 "field": "dueDate",
 "messages": [
 "The format of Due Date is invalid"
 ]
 }
 ]
}
```

- **(422) Unable to process because sum of the Bill Cost Center percentages** — 200 OK

Requisição do exemplo: `id` = 1337; no body, `"accountId": 29`, `costCenters` = `[{"id": 1, "percentage": 90}, {"id": 7, "percentage": 90}]` e `"digitableLine": "00199486031756796747029953503918426130000466464"` (demais campos iguais ao body principal).

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "BILL_02",
 "message": "The sum of the Bill Cost Center percentages must be 100"
 }
 ]
}
```

### PATCH /bill/:id/settle
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/bill/:id/settle`

Quitação manual de uma despesa no sistema Conexa.

|  | **Type** | **Description** | **Required** |
| --- | --- | --- | --- |
| settlementDate | string&lt;date&gt; | Data de quitação da Despesa. Formato: **yyyy-MM-dd** | Sim |
| paymentMethod | object/null | Objeto contendo os detalhes relacionados ao Meio de Pagamento da quitação | Não |
| paymentMethod.id | integer | ID do Meio de Pagamento | Sim, se `paymentMethod` for informado |
| paymentMethod.installmentsQuantity | integer | Quantidade de parcelas da quitação. Limitado pela configuração de parcelas máximas do Meio de Pagamento selecionado | Sim, se `paymentMethod` for informado |
| accountId | integer | ID da Conta de pagamento vinculada a Despesa | Não, mantém a conta já vinculada à Despesa por padrão |
| paidAmount | decimal | Valor pago. Não pode ser negativo | Não, valor da despesa (`amount`) por padrão |
| isPartial | boolean | Indica se a quitação é parcial. Quando `true` e `paidAmount` for menor que o valor da despesa, gera uma nova Despesa em aberto com o valor restante e acrescenta à descrição da Despesa quitada uma observação sobre a alteração do valor | Não, falso por padrão |
| updateAmountOnExcess | boolean | Quando `paidAmount` for maior que o valor da despesa, indica se o valor da despesa deve ser atualizado para o valor pago | Não, falso por padrão (equivalente ao checkbox "valor excedente" da tela de quitação, que vem desmarcado) |

**Observações:** Só é possível quitar uma Despesa cujo status atual seja **unpaid**, **scheduled** ou **received**.

#### Response:

| **Index** | **Type** | **Description** |
| --- | --- | --- |
| remainderBillId | integer/null | ID da Despesa remanescente gerada, quando a quitação for parcial (`isPartial: true` e `paidAmount` menor que o valor da despesa). `null` caso contrário |

**Path variables**

| chave | exemplo | descrição |
| --- | --- | --- |
| id | 1356 | |

**Body (raw)**

```json
{
 "settlementDate": "2026-09-15",
 "paymentMethod": {
 "id": 35,
 "installmentsQuantity": 4
 },
 "accountId": 29,
 "paidAmount": 49.99,
 "isPartial": false,
 "updateAmountOnExcess": false
 }
```

**Exemplos de resposta:**

- **(200) Success with remainder bill** — 200 OK

Requisição do exemplo: `id` = 1232; no body, `"isPartial": true` (demais campos iguais ao body principal).

```json
{
 "remainderBillId": 1356
}
```

- **(200) Success without remainder bill** — 200 OK

Requisição do exemplo: `id` = 1232 (body igual ao principal).

```json
{
 "remainderBillId": null
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo (`id` = 1232):

```json
{
 "paymentMethod": {
 "id": 35,
 "installmentsQuantity": 4
 },
 "accountId": 29,
 "paidAmount": -15.99,
 "isPartial": "yes",
 "updateAmountOnExcess": false
 }
```

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "settlementDate",
 "messages": [
 "Settlement Date cannot be blank"
 ]
 },
 {
 "field": "isPartial",
 "messages": [
 "Is Partial must be boolean"
 ]
 },
 {
 "field": "paidAmount",
 "messages": [
 "Paid Amount must be greater than or equal to \"0\""
 ]
 }
 ]
}
```

- **(422) Unable to process** — 200 OK

Requisição do exemplo: `id` = 1232; no body, `"installmentsQuantity": 14`, `"accountId": 15`, `"paidAmount": 15.99` (demais campos iguais ao body principal).

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "BILL_05",
 "message": "The maximum number of installments for this Payment Method is 12"
 }
 ]
}
```

## Bill Category

### GET /billCategory/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/billCategory/:id`

Recuperação dos dados da Categoria da Despesa.

#### Response:

| **Index** | **Type** | **Description** |
| --- | --- | --- |
| billCategoryId | integer | ID da categoria de despesa |
| name | string | Nome da categoria de despesa |
| isActive | boolean | Indica se a categoria de despesa está ativa |
| subcategories | array of objects | Array de objetos com as subcategorias da |
| subcategories[].id | integer | ID da subcategoria |
| subcategories[].name | string | Nome da subcategoria |

**Path variables**

| chave | exemplo | descrição |
| --- | --- | --- |
| id | 13 | |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: `id` = 2.

```json
{
 "billCategoryId": 2,
 "name": "DESPESA COM PESSOAL",
 "isActive": true,
 "subcategories": [
 {
 "id": 22,
 "name": "Assistência Médica"
 },
 {
 "id": 20,
 "name": "Bolsa Estágio"
 },
 {
 "id": 50,
 "name": "Comissão"
 },
 {
 "id": 59,
 "name": "dfasdas"
 },
 {
 "id": 23,
 "name": "Diversos"
 },
 {
 "id": 18,
 "name": "Encargos Sociais: FGTS/INSS"
 },
 {
 "id": 24,
 "name": "Férias/Décimo Terceiro Salário"
 },
 {
 "id": 17,
 "name": "Indenização Trabalhista"
 },
 {
 "id": 21,
 "name": "Serviços Temporários"
 },
 {
 "id": 57,
 "name": "Trest"
 },
 {
 "id": 19,
 "name": "Vale Transporte/Auxilio Transporte"
 }
 ]
}
```

- **(403) Resource not available in your system** — 403 Forbidden

Requisição do exemplo: `id` = 2.

```json
{
 "message": "API V2 is not available in your system."
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: `id` = 300459.

```json
{
 "message": "This BillCategory does not exist or you have no permission to access it"
}
```

### GET /billCategories
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/billCategories?limit=10`

Listagem paginada de Categorias de Despesa.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
| --- | --- | --- | --- |
| data | array | Lista de Categorias de Despesa contendo o mesmo modelo de dados presente em GET /billCategory/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
| --- | --- | --- | --- |
| id[] | 1,2,3 | IDs das categorias de despesas | não |
| name | IMPOSTO E TAXAS | Nome da categoria | não |
| isActive | 1 | Status de ativação (1 = ativo, 0 = inativo) | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/billCategories?name=IMPOSTO E TAXAS&limit=10&offset=0`

```json
{
 "data": [
 {
 "billCategoryId": 6,
 "name": "IMPOSTO E TAXAS",
 "isActive": true,
 "subcategories": [
 {
 "id": 58,
 "name": "AVA"
 },
 {
 "id": 39,
 "name": "Contribuição Sindical"
 },
 {
 "id": 37,
 "name": "Impostos"
 },
 {
 "id": 40,
 "name": "Multas Fiscais"
 },
 {
 "id": 38,
 "name": "Taxas"
 }
 ]
 }
 ],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(200) Success - Empty results** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/billCategories?id[]=1,2,3&name=IMPOSTO E TAXAS&isActive=1&limit=10&offset=0`

```json
{
 "data": [],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/billCategories?id[]=2,taxa&limit=10&offset=0`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "id",
 "messages": [
 "Index 1 must be integer"
 ]
 }
 ]
}
```

## Bill Subcategory

### GET /billSubcategory/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/billSubcategory/:id`

Recuperação dos dados da Subcategoria da Despesa.

#### Response:

| **Index** | **Type** | **Description** |
| --- | --- | --- |
| billSubcategoryId | integer | ID da subcategoria de despesa |
| name | string | Nome da subcategoria de despesa |
| billCategoryId | integer | ID da categoria de despesa vinculada |
| dreCategory | string/null | Categoria do DRE¹ |
| accountingCode | integer/null | Código para o software contábil. Retorna o código sintético configurado ou o código individual da subcategoria |
| isActive | boolean | Indica se está ativo |

¹ Demonstrativo de Resultados do Exercício (DRE) vinculada à subcategoria, tendo os possíveis valores: **"Não exibir no DRE"**, **"Custo dos Serviços Prestados"**, **"Custo das Vendas de Produtos"**, **"Impostos Sobre Vendas"**, **"Despesas Administrativas"**, **"Despesas Comerciais"**, **"Despesas Financeiras"**, **"Despesas Operacionais"**, **"Empréstimos e Dívidas"**, **"Investimentos em Imobilizado"**, **"Outras Despesas Não Operacionais"**.

**Path variables**

| chave | exemplo | descrição |
| --- | --- | --- |
| id | 47 | ID da subcategoria da despesa |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

```json
{
 "billSubcategoryId": 47,
 "name": "Retirada Pró-labore",
 "billCategoryId": 8,
 "dreCategory": "Despesas Administrativas",
 "accountingCode": null,
 "isActive": true
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: `id` = 470.

```json
{
 "message": "Bill Subcategory \"470\" not found"
}
```

### GET /billSubcategories
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/billSubcategories?limit=10`

Listagem paginada de Subcategorias de Despesa.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
| --- | --- | --- | --- |
| data | array | Lista de Subcategorias de Despesa contendo o mesmo modelo de dados presente em GET /billSubcategory/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
| --- | --- | --- | --- |
| id[] | 3,4 | IDs das subcategorias de despesas | não |
| name |  Retirada Pró-labore | Nome da subcategoria | não |
| billCategoryId[] | 1,2 | IDs das categorias de depessas | não |
| dreCategory | Não exibir no DRE | Opções de Categoria de DRE, podendo ser: Não exibir no DRE, Custo dos Serviços Prestados, Custo das Vendas de Produtos, Impostos Sobre Vendas, Despesas Administrativas, Despesas Comerciais, Despesas Financeiras, Despesas Operacionais, Empréstimos e Dívidas, Investimentos em Imobilizado ou Outras Despesas Não Operacionais | não |
| isActive | 1 | Status de ativação (1 para ativo e 0 para inativo) | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/billSubcategories?dreCategory=Não exibir no dre&limit=20&offset=0`

```json
{
 "data": [
 {
 "billSubcategoryId": 1,
 "name": "Aluguel",
 "billCategoryId": 1,
 "dreCategory": "Despesas Administrativas",
 "accountingCode": 10004,
 "isActive": true
 }
 // ... mais 19 itens omitidos
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": true
 }
}
```

- **(200) Success - Empty results** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/billSubcategories?id[]=3,4&name= Retirada Pró-labore&billCategoryId[]=1,2&dreCategory=Não exibir no dre&limit=10&offset=0`

```json
{
 "data": [],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/billSubcategories?dreCategory=Despesas com Trade&limit=10&offset=0`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "dreCategory",
 "messages": [
 "Dre Category is not on the list (Não exibir no DRE, Custo dos Serviços Prestados, Custo das Vendas de Produtos, Impostos Sobre Vendas, Despesas Administrativas, Despesas Comerciais, Despesas Financeiras, Despesas Operacionais, Empréstimos e Dívidas, Investimentos em Imobilizado, Outras Despesas Não Operacionais)"
 ]
 }
 ]
}
```

## Supplier

### POST /supplier
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/supplier`

Criação de um fornecedor no sistema Conexa.

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| name | string | Nome ou nome fantasia | Sim |
| fieldOfActivity | string | Ramo de atividade | Não |
| notes | string | Observações | Não |
| cellNumber | string | Celular | Não |
| website | string | Site | Não |
| naturalPerson | object | Dados referentes a pessoa física | Não |
| naturalPerson.cpf | string | CPF | Não |
| naturalPerson.rg | string | RG | Não |
| naturalPerson.issuingAuthority | string | Órgão expedidor | Não |
| legalPerson | object | Dados referentes a pessoa jurídica | Não |
| legalPerson.legalName | string | Razão social | Não |
| legalPerson.cnpj | string | CNPJ | Não |
| legalPerson.stateInscription | string | Inscrição estadual | Não |
| legalPerson.municipalInscription | string | Inscrição municipal | Não |
| address | object | Endereço do fornecedor | Não |
| address.zipCode | string | CEP | Não |
| address.state | string | Sigla do estado (UF) | Não |
| address.city | string | Cidade | Não |
| address.street | string | Logradouro | Não |
| address.number | string | Número | Não |
| address.neighborhood | string | Bairro | Não |
| address.additionalDetails | string | Complemento | Não |
| phones | array of string | Lista com os telefones de contato | Não |
| emails | array of string | Lista com e-mails de contato | Não |
| contactPersonNames | array of string | Lista de pessoas de contato | Não |

#### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID do fornecedor criado |

**Body (raw):**
```json
{
 "name": "Fake Company ABC",
 "fieldOfActivity": "Indústria",
 "notes": "Uma empresa que produz droides de batalha, incluindo os Droidekas",
 "cellNumber": "11988997766",
 "website": "fakeabc.app",
 "naturalPerson": {
 "cpf": "516.079.209-05",
 "rg": "30.340.779-7",
 "issuingAuthority": "SSP BA"
 },
 "legalPerson": {
 "legalName": "Fake Company ABC Ltda",
 "cnpj": "99.557.155/0001-90",
 "stateInscription": "4569",
 "municipalInscription": "145263"
 },
 "address": {
 "zipCode":"13058-111", 
 "state": "SP",
 "city": "Campinas",
 "street": "Rua Alziro Arten",
 "number": "443",
 "neighborhood": "Conjunto Habitacional Parque da Floresta",
 "additionalDetails": "Sala 4, Térreo"
 },
 "phones": ["(75) 2222-5455", "(75) 3885-3355"],
 "emails" : ["admin@fakeabc.com", "crm@fakeabc.com"],
 "contactPersonNames": ["Maria", "José", "João"]
}
```

**Exemplos de resposta:**

- **(201) Success - Pessoa Jurídica** — 201 Created

  Requisição do exemplo (diferenças em relação ao body principal): sem o objeto `naturalPerson`; `"contactPersonNames": ["José", "João"]`.

```json
{
 "id": 5
}
```

- **(201) Success - Pessoa Física** — 201 Created

  Requisição do exemplo:
```json
{
 "name": "Júlia Alvarez",
 "fieldOfActivity": "Contadora",
 "notes": "Contadora da Av. Albert Einstein",
 "cellNumber": "11988997766",
 "website": "juliaalvarezcontadora123.app",
 "naturalPerson": {
 "cpf": "516.079.209-05",
 "rg": "30.340.779-7",
 "issuingAuthority": "SSP BA"
 },
 "address": {
 "zipCode":"13058-111", 
 "state": "SP",
 "city": "Campinas",
 "street": "Rua Alziro Arten",
 "number": "443",
 "neighborhood": "Conjunto Habitacional Parque da Floresta",
 "additionalDetails": "Sala 4, Térreo"
 },
 "phones": ["(75) 2222-5455", "(75) 3885-3355"],
 "emails" : ["admin@contadora123.com", "juliaalvarez@contadora123.com"],
 "contactPersonNames": ["Júlia"]
}
```
```json
{
 "id": 4
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo (diferenças em relação ao body principal): `"name": "Fake Company A"`; `naturalPerson.cpf`: `"516.079"`; sem o objeto `legalPerson`.

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "naturalPerson.cpf",
 "messages": [
 "Invalid CPF"
 ]
 }
 ]
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

  Requisição do exemplo (diferenças em relação ao body principal): `"name": "Fake Company A"`; `legalPerson.legalName`: `"Empresa Fake ABC Ltda"` (envia `naturalPerson` e `legalPerson` ao mesmo tempo).

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "SUPPLIER_01",
 "message": "The supplier cannot be a natural person and a legal person at the same time."
 }
 ]
}
```

### GET /supplier/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/supplier/:id`

Recuperação dos dados de Fornecedor.

#### Response:

| **Index** | **Type** | **Description** |
|---|---|---|
| supplierId | integer | ID do fornecedor |
| name | string | Nome ou nome fantasia |
| fieldOfActivity | string/null | Ramo de atividade |
| notes | string/null | Observações |
| cellNumber | string/null | Número de celular |
| website | string/null | Website |
| type | string/null | Tipo do fornecedor, podendo ser: **legalPerson** (pessoa jurídica) ou **naturalPerson** (pessoa física) |
| naturalPerson | object/null | Informações da pessoa física (se aplicável) |
| naturalPerson.cpf | string/null | CPF |
| naturalPerson.rg | string/null | RG |
| naturalPerson.issuingAuthority | string/null | Órgão expedidor |
| legalPerson | object/null | Informações da pessoa jurídica (se aplicável) |
| legalPerson.legalName | string/null | Razão social |
| legalPerson.cnpj | string/null | CNPJ |
| legalPerson.stateInscription | string/null | Inscrição estadual |
| legalPerson.municipalInscription | string/null | Inscrição municipal |
| address | object | Endereço |
| address.zipCode | string/null | CEP |
| address.city | string/null | Cidade |
| address.state | string/null | Estado |
| address.street | string/null | Rua |
| address.number | string/null | Número |
| address.neighborhood | string/null | Bairro |
| address.additionalDetails | string/null | Complemento |
| phones | array/null | Lista de números de telefone |
| emails | array/null | Lista de endereços de e-mail |
| contactPersonNames | array/null | Lista de nomes de pessoas de contato |
| origin | string | Origem do cadastro |
| isActive | boolean | Se o fornecedor está ativo |
| createdAt | string | Data de criação do fornecedor. Padrão ISO 8601 (Y-m-dTH:i:sP) |
| updatedAt | string/null | Data de atualização do fornecedor. Padrão ISO 8601 (Y-m-dTH:i:sP) |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 7 | |

**Exemplos de resposta:**

- **(200) Success - Legal Person** — 200 OK

  Requisição do exemplo: `id` = `1`

```json
{
 "supplierId": 1,
 "name": "CONEXA",
 "fieldOfActivity": "Desenvolvimento e licenciamento de programas de computador não-customizáveis",
 "notes": null,
 "cellNumber": "75991927676",
 "website": null,
 "legalPerson": {
 "legalName": "WEBFEIRA ESCRITORIO VIRTUAL E TECNOLOGIA WEB LTDA",
 "cnpj": "17992846000158",
 "stateInscription": null,
 "municipalInscription": null
 },
 "address": {
 "zipCode": "44076200",
 "city": "Feira de Santana",
 "state": "BA",
 "street": "Rua São Domingos",
 "number": "475",
 "neighborhood": "Capuchinhos",
 "additionalDetails": null
 },
 "phones": [
 "08000090039"
 ],
 "emails": [
 "lorem.ipsun@dolor.cirius"
 ],
 "contactPersonNames": null,
 "type": "legalPerson",
 "origin": "Sistema",
 "createdAt": "2015-08-22T11:34:51-03:00",
 "updatedAt": "2017-07-27T16:51:17-03:00",
 "isActive": true
}
```

- **(200) Success - Natural Person** — 200 OK

```json
{
 "supplierId": 7,
 "name": "Maria Clara Silva Filho",
 "fieldOfActivity": "Segurança",
 "notes": null,
 "cellNumber": "75999999999",
 "website": "mcsfilho.lorem.ipsum",
 "naturalPerson": {
 "cpf": "76904244496",
 "rg": "250096134",
 "issuingAuthority": "DETRAN"
 },
 "address": {
 "zipCode": "70702905",
 "city": "Brasília",
 "state": "DF",
 "street": "SHN Quadra 2 Bloco H",
 "number": "475",
 "neighborhood": "Asa Norte",
 "additionalDetails": null
 },
 "phones": null,
 "emails": [
 "mcsfilho@lorem.ipsum"
 ],
 "contactPersonNames": [
 "Maria Clara",
 "Antônio Claro"
 ],
 "type": "naturalPerson",
 "origin": "API",
 "createdAt": "2025-10-28T07:54:38-03:00",
 "updatedAt": null,
 "isActive": true
}
```

- **(404) Not found** — 404 Not Found

  Requisição do exemplo: `id` = `103`

```json
{
 "message": "Supplier \"103\" not found"
}
```

### GET /suppliers
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/suppliers?limit=10`

Listagem paginada de Fornecedores.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Fornecedores contendo o mesmo modelo de dados presente em GET /supplier/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 1,7 | IDs dos fornecedores | não |
| name | Conexa | Nome ou nome fantasia | não |
| legalName | Webfeira | Razão Social | não |
| cnpj | 17992846000158 | CNPJ | não |
| cpf | 994.735.490-32 | CPF | não |
| email | lorem.ipsun@dolor.cirius | E-mail | não |
| isActive | 1 | Status do fornecedor (ativo = 1 e inativo=0) | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

  Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/suppliers?name=Conexa&limit=10&offset=0`

```json
{
 "data": [
 {
 "supplierId": 1,
 "name": "CONEXA",
 "fieldOfActivity": "Desenvolvimento e licenciamento de programas de computador não-customizáveis",
 "notes": null,
 "cellNumber": "75991927676",
 "website": null,
 "legalPerson": {
 "legalName": "WEBFEIRA ESCRITORIO VIRTUAL E TECNOLOGIA WEB LTDA",
 "cnpj": "17992846000158",
 "stateInscription": null,
 "municipalInscription": null
 },
 "address": {
 "zipCode": "44076200",
 "city": "Feira de Santana",
 "state": "BA",
 "street": "Rua São Domingos",
 "number": "475",
 "neighborhood": "Capuchinhos",
 "additionalDetails": null
 },
 "phones": [
 "08000090039"
 ],
 "emails": [
 "lorem.ipsun@dolor.cirius"
 ],
 "contactPersonNames": null,
 "type": "legalPerson",
 "origin": "Sistema",
 "createdAt": "2015-08-22T11:34:51-03:00",
 "updatedAt": "2017-07-27T16:51:17-03:00",
 "isActive": true
 }
 ],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/suppliers?cpf=11122233344&limit=10`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "cpf",
 "messages": [
 "Invalid CPF"
 ]
 }
 ]
}
```

## Extra Field

### POST /extraField
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/extraField`

Criação de um Campo Extra no sistema Conexa.

#### Body

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| name | string | Nome do campo extra (máx. 255 caracteres) | Sim |
| type | string | Tipo do campo extra. Valores aceitos: `customer`, `plan`, `contract`. Padrão: `customer` | Sim |
| showCustomerService | boolean | Exibir campo nas informações de atendimento. Permitido apenas quando `type` for `customer` | Não |

#### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID do campo extra criado |

**Body (raw):**
```json
{
 "name": "Filiação",
 "type": "customer",
 "showCustomerService": false
}
```

**Exemplos de resposta:**

- **(201) Success - customer** — 201 Created

```json
{
 "id": 124
}
```

- **(201) Success - contract** — 201 Created

  Requisição do exemplo:
```json
{
 "name": "Tipo do Contrato",
 "type": "contract"
}
```
```json
{
 "id": 125
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo:
```json
{
 "name": 123,
 "type": "person",
 "showCustomerService": false
}
```
```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "name",
 "messages": [
 "Name must be string"
 ]
 },
 {
 "field": "type",
 "messages": [
 "Type is not on the list (customer, contract, plan)"
 ]
 }
 ]
}
```

### GET /extraField/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/extraField/:id`

Recuperação dos dados de um Campo Extra.

#### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID do campo extra |
| name | string | Nome do campo extra |
| type | string | Tipo do campo extra: `customer`, `plan` ou `contract` |
| showCustomerService | boolean | Indica se o campo é exibido nas informações de atendimento |
| createdAt | string | Data de criação. Formato: W3C (**Y-m-d\TH:i:sP**) |
| updatedAt | string/null | Data de atualização. Formato: W3C (**Y-m-d\TH:i:sP**) |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 124 | ID do Campo Extra |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

```json
{
 "id": 124,
 "createdAt": "2026-06-08T21:26:56-03:00",
 "updatedAt": null,
 "name": "Filiação",
 "showCustomerService": false,
 "type": "customer"
}
```

- **(404) Not found** — 404 Not Found

  Requisição do exemplo: `id` = `7`

```json
{
 "message": "Extra Field \"7\" not found"
}
```

### GET /extraFields
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/extraFields`

Listagem paginada de Campos Extras.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula.

#### Response

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Campos Extra com o mesmo modelo de dados de `GET /extraField/:id` | - |
| pagination | object | Informações de paginação | - |
| pagination.limit | integer | Quantidade de itens retornados | - |
| pagination.offset | integer | Deslocamento utilizado | - |
| pagination.hasNext | boolean | Indica se há mais itens além dos retornados | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 1,7 | Filtrar por um ou mais IDs | não |
| name | TIpo | Filtrar por nome (busca parcial) | não |
| type | contract | Filtrar por tipo. Valores aceitos: `customer`, `plan`, `contract` | não |
| showCustomerService | 1 | Filtrar pelo campo de exibição em atendimento | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | não |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Body (raw):** vazio (modo raw, linguagem json, sem conteúdo).

**Exemplos de resposta:**

- **(200) Success** — 200 OK

  Requisição do exemplo: `http://localhost/cliente/index.php/api/v2/extraFields` (todos os query params desativados)

```json
{
 "data": [
 {
 "id": 1,
 "createdAt": "2026-06-02T14:01:35-03:00",
 "updatedAt": null,
 "name": "Naturalidade",
 "showCustomerService": false,
 "type": "customer"
 },
 {
 "id": 2,
 "createdAt": "2026-06-02T14:01:35-03:00",
 "updatedAt": null,
 "name": "Sócio (a)",
 "showCustomerService": false,
 "type": "customer"
 },
 {
 "id": 98,
 "createdAt": "2026-06-02T14:01:35-03:00",
 "updatedAt": null,
 "name": "Alvará Sanitário",
 "showCustomerService": false,
 "type": "customer"
 },
 {
 "id": 99,
 "createdAt": "2026-06-02T14:01:35-03:00",
 "updatedAt": null,
 "name": "Alvará",
 "showCustomerService": false,
 "type": "customer"
 },
 {
 "id": 108,
 "createdAt": "2026-06-02T18:56:09-03:00",
 "updatedAt": "2026-06-05T17:51:23-03:00",
 "name": "Tipo de contrato",
 "showCustomerService": false,
 "type": "contract"
 },
 {
 "id": 119,
 "createdAt": "2026-06-06T13:38:09-03:00",
 "updatedAt": null,
 "name": "ID Contrato",
 "showCustomerService": false,
 "type": "contract"
 }
 ],
 "pagination": {
 "itemPerPage": 20,
 "currentPage": 1,
 "totalPages": 1,
 "totalItems": 6
 }
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/extraFields?type=contracts`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "type",
 "messages": [
 "Type is not on the list (customer, contract, plan)"
 ]
 }
 ]
}
```

### PATCH /extraField/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/extraField/:id`

Atualização parcial de um Campo Extra no sistema Conexa.

> Apenas os campos enviados no body serão atualizados. Campos ausentes mantêm o valor atual.
> O campo `showCustomerService` só pode ser enviado quando o `type` for `customer`.

#### Body

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| name | string | Nome do campo extra (máx. 255 caracteres) | Não |
| type | string | Tipo do campo extra. Valores aceitos: `customer`, `plan`, `contract` | Não |
| showCustomerService | boolean | Exibir campo nas informações de atendimento. Permitido apenas quando `type` for `customer` | Não |

#### Response

Retorna os dados atualizados do campo extra, com o mesmo modelo de dados de `GET /extraField/:id`.

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 1251 | ID do Campo Extra |

**Body (raw):**
```json
{
 "name": "Filiação do cliente",
 "type": "contract",
 "showCustomerService": true
}
```

**Exemplos de resposta:**

- **(200) Success** — 200 OK

  Requisição do exemplo: `id` = `125`; body:
```json
{
 "name": "Filiação do cliente",
 "type": "customer",
 "showCustomerService": false
}
```
```json
{
 "id": 125,
 "name": "Filiação do cliente",
 "showCustomerService": false,
 "type": "customer",
 "createdAt": "2026-06-08T21:32:36-03:00",
 "updatedAt": "2026-06-08T21:39:53-03:00"
}
```

- **(422) Unprocessable Entity** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

  Requisição do exemplo: `id` = `125` (mesmo body da requisição principal)

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "EXTRA_FIELD_02",
 "message": "It is not allowed to set the extra field to show in customer service, because it is not of type 'customer'"
 }
 ]
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo: `id` = `125`; body com `"name": 123` (demais campos iguais)

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "name",
 "messages": [
 "Name must be string"
 ]
 }
 ]
}
```

- **(404) Not found** — 404 Not Found

```json
{
 "message": "Extra Field \"1251\" not found"
}
```

### DELETE /extraField/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/extraField/:id`

Exclusão de um Campo Extra no sistema Conexa.

> ⚠ A exclusão é permanente. Todos os valores desse campo extra vinculados a clientes, planos ou contratos serão removidos junto.

#### Response

Retorna `204 No Content` em caso de sucesso.

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 125 | ID do Campo Extra |

**Exemplos de resposta:**

- **(204) Success** — 204 No Content

  (sem corpo)

- **(404) Not found** — 404 Not Found

```json
{
 "message": "Extra Field \"125\" not found"
}
```

## Cost Center

### POST /costCenter
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/costCenter`

Criação de um Centro de Custo no sistema Conexa.

#### Body

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| name | string | Nome do centro de custo (máx. 255 caracteres) | Sim |

#### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID do centro de custo criado |

**Body (raw):**
```json
{
 "name": "CC Maquininha"
}
```

**Exemplos de resposta:**

- **(201) Success** — 201 Created

```json
{
 "id": 12
}
```

- **(422) Unable to process** — 200 OK (código registrado assim no exemplo)

  Requisição do exemplo:
```json
{
 "name": "CC Cielo"
}
```
```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "COST_CENTER_01",
 "message": "There is already a cost center with this name"
 }
 ]
}
```

### GET /costCenter/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/costCenter/:id`

Recuperação dos dados do Centro de Custo.

#### Response:

| **Index** | **Type** | **Description** |
|---|---|---|
| costCenterId | integer | ID do centro de custo |
| name | string | Nome |
| createdAt | string | Data-hora de criação. Padrão ISO 8601 (Y-m-d\TH:i:sP) |
| updatedAt | string/null | Data-hora da última atualização. Padrão ISO 8601 (Y-m-d\TH:i:sP) |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 8 | ID do centro de custo |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

```json
{
 "costCenterId": 8,
 "name": "CC PagSeguro",
 "createdAt": "2026-02-09T12:15:25-03:00",
 "updatedAt": null
}
```

- **(404) Not found** — 404 Not Found

  Requisição do exemplo: `id` = `80`

```json
{
 "message": "CostCenter \"80\" not found"
}
```

### GET /costCenters
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/costCenters?limit=10`

Listagem paginada de Centros de Custo.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Centros de Custo contendo o mesmo modelo de dados presente em GET /costCenter/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 1,2,3,4 | IDs dos centros de custo | não |
| name | CC Cielo | Nome do centro de custo | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

  Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/costCenters?name=CC Cielo&limit=10&offset=0`

```json
{
 "data": [
 {
 "costCenterId": 11,
 "name": "CC Cielo",
 "createdAt": "2026-02-10T20:24:06-03:00",
 "updatedAt": null
 }
 ],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(200) Success - Empty results** — 200 OK

  Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/costCenters?id[]=1,2,3&name=CC Cielo&limit=10`

```json
{
 "data": [],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

## Account

### GET /account/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/account/:id`

Recuperação dos dados de Conta Bancária no sistema Conexa.

#### Response:

| **Index** | **Type** | **Description** | **Required** | **Conexa's Product** |
|---|---|---|---|---|
| accountId | integer | ID da conta | Sim | Todos |
| companyId | integer | ID da empresa proprietária da conta | Sim | Todos |
| name | string | Nome da conta | Sim | Todos |
| movementBlockUntil | string/null | Data até quando a movimentação está bloqueada. Formato: **YYYY-MM-DD** | Não (depende de configuração) | Todos |
| automaticBankReconciliation | boolean | Indica se possui conciliação bancária automática | Não (depende de configuração) | Todos |
| accountingCode | integer/null | Código contábil para integração com software contábil | Sim | Conexa Contabilidade |
| isActive | boolean | Status ativo/inativo da conta | Sim | Todos |
| balance | decimal/null | Saldo atual conforme o extrato; `null` quando a identidade não pode acessar o extrato da conta | Todos | |
| syncedAt | string/null | Data-hora da última sincronização. Padrão ISO 8601 (Y-m-dTH:i:sP) | Sim | Todos |
| createdAt | string | Data-hora de criação. Padrão ISO 8601 (Y-m-dTH:i:sP) | Sim | Todos |
| updatedAt | string/null | Data-hora da última atualização. Padrão ISO 8601 (Y-m-dTH:i:sP) | Sim | Todos |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 3 | |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

```json
{
 "accountId": 3,
 "companyId": 3,
 "name": "Itaú (AG:1111- CC:11111-1)",
 "movementBlockUntil": null,
 "automaticBankReconciliation": false,
 "accountingCode": null,
 "isActive": true,
 "balance": -100.99,
 "syncedAt": null,
 "createdAt": "2017-12-12T15:45:49-03:00",
 "updatedAt": "2026-02-26T11:16:16-03:00"
}
```

- **(404) Not found** — 404 Not Found

  Requisição do exemplo: `id` = `39`

```json
{
 "message": "Account \"39\" not found"
}
```

### GET /accounts
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/accounts`

Listagem paginada de Contas.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Contas contendo o mesmo modelo de dados presente em GET /account/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 3,7,22 | IDs das contas | não |
| companyId[] | 4 | IDs das unidades | não |
| name | Caixa | Nome da conta | não |
| isActive | 0 | Status de atividade (1 = ativo, 0 = inativo) | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | não |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/accounts?id[]=3,7,22&limit=10&offset=0`

```json
{
 "data": [
 {
 "accountId": 3,
 "companyId": 3,
 "name": "Itaú (AG:1111- CC:11111-1)",
 "movementBlockUntil": null,
 "automaticBankReconciliation": false,
 "accountingCode": null,
 "isActive": true,
 "balance": -100.99,
 "syncedAt": null,
 "createdAt": "2017-12-12T15:45:49-03:00",
 "updatedAt": "2026-02-26T11:16:16-03:00"
 },
 {
 "accountId": 7,
 "companyId": 3,
 "name": "Caixa (AG:- CC:-)",
 "movementBlockUntil": null,
 "automaticBankReconciliation": true,
 "accountingCode": null,
 "isActive": true,
 "balance": 1520,
 "syncedAt": null,
 "createdAt": "2019-07-29T14:43:58-03:00",
 "updatedAt": "2026-07-20T10:15:54-03:00"
 },
 {
 "accountId": 22,
 "companyId": 3,
 "name": "Efí Cwk",
 "movementBlockUntil": null,
 "automaticBankReconciliation": false,
 "accountingCode": null,
 "isActive": true,
 "balance": 109.97,
 "syncedAt": null,
 "createdAt": "2025-10-21T16:46:42-03:00",
 "updatedAt": "2026-02-26T11:16:16-03:00"
 }
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/accounts?isActive=true&limit=10`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "isActive",
 "messages": [
 "Is Active must be either 1 or 0"
 ]
 }
 ]
}
```

### GET /account/:id/movements
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/account/:id/movements`

Listagem paginada das Movimentações do Extrato de uma única conta no Conexa.

> O ID da conta é obrigatório no path. Todos os parâmetros de query são opcionais.

#### Response:

| **Index** | **Type** | **Description** |
|---|---|---|
| data | array of objects | Movimentações individuais da conta |
| data[].company | object | Unidade proprietária da conta |
| data[].company.id | integer | ID da unidade |
| data[].company.name | string/null | Nome da unidade |
| data[].type | string | Tipo de movimentação, podendo ser: `charge`, `bill`, `transfer`, `deposit` e `withdrawal` |
| data[].movementDate | string | Data financeira do extrato. Formato: `YYYY-MM-DD` |
| data[].operationDate | string/null | Data e hora da operação em ISO 8601 (`YYYY-MM-DDThh:mm:ss±hh:mm`) |
| data[].direction | string | `in` para entrada ou `out` para saída |
| data[].description | string/null | Descrição textual, sem HTML de apresentação |
| data[].charge | object/null | Dados de cobrança ou baixa de boleto; objeto somente quando `type` é `charge` |
| data[].charge.id | integer | ID da cobrança |
| data[].charge.receivingMovementId | integer | ID do movimento de recebimento |
| data[].charge.receivingMethod | object/null | Meio de recebimento vinculado |
| data[].charge.receivingMethod.id | integer | ID do meio de recebimento |
| data[].charge.receivingMethod.name | string/null | Nome do meio de recebimento |
| data[].bill | object/null | Dados da despesa ou tarifa bancária; objeto somente quando `type` é `bill` |
| data[].bill.id | integer | ID da despesa |
| data[].bill.chargeId | integer/null | ID da cobrança vinculada à despesa, quando houver |
| data[].bill.paymentMovementId | integer | ID do movimento de pagamento |
| data[].bill.category | object/null | Categoria do pagamento, quando vinculada |
| data[].bill.category.id | integer | ID da categoria |
| data[].bill.category.name | string/null | Nome da categoria |
| data[].bill.subcategory | object/null | Subcategoria do pagamento, quando vinculada |
| data[].bill.subcategory.id | integer | ID da subcategoria |
| data[].bill.subcategory.name | string/null | Nome da subcategoria |
| data[].transfer | object/null | Dados da transferência; objeto somente quando `type` é `transfer` |
| data[].transfer.id | integer | ID da transferência |
| data[].transfer.sourceAccount | object | Conta de origem |
| data[].transfer.sourceAccount.id | integer | ID da conta de origem |
| data[].transfer.sourceAccount.name | string/null | Nome da conta de origem |
| data[].transfer.targetAccount | object | Conta de destino |
| data[].transfer.targetAccount.id | integer | ID da conta de destino |
| data[].transfer.targetAccount.name | string/null | Nome da conta de destino |
| data[].deposit | object/null | Dados do depósito; objeto somente quando `type` é `deposit` |
| data[].deposit.id | integer | ID do registro de depósito |
| data[].deposit.type | string/null | Nome do tipo de depósito |
| data[].withdrawal | object/null | Dados da retirada; objeto somente quando `type` é `withdrawal` |
| data[].withdrawal.id | integer | ID do registro de retirada |
| data[].withdrawal.type | string/null | Nome do tipo registrado para a retirada |
| data[].bankTransactionId | integer/null | ID da transação bancária conciliada |
| data[].statement | string/null | Demonstrativo, quando disponível |
| data[].amount | number | Valor com sinal, sendo positivo quando `direction: "in"` e negativo quando `direction: "out"` |
| data[].reconciled | boolean | Indica se a movimentação foi conciliada |
| pagination | object | Metadados para percorrer as páginas |
| pagination.limit | integer | Quantidade máxima de itens por página |
| pagination.offset | integer | Posição inicial da página |
| pagination.hasNext | boolean | Indica se há outra página |

#### Notes:

1. O filtro de entrada `category` preserva a semântica do extrato: compara o nome do meio de recebimento em cobranças e baixas de boleto (ambos `charge`); a categoria de pagamento em despesas e tarifas bancárias (ambas `bill`); o tipo de depósito em depósitos e retiradas; e o texto `Transferência` em transferências. Ele não corresponde a um campo `category` no nível principal da resposta. No retorno, `category` e `subcategory` existem somente dentro de `bill`;
2. Transferências recebidas são caracterizadas por `type: "transfer"` e `direction: "in"`. Já transferências enviadas têm o mesmo tipo porém `direction: "out"`;
3. Na autenticação por usuário e senha, o usuário precisa das permissões de visualizar a conta e de acessar o extrato da conta;
4. Em cada item de `data`, as cinco chaves de tipo estão sempre presentes. Exatamente a chave igual a `type` contém um objeto; as outras quatro têm valor `null`. Uma chave interna só existe quando o objeto que a contém não é `null`.

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 29 | ID da conta |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| movementDateFrom | 2026-09-26 | Data de movimentação: define a data a partir de quando as movimentações financeiras serão buscadas. Formato: yyyy-MM-dd | não |
| movementDateTo | 2026-11-26 | Data de movimentação: define a data até quando as movimentações financeiras serão buscadas. Formato: yyyy-MM-dd | não |
| operationDateFrom | 2026-09-26 | Data de operação: define a data a partir de quando as operações financeiras serão buscadas. Formato: yyyy-MM-dd | não |
| operationDateTo | 2026-10-26 | Data de operação: define a data até quando as operações financeiras serão buscadas. Formato: yyyy-MM-dd | não |
| direction | all | Direção da movimentação, podendo ser: all (todas), in (entrada), out (saída) | não |
| category | DESPESAS ADMINISTRATIVAS | Nome da categoria do extrato | não |
| reconciled | 1 | Movimentação conciliada ou não | não |
| limit | 20 | Quantidade de registros a ser retornado | não |
| offset | 0 | Posição inicial da busca. Recomendação para buscar novos dados: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

```json
{
 "data": [
 {
 "company": {
 "id": 14,
 "name": "DECO"
 },
 "type": "transfer",
 "movementDate": "2026-10-22",
 "operationDate": "2026-11-13T14:50:09-03:00",
 "direction": "out",
 "description": "Transferência enviada da conta Caixa Fixo DECO para a conta BB (AG: 0414-4 CC: 29.022-X): Lorem dolor",
 "charge": null,
 "bill": null,
 "transfer": {
 "id": 2,
 "sourceAccount": {
 "id": 29,
 "name": "Caixa Fixo DECO"
 },
 "targetAccount": {
 "id": 15,
 "name": "BB (AG: 0444-4 CC: 22.111-X)"
 }
 },
 "deposit": null,
 "withdrawal": null,
 "bankTransactionId": null,
 "statement": null,
 "amount": -100,
 "reconciled": false
 }
 // ... mais 5 itens omitidos (tipos deposit, charge, transfer, bill, withdrawal)
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/account/:id/movements?movementDateFrom=16/10/2026&movementDateTo=11/16/2026&reconciled=2` (id = 29)

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "movementDateFrom",
 "messages": [
 "The format of Movement Date From is invalid"
 ]
 },
 {
 "field": "movementDateTo",
 "messages": [
 "The format of Movement Date To is invalid"
 ]
 },
 {
 "field": "reconciled",
 "messages": [
 "Reconciled must be a boolean"
 ]
 }
 ]
}
```

## Company

Endpoints que correspondem a Unidade no sistema Conexa.

### GET /company/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/company/:id`

Recuperação dos dados de uma Unidade no sistema Conexa.

#### Response:

| **Index** | **Type** | **Description** |
|---|---|---|
| tradeName | string | Nome fantasia |
| legalName | string | Razão social |
| cnpj | string | CNPJ (somente números) |
| address | object | Objeto de endereço |
| address.zipCode | string | Código de Endereçamento Postal (CEP) |
| address.street | string | Logradouro |
| address.number | string | Número |
| address.neighborhood | string | Bairro |
| address.additionalDetails | string | Complemento do endereço |
| address.city | string | Nome da cidade |
| address.state | object | Objeto do estado |
| address.state.id | string | ID do estado |
| address.state.name | string | Nome do estado |
| address.state.abbreviation | string | Sigla do estado |
| phone | string | Número de telefone |
| notificationEmails | array of string | Lista de e-mails para notificações |
| backupEmails | array of string | Lista de e-mails de backup |
| timeZone | string | Fuso horário (ex.: "America/Sao_Paulo") |
| notes | string | Observações sobre a unidade |
| active | boolean | Indica se a unidade está ativa |
| createdAt | string | Data e hora de cadastro. Formato: W3C (**Y-m-d\TH:i:sP**) |
| updatedAt | string | Data e hora da última modificação. Formato: W3C (**Y-m-d\TH:i:sP**) |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 3 | ID da unidade |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

```json
{
 "tradeName": "Coworking Modelo",
 "legalName": "Coworking Modelo",
 "cnpj": "17992846000158",
 "address": {
 "zipCode": "44001-232",
 "city": "Feira de Santana",
 "state": {
 "id": 5,
 "name": "Bahia",
 "abbreviation": "BA"
 },
 "street": "RUA BARAO DO RIO BRANCO",
 "number": "1348",
 "neighborhood": "Centro",
 "additionalDetails": "Sala 106"
 },
 "phone": null,
 "notificationEmails": [
 "lorem.ipsum@dolor.fames"
 ],
 "backupEmails": null,
 "timeZone": "America/Bahia",
 "notes": null,
 "active": true,
 "createdAt": "2023-09-22T00:00:00-03:00",
 "updatedAt": "2025-08-15T11:14:53-03:00"
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: id = 7

```json
{
 "message": "This Company does not exist or you have no permission to access it"
}
```

### GET /companies
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/companies?limit=10`

Listagem paginada de Unidades.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Unidades contendo o mesmo modelo de dados presente em GET /company/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 3,4 | IDs da unidades | não |
| tradeName | Modelo | Nome fantasia da unidade | não |
| legalName | Modelo Ltda | Razão social da unidade | não |
| cnpj | 17.992.846/0001-58 | CNPJ da unidade | não |
| city | Feira de Santana | Cidade da unidade | não |
| active | 1 | Status de atividade (1 = ativo, 0 = inativo) | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/companies?id[]=3,4&active=1&limit=10&offset=0`

```json
{
 "data": [
 {
 "companyId": 3,
 "tradeName": "Modelo",
 "legalName": "Conexa Modelo Ltda",
 "cnpj": "17992846000158",
 "address": {
 "zipCode": "44001-232",
 "city": "Feira de Santana",
 "state": {
 "id": 5,
 "name": "Bahia",
 "abbreviation": "BA"
 },
 "street": "RUA BARAO DO RIO BRANCO",
 "number": "1348",
 "neighborhood": "Centro",
 "additionalDetails": "Sala 106"
 },
 "phone": null,
 "notificationEmails": [
 "lorem@ipsun.dolor"
 ],
 "backupEmails": null,
 "timeZone": "America/Bahia",
 "notes": null,
 "active": true,
 "createdAt": "2023-09-22T00:00:00-03:00",
 "updatedAt": "2025-08-26T09:12:03-03:00"
 }
 // ... mais 1 item omitido (companyId 4, "MODEL GROUP")
 ],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(200) Success - Empty result** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/companies?id[]=3,4&tradeName=Modelo&legalName=Modelo Ltda&cnpj=17.992.846/0001-58&city=Feira de Santana&active=1&limit=10&offset=0`

```json
{
 "data": [],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/companies?cnpj=17992846000158&active=test&limit=10&offset=0`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "active",
 "messages": [
 "Active must be either 1 or 0"
 ]
 }
 ]
}
```

- **(401) Unauthorized** — 401 Unauthorized

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/companies?id[]=3,4&tradeName=Modelo&legalName=Modelo Ltda&cnpj=17.992.846/0001-58&city=Feira de Santana&active=1&limit=10&offset=0`

```json
{
 "message": "Authentication required"
}
```

## Service Category

### GET /serviceCategory/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/serviceCategory/:id`

Recuperação dos dados de Categoria de Serviço.

#### Response:

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| serviceCategoryId | int | ID do registro | Sim |
| name | string | Nome da categoria | Sim |
| companies | array of objects | Unidades às quais a categoria pertence | Sim |
| companies[].id | int | ID da unidade | Sim |
| companies[].name | string/null | Nome fantasia (preferencialmente) ou razão social da unidade | Sim |
| description | string/null | Descrição da categoria | Sim |
| municipalIbsPercentage | decimal | Porcentagem do IBS municipal (Novo Imposto da reforma tributária) | Sim |
| stateIbsPercentage | decimal | Porcentagem do IBS Estadual (Novo Imposto da reforma tributária) | Sim |
| cbsPercentage | decimal | Porcentagem do CBS (Novo Imposto da reforma tributária) | Sim |
| cnaeCode | string/null | Código CNAE - Classificação Nacional de Atividades Econômicas | Sim |
| nbsCode | string/null | Código NBS - Nomenclatura Brasileira de Serviços | Sim |
| municipalServiceCode | string/null | Código de Serviço do Município | Sim |
| municipalTaxCode | string/null | Código de Tributação do Município | Sim |
| operationIndicatorCode | string/null | Código do Indicador de Operação (CIndOp) | Sim |
| taxClassificationCode | string/null | Código de Classificação Tributária (cClassTrib) | Sim |
| taxSituationCode | string/null | Código de Situação tributária (CST) - Geralmente composto pelos 3 primeiros dígitos do cClassTrib | Sim |
| isActive | bool | Indica se a categoria está ativa ou não | Sim |
| ~~municipalBenefitCode~~ | ~~string/null~~ | ~~Código de Benefício Municipal do Portal Nacional~~ | ~~Se o município utiliza a NFSe Nacional~~ |
| municipalBenefit | object/null | Dados de Benefício Municipal do Portal Nacional | Sim |
| municipalBenefit.code | string | Código | Sim |
| municipalBenefit.type | string | Tipo de dedução, podendo ser: **none** (sem dedução da ase de cálculo), **fixed** (valor fixo) ou **percent** (percentual) | Sim |
| municipalBenefit.value | decimal/null | Valor | Sim |
| commissionPercentage | decimal | Porcentagem de comissão | Se o módulo de Comissão estiver ativado |
| nfsePercentage | decimal | Porcentagem da Nota Fiscal | Depende de configuração do sistema |
| receiptPercentage | decimal | Porcentagem do Recibo | Depende de configuração do sistema |
| taxDeductions | object | Alíquotas de Impostos | Depende de configuração do sistema |
| taxDeductions.iss | decimal | Alíquota ISS | - |
| taxDeductions.inss | decimal | Alíquota INSS | - |
| taxDeductions.pis | decimal | Alíquota PIS | - |
| taxDeductions.cofins | decimal | Alíquota COFINS | - |
| taxDeductions.ir | decimal | Alíquota IR | - |
| taxDeductions.csll | decimal | Alíquota CSLL | - |
| taxDeductions.irp | decimal | Alíquota IR (empresa pública) | - |
| taxDeductions.minValueDarf | decimal | Valor Mínimo do DARF | - |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 47 | |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: id = 539

```json
{
 "serviceCategoryId": 47,
 "stateIbsPercentage": 0,
 "municipalIbsPercentage": 0,
 "cbsPercentage": 0,
 "companies": [
 {
 "id": 4,
 "name": "ARCUS GROUP"
 }
 ],
 "isActive": true,
 "municipalBenefitCode": "35503080000101",
 "municipalBenefit": {
 "code": "35503080000101",
 "type": "percent",
 "value": 1.5
 },
 "propertyCibCode": null,
 "taxDeductions": {
 "iss": 2,
 "inss": 0,
 "pis": 0,
 "cofins": 0,
 "ir": 0,
 "csll": 0,
 "irp": 0,
 "minValueDARF": 0
 },
 "name": "Locação (Benefício Municipal - percent)",
 "description": "Serviços de escritório virtual",
 "cnaeCode": null,
 "nbsCode": null,
 "municipalServiceCode": null,
 "municipalTaxCode": null,
 "taxSituationCode": null,
 "taxClassificationCode": null,
 "operationIndicatorCode": null,
 "operationTypeCode": null,
 "commissionPercentage": 0,
 "nfsePercentage": 100,
 "receiptPercentage": 0
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: id = 150

```json
{
 "message": "This ServiceCategory does not exist or you have no permission to access it"
}
```

### GET /serviceCategories
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/serviceCategories?limit=10`

Listagem paginada de Categorias de Serviço.

Os itens definidos como array podem ter multiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Categorias de Serviço contendo o mesmo modelo de dados presente em GET /serviceCategory/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 14,15 | IDs das categorias de serviço | não |
| companyId[] | 3,4 | IDs das unidades | não |
| name | CS1 | Nome da categoria de serviço | não |
| city | rio de janeiro | Nome da cidade | não |
| cnaeCode | 6110803 | Código CNAE | não |
| municipalServiceCode | 071002 | Código de Serviço do Município | não |
| municipalTaxCode | 03.03 | Código de Tributo do Município | não |
| nbsCode | 118032900 | Código NBS | não |
| description | serviços de locação | Descrição da Categoria de Serviço | não |
| isActive | 12 | Status de atividade (1 = ativo, 0 = inativo) | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/serviceCategories?name=Benefício Municipal`

```json
{
 "data": [
 {
 "serviceCategoryId": 38,
 "stateIbsPercentage": 0,
 "municipalIbsPercentage": 0,
 "cbsPercentage": 0,
 "companies": [
 {
 "id": 5,
 "name": "ASSESSORIA TESTE"
 }
 ],
 "isActive": true,
 "municipalBenefitCode": "41069020000005",
 "municipalBenefit": {
 "code": "41069020000005",
 "type": "none",
 "value": null
 },
 "propertyCibCode": null,
 "taxDeductions": {
 "iss": 2.02,
 "inss": 0,
 "pis": 0,
 "cofins": 0,
 "ir": 0,
 "csll": 0,
 "irp": 0,
 "minValueDARF": 0
 },
 "name": "Serviços (Benefício Municipal - none)",
 "description": "Serviços de escritório virtual",
 "cnaeCode": null,
 "nbsCode": null,
 "municipalServiceCode": null,
 "municipalTaxCode": null,
 "taxSituationCode": null,
 "taxClassificationCode": null,
 "operationIndicatorCode": null,
 "operationTypeCode": null,
 "commissionPercentage": 0,
 "nfsePercentage": 100,
 "receiptPercentage": 0
 }
 // ... mais 2 itens omitidos (serviceCategoryId 46 "Serviços (Benefício Municipal - fixed)" e 47 "Locação (Benefício Municipal - percent)")
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(200) Success - Empty results** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/serviceCategories?description=serviço de locação&limit=10`

```json
{
 "data": [],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/serviceCategories?id[]=14,15&companyId[]=lorem&isActive=12&limit=10`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "companyId",
 "messages": [
 "Index 0 must be integer"
 ]
 },
 {
 "field": "isActive",
 "messages": [
 "Is Active must be either 1 or 0"
 ]
 }
 ]
}
```

## Potential Customer

Endpoints que correspondem ao recurso de Cliente Potencial (Negociações) do CRM no sistema Conexa.

#### Códigos de Erro (422 - Unable to process)

| **Error Code** | **Description** |
|---|---|
| POTENTIAL_CUSTOMER_01 | The responsible user does not exist or is deactivated. |
| POTENTIAL_CUSTOMER_02 | The user {responsibleUserId} ('responsibleUserId' field) doesn't have permission to be responsible for this potential customer because they don't have access to the company associated with it. |

### POST /potentialCustomer
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/potentialCustomer`

Cadastro de Cliente Potencial (Negociações) do CRM no sistema Conexa.

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| companyId | integer | ID da unidade | Sim |
| partnerId | integer | ID do parceiro/origem | Sim |
| contactNames | string | Nome para contato | Sim |
| name | string | Nome da empresa do cliente potencial (máx. 255 caracteres) | Não |
| fieldOfActivityId | integer | ID do ramo de atividade | Não |
| responsibleUserId | integer | ID do usuário (funcionário) responsável | Não |
| phones | array of string | Lista de telefones de contato | Não |
| emails | array of string | Lista de e-mails de contato | Não |
| statusId | integer | ID do status do cliente potencial | Não |
| contactMethodId | integer | ID da forma de contato | Não |
| interestServicesIds | array of integer | Lista de IDs dos serviços de interesse | Não |
| website | string | Site da unidade (máx. 255 caracteres) | Não |
| notes | string | Observações sobre o cliente potencial | Não |
| receiveInformativeEmails | boolean | Flag para receber e-mails informativos | Não |

#### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID do Cliente Potencial |

**Body (raw)**

```json
{
 "companyId": 3,
 "partnerId": 1,
 "contactNames": "João Caio Igor da Silva Neto",
 "name": "Lorem Ipsun Company Ltda",
 "phones": [
 "(75) 2222-3333",
 "75 3885-3344",
 "75988776655"
 ],
 "emails": [
 "lorem.ipsun@company.example.ltda",
 "joao.caio.igor@company.com"
 ],
 "responsibleUserId": 1,
 "statusId": 4,
 "contactMethodId": 2,
 "fieldOfActivityId": 36,
 "interestServicesIds": [
 1,
 2,
 3
 ],
 "website": "https://www.exemplo.com.br",
 "notes": "Cliente interessado em nossos serviços",
 "receiveInformativeEmails": true
}
```

**Exemplos de resposta:**

- **(201) Success** — 201 Created

Requisição do exemplo:

```json
{
 "companyId": 4,
 "partnerId": 5,
 "contactNames": "Karla Moreira",
 "name": "Xavier e Associados Ltda",
 "phones": [
 "(85) 6463-0828",
 "(66) 9627-4655",
 "(12) 0581-0812"
 ],
 "emails": null,
 "responsibleUserId": 1,
 "statusId": 4,
 "contactMethodId": 2,
 "fieldOfActivityId": 36,
 "interestServicesIds": [
 1,
 2,
 3
 ],
 "website": "https://remarkable-reasoning.org/",
 "notes": "Combibo acidus conspergo ater canonicus virga autem.",
 "receiveInformativeEmails": false
}
```

```json
{
 "id": 98
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo (campos que diferem): `"partnerOriginId": 1` (no lugar de partnerId), `"businessFieldId": 36` (no lugar de fieldOfActivityId), `"phones": ["(75) 2222-", "75 3885-3344", "75988776655"]`, `"emails": ["lorem.ipsun@company.example.ltda", "joao.caio.igor@company.example.ltda", "alvares@com", 4]`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "emails",
 "messages": [
 "Index 3 value must be string",
 "Index 2 the email 'alvares@com' is not a valid email address!",
 "Index 3 the email '4' is not a valid email address!"
 ]
 },
 {
 "field": "phones",
 "messages": [
 "Index 0 field must be a valid phone number"
 ]
 }
 ]
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

Requisição do exemplo (campo que difere): `"responsibleUserId": 597`

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "POTENTIAL_CUSTOMER_02",
 "message": "The user 597 ('responsibleUserId' field) doesn't have permission to be responsible for this potential customer because they don't have access to the company associated with it."
 }
 ]
}
```

## Conexa Coworking

Endpoints de uso exclusivo do produto Conexa Coworking

## Conexa Coworking › Room

### GET /room/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/room/:id`

Recuperação dos dados de uma Sala de Reunião na Conexa.

#### Response

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| roomId | integer | ID da sala | Sim |
| companyId | integer | ID da unidade da sala | Sim |
| name | string/null | Nome da sala | Sim |
| description | string/null | Descrição da sala | Sim |
| imageUrl | string/null | URL pública da primeira imagem da sala, com ID criptografado | Sim |
| capacity | integer | Capacidade máxima de pessoas; 0 quando não configurada | Sim |
| amenities | array of strings | Nomes das comodidades; Array vazio quando não configuradas | Sim |
| extension | string/null | Ramais da sala separados por vírgula | Não* |
| isPrivate | boolean | Indica vínculo com cliente (sala privativa) | Não* |
| customerId | integer/null | ID do cliente vinculado à sala privativa | Não* |
| isCustomerBookable | boolean | Permite reservas pela Área do Cliente | Sim |
| showPricesInCustomerArea | boolean | Exibe preços na Área do Cliente | Sim |
| isActive | boolean | Indica se a sala está ativa | Sim |
| serviceCategoryId | integer | ID da categoria de serviço | Sim |
| costCenterId | integer | ID do centro de custo | Sim |
| price | decimal/null | Valor por hora em reais | Sim |
| morningPrice | object | Preços em reais por grupo de dias | Sim |
| morningPrice.weekdays | decimal/null | Segunda a sexta | Sim |
| morningPrice.saturday | decimal | Sábado | Sim |
| morningPrice.sundayAndHoliday | decimal | Domingos e feriados, que compartilham o mesmo preço no cadastro | Sim |
| morningPrice.startTime | string/null | Início do turno. Formato HH:MM | Sim |
| morningPrice.endTime | string/null | Fim do turno. Formato HH:MM | Sim |
| afternoonPrice | object | Preços em reais por grupo de dias | Sim |
| afternoonPrice.weekdays | decimal/null | Segunda a sexta | Sim |
| afternoonPrice.saturday | decimal | Sábado | Sim |
| afternoonPrice.sundayAndHoliday | decimal | Domingos e feriados, que compartilham o mesmo preço no cadastro | Sim |
| afternoonPrice.startTime | string/null | Início do turno. Formato HH:MM | Sim |
| afternoonPrice.endTime | string/null | Fim do turno. Formato HH:MM | Sim |
| eveningPrice | object | Preços em reais por grupo de dias | Sim |
| eveningPrice.weekdays | decimal/null | Segunda a sexta | Sim |
| eveningPrice.saturday | decimal | Sábado | Sim |
| eveningPrice.sundayAndHoliday | decimal | Domingos e feriados, que compartilham o mesmo preço no cadastro | Sim |
| eveningPrice.startTime | string/null | Início do turno. Formato HH:MM | Sim |
| eveningPrice.endTime | string/null | Fim do turno. Formato HH:MM | Sim |
| dailyPrice | object | Preços em reais por grupo de dias | Sim |
| dailyPrice.weekdays | decimal/null | Segunda a sexta | Sim |
| dailyPrice.saturday | decimal | Sábado | Sim |
| dailyPrice.sundayAndHoliday | decimal | Domingos e feriados, que compartilham o mesmo preço no cadastro | Sim |
| advancedPricing | array of objects/null | Faixas de duração por cliente; null quando precificacaoAvancadaSala não é 1 | Não* |
| advancedPricing[].duration | string | Duração no formato HH:MM, de 00:30 a 12:00; a última faixa representa 12 horas ou mais | Sim |
| advancedPricing[].payAsYouGoCustomer | decimal/null | Valor para cliente avulso (tipo A); null se faltar esse registro | Sim |
| advancedPricing[].contractualCustomer | decimal/null | Valor para cliente contratual (tipo C); null se faltar esse registro | Sim |
| hourlyPrices | object/null | Intervalos por tipo de dia; null quando não existem intervalos cadastrados | Sim |
| hourlyPrices.weekdays | array of objects | Segunda a sexta; Array vazio quando não houver intervalos nesse tipo de dia | Sim |
| hourlyPrices.weekdays[].startTime | string | Horário inicial, no formato HH:MM | Sim |
| hourlyPrices.weekdays[].endTime | string | Horário final, no formato HH:MM; 00:00 representa meia-noite | Sim |
| hourlyPrices.weekdays[].price | decimal | Preço por hora em reais para o intervalo | Sim |
| hourlyPrices.saturday | array of objects | Sábado; Array vazio quando não houver intervalos nesse tipo de dia | Sim |
| hourlyPrices.saturday[].startTime | string | Horário inicial, no formato HH:MM | Sim |
| hourlyPrices.saturday[].endTime | string | Horário final, no formato HH:MM; 00:00 representa meia-noite | Sim |
| hourlyPrices.saturday[].price | decimal | Preço por hora em reais para o intervalo | Sim |
| hourlyPrices.sunday | array of objects | Domingo; Array vazio quando não houver intervalos nesse tipo de dia | Sim |
| hourlyPrices.sunday[].startTime | string | Horário inicial, no formato HH:MM | Sim |
| hourlyPrices.sunday[].endTime | string | Horário final, no formato HH:MM; 00:00 representa meia-noite | Sim |
| hourlyPrices.sunday[].price | decimal | Preço por hora em reais para o intervalo | Sim |
| hourlyPrices.holiday | array of objects | Feriado; Array vazio quando não houver intervalos nesse tipo de dia | Sim |
| hourlyPrices.holiday[].startTime | string | Horário inicial, no formato HH:MM | Sim |
| hourlyPrices.holiday[].endTime | string | Horário final, no formato HH:MM; 00:00 representa meia-noite | Sim |
| hourlyPrices.holiday[].price | decimal | Preço por hora em reais para o intervalo | Sim |
| operatingHours | object | Funcionamento de segunda a sexta | Sim |
| operatingHours.startTime | string/null | Horário inicial. Formato HH:MM | Sim |
| operatingHours.endTime | string/null | Horário final. Formato HH:MM | Sim |
| lunchBreak | object/null | Intervalo de almoço. Retorna null se a opção estiver desmarcada ou ambos os horários forem null | Sim |
| lunchBreak.startTime | string/null | Horário inicial. Formato HH:MM | Sim |
| lunchBreak.endTime | string/null | Horário final. Formato HH:MM | Sim |
| saturdayOperatingHours | object/null | Funcionamento aos sábados. Retorna null se a opção estiver desmarcada ou ambos os horários forem null | Sim |
| saturdayOperatingHours.startTime | string/null | Horário inicial. Formato HH:MM | Sim |
| saturdayOperatingHours.endTime | string/null | Horário final. Formato HH:MM | Sim |
| sundayOperatingHours | object/null | Funcionamento aos domingos. Retorna null se a opção estiver desmarcada ou ambos os horários forem null | Sim |
| sundayOperatingHours.startTime | string/null | Horário inicial. Formato HH:MM | Sim |
| sundayOperatingHours.endTime | string/null | Horário final. Formato HH:MM | Sim |
| address | object/null | Endereço próprio da sala ou, quando configurado, endereço da unidade; null apenas quando não há dados de endereço disponíveis | Sim |
| address.additionalDetails | string/null | Complemento | Sim |
| address.city | string/null | Nome da cidade | Sim |
| address.neighborhood | string/null | Bairro | Sim |
| address.number | string/null | Número | Sim |
| address.state | object/null | Informações do estado | Sim |
| address.state.id | integer | ID do estado | Sim |
| address.state.name | string/null | Nome do estado | Sim |
| address.state.abbreviation | string | UF do estado | Sim |
| address.street | string/null | Logradouro | Sim |
| address.zipCode | string/null | CEP somente com dígitos, sem máscara; null quando não informado | Sim |
| createdAt | string/null | Data e hora de criação, em ISO 8601 com o offset do fuso da unidade | Sim |
| updatedAt | string/null | Data e hora da última atualização, em ISO 8601 com o offset do fuso da unidade | Sim |

\* Os campos opcionais são retornados nas seguintes condições:

- `extension`: somente quando o módulo opcional ramal está ativo.
- `isPrivate` e `customerId`: somente quando `isPrivateOfficeEnabled` está desabilitada.
- `advancedPricing`: somente quando a configuração avançada `precificacaoAvancada` está ativa.

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 2558 | |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: id = 2591

```json
{
 "roomId": 2591,
 "companyId": 3,
 "name": "HUE3",
 "isActive": true,
 "description": "Sala espaçosa e climatizada, ideal para longas reuniões",
 "imageUrl": null,
 "address": {
 "additionalDetails": "Sala 106",
 "city": "Feira de Santana",
 "neighborhood": "Centro",
 "number": "1348",
 "state": {
 "id": 5,
 "name": "Bahia",
 "abbreviation": "BA"
 },
 "street": "RUA BARAO DO RIO BRANCO",
 "zipCode": "44001232"
 },
 "operatingHours": {
 "startTime": "08:00",
 "endTime": "18:00"
 },
 "lunchBreak": null,
 "saturdayOperatingHours": null,
 "sundayOperatingHours": null,
 "price": 50,
 "morningPrice": {
 "weekdays": 0,
 "saturday": 0,
 "sundayAndHoliday": 0,
 "startTime": null,
 "endTime": null
 },
 "afternoonPrice": {
 "weekdays": 0,
 "saturday": 0,
 "sundayAndHoliday": 0,
 "startTime": null,
 "endTime": null
 },
 "eveningPrice": {
 "weekdays": 0,
 "saturday": 0,
 "sundayAndHoliday": 0,
 "startTime": null,
 "endTime": null
 },
 "dailyPrice": {
 "weekdays": 0,
 "saturday": 0,
 "sundayAndHoliday": 0
 },
 "advancedPricing": null,
 "hourlyPrices": null,
 "capacity": 10,
 "amenities": [
 "Projetor",
 "Ar-condicionado",
 "Wi-Fi",
 "Televisão",
 "Cabo HDMI"
 ],
 "isCustomerBookable": true,
 "showPricesInCustomerArea": true,
 "serviceCategoryId": 1,
 "costCenterId": 6,
 "createdAt": "2025-11-01T23:25:10-03:00",
 "updatedAt": "2026-11-11T18:33:45-03:00"
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: id = 25910

```json
{
 "message": "This Room does not exist or you have no permission to access it"
}
```

### GET /rooms
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/rooms`

Listagem paginada de Sala de Reunião.

Os itens definidos como array podem ter múltiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Sala de Reunião contendo o mesmo modelo de dados presente em GET /room/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 2661,2591 | IDs das salas | não |
| companyId[] | 3,4 | IDs das unidades | não |
| name | Sala | Busca parcial pelo nome da sala | não |
| isActive | true | 1 para ativa e 0 para inativa | não |
| capacity | 10 | Capacidade exata da sala, maior ou igual a 0 | não |
| isCustomerBookable | 1 | 1 para salas disponíveis para reserva na Área do Cliente; 0 para salas não disponíveis, inclusive quando essa configuração está vazia | não |
| limit | 10 | Quantidade de registros a ser retornado (1 a 100) | não |
| offset | 0 | Posição inicial da busca. Recomendação para buscar novos dados: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

  Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/rooms?id[]=2661,2591`

```json
{
 "data": [
 {
 "roomId": 2591,
 "companyId": 3,
 "name": "HUE3",
 "isActive": true,
 "description": "Sala espaçosa e climatizada, ideal para longas reuniões",
 "imageUrl": null,
 "address": {
 "additionalDetails": "Sala 106",
 "city": "Feira de Santana",
 "neighborhood": "Centro",
 "number": "1348",
 "state": {
 "id": 5,
 "name": "Bahia",
 "abbreviation": "BA"
 },
 "street": "RUA BARAO DO RIO BRANCO",
 "zipCode": "44001232"
 },
 "operatingHours": {
 "startTime": "08:00",
 "endTime": "18:00"
 },
 "lunchBreak": null,
 "saturdayOperatingHours": null,
 "sundayOperatingHours": null,
 "price": 50,
 "morningPrice": {
 "weekdays": 0,
 "saturday": 0,
 "sundayAndHoliday": 0,
 "startTime": null,
 "endTime": null
 },
 "afternoonPrice": {
 "weekdays": 0,
 "saturday": 0,
 "sundayAndHoliday": 0,
 "startTime": null,
 "endTime": null
 },
 "eveningPrice": {
 "weekdays": 0,
 "saturday": 0,
 "sundayAndHoliday": 0,
 "startTime": null,
 "endTime": null
 },
 "dailyPrice": {
 "weekdays": 0,
 "saturday": 0,
 "sundayAndHoliday": 0
 },
 "advancedPricing": null,
 "hourlyPrices": null,
 "capacity": 10,
 "amenities": [
 "Projetor",
 "Ar-condicionado",
 "Wi-Fi",
 "Televisão",
 "Cabo HDMI"
 ],
 "isCustomerBookable": true,
 "showPricesInCustomerArea": true,
 "serviceCategoryId": 1,
 "costCenterId": 6,
 "createdAt": "2025-11-01T23:25:10-03:00",
 "updatedAt": "2026-11-11T19:05:43-03:00"
 }
 // ... mais 1 item omitido (roomId 2661, "Sala premium")
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/rooms?isActive=true`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "isActive",
 "messages": [
 "Is Active must be either 1 or 0"
 ]
 }
 ]
}
```

## Conexa Coworking › Booking

Endpoints que correspondem a Reserva de Sala no sistema Conexa.

**Obs.:** para ter acesso à esses endpoints entre em contato com o nossa equipe de atendimento!

#### Códigos de Erro (422 - Unable to process)

| **Error Code** | **Message** |
|---|---|
| BOOKING_02 | This is not a room booking |
| BOOKING_03 | It is not possible to cancel a booking made through Marketplace |
| BOOKING_04 | This booking has already been cancelled |
| BOOKING_05 | This booking has been invoiced and cannot be cancelled |
| BOOKING_06 | It is not possible to cancel a reservation less than :hoursInAdvanceh in advance |

### POST /room/booking
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/room/booking`

Cadastro de uma **Reseva de Sala de Reunião** no sistema Conexa.

#### Body

| **Index** | **Type** | **Description** |
|---|---|---|
| customerId | integer | ID do cliente |
| personId | integer | ID do solicitante |
| roomId | integer | ID da sala de reunião |
| date | string | Data da reserva. Formato: **yyyy-MM-dd** |
| startTime | string | Hora de início da reserva. Formato **HH:mm** |
| finalTime | string | Hora de término da reserva. Formato **HH:mm** |
| notes | string | Observações |
| sendCustomerEmail | boolean | Flag para envio do e-mail de atualização da reserva para o cliente |
| sendRequesterEmail | boolean | Flag para envio do e-mail de atualização da reserva para o solicitante |
| visitors | array of objects | Lista de convidados da reserva |
| visitors[].name | string | Nome do convidado |
| visitors[].email | string | E-mail do convidado |

#### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| id | integer | ID da reserva |

**Body (raw)**

```json
{
 "customerId": 450,
 "personId": 458,
 "roomId": 	4140,
 "date": "2025-12-25",
 "startTime": "08:00",
 "finalTime": "16:00",
 "notes": "Atualização observações",
 "sendCustomerEmail": true,
 "sendRequesterEmail": true,
 "visitors": [
 {
 "name": "Convidado Fake",
 "email": "convidadofake1@gmail.com"
 }
 ]
}
```

**Exemplos de resposta:**

- **(201) Success** — 201 Created

```json
{
 "id": 143191
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo (campos que diferem): `"roomId": 41401`, `"sendCustomerEmail": "1"`, `"sendRequesterEmail": "1"`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "sendCustomerEmail",
 "messages": [
 "Send Customer Email must be boolean"
 ]
 },
 {
 "field": "sendRequesterEmail",
 "messages": [
 "Send Requester Email must be boolean"
 ]
 }
 ]
}
```

- **(403) Forbidden** — 403 Forbidden

```json
{
 "message": "The booking endpoint is only available for authorized customers. To request access, contact Conexa support via chat or by sending an email to suporte@conexa.app"
}
```

- **(404) Not found** — 404 Not Found

  Requisição do exemplo (campo que difere): `"roomId": 41401`

```json
{
 "message": "This Room does not exist or you have no permission to access it"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "E_UNAVAILABLE_ROOM_ALREADY_BOOKED",
 "message": "Room already booked for this time"
 }
 ]
}
```

### GET /room/booking/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/room/booking/:id`

Recuperação dos dados de uma Reserva de Sala na Conexa.

#### Response

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| bookingId | integer | ID único da reserva | Sim |
| saleId | integer | ID da venda associada | Sim |
| place | object | Objeto contendo informações do local/sala | Sim |
| place.id | integer | ID da sala | Sim |
| place.name | string | Nome da sala | Sim |
| customerId | integer | ID do cliente responsável pela reserva | Sim |
| personId | integer/null | ID da pessoa responsável pela reserva | Sim |
| idRecurringBooking | integer/null | ID da reserva recorrente (se aplicável) | Sim |
| status | string | Status da reserva, podendo ser: **'notBilled'**, **'billed'**, **'billedCancelled'**, **'partiallyPaid'**, **'paid'**, **'cancelled'**, **'deductedFromQuota'** | Sim |
| notes | string/null | Observações/anotações da reserva | Sim |
| createdAt | string | Data e hora de criação da reserva (ISO 8601) | Sim |
| updatedAt | string | Data e hora da última atualização (ISO 8601) | Sim |
| completed | boolean | Indica se a reserva foi concluída | Sim |
| cancellationReason | string/null | Motivo do cancelamento (se aplicável) | Sim |
| deviceAccessReleased | boolean | Indica se o acesso por dispositivo foi liberado | Sim |
| isOnlinePayment | boolean | Indica se o pagamento foi realizado online | Sim |
| isBilled | boolean | Indica se a reserva foi faturada | Sim |
| startTime | string | Data e hora de início da reserva (ISO 8601) | Sim |
| finalTime | string | Data e hora de término da reserva (ISO 8601) | Sim |
| visitorPassword | string/null | Senha para visitante (se aplicável) | Sim |
| internetPassword | string/null | Senha para acesso à internet (se aplicável) | Sim |
| origin | string | Origem da reserva, podendo ser: **managerArea**, **app**, **api**, **broker**, **customerArea** | Sim |
| settings | object | Objeto com configurações específicas da sala | Não* |
| settings.temperature | decimal/null | Temperatura configurada para o ambiente (em °C) | Sim |
| settings.roomPassword | string/null | Senha de acesso físico à sala | Sim |
| visitors | array of objects | Lista de objetos dos visitantes da reserva | Sim |
| visitor[].id | integer | Identificador único do visitante | Sim |
| visitors[].name | string | Nome do visitante | Sim |
| visitors[].email | string | E-mail do visitante | Sim |

\* O campo `settings` só é retornado para domínios habilitados no sistema.

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 143184 | |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

  Requisição do exemplo: `http://localhost/cliente/index.php/api/v2/room/booking/:id` (id = 143184)

```json
{
 "isActive": true,
 "status": "paid",
 "bookingId": 143184,
 "saleId": 189571,
 "place": {
 "id": 4121,
 "name": "Sala de Reunião Compacta"
 },
 "customerId": 450,
 "personId": 408,
 "idRecurringBooking": null,
 "notes": "Deixar o ar-condicionado à 23º",
 "createdAt": "2025-11-12T07:58:45-03:00",
 "updatedAt": "2025-11-12T08:00:01-03:00",
 "completed": false,
 "cancellationReason": null,
 "deviceAccessReleased": false,
 "isOnlinePayment": true,
 "isBilled": true,
 "startTime": "2025-11-12T10:00:00-03:00",
 "finalTime": "2025-11-12T12:00:00-03:00",
 "visitorPassword": null,
 "internetPassword": "9MC4H2",
 "origin": "managerArea",
 "settings": {
 "temperature": 23,
 "roomPassword": "4155"
 },
 "visitors": [
 {
 "id": 1,
 "name": "Maya Luzia Ester Teixeira",
 "email": "maya.lorem@ipsun.dolor"
 },
 {
 "id": 2,
 "name": "Sophie Elaine Souza",
 "email": "sophie.lorem@ipsun.dolor"
 }
 ]
}
```

- **(403) Forbidden** — 403 Forbidden

```json
{
 "message": "The booking endpoint is only available for authorized customers. To request access, contact Conexa support via chat or by sending an email to suporte@conexa.app"
}
```

- **(404) Not found** — 404 Not Found

  Requisição do exemplo: id = 143186

```json
{
 "message": "This Booking does not exist or you have no permission to access it"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

  Requisição do exemplo: id = 143185

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "BOOKING_02",
 "message": "This is not a room booking"
 }
 ]
}
```

### PATCH /room/booking/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/room/booking/:id`

Edição de campos de uma **Reseva de Sala de Reunião** no sistema Conexa.

#### Body

| **Index** | **Type** | **Description** |
|---|---|---|
| personId | integer | ID do solicitante |
| roomId | integer | ID da sala de reunião |
| date | string | Data da reserva. Formato: **yyyy-MM-dd** |
| startTime | string | Hora de início da reserva. Formato **HH:mm** |
| finalTime | string | Hora de término da reserva. Formato **HH:mm** |
| notes | string | Observações |
| sendCustomerEmail | boolean | Flag para envio do e-mail de atualização da reserva para o cliente |
| sendRequesterEmail | boolean | Flag para envio do e-mail de atualização da reserva para o solicitante |
| sendVisitorsEmail | boolean | Flag para envio do e-mail de atualização da reserva para o convidado |
| visitors | array of objects | Lista de convidados da reserva |
| visitors[].name | string | Nome do convidado |
| visitors[].email | string | E-mail do convidado |

#### Response

Mesmo modelo de dados retornado em GET /room/booking/:id

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 142510 | |

**Body (raw)**

```json
{
 "personId": 458,
 "roomId": 	4140,
 "date": "2025-12-22",
 "startTime": "08:00",
 "finalTime": "16:00",
 "notes": "Atualização observações",
 "sendCustomerEmail": true,
 "sendRequesterEmail": true,
 "sendVisitorsEmail": true,
 "visitors": [
 {
 "name": "Convidado Fake",
 "email": "convidadofake1@gmail.com"
 }
 ]
}
```

**Exemplos de resposta:**

- **(200) Success** — 200 OK

  Requisição do exemplo (campos que diferem): `"roomId": 4121`, `"startTime": "15:00"`

```json
{
 "isActive": true,
 "status": "billed",
 "bookingId": 142510,
 "saleId": 186981,
 "place": {
 "id": 4121,
 "name": "Sala de Reunião Compacta"
 },
 "customerId": 450,
 "personId": 458,
 "idRecurringBooking": null,
 "notes": "Atualização observações",
 "createdAt": "2023-10-25T14:55:27-03:00",
 "updatedAt": "2023-10-25T14:55:28-03:00",
 "completed": false,
 "cancellationReason": null,
 "deviceAccessReleased": false,
 "isOnlinePayment": false,
 "isBilled": true,
 "startTime": "2025-12-22T15:00:00-03:00",
 "finalTime": "2025-12-22T16:00:00-03:00",
 "visitorPassword": null,
 "internetPassword": "F8Z5TW",
 "settings": {
 "temperature": 23,
 "roomPassword": "3518"
 },
 "visitors": [
 {
 "id": 3,
 "name": "Convidado Fake",
 "email": "convidadofake1@gmail.com"
 }
 ]
}
```

- **(400) Field validation error** — 400 Bad Request

  Requisição do exemplo (campos que diferem): `"roomId": 4121`, `"date": "22/12/2025"`, `"startTime": "15:00"`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "date",
 "messages": [
 "The format of Date is invalid"
 ]
 },
 {
 "field": "startTime",
 "messages": [
 "The format of Start Time is invalid"
 ]
 }
 ]
}
```

- **(403) Forbidden** — 403 Forbidden

```json
{
 "message": "The booking endpoint is only available for authorized customers. To request access, contact Conexa support via chat or by sending an email to suporte@conexa.app"
}
```

- **(422) Unable to process** — 200 OK (status salvo assim na coleção, embora o nome indique 422)

  Requisição do exemplo (campos que diferem): `"roomId": 4121`, `"startTime": "15:00"`

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "E_CHANGE_BILLED_RESERVATION_ROOM",
 "message": "It is not possible to change the room of a billed booking"
 }
 ]
}
```

### PATCH /room/booking/:id/cancel
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/room/booking/:id/cancel`

Cancela uma Reserva de Sala na Conexa.

#### Body

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| cancelSale | boolean | Indicativo se deseja cancelar a reserva e a venda associada. Default: **true** | Não |
| sendEmailCustomer | boolean | Indicativo se deve enviar um e-mail para o cliente. Default: **true** | Não |
| sendEmailRequester | boolean | Indicativo se deve enviar um e-mail para o solicitante. Default: **true** | Não |
| sendEmailVisitors | boolean | Indicativo se deve enviar um e-mail para o convidado. Default: **true** | Não |

#### Response

Mesmo modelo de dados retornado em GET /room/booking/:id

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 142495 | |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

```json
{
 "isActive": false,
 "status": "cancelled",
 "bookingId": 142495,
 "saleId": 186801,
 "place": {
 "id": 4133,
 "name": "Dailys"
 },
 "customerId": 596,
 "personId": null,
 "idRecurringBooking": 447,
 "notes": null,
 "createdAt": "2023-09-19T19:03:19-03:00",
 "updatedAt": "2023-09-19T19:03:19-03:00",
 "completed": false,
 "cancellationReason": null,
 "deviceAccessReleased": false,
 "isOnlinePayment": false,
 "isBilled": false,
 "startTime": "2023-12-04T19:00:00-03:00",
 "finalTime": "2023-12-04T20:00:00-03:00",
 "visitorPassword": null,
 "internetPassword": "NJ52T2",
 "settings": {
 "temperature": 23,
 "roomPassword": "2962"
 },
 "visitors": null
}
```

- **(403) Forbidden** — 403 Forbidden

```json
{
 "message": "The booking endpoint is only available for authorized customers. To request access, contact Conexa support via chat or by sending an email to suporte@conexa.app"
}
```

- **(404) Not Found** — 404 Not Found

  Requisição do exemplo: id = 518

```json
{
 "message": "This Booking does not exist or you have no permission to access it"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

  Requisição do exemplo: id = 143184

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "BOOKING_05",
 "message": "This booking has been invoiced and cannot be cancelled"
 }
 ]
}
```

### GET /room/bookings
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/room/bookings?limit=10`

Listagem paginada de Reservas de Sala.

Os itens definidos como array podem ter múltiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Reservas de Sala contendo o mesmo modelo de dados presente em GET /room/booking/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 143063, 142600 | IDs das reservas | não |
| companyId[] | 4,5 | IDs das unidades | não |
| customerId[] | 450,216 | IDs dos clientes | não |
| roomId[] | 4140, 4141 | IDs das salas | não |
| isActive | 0 | Filtra por reservas ativas ou não ( 1 para ativas e 0 para inativas) | não |
| status | notBilled | Status da venda/cobrança da reserva. Podendo ser: billed, notBilled, billedCancelled, partiallyPaid, paid, cancelled ou deductedFromQuota | não |
| origin | managerArea | Origem da reserva. Podendo ser: managerArea, api, app, customerArea, broker | não |
| bookingDateTimeFrom | 2025-11-28T00:00:00-03:00 | Data e hora da reserva: define uma data e hora a partir de quando as reservas serão buscadas. Formato: W3C (Y-m-d\TH:i:sP) | não |
| bookingDateTimeTo | 2025-11-28T23:59:59-03:00 | Data e hora da reserva: define a data e hora até quando as reservas serão buscadas. Formato: W3C (Y-m-d\TH:i:sP) | não |
| createdAtFrom | 2025-11-27T08:00:00-03:00 | Data e hora de criação: define a data e hora a partir de quando as reservas serão buscadas. Formato: W3C (Y-m-d\TH:i:sP) | não |
| createdAtTo | 2025-11-28T12:00:00-03:00 | Data e hora de criação: define a data e hora até quando as reservas serão buscadas. Formato: W3C (Y-m-d\TH:i:sP) | não |
| limit | 10 | Quantidade de registros retornados (1 a 100) | sim |
| offset | 0 | Posição inicial da busca. Recomendação: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

  Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/room/bookings?createdAtTo=2025-11-28T12:00:00-03:00&limit=10&offset=0`

```json
{
 "data": [
 {
 "isActive": true,
 "status": "notBilled",
 "bookingId": 1,
 "saleId": 13,
 "place": {
 "id": 2106,
 "name": "Sala de Reunião 1"
 },
 "customerId": 14,
 "personId": 1,
 "idRecurringBooking": null,
 "notes": null,
 "createdAt": "2017-12-08T14:54:32-03:00",
 "updatedAt": "2017-12-08T14:56:28-03:00",
 "completed": true,
 "cancellationReason": null,
 "deviceAccessReleased": false,
 "isOnlinePayment": false,
 "isBilled": false,
 "startTime": "2017-12-08T10:30:00-03:00",
 "finalTime": "2017-12-08T13:15:00-03:00",
 "visitorPassword": null,
 "internetPassword": "WHY9Q6",
 "settings": {
 "temperature": null,
 "roomPassword": null
 },
 "visitors": null
 }
 // ... mais 4 itens omitidos (bookingId 2, 3, 4 e 216)
 ],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(200) Success - Empty results** — 200 OK

  Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/room/bookings?createdAtFrom=2025-11-28T08:00:00-03:00&createdAtTo=2025-11-28T12:00:00-03:00&limit=10`

```json
{
 "data": [],
 "pagination": {
 "limit": 10,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Query params validation error** — 400 Bad Request

  Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/room/bookings?customerId[]=Company Ltda&bookingDateTimeFrom=2025-11-28&limit=10`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "customerId",
 "messages": [
 "Index 0 must be integer"
 ]
 },
 {
 "field": "bookingDateTimeFrom",
 "messages": [
 "The format of bookingDateTimeFrom should be Y-m-d\\TH:i:sP"
 ]
 }
 ]
}
```

- **(403) Forbidden** — 403 Forbidden

  Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/room/bookings?id[]=143063, 142600&limit=10`

```json
{
 "message": "The booking endpoint is only available for authorized customers. To request access, contact Conexa support via chat or by sending an email to suporte@conexa.app"
}
```

### POST /room/booking/simulate
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/room/booking/simulate`

Simula uma reserva de sala de reunião no sistema Conexa.

#### Body:

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| customerId | integer | ID do cliente | Sim |
| roomId | integer | Id da sala | Sim |
| date | date | Data da reserva. Formato: **yyyy-MM-dd** | Sim |
| startTime | string | Horário de início da reserva. Formato: **HH:mm** | Sim |
| finalTime | string | Horário de fim da reserva, maior que o horário de início. Formato: **HH:mm** | Sim |

#### Response

| **Index** | **Type** | **Description** |
|---|---|---|
| value | decimal | Valor final da reserva, com os descontos aplicados |
| originalValue | decimal | Valor da reserva sem descontos |
| discounts | array | Lista de descontos aplicados. Vazia quando não há desconto |
| discounts[].type | string | Origem do desconto: **FIXED_ROOM** (sala fixa do cliente), **HOUR_PACKAGE** (pacote de horas) ou **CONTRACT** (desconto de contrato em salas) |
| discounts[].description | string | Descrição do desconto |
| discounts[].value | decimal | Valor abatido por este desconto |

**Body (raw)**

```json
{
 "customerId": 10004681,
 "roomId": 4947,
 "date": "2026-12-04",
 "startTime": "08:00",
 "finalTime": "10:00"
}
```

**Exemplos de resposta:**

- **(200) Success** — 200 OK

```json
{
 "value": 200,
 "originalValue": 200,
 "discounts": []
}
```

- **(200) Success - Contract Discount** — 200 OK

Requisição do exemplo: `"customerId": 512, "roomId": 2591` (demais campos iguais)

```json
{
 "value": 127.4,
 "originalValue": 130,
 "discounts": [
 {
 "type": "CONTRACT",
 "description": "Contract discount of 2% on rooms",
 "value": 2.6
 }
 ]
}
```

- **(200) Success - Package Discount** — 200 OK

Requisição do exemplo: `"customerId": 10004681, "roomId": 2591` (demais campos iguais)

```json
{
 "value": 0,
 "originalValue": 130,
 "discounts": [
 {
 "type": "HOUR_PACKAGE",
 "description": "Booking covered by hour package",
 "value": 130
 }
 ]
}
```

- **(404) Not Found** — 404 Not Found

Requisição do exemplo:

```json
{
 "customerId": 123,
 "roomId": 100,
 "date": "2026-11-20",
 "startTime": "08:00",
 "finalTime": "10:00"
}
```

```json
{
 "message": "This Room does not exist or you have no permission to access it"
}
```

- **(403) Forbidden** — 403 Forbidden

Requisição do exemplo:

```json
{
 "customerId": 512,
 "roomId": 100,
 "date": "2026-11-20",
 "startTime": "08:00",
 "finalTime": "10:00"
}
```

```json
{
 "message": "Resource not available in this version of the software"
}
```

- **(422) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

Requisição do exemplo:

```json
{
 "customerId": 512,
 "roomId": 2591,
 "date": "2026-12-02",
 "startTime": "08:00",
 "finalTime": "10:00"
}
```

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "E_UNAVAILABLE_ROOM_ALREADY_BOOKED",
 "message": "Room already booked for this time"
 }
 ]
}
```

## Conexa Coworking › Check-in

Endpoints que correspondem a Check-In no sistema Conexa.

### POST /checkin
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/checkin`

> ⚠️ Disponível apenas para Conexa Coworking

Registro de Check-In (data e hora atuais) através do ID da pessoa (`personId`) e do ID do espaço de trabalho (`workSpaceId`) no sistema Conexa.

ℹ️ É permitido realizar um Check-In retroativo, porém é necessário informar horário de Check-Out!

#### Body

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| personId | integer | ID da pessoa | Sim |
| workspaceId | integer | ID do espaço de trabalho | Sim |
| notes | string | Observações | Não |
| datetime | string | Data e hora do check-in. Formato: W3C (**Y-m-d\TH:i:sP**) | Não |
| checkoutDatetime | string | Data e hora do check-out, sendo no mesmo dia que o check-in. Formato: W3C (**Y-m-d\TH:i:sP**) | Sim, quando `datetime` é informado |

**Body (raw)**

```json
{
 "personId": 458,
 "workspaceId": 2582,
 "notes": "Check-in via integração",
 "datetime": "2024-04-23T08:01:00-03:00",
 "checkoutDatetime": "2024-04-23T13:39:48-03:00"
}
```

**Exemplos de resposta:**

- **(204) Success - Check-in data e hora atuais** — 204 No Content

Requisição do exemplo:

```json
{
 "personId": 458,
 "workspaceId": 2582,
 "notes": "Check-in via integração"
}
```

(sem corpo)

- **(204) Success - Check-in retroativo** — 204 No Content

Requisição do exemplo: `"datetime": "2024-04-18T08:00:00-03:00", "checkoutDatetime": "2024-04-18T13:39:48-03:00"` (demais campos iguais)

(sem corpo)

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo:

```json
{
 "personId": 458,
 "notes": "Check-in via integração"
}
```

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "workspaceId",
 "messages": [
 "Workspace ID cannot be blank"
 ]
 }
 ]
}
```

- **(403) Not authorized** — 403 Forbidden

Requisição do exemplo: `"datetime": "2024-04-18T08:00:00-03:00", "checkoutDatetime": "2024-04-18T13:39:48-03:00"` (demais campos iguais)

```json
{
 "message": "You are not authorized to perform this action."
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: `"datetime": "2024-04-08T13:38:00-03:00", "checkoutDatetime": "2024-04-08T13:39:48-03:00"` (demais campos iguais)

```json
{
 "message": "This Workstation does not exist or you have no permission to access it."
}
```

- **(422) Unable to process** — 422 Unprocessable Entity

Requisição do exemplo: `"datetime": "2024-04-08T13:38:00-03:00", "checkoutDatetime": "2024-04-08T13:39:48-03:00"` (demais campos iguais)

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "CHECKIN_04",
 "message": "There is already a check-in/check-out record for this Person in the space at that time"
 }
 ]
}
```

## Conexa Coworking › Check-out

Endpoints que correspondem a Check-Out, tanto em Ambiente Compartilhado quanto em Sala de Reunião, no sistema Conexa.

### POST /checkout
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/checkout`

Registro de Check-Out através do ID da pessoa (`personId`), ID do espaço de trabalho (`workSpaceId`) e da data e hora (`datetime`) no sistema Conexa. Caso não seja informado o `datetime`, será utilizado data e hora atuais.

ℹ️ É permitido realizar um Check-Out pendente, informando a data e horário de Check-Out no parâmetro `datetime`!

#### Body

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| personId | integer | ID da pessoa | Sim |
| workspaceId | integer | ID do espaço de trabalho | Sim |
| datetime | string | Data e hora do check-out. Formato: W3C (**Y-m-d\TH:i:sP**) | Não |
| notes | string | Observações | Não |

**Body (raw)**

```json
{
 "personId": 458,
 "workspaceId": 2582,
 "notes": "Check-out via integração",
 "datetime": "2024-04-25T19:00:00-03:00"
}
```

**Exemplos de resposta:**

- **(204) Success - Check-out data e hora atuais** — 204 No Content

Requisição do exemplo:

```json
{
 "personId": 458,
 "workspaceId": 2582
}
```

(sem corpo)

- **(204) Success - Check-out retroativo de um check-in** — 204 No Content

Requisição do exemplo:

```json
{
 "personId": 458,
 "workspaceId": 2582,
 "datetime": "2024-04-20T16:00:00-03:00",
 "notes": "Check-out via integração"
}
```

(sem corpo)

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo:

```json
{
 "personId": 458,
 "workspaceId": 2582,
 "datetime": "2024-04-20 16:00",
 "notes": "Check-out via integração"
}
```

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "datetime",
 "messages": [
 "The format of datetime should be Y-m-d\\TH:i:sP"
 ]
 }
 ]
}
```

- **(404) Not found check-in** — 404 Not Found

Requisição do exemplo:

```json
{
 "personId": 458,
 "workspaceId": 2582
}
```

```json
{
 "message": "This Checkin does not exist or you have no permission to access it."
}
```

### POST /room/booking/:id/checkout
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/room/booking/:id/checkout`

Registro de Check-Out de Sala através do ID da reserva (`bookingId`) no sistema Conexa.

#### Body

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| sendEmail | boolean | Flag que envia o checkout por email ao cliente e solicitante (caso exista na reserva) | Não |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 140871 | |

**Body (raw)**

```json
{
 "sendEmail": true
}
```

**Exemplos de resposta:**

- **(204) Success** — 204 No Content

Requisição do exemplo: `id` = 140918

(sem corpo)

- **(204) Success - Empty body** — 204 No Content

Requisição do exemplo: `id` = 140871, sem corpo na requisição

(sem corpo)

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `id` = 140918

```json
{
 "sendEmail": "true"
}
```

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "sendEmail",
 "messages": [
 "Send Email must be boolean"
 ]
 }
 ]
}
```

- **(404) Not Found** — 404 Not Found

Requisição do exemplo: `id` = 1409185

```json
{
 "message": "This Booking does not exist or you have no permission to access it"
}
```

- **(412) Unable to process** — 422 Unprocessable Entity (WebDAV) (RFC 4918)

Requisição do exemplo: `id` = 140918

```json
{
 "message": "It was not possible to process your request",
 "errors": [
 {
 "code": "BOOKING_01",
 "message": "This booking has already been completed"
 }
 ]
}
```

## Conexa Coworking › Customer Service

(descrição vazia)

### GET /customerService/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/customerService/:id`

Recuperação dos dados de um atendimento realizado para um cliente no sistema Conexa.

#### Response

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| customerServiceId | integer | ID do atendimento | Sim |
| type | string/null | Tipo do atendimento, como phoneCall ou faceToFaceVisit | Sim |
| requester | object | Dados do solicitante | Sim |
| requester.name | string | Nome do solicitante | Sim |
| requester.phones | array de strings/null | Telefones do solicitante | Sim |
| requester.email | string/null | E-mail do solicitante | Sim |
| requester.company | string/null | Empresa do solicitante | Sim |
| emails | array de strings/null | E-mails dos destinatários do atendimento | Sim |
| cellNumber | array de strings/null | Celulares dos destinatários | Sim |
| notes | array de objetos/null | Anotações | Sim |
| notes[].content | string | Conteúdo da anotação | Sim |
| notes[].createdAt | string/null | Data e hora da anotação | Sim |
| userId | integer | ID do usuário responsável | Sim |
| customerId | integer | ID do cliente | Sim |
| companyId | integer | ID da unidade | Sim |
| messageText | string/null | Texto do atendimento armazenado em textoMensagem | Sim |
| sentEmail | string/null | Indica se o e-mail foi enviado. Podendo ser: **yes**, **no**, **pending** ou nulo | Sim |
| hasRead | boolean | Indica leitura do atendimento | Sim |
| attachment | string/null | Link do anexo do atendimento | Sim |
| status | object/null | Status do atendimento | Não (depende de configuração do sistema) |
| status.id | integer | ID original do status | Sim |
| status.name | string | Nome do status do atendimento | Sim |
| createdAt | string/null | Data de cadastro. Formato: W3C (Y-m-d\TH:i:sP) | Sim |
| updatedAt | string/null | Data da última modificação. Formato: W3C (Y-m-d\TH:i:sP) | Sim |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 283 | ID do atendimento |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

```json
{
 "customerServiceId": 283,
 "type": "faceToFaceVisit",
 "requester": {
 "name": "Sara Olivia Raimunda Santos",
 "phones": [
 "4525853366",
 "45984960221"
 ],
 "email": "lorem_76b10b2e@ipsum.dolor",
 "company": "Levi e Augusto Publicidade e Propaganda Ltda"
 },
 "emails": [
 "lorem_93353387@ipsum.dolor"
 ],
 "cellNumber": null,
 "notes": [
 {
 "content": "Lorem ipsum curabitur magna amet dui nunc vivamus varius a commodo enim dictumst, eros integer duis maecenas mattis donec litora amet lorem erat nulla, malesuada quam pellentesque pretium nibh aliquet ipsum molestie malesuada placerat odio. ",
 "createdAt": "2026-11-12T21:02:21-03:00"
 }
 ],
 "userId": 2,
 "customerId": 216,
 "companyId": 3,
 "messageText": "Recebemos um(a) Visita Presencial de Sara Olivia Raimunda Santos. Contatos dele(a): (45) 2585-3366 / (45) 98496-0221 sara_olivia_santos@bcconsult.com.br",
 "sentEmail": "no",
 "hasRead": false,
 "attachment": "https://staging.conexa.app/index.php?r=recado/getAttachmentUrl&id=74Z%2B4c32Eq%2F5Sm6THCsW1Q1L8cx7Ab3wnXxSMDG%2F%2BMzK%2FQajmQJjkvL0137cGU%2FUnmMidOxaa6iym9FQ%2FiNtEg%3D%3D",
 "createdAt": "2026-11-12T21:01:13-03:00",
 "updatedAt": "2026-11-12T21:01:25-03:00"
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: `id` = 2821

```json
{
 "message": "This Customer Service does not exist or you have no permission to access it"
}
```

### GET /customerServices
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/customerServices`

Listagem paginada de atendimento realizado para um cliente no sistema Conexa.

Os itens definidos como array podem ter múltiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Atendimento contendo o mesmo modelo de dados presente em GET /customerService/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 282,283 | IDs dos atendimentos | não |
| userId[] | 1,2 | IDs dos usuários (funcionários) | não |
| customerId[] | 216,450 | IDs dos clientes | não |
| companyId[] | 3,4 | IDs das unidades | não |
| serviceType | phoneCall | TIpo de atendimento realizado | não |
| statusId | 1 | ID do status (depende de configuração) | não |
| status | Registrado | Nome do status (depende de configuração) | não |
| requester | Maria | Nome do solicitante | não |
| createdAtFrom | 2026-11-12T00:00:00-03:00 | Data de criação: define a data a partir de quando os atendimentos serão buscadas. Formato: W3C (Y-m-d\TH:i:sP) | não |
| createdAtTo | 2026-11-30T23:59:59-03:00 | Data de criação: define a data até quando os atendimentos serão buscadas. Formato: W3C (Y-m-d\TH:i:sP) | não |
| limit | 10 | Quantidade de registros a ser retornado (1 a 100) | não |
| offset | 0 | Posição inicial da busca. Recomendação para buscar novos dados: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/customerServices?id[]=282,283`

```json
{
 "data": [
 {
 "customerServiceId": 283,
 "type": "faceToFaceVisit",
 "requester": {
 "name": "Sara Olivia Raimunda Santos",
 "phones": [
 "4525853366",
 "45984960221"
 ],
 "email": "lorem_76b10b2e@ipsum.dolor",
 "company": "Levi e Augusto Publicidade e Propaganda Ltda"
 },
 "emails": [
 "lorem_93353387@ipsum.dolor"
 ],
 "cellNumber": null,
 "notes": [
 {
 "content": "Lorem ipsum curabitur magna amet dui nunc vivamus varius a commodo enim dictumst, eros integer duis maecenas mattis donec litora amet lorem erat nulla, malesuada quam pellentesque pretium nibh aliquet ipsum molestie malesuada placerat odio. ",
 "createdAt": "2026-11-12T21:02:21-03:00"
 }
 ],
 "userId": 2,
 "customerId": 216,
 "companyId": 3,
 "messageText": "Recebemos um(a) Visita Presencial de Sara Olivia Raimunda Santos. Contatos dele(a): (45) 2585-3366 / (45) 98496-0221 sara_olivia_santos@bcconsult.com.br",
 "sentEmail": "pending",
 "hasRead": false,
 "attachment": "https://staging.conexa.app/index.php?r=recado/getAttachmentUrl&id=ZRrP3f4WuNMHSsaY4Xm9wZy4yOz4BaYCWtBUPrQNF0ctQDqKdgAtaWEx67ERD1flRYKnAmYkjfPBszt21TGrlA%3D%3D",
 "createdAt": "2026-11-12T21:01:13-03:00",
 "updatedAt": "2026-11-12T21:01:25-03:00"
 },
 {
 "customerServiceId": 282,
 "type": "phoneCall",
 "requester": {
 "name": "UNIMED",
 "phones": null,
 "email": "lorem_fb25a816@ipsum.dolor",
 "company": null
 },
 "emails": [
 "lorem_03c9e4b2@ipsum.dolor"
 ],
 "cellNumber": null,
 "notes": null,
 "userId": 2,
 "customerId": 450,
 "companyId": 3,
 "messageText": "Recebemos um(a) Telefonema de UNIMED. Contatos dele(a):",
 "sentEmail": "yes",
 "hasRead": false,
 "attachment": null,
 "createdAt": "2025-09-19T12:37:06-03:00",
 "updatedAt": "2026-11-12T21:01:25-03:00"
 }
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/customerServices?serviceType=mail&createdAtFrom=2026-11-01T00:00:00`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "serviceType",
 "messages": [
 "Service Type is not on the list (phoneCall, faceToFaceVisit)"
 ]
 },
 {
 "field": "createdAtFrom",
 "messages": [
 "The format of createdAtFrom should be Y-m-d\\TH:i:sP"
 ]
 }
 ]
}
```

## Conexa Coworking › Correspondence

(descrição vazia)

### GET /correspondence/:id
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/correspondence/:id`

Recuperação dos dados de uma correspondência no sistema Conexa.

#### Response

| **Index** | **Type** | **Description** | **Required** |
|---|---|---|---|
| correspondenceId | integer | ID da correspondência | Sim |
| customerId | integer | ID do cliente | Sim |
| companyId | integer | ID da unidade | Sim |
| sender | string | Remetente | Sim |
| emails | string[]/null | E-mails | Sim |
| trackingCode | string/null | Código de rastreio | Sim |
| status | string/null | Status da correspondência, podendo ser: `waitingPickup`, `delivered`, `deliveredByEmail` ou `forwarded` | Sim |
| receiptDate | string/null | Data/hora de recebimento | Sim |
| deliveryDate | string/null | Data/hora de entrega | Sim |
| deliveredToEmails | string[]/null | E-mails destinatários quando a correspondência é entregue por e-mail | Sim |
| deliveredBy | object/null | Responsável pela entrega ou encaminhamento | Sim |
| deliveredBy.id | integer | ID do usuário responsável pela entrega | Sim |
| deliveredBy.name | string/null | Nome do usuário responsável pela entrega | Sim |
| deliveredToPerson | object/null | Pessoa vinculada à entrega ou que autorizou o encaminhamento | Sim |
| deliveredToPerson.id | integer | ID da pessoa vinculada | Sim |
| deliveredToPerson.name | string/null | Nome da pessoa vinculada | Sim |
| notes | string/null | Observações da correspondência | Sim |
| shippingMethod | string/null | Forma de envio, podendo ser: `motorcycleCourier`, `sedex`, `pac`, `mail` ou `others` | Sim |
| attachment | string/null | URL do anexo associado | Sim |
| mailboxes | string[]/null | Caixas postais vinculadas ao cliente | Não (depende de configuração no sistema) |
| createdAt | string/null | Data/hora de cadastro | Sim |
| updatedAt | string/null | Data/hora da última alteração | Sim |

**Path variables**

| chave | exemplo | descrição |
|---|---|---|
| id | 146 | |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

```json
{
 "correspondenceId": 146,
 "mailboxes": null,
 "status": "delivered",
 "deliveryDate": "2026-11-12T21:30:00-03:00",
 "deliveredToEmails": null,
 "deliveredBy": {
 "id": 2,
 "name": "Breno Caires"
 },
 "deliveredToPerson": {
 "id": 458,
 "name": "Benício Tomás Miguel Castro"
 },
 "createdAt": "2026-11-12T21:30:11-03:00",
 "updatedAt": "2026-11-12T21:30:11-03:00",
 "customerId": 450,
 "companyId": 3,
 "sender": "Manuel Henry Carvalho",
 "trackingCode": "AA123456789BR",
 "receiptDate": "2026-11-12T21:30:00-03:00",
 "emails": [
 "lorem_b8234624@ipsum.dolor",
 "lorem_c2213423@ipsum.dolor"
 ],
 "notes": "Entregue em mãos",
 "shippingMethod": null,
 "attachment": "https://staging.conexa.app/index.php?r=correspondencia/getAttachmentUrl&attachments=IKODqj7H%2BL%2FzjMKopU%2BzaJzwZVXU28gnsBH2zh9GMdKpmz4XEoggPNL9uqMH5RRROVzev9ppag4lA8U02bP7DFSsGgXdCqlHrQSDJnyVBkbh3P%2BfoDdBv4BUVbow%2BFriQ3pOH%2FCUEewaPjH5%2FWZb%2FgvddsW%2Fg9MDJcDKPoTJc4kT7mLa%2Bat%2FLaIpxWO0wOKi1Zp5YX4mbUCq7oHHQiGiO02UuX4PHBKzY16UgFvrhE4zWIbXhFPcCxDrq2lJPWAZ"
}
```

- **(404) Not found** — 404 Not Found

Requisição do exemplo: `id` = 1461

```json
{
 "message": "This Correspondence does not exist or you have no permission to access it"
}
```

### GET /correspondences
`https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/correspondences`

Listagem paginada de correspondências no sistema Conexa.

Os itens definidos como array podem ter múltiplos valores atribuídos separados por vírgula.

#### Response:

| **Index** | **Type** | **Description** | **Warn** |
|---|---|---|---|
| data | array | Lista de Correspondência contendo o mesmo modelo de dados presente em GET /correspondence/:id | - |
| pagination | object | Paginação | - |
| pagination.limit | integer | Quantidades de itens retornados | - |
| pagination.offset | integer | Posição inicial da busca | - |
| pagination.hasNext | boolean | Indica se existem mais registros para a próxima página | - |

**Query params**

| chave | exemplo | descrição | ativo por padrão |
|---|---|---|---|
| id[] | 136,146,143,127 | IDs das correspondências | não |
| customerId[] | 541,542 | IDs dos clientes | não |
| companyId[] | 1,2 | IDs das unidades | não |
| status | waitingPickup | Status | não |
| sender | Correios | Nome do remetente | não |
| trackingCode | AB123456789BR | Código de rastreio | não |
| shippingMethod | sedex | Forma de envio | não |
| receiptDateFrom | 2026-11-01 | Data de recebimento: define a data a partir de quando as correspondências recebidas serão buscadas. Formato: yyyy-MM-dd | não |
| receiptDateTo | 2026-11-05 | Data de recebimento: define a data até quando as correspondências recebidas serão buscadas. Formato: yyyy-MM-dd | não |
| deliveryDateFrom | 2026-11-01 | Data de entrega: define a data a partir de quando as correspondências entregues serão buscadas. Formato: yyyy-MM-dd | não |
| deliveryDateTo | 2026-11-05 | Data de entrega: define a data até quando as correspondências entregues serão buscadas. Formato: yyyy-MM-dd | não |
| limit | 20 | Quantidade de registros a ser retornado (1 a 100) | não |
| offset | 0 | Posição inicial da busca. Recomendação para buscar novos dados: offset atual + limit | não |

**Exemplos de resposta:**

- **(200) Success** — 200 OK

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/correspondences?id[]=136,146,143,127`

```json
{
 "data": [
 {
 "correspondenceId": 146,
 "mailboxes": null,
 "status": "delivered",
 "deliveryDate": "2026-11-12T21:30:00-03:00",
 "deliveredToEmails": null,
 "deliveredBy": {
 "id": 2,
 "name": "Recepção"
 },
 "deliveredToPerson": {
 "id": 458,
 "name": "Benício Tomás Miguel Castro"
 },
 "createdAt": "2026-11-12T21:30:11-03:00",
 "updatedAt": "2026-11-12T21:30:11-03:00",
 "customerId": 450,
 "companyId": 3,
 "sender": "Manuel Henry Carvalho",
 "trackingCode": "AA123456789BR",
 "receiptDate": "2026-11-12T21:30:00-03:00",
 "emails": [
 "lorem_a1a97b76@ipsum.dolor"
 ],
 "notes": "Entregue em mãos",
 "shippingMethod": null,
 "attachment": "https://staging.conexa.app/index.php?r=correspondencia/getAttachmentUrl&attachments=6S2r%2FU8JyIvYhodrYVX90oTtotxhJ%2Bf9NxHFh2cK7kTbJ%2F9w3z%2FKRLYmg%2BM2h0g4T8DVxXTfIUp8yJcC%2FcORCKuAyf%2BjE2%2FALUgvsOsVQf%2FVJ2nzEcoQBM6ThouRjU2tuFn5Rf%2B8%2FSe68aGYOmsyGGxhB3SPgg2gd9Y2z2tSBOuogzsKMNEvCx2WJSkfZWR3l7s2rFbDx3pMkocsMyTmAtMVqpRJFFx4SNzQq0%2FnJA4gfgDzcwMzWq%2F%2FPLsGX7iJ"
 }
 // ... mais 3 itens omitidos (correspondenceId 143 waitingPickup, 136 deliveredByEmail, 127 forwarded)
 ],
 "pagination": {
 "limit": 20,
 "offset": 0,
 "hasNext": false
 }
}
```

- **(400) Field validation error** — 400 Bad Request

Requisição do exemplo: `https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2/correspondences?id[]=136,146,143,127&receiptDateFrom=01/11/2026`

```json
{
 "message": "Field validation error",
 "errors": [
 {
 "field": "receiptDateFrom",
 "messages": [
 "The format of Receipt Date From is invalid"
 ]
 }
 ]
}
```

## Autenticação da coleção

Tipo: **Bearer Token** — token: `<token>` (herdado por todas as pastas e requisições, exceto quando indicado).

**Eventos da coleção:** scripts `prerequest` e `test` definidos, ambos vazios.

```js
// prerequest
""
// test
""
```

## Variáveis

| chave | valor |
|---|---|
| baseUrl | https://YOUR_SUBDOMAIN.conexa.app/index.php/api/v2 |
| accessToken | `<token>` |
