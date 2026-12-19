---
type: Service
title: Conexa API v2
description: The upstream REST API this gem wraps — a per-tenant subdomain, a Bearer application token, and 95 documented operations (2026-12-19).
resource: https://{tenant}.conexa.app/index.php/api/v2
tags: [api-contract, http]
timestamp: 2026-12-19T12:00:00Z
---

# Overview

Conexa is a Brazilian coworking / recurring-billing platform. Each customer gets
a tenant subdomain, and the v2 REST API lives at a fixed suffix under it:

```
https://{tenant}.conexa.app/index.php/api/v2
```

The `/index.php` segment is not incidental — it is hard-coded in
`Conexa.api_endpoint` and is part of every real URL.

# Conventions

| Aspect | Convention |
|--------|-----------|
| Auth | `Authorization: Bearer <application token>`, created in Conexa under **Config > Integrações > API / Token**. No refresh flow. |
| Casing | camelCase throughout, request and response (`customerId`, `dueDate`). |
| Envelope | `{"data": …}`, plus `{"pagination": {limit, offset, hasNext}}` on list endpoints. |
| Singular/plural | Read-one and write endpoints are singular (`/charge/:id`); list endpoints are plural (`/charges`) — but the plural is the **English** plural, not `+s`. `/companies`, not `/companys`. |
| Actions | Since the 2026-12 documentation, `/resource/:id/action`: `PATCH /contract/:id/end`, `PATCH /charge/:id/settle`, `PATCH /bill/:id/settle`, `GET /charge/:id/pix`. They were `/resource/action/:id` before (`/charge/settle/:id`). The verb varies: `PATCH` for state changes, `POST` for `signature/request`, `payWithCreditCard` and `booking/simulate`. |
| Errors | Two shapes — see [Error model](../architecture/error-model.md). |

## Verified against the live tenant, 2026-08-12

A read-only probe (36 documented GETs, no writes) settled several things the
0.2.0 work had only inferred from the collection:

| Question | Answer |
|----------|--------|
| Envelope on every list endpoint | `{data, pagination: {hasNext, limit, offset}}`, uniform — no exceptions found |
| Does any list answer with a **top-level array**? | **No.** The gem handles that shape defensively; it was a hypothesis, never observed |
| `/companys` vs `/companies` | **Both route.** The API is not permissive in general (`/companyzzz` 404s), so this is a real alias |
| `/accounts`, `/suppliers`, `/serviceCategories` | Exist and return data, despite being absent from the collection |
| `/creditCard` reads | **Do not exist.** Only `POST /creditCard` is real |
| Error shapes | `400 {message, errors:[{field, messages}]}` and `404 {message}`, exactly as documented |

Still unverified, because answering it requires a write: whether a successful
write ever answers `200 {}` rather than `204` with no body. The gem handles both.

**Rate limit: 60 requests per minute** (`x-rate-limit-limit`). A 429 raises `Conexa::RateLimitError` since 0.3.0 — see [Error model](../architecture/error-model.md). List endpoints
return full objects, so fetch the index and join locally rather than issuing a
`GET /resource/:id` per row.

## Behaviours that are not in the reference tables

- **Successful writes may answer `200` with an empty body.** Confirmed on
  `PATCH /charge/settle/:id` and `PATCH /contract/end/:id` (the pre-2026-12 paths; the
  current ones are `/charge/:id/settle` and `/contract/:id/end`, not yet checked live). The operation
  completes server-side; only the body is empty. This breaks the gem — see
  [empty response body raises NoMethodError](../defects/empty-body-nomethoderror.md).
- **`page` is validated and then ignored** on list endpoints, which always answer
  `offset: 0` (the gem rejects `page`/`size` outright since 0.3.0). See
  [page is accepted and silently ignored](../defects/page-param-silently-ignored.md).
- **`PATCH /contract/:id/end` is not only a terminator** — it also amends an
  existing end date, and a future date on a closed contract reopens it. See
  [Contract lifecycle](contract-lifecycle.md).

The authoritative field-level reference is
[the vendored Markdown reference](api-v2-reference.md) (2026-12-19). The earlier
[Postman collection export](postman-collection.md) is superseded.

# Citations

[1] [Conexa API v2 public documentation](https://documenter.getpostman.com/view/25182821/2s93RZMpcB)
[2] Behaviours verified against a production tenant, 2026-08-07 — [issue #20](https://github.com/guilhermegazzinelli/conexa-ruby/issues/20).
