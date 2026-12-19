# Migrando para a conexa 0.3.0

Este guia cobre o que muda ao sair da 0.2.x. Para a lista completa de novidades, veja o [CHANGELOG](../CHANGELOG.md).

> **Aviso sobre validação.** A 0.3.0 foi escrita contra `docs/api-v2-reference.md` (extração da documentação publicada do Conexa, de 19/12/2026) e testada com HTTP simulado. Ainda não foi executada contra um tenant real. Os quatro caminhos de ação que mudaram (seção 3) e todos os endpoints novos estão nessa situação.

## Resumo

| Mudança | Precisa alterar código? |
|---------|-------------------------|
| `page`/`size` removidos | Sim, se você ainda os usa |
| `Charge#cancel` e `Charge#send_email` removidos | Sim, se você os chama |
| Ações movidas para `/recurso/:id/acao` | Não |
| Campos renomeados na API | Não agora; o leitor antigo avisa e some na 0.4.0 |
| `RateLimitError` novo | Só se você captura `ResponseError` antes dele |

## 1. Paginação: `page`/`size` foram removidos

Antes (0.2.x, convertido com aviso):

```ruby
Conexa::Contract.all(page: 3, size: 10)
Conexa::Customer.find_by({ status: "active" }, 3, 5)   # argumentos posicionais (page, size)
```

Depois (0.3.0):

```ruby
Conexa::Contract.all(limit: 10, offset: 20)
Conexa::Customer.find_by({ status: "active", limit: 5, offset: 10 })
```

Fórmula: `limit: size, offset: (page - 1) * size`.

Passar `page:` ou `size:` (chave símbolo ou string), ou argumentos posicionais extras, agora levanta `Conexa::ParamError` **antes de qualquer requisição**, com `parameter_name` igual a `"page"` ou `"size"` e `type` igual a `"removed"`. A mensagem traz a fórmula acima. A API v2 valida `page` e depois o ignora, então o formato antigo sempre devolveu a primeira página.

Para percorrer todas as páginas use `next_page`:

```ruby
result = Conexa::Customer.all(limit: 100)
loop do
  result.data.each { |customer| process(customer) }
  break unless result.has_next?
  result = result.next_page
end
```

Se você chamava `Model.extract_page_size_or_params` diretamente (uso interno), o método agora é `Model.extract_pagination_params(**params)` e só entende `limit`/`offset`.

## 2. `Charge#cancel` e `Charge#send_email` foram removidos

Antes:

```ruby
Conexa::Charge.cancel(789)
charge.send_email
```

Depois: não há substituto. Os dois chamavam `POST /charge/cancel/:id` e `POST /charge/sendEmail/:id`, rotas que a API não documenta e que não existem, então só podiam falhar. Agora chamar qualquer um dos quatro (`#cancel`, `.cancel`, `#send_email`, `.send_email`) levanta `NoMethodError`. Remova as chamadas. `RoomBooking#cancel` continua igual.

## 3. Caminhos das ações movidos (sem mudança de código)

A documentação de 2026-12 lista as ações como `/recurso/:id/acao`:

| Método do gem | Antes | Agora |
|---------------|-------|-------|
| `Contract#end_contract` / `.set_end_date` | `PATCH /contract/end/:id` | `PATCH /contract/:id/end` |
| `RecurringSale#end_recurring_sale` | `PATCH /recurringSale/end/:id` | `PATCH /recurringSale/:id/end` |
| `Charge#settle` | `PATCH /charge/settle/:id` | `PATCH /charge/:id/settle` |
| `Charge#pix` | `GET /charge/pix/:id` | `GET /charge/:id/pix` |

Nomes e argumentos dos métodos não mudaram: **seu código continua igual**.

Atenção: o gem **não** tenta o caminho antigo se o novo falhar. Se o seu tenant ainda responde só no caminho antigo, essas quatro chamadas devolvem `404` (`Conexa::NotFound`) antes de qualquer processamento. A razão é deliberada: uma segunda tentativa dobraria o tráfego contra o limite de 60 requisições por minuto. Esses quatro caminhos **não foram validados contra um tenant real**. Se você receber `404` em uma delas ao atualizar, abra uma issue com a mensagem exata (`Unable to resolve the request` indica rota inexistente).

## 4. Campos renomeados na API

A API passou a enviar alguns campos com outro nome. A 0.3.0 traz leitores que aceitam os dois. Eles checam a presença da chave, então `false` continua sendo uma resposta válida. Os nomes antigos funcionam, avisam uma vez por processo e **serão removidos na 0.4.0**.

| Use agora | Deprecado (0.4.0) | Observação |
|-----------|-------------------|------------|
| `Product#service_category_id` | `Product#category_id` | API: `serviceCategoryId`, com fallback para `categoryId` |
| `Person#is_company_partner` | `Person#is_company_pertner` | API: `isCompanyPartner`, com fallback para a grafia antiga `isCompanyPertner` |
| `ServiceCategory#municipal_benefit` (`code`, `type`, `value`) | `ServiceCategory#municipal_benefit_code` | `type`: `none`, `fixed` ou `percent` |
| `Sale#product_id` | n/a | `GET /sale` agora devolve o objeto `product`; o leitor usa `productId` se existir, senão `product.id` |
| `RoomBooking#room_id` | n/a | usa `roomId` se existir, senão `place.id` |

Não existem aliases camelCase para esses campos: `sale.productId` é `nil` num `GET /sale` de 2026-12. Use `sale.product_id`.

`Customer.create` também mudou: se `address.country` vier com duas letras (`"BR"`), o gem o reescreve para `address.country_code` (maiúsculo) e avisa uma vez. Nomes como `"United States"` não são tocados, um `country_code` explícito prevalece, o `PATCH` nunca é reescrito (continua usando `address.country`) e o hash que você passou não é alterado. A reescrita some na 0.4.0: passe `country_code` direto.

Antes:

```ruby
Conexa::Customer.create(name: "Ana", address: { country: "BR", city: "São Paulo" })
```

Depois:

```ruby
Conexa::Customer.create(name: "Ana", address: { country_code: "BR", city: "São Paulo" })
```

## 5. `RateLimitError` e a ordem dos `rescue`

Uma resposta HTTP 429 (em qualquer verbo) agora levanta `Conexa::RateLimitError`, subclasse de `Conexa::ResponseError`. Ela expõe `#limit`, `#remaining` e `#retry_after` (Integer ou `nil`), lidos de `X-Rate-Limit-Limit`, `X-Rate-Limit-Remaining` e `X-Rate-Limit-Reset` (segundos).

Como herda de `ResponseError`, **capture `RateLimitError` primeiro**. Se `rescue Conexa::ResponseError` vier antes, ele pega o 429 e o `rescue` específico nunca roda.

Antes:

```ruby
begin
  Conexa::Charge.find(1)
rescue Conexa::ResponseError => e
  # um 429 caía aqui, indistinguível de qualquer outro erro HTTP
end
```

Depois:

```ruby
begin
  Conexa::Charge.find(1)
rescue Conexa::RateLimitError => e
  sleep(e.retry_after || 60)
  retry
rescue Conexa::ResponseError => e
  # os demais erros HTTP
end
```

O gem **não** tenta de novo nem espera: o `retry` acima é seu. Um 429 em uma escrita significa que a escrita não foi feita, mas confira antes de repetir operações que movem dinheiro (`Charge#settle`, `Bill#settle`).

## Checklist

1. Procure `page:`, `size:` e chamadas posicionais `find_by(params, page, size)` e converta para `limit`/`offset`.
2. Procure `.cancel` e `.send_email` em `Charge` e remova.
3. Rode o código de ações (`settle`, `pix`, encerrar contrato e venda recorrente) em um ambiente seguro e confirme que não há `404`.
4. Troque os leitores deprecados da seção 4 antes da 0.4.0.
5. Coloque `rescue Conexa::RateLimitError` antes de `rescue Conexa::ResponseError`.
