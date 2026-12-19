---
type: Runbook
title: Validating against the live API
description: How to check a claim about the API without a test tenant — read-only probing, what the collection can and cannot settle, and the endpoints that are never touched.
tags: [api-contract, testing, auth]
timestamp: 2026-12-19T12:00:00Z
---

# Overview

There is no test tenant. Every claim about API behaviour is therefore either
verified against production, read-only, or it is a hypothesis — and this project
has shipped hypotheses as facts twice:

- `Company.all` was reported as unable to work against a live tenant. The API
  routes both `/companys` and `/companies`.
- `Request#run` grew handling for a top-level array response. No list endpoint
  has ever returned one.

Both were inferred from [the collection](../api/postman-collection.md) and stated
as observed. The habit worth keeping is narrow: **the collection settles verbs
and paths; only the API settles fields and behaviour.**

# The read-only probe

`claude_scripts/probe_api_shapes/` walks every documented read and reports
**shape only** — status, whether the body is empty, top-level type, key names,
counts. Never values, so its output is safe to paste into an issue.

```bash
CONEXA_API_HOST=https://yourtenant.conexa.app \
CONEXA_API_TOKEN=... \
ruby claude_scripts/probe_api_shapes/probe.rb
```

Three layers keep it safe, deliberately redundant because it talks to production:
[read-only mode](../architecture/read-only-mode.md) is on, only `GET` requests are
constructed, and no money-moving endpoint appears in its list. The API allows 60
requests per minute; the script waits between calls.

For one-off questions on the Checkbits tenant, the `ckbt-conexa` skill already
holds the key and answers `conexa.py raw "/rota"` without exporting anything.

# What is off limits

Never probed, in any mode (paths as of 2026-12): `PATCH /charge/:id/settle`,
`PATCH /bill/:id/settle`, `POST /charge/:id/payWithCreditCard`,
`PATCH /contract/:id/end`, `PATCH /recurringSale/:id/end`, `POST /room/booking/:id/checkout`, and every
`DELETE`. Settling moves money and can issue an NF-e.

With one exception for the four moved action paths, described under "Pending live
checks" below, because their only open question is the route, not the behaviour.

A write mode was designed and dropped. It would have used a sentinel id that does
not exist — the API distinguishes "route does not exist" from "resource does not
exist", so the verb fixes could have been confirmed without performing anything —
and it was still not worth breaking the read-only rule for the one question it
would have answered.

# Reading the errors

The API's 404s say three different things, and telling them apart is most of the
diagnostic value:

| Message | Means |
|---------|-------|
| `Unable to resolve the request "api/v2/..."` | the route does not exist |
| `The system is unable to find the requested action "view"` | the controller exists, that action does not |
| `This X does not exist or you have no permission to access it` | resource-level, or permissions |

Only the third is about your account. That distinction is what settled whether
[`CreditCard` reads exist](../architecture/resource-catalog.md) — they do not —
rather than being switched off for one tenant.

Enums are discoverable the same way: a `400` on an unrecognised filter value names
the accepted set, so `status=pending` answers with the real list instead of
requiring a guess. That is how
[the status predicates](../defects/status-predicates-read-fields-that-do-not-exist.md)
were finally pinned down.

# What has been settled so far

| Question | Answer | When |
|----------|--------|------|
| List envelope | `{data, pagination: {hasNext, limit, offset}}`, uniform | 2026-08-12 |
| Any top-level array response? | No | 2026-08-12 |
| `page` honoured? | Validated, then ignored — always offset 0 | 2026-08-07 |
| `/companys` vs `/companies` | Both route | 2026-08-12 |
| `/creditCard` reads | Do not exist | 2026-08-12 |
| `Contract` open/closed | `isActive`; there is no `status` field | 2026-08-13 |
| `Charge.status` values | `unpaid`, `paid`, `cancelled`, `negotiated`, +5 | 2026-08-13 |

Still open, because answering it requires a write: whether a successful write ever
answers `200 {}` rather than `204` with no body. The gem handles both.

# Pending live checks for 0.3.0

0.3.0 was written against [the vendored reference](../api/api-v2-reference.md)
(2026-12-19) and stubbed HTTP. **None of the following has been run against a
tenant.** The maintainer is to provide a token later; until then the CHANGELOG
marks these as not validated.

## The four action paths that moved

| Method | New path | Old path |
|--------|----------|----------|
| `Charge#pix` | `GET /charge/:id/pix` | `GET /charge/pix/:id` |
| `Charge#settle` | `PATCH /charge/:id/settle` | `PATCH /charge/settle/:id` |
| `Contract#set_end_date` | `PATCH /contract/:id/end` | `PATCH /contract/end/:id` |
| `RecurringSale#end_recurring_sale` | `PATCH /recurringSale/:id/end` | `PATCH /recurringSale/end/:id` |

The gem has no fallback, so a tenant still answering only the old path gives `404`.

Safe method, in order:

1. **`GET /charge/:id/pix`** with a real charge id. It is a read, so it is safe.
2. **The three `PATCH`es with a nonexistent id (`0`)**, never a real one. The API
   distinguishes "route does not exist" from "resource does not exist" (see
   [Reading the errors](#reading-the-errors)): `This X does not exist or you have no
   permission…` means the route exists and nothing was processed; `Unable to
   resolve the request` means the route is wrong. Nothing is performed in either case.
   Do this with a transport call (`Conexa::Request`), not `Charge.settle(0)`, which
   calls `find` first and answers `NotFound` without reaching the route.

## New read endpoints

Plain `GET`s, safe to probe read-only; check status, envelope and key names only:

- `/room/:id`, `/rooms`
- `/customerService/:id`, `/customerServices`
- `/correspondence/:id`, `/correspondences`
- `/account/:id/movements`
- `/extraField/:id`, `/extraFields`

For each, confirm that `pagination` is `{hasNext, limit, offset}`, that the primary
key is the one the gem assumes (`room_id`, `customer_service_id`,
`correspondence_id`, and `id` for extra fields), and that the array filters work
with the bracket key (`companyId[]=3,4`). Also check the response renames the gem
now reads defensively: `serviceCategoryId`, `isCompanyPartner`, `municipalBenefit`,
the `product` object on `GET /sale`, and `place` on room bookings.

## New writes (no safe probe)

`POST /potentialCustomer`, `POST`/`PATCH`/`DELETE` on `/extraField`,
`POST /costCenter`, `PATCH /bill/:id`, `PATCH /bill/:id/settle`,
`POST /contract/:id/signature/request`, `POST /room/booking/simulate` and
`POST /charge/:id/payWithCreditCard` can only be checked by performing them.
`simulate` is the one harmless write; the others need a disposable record, and
`payWithCreditCard` is documented as under development by Conexa itself.

# Citations


[1] `claude_scripts/probe_api_shapes/README.md`.
[2] Probes run read-only against the Checkbits production tenant, 2026-08-12 and 2026-08-13.
