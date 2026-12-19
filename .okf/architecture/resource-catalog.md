---
type: Reference
title: Resource catalogue — gem classes vs documented endpoints
description: Every Model subclass, the URL it emits, and whether the vendored API reference documents it — the audit table that surfaced the URL and verb defects, now enforced in CI.
tags: [api-contract, http]
timestamp: 2026-12-19T12:00:00Z
---

# Overview

26 classes inherit from `Conexa::Model`. Because URLs are
[derived from the class name](request-pipeline.md), the only way to know whether
a resource is correct is to compare what it emits against
[the vendored API reference](../api/api-v2-reference.md).

This table is that comparison, **generated against `docs/api-v2-reference.md`,
2026-12-19** (gem 0.3.0, unreleased). It is no longer a manual exercise:
`spec/contract/api_contract_spec.rb` performs the same sweep on every CI run and
fails on a mismatch — see
[stubbed specs hide contract drift](../decisions/stubbed-specs-hide-contract-drift.md).
The rows marked "live-verified" were checked against a tenant in 2026-08 (the
earlier collection); nothing new in this table has been checked live yet — see
[Validating against the live API](../operations/validating-against-the-api.md).

# Schema

`ok` = the reference documents that exact path and verb.

| Class | Emits | Documented? |
|-------|-------|-------------|
| `Account` | `GET /accounts` | not documented, **verified to exist** (2026-08-12) |
| `Account` | `GET /account/:id` | ok |
| `Bill` | `GET /bills`, `GET /bill/:id` | ok |
| `BillCategory` | `GET /billCategories`, `GET /billCategory/:id` | ok |
| `BillSubcategory` | `GET /billSubcategories`, `GET /billSubcategory/:id` | ok |
| `Charge` | `GET /charges`, `GET /charge/:id` | ok |
| `Company` | `GET /companies`, `GET /company/:id` | ok |
| `Contract` | `GET /contracts`, `GET /contract/:id` | ok |
| `Correspondence` | `GET /correspondences`, `GET /correspondence/:id` | ok, **new in 0.3.0**, read-only |
| `CostCenter` | `GET /costCenters`, `GET /costCenter/:id`; `POST /costCenter` | ok |
| `CreditCard` | `GET /creditCard`, `GET /creditCard/:id` | **verified NOT to exist** (2026-08-12) — see below |
| `Customer` | `GET /customers`, `GET /customer/:id` | ok |
| `CustomerService` | `GET /customerServices`, `GET /customerService/:id` | ok, **new in 0.3.0**, read-only |
| `ExtraField` | `GET /extraFields`, `GET /extraField/:id`; `POST /extraField`, `PATCH`/`DELETE /extraField/:id` | ok, **new in 0.3.0**, full CRUD |
| `InvoicingMethod` | `GET /invoicingMethods`, `GET /invoicingMethod/:id` | ok |
| `PaymentMethod` | `GET /paymentMethods`, `GET /paymentMethod/:id` | ok |
| `Person` | `GET /persons`, `GET /person/:id` | ok |
| `Plan` | `GET /plans`, `GET /plan/:id` | ok |
| `PotentialCustomer` | `POST /potentialCustomer` | ok, **new in 0.3.0**, create only (no read endpoint) |
| `Product` | `GET /products`, `GET /product/:id` | ok |
| `ReceivingMethod` | `GET /receivingMethods`, `GET /receivingMethod/:id` | ok |
| `RecurringSale` | `GET /recurringSales`, `GET /recurringSale/:id` | ok |
| `Room` | `GET /rooms`, `GET /room/:id` | ok, **new in 0.3.0**, read-only |
| `RoomBooking` | `GET /room/bookings`, `GET /room/booking/:id` | ok |
| `Sale` | `GET /sales`, `GET /sale/:id` | ok |
| `ServiceCategory` | `GET /serviceCategories`, `GET /serviceCategory/:id` | not documented, **verified to exist** (2026-08-12) |
| `Supplier` | `GET /suppliers`, `GET /supplier/:id` | not documented, **verified to exist** (2026-08-12) |

`Company` emitted `/companys` and now emits the documented `/companies` — but the
live API [routes both](../defects/wrong-url-for-company-list.md), so this was an
inconsistency, not the 404 it was first reported as. Resources with irregular
English plurals override anyway; `RoomBooking`, `Account`, `ServiceCategory`,
`RecurringSale` and now `Company` do.

**`CreditCard` reads do not exist.** Verified 2026-08-12: `GET /creditCard` answers
`404 Unable to resolve the request` and `GET /creditCard/:id` answers `404 unable
to find the requested action "view"`. The collection documents only
`POST /creditCard`, and the API agrees. `CreditCard` is therefore **write-only** in 0.2.0: `all`/`find`/`find_by` and
their aliases raise `Conexa::RequestError` explaining that the API has no read,
and `#create` skips the re-fetch `Model#create` normally does. `#save`/`#destroy`
are left alone — undocumented and, unlike the reads, *unverified*, because
probing them means writing.

**Create-only and read-only classes (0.3.0).** `PotentialCustomer` has no read
endpoint, so `find`/`all`/`where`/`find_by*`/`destroy`/`save`/`fetch` raise
`Conexa::RequestError`; the contract spec lists it in `CREATE_ONLY` and covers its
`POST` through the ACTIONS table. `Room`, `CustomerService` and `Correspondence`
are the opposite: reads only, and `create`/`save`/`destroy` raise
`RequestError` ("… é somente leitura …") before any request. Primary keys are
`room_id`, `customer_service_id` and `correspondence_id`; `ExtraField` uses `id`.

The "not documented" rows are **not** bugs — the collection is incomplete for
several read endpoints. As of 2026-08-12 they are no longer merely assumed: a
read-only probe against the production tenant confirmed `/accounts`,
`/suppliers` and `/serviceCategories` return real data, and that `/creditCard`
does not. They stay on the contract spec's explicit allowlist, which is what makes
a **new** undocumented path fail instead of slipping through.

`OrderCommon` was in this table until 0.2.0, targeting `/order/:id` and
`/order/:id/refund`. **API v2 documents no `/order` endpoint at all**, which is
why it went — not because it was broken: unlike
[the JWT auth classes removed alongside it](../defects/dead-legacy-token-manager.md),
it executed and issued a real `DELETE`.

# Action endpoints

Beyond CRUD, these methods build their own path *and* pick their own verb. This
is where the verb defects lived; the ACTIONS table in
`spec/contract/api_contract_spec.rb` mirrors this list and fails if a new
hand-written endpoint is added without a row.

Since 0.3.0 the four moved actions use the 2026-12 shape `/resource/:id/action`
(it was `/resource/action/:id`). The gem has no fallback to the old path.

| Method | Emits | Documented |
|--------|-------|------------|
| `Charge#settle` | `PATCH /charge/:id/settle` | ok (moved in 2026-12; was `/charge/settle/:id`) |
| `Contract#set_end_date` (`end_contract`) | `PATCH /contract/:id/end` | ok (moved in 2026-12) |
| `RecurringSale#end_recurring_sale` | `PATCH /recurringSale/:id/end` | ok (moved in 2026-12) |
| `Charge#pix` | `GET /charge/:id/pix` | ok (moved in 2026-12) |
| `Charge#pay_with_credit_card` | `POST /charge/:id/payWithCreditCard` | ok, **experimental** ("Em Desenvolvimento") |
| `Contract#request_signature` | `POST /contract/:id/signature/request` | ok |
| `Bill#settle` | `PATCH /bill/:id/settle` | ok |
| `Account.movements` | `GET /account/:id/movements` | ok |
| `RoomBooking.simulate` | `POST /room/booking/simulate` | ok |
| `RoomBooking#cancel` | `PATCH /room/booking/:id/cancel` | ok |
| `RoomBooking#checkout` | `POST /room/booking/:id/checkout` | ok |
| `RoomBooking.checkin` / `.standalone_checkout` | `POST /checkin`, `POST /checkout` | ok |
| `CreditCard#create`, `PotentialCustomer#create` | `POST /creditCard`, `POST /potentialCustomer` | ok; skip the re-fetch (no read endpoint) |

`Bill#save` and `ExtraField#save` use the generic `PATCH /resource/:id`.
`Charge#cancel` and `Charge#send_email` (`POST /charge/cancel/:id`,
`POST /charge/sendEmail/:id`, undocumented and verified absent) were **removed in
0.3.0**.

See [wrong HTTP verb on action endpoints](../defects/wrong-verb-on-action-endpoints.md).

# Regenerating

Only needed after refreshing the collection; the contract spec covers day-to-day
drift.

```bash
bundle exec rspec spec/contract/api_contract_spec.rb
```

# Citations

[1] Generated from `lib/conexa/resources/*.rb` (0.3.0, unreleased) against `docs/api-v2-reference.md`, 2026-12-19. The previous edition was generated against v0.2.0 and `docs/postman-collection.json`, 2026-08-11.
