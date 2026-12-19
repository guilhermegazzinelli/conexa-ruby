---
type: Reference
title: Vendored API v2 reference (Markdown extraction)
description: docs/api-v2-reference.md is a Markdown extraction of Conexa's published API v2 documentation, 95 operations, taken 2026-12-19. It is the reference of record that the contract specs read.
resource: file://docs/api-v2-reference.md
tags: [api-contract, testing]
timestamp: 2026-12-19T12:00:00Z
---

# Overview

`docs/api-v2-reference.md` is the reference of record for this repo since 0.3.0.
It replaces [the vendored Postman collection](postman-collection.md), which stays
in the repo as history and which nothing reads any more.

| | |
|---|---|
| Source | Conexa's published Postman collection, id `2s93RZMpcB` ("API v2 Conexa", published 2024-03-12) |
| Extracted | 2026-12-19, supplied by the maintainer |
| Operations | **95** (the JSON collection of 2026-08-13 had 83) |
| Language | the original Portuguese, kept as is |

The extraction was **not** produced by this repo. The sandbox used for the 0.3.0
work could not reach Postman, so a fresh export was impossible and the
maintainer provided the Markdown.

What changed against the 2026-08-13 collection: the action endpoints moved from
`/resource/action/:id` to `/resource/:id/action` (see
[Charge settlement](charge-settlement.md) and
[Contract lifecycle](contract-lifecycle.md)), and 12 operations were added: `GET /account/:id/movements`, the read pairs for
`/room`, `/customerService` and `/correspondence` (6), `PATCH /bill/:id`,
`PATCH /bill/:id/settle`, `POST /charge/:id/payWithCreditCard`, `POST /costCenter`
and `POST /room/booking/simulate`. `/extraField` and `/potentialCustomer` were
already in the 2026-08-13 collection.

# How the gem's specs read it

`spec/support/api_reference.rb` (`ApiReference`) replaced `PostmanCollection` in
`spec/contract/api_contract_spec.rb` and in the status-predicate specs. It relies
on the format the extraction produces:

- every operation is a `### VERB /path` heading (a title suffix after the path is ignored);
- response examples are bullets `- **(name)** — 2xx Status`, optionally followed by a
  "Requisição do exemplo" block and then the response JSON;
- JSON blocks may carry `//` and `/* */` comments, which the parser strips.

It exposes `documented?(verb, path)`, `response_fields(verb, path)` and
`methods_for(path)`. `operations` raises if the file yields nothing, so a format
change fails loudly instead of letting the contract spec pass over an empty set.

`response_fields` is a **union across all success examples**, never an exact set,
for the same reason as before: documentation under-documents responses.

# Known limits

- **Lossy extraction.** HTTP response headers and cookies were left out. Examples
  that are nearly identical to the main body show only the fields that change. Some
  examples keep a name and a status code that disagree in the source (a "(422)"
  example saved as 200 OK); the extraction kept them as they were.
- **Truncated arrays.** Long arrays in response examples show the first item plus a
  comment saying how many were omitted. A field that appears only in a later item is invisible.
  Base64 images (the Pix QR code) are cut.
- **Under-documented responses.** As before, the live API returns fields no
  documentation shows (`isActive` on `GET /contract/:id`), and the documentation
  has typos and gaps (for example the `/extraFields` example still shows the old
  pagination fields while its table says `limit`/`offset`/`hasNext`;
  `requireDigitalCertificate` is in the signature example body but not its table).
- **The documentation is not the API.** Nothing in 0.3.0 that rests only on this file
  has been checked against a live tenant. See
  [Validating against the live API](../operations/validating-against-the-api.md).

# Refreshing it

1. **Ask for a new extraction** from whoever has Postman access, in the same
   format (that is how this one arrived), or
2. **export the collection natively** from Postman (Collection v2.1), then convert
   it to the same Markdown layout. The native export carries descriptions in
   Markdown and `url` as a Hash or String depending on the export date; see the
   [older page](postman-collection.md#refreshing-it).

The documenter endpoint used for the 2026-08 fallback renders HTML and is not a
good source for this layout.

After a refresh, run `bundle exec rspec spec/contract`, prune the `UNDOCUMENTED`
allowlist for paths that are now documented, and regenerate the
[resource catalogue](../architecture/resource-catalog.md).

# Citations

[1] `docs/api-v2-reference.md`, header and "Notas da extração".
[2] `spec/support/api_reference.rb`.
[3] [Conexa API v2 public documentation](https://documenter.getpostman.com/view/25182821/2s93RZMpcB)
