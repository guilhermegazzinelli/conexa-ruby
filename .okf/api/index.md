# API

The upstream contract the gem is supposed to honour, and the document that
defines it. When the gem and this area disagree, this area has been right every
time.

* [Conexa API v2](conexa-api-v2.md) - the service: subdomain, Bearer token, envelope and casing conventions.
* [Vendored API v2 reference](api-v2-reference.md) - `docs/api-v2-reference.md`, the Markdown extraction (95 operations, 2026-12-19) the contract specs read, its limits, and how to refresh it.
* [Vendored Postman collection](postman-collection.md) - `docs/postman-collection.json` (83 operations, 2026-08-13). **Superseded**, kept as history.

# Operations with non-obvious semantics

* [Contract create and end](contract-lifecycle.md) - the conditional `dueDay` rule, atomic create-and-settle, and the "end" endpoint that also amends and reopens.
* [Charge settlement](charge-settlement.md) - a money-moving write whose documented success response is an empty `204`.
