---
type: Component
title: Error model
description: The exception taxonomy raised by Request#run, and how the API's two different error shapes land in it.
tags: [errors, http]
timestamp: 2026-12-19T12:00:00Z
---

# Overview

All error classification happens in one place — the `rescue` chain of
`Request#run` (`lib/conexa/request.rb`). Resource classes never raise on their
own.

# Schema

| Class | Raised when | Carries |
|-------|-------------|---------|
| `Conexa::ConexaError` | — | base class for everything below |
| `Conexa::NotFound` | HTTP 404 with a decodable body | the parsed response, request params |
| `Conexa::ResponseError` | any other HTTP error **with** a `message` key; also any undecodable error body | request params, the RestClient error, a composed message |
| `Conexa::RateLimitError` | HTTP **429** on any verb (since 0.3.0); subclass of `ResponseError` | `#limit`, `#remaining`, `#retry_after` (Integer or nil, from `X-Rate-Limit-Limit`, `-Remaining`, `-Reset`) |
| `Conexa::ValidationError` | an HTTP error body **without** a `message` key | a list of `ParamError` built from `response['message']` |
| `Conexa::ConnectionError` | failures to *reach* the API: `SocketError`, `RestClient::ServerBrokeConnection`, `RestClient::SSLCertificateNotVerified`, `RestClient::Exceptions::Timeout` | the underlying error |
| `Conexa::RequestError` | client-side guard failures, before anything is sent: blank id, bad `limit`/`offset`, create-only and read-only resources called on an unsupported method, a path that will not parse as a URL | — |
| `Conexa::ReadOnlyError` | a mutating verb while [read-only mode](read-only-mode.md) is on | — |
| `Conexa::MissingCredentialsError` | nothing, since 0.2.0 — kept for compatibility after the JWT auth path was removed | — |

## Rate limiting (0.3.0)

The API allows 60 requests per minute. A 429 raises `Conexa::RateLimitError` from
the same `rescue` chain, ahead of the generic `ResponseError` branch. The message
includes `Rate limit exceeded!`. Because the class **inherits** from
`ResponseError`, a caller must rescue it first: `rescue ResponseError` above
`rescue RateLimitError` swallows it. The gem does not retry, sleep or throttle: a
retry against a 60/min limit is a decision for the caller (an opt-in retry is a
possible future issue). A 429 on a write means the write was not performed.

`ValidationError` is effectively unreachable against the real contract: all 161
error responses in [the 2026-08 collection](../api/postman-collection.md) carry a
`message`, and this branch only fires without one. Until 0.2.0 it also rendered as
the bare string `"Conexa::ValidationError"` and its `#to_h` raised — it now
reports what actually arrived. Treat reaching it as a sign the API returned
something undocumented.

The exception message itself is `message` plus the normalised errors, e.g.
`422 … => It was not possible to process your request — CHARGE_11: Only open
charges can be settled.` It used to append a dangling `"=> Erros: "` to the 75
responses with no `errors` array, and dump Ruby's `#inspect` for the rest.

## The API answers errors in two shapes

This is the part that costs debugging time. Conexa API v2 returns:

```json
{"errors": [{"field": "date", "messages": ["Date cannot be blank"]}]}          // field validation
{"errors": [{"code": "CONTRACT_RECURRING_SALE_10", "message": "The due day…"}]} // business rule
```

`Request#run` stringifies the whole `errors` array into the exception message, so
the gem always surfaced both. What was missing was a structured accessor, which
left every consumer to reimplement the formatting and get the second shape wrong.
0.2.0 adds them to `ResponseError`:

| Method | Returns |
|--------|---------|
| `api_response` | the decoded error body |
| `api_errors` | `[{field:, code:, message:}]`, both shapes normalised |
| `api_error_codes` | `["CHARGE_11"]` — the part worth branching on |
| `api_error_messages` | one readable line per error |

`api_error_codes` is the one to reach for: `CHARGE_11` ("only charges with an
open status can be settled") is how a caller tells an already-settled charge from
a real failure. See
[error shapes are not normalised for consumers](../defects/error-shape-normalisation-gap.md).

## The success path used to raise too

Until 0.2.0 a 2xx with an empty body escaped this taxonomy entirely and raised a
raw `NoMethodError` that `rescue Conexa::ConexaError` did not catch — see
[empty response body raises NoMethodError](../defects/empty-body-nomethoderror.md).
It now returns `{}`.

0.2.0 also adds `Conexa::ReadOnlyError`, raised before a mutating request is sent
while [read-only mode](read-only-mode.md) is on.

Page and size arguments no longer reach the pipeline: since 0.3.0 `page:`/`size:`
raise `Conexa::ParamError` (type `removed`) in `Model.extract_pagination_params`,
before a request is built. `Charge#pay_with_credit_card` scrubs card data (number,
expiration date, CVC, name) from the `request_params` and the RestClient request
kept on the error it raises, so logging the exception does not log a card.

# Citations


[1] `lib/conexa/errors.rb`, `lib/conexa/request.rb` — gem v0.1.1.
[2] Error shapes confirmed against [the published collection](../api/postman-collection.md) and live production traffic, 2026-08-07 ([issue #20](https://github.com/guilhermegazzinelli/conexa-ruby/issues/20)).
