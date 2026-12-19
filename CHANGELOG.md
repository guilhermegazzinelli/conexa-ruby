# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

Targets **0.3.0**. `lib/conexa/version.rb` still reads 0.2.1 and no release date
is set; the version and date are filled in when 0.3.0 is cut. Migration steps
for every breaking change below: [docs/MIGRATING-0.3.0.md](docs/MIGRATING-0.3.0.md).

**Not validated against a live tenant.** Nothing in this release was run against
a real Conexa account. It was written against `docs/api-v2-reference.md`, an
extraction of Conexa's published documentation taken 2026-12-19, and tested with
stubbed HTTP. That covers, specifically:

- the four action paths that moved (see Breaking);
- every new endpoint and method under Added;
- the response-field readers under Changed (the field names come from the
  documentation, which is known to under-document responses).

The checks planned once a token is available are listed in
`.okf/operations/validating-against-the-api.md`.

### Breaking
- **Legacy `page`/`size` pagination is removed** from `find_by`, `all`, `where`
  and `find_by_hash`, including the positional `(page, size)` form. Passing
  `page:` or `size:` (symbol or string keys) or extra positional arguments now
  raises `Conexa::ParamError` before any request is sent, with the
  `limit`/`offset` conversion in the message. 0.2.0 converted these arguments
  with a warning and promised removal in 0.3.0. The API validates `page`
  and then ignores it, so the old form only ever returned the first page.
  Use `limit: size, offset: (page - 1) * size`.
  `Model.extract_page_size_or_params` is now
  `Model.extract_pagination_params(**params)` and understands only
  `limit`/`offset`.
- **`Charge#cancel`, `Charge.cancel`, `Charge#send_email` and
  `Charge.send_email` are removed.** They called `POST /charge/cancel/:id` and
  `POST /charge/sendEmail/:id`, which the API does not document and does not
  have. They could only fail. Calling them now raises `NoMethodError`; there is
  no replacement. `RoomBooking#cancel` is unchanged.
- **Action endpoints moved to `/resource/:id/action`.** The 2026-12
  documentation lists `PATCH /contract/:id/end`, `PATCH /recurringSale/:id/end`,
  `PATCH /charge/:id/settle` and `GET /charge/:id/pix`; the gem used
  `/contract/end/:id` and so on. `Contract#end_contract`,
  `RecurringSale#end_recurring_sale`, `Charge#settle` and `Charge#pix` keep their
  names and arguments, so **no code change is needed**. The gem does not fall
  back to the old path: a tenant that still answers only the old path returns
  `404` before anything is processed, and a retry against a 60 requests/minute
  limit would double the traffic. **Not validated against a live tenant.**

### Added
Everything in this section follows `docs/api-v2-reference.md` and is not
validated against a live tenant.

- **`docs/api-v2-reference.md`**, a Markdown extraction of Conexa's published
  collection (`2s93RZMpcB`, taken 2026-12-19, 95 operations; the previous
  `docs/postman-collection.json` had 83). It replaces the JSON as the reference
  the contract specs read, through `spec/support/api_reference.rb`. The JSON
  stays in the repository as history and nothing reads it. It could not be
  re-exported: the maintainer's sandbox cannot reach Postman, so the extraction
  was supplied by the maintainer.
- **`Conexa::ExtraField`**: full CRUD on `/extraField` and `/extraFields`
  (`.create`, `.find`, `.all`, `#save`, `.destroy`). The primary key is `id`.
  `showCustomerService` is only valid for type `customer`. `DELETE` is
  permanent and removes every stored value.
- **`Conexa::PotentialCustomer`**: `POST /potentialCustomer`. Create only, since
  the API has no read endpoint; `find`, `all`, `where`, `destroy`, `save` and
  `fetch` raise `RequestError`. Required: `company_id`, `partner_id`,
  `contact_names`.
- **`Conexa::Room`, `Conexa::CustomerService`, `Conexa::Correspondence`**:
  read-only (`/room/:id` and `/rooms`, `/customerService/:id` and
  `/customerServices`, `/correspondence/:id` and `/correspondences`). `create`,
  `save` and `destroy` raise `RequestError` before any request. Array filters
  take the bracket key: `Room.all("company_id[]" => "3,4")` sends
  `companyId[]=3,4`.
- **`Contract#request_signature(params)`** and `Contract.request_signature(id,
  params)`: `POST /contract/:id/signature/request`, answers `204` and returns
  the contract. Not idempotent. The class form does a `find` first (one extra
  GET). Error codes `SIGNATURE_01` to `SIGNATURE_14` are listed in the YARD docs.
- **`Bill#save`** now sends `PATCH /bill/:id` with the changed attributes (it
  used to raise). The API refuses `status`, `payment_date`, `paid_amount` and
  `payment_method_id` in this call, and a settled bill cannot change `amount` or
  `account_id`.
- **`Bill#settle(params)`** and `Bill.settle(id, params)`:
  `PATCH /bill/:id/settle`. Moves money; do not retry blindly. Returns a
  `ConexaObject` carrying `remainder_bill_id` (Integer or nil), not the bill.
  Only unpaid, scheduled or received bills can be settled.
- **`CostCenter.create(name:)`**: `POST /costCenter`, then a re-fetch.
  `COST_CENTER_01` on a duplicate name.
- **`Account#movements(params)`** and `Account.movements(id, params)`:
  `GET /account/:id/movements`, returns a `Conexa::Result` like `.all` (default
  `limit: 100, offset: 0`); `next_page` stays on the movements endpoint. Filters:
  `movement_date_from/to`, `operation_date_from/to`, `direction`
  (`all|in|out`), `category`, `reconciled`.
- **`RoomBooking.simulate(params)`**: `POST /room/booking/simulate`, returns
  `value`, `original_value` and `discounts[]`. It writes nothing, but it is a
  `POST`, so read-only mode blocks it (the guard fails closed).
- **`Charge#pay_with_credit_card(params)`** and
  `Charge.pay_with_credit_card(id, params)`: `POST /charge/:id/payWithCreditCard`.
  **Experimental**: the documentation marks the endpoint "Em Desenvolvimento".
  The first call in a process prints an `EXPERIMENTAL` warning. It moves money.
  Card data is scrubbed from any error the call raises (see Fixed).
- **Charge billet**: `charge.billet` with `status`, `url` and `digitable_line`,
  `Charge::BILLET_STATUSES`, and the create parameters `generate_billet` and
  `max_credit_card_installments` (1 to 12).
- **`Conexa::RateLimitError`** (a subclass of `ResponseError`) for HTTP 429 on any
  verb, with `#limit`, `#remaining` and `#retry_after` read from the
  `X-Rate-Limit-*` headers (Integer or nil). The gem does not retry or sleep. A
  429 on a write means the write was not performed. Rescue it before
  `ResponseError`, which it inherits from, or the broader clause catches it
  first. A possible opt-in retry is left for a later release.
- `Conexa::Deprecation.warn_once` accepts `label:` (default
  `"DEPRECATION WARNING"`).
- Documented in the resource YARD: `Product#is_default_product`, Customer
  `origin` and the `cell_number` filter (also on Person), Account `balance`,
  BillCategory `subcategories`, RoomBooking `visitors` and `place`,
  ServiceCategory `municipal_benefit`, and the error codes `CHARGE_00` and
  `CHARGE_03`-`17`, `BILL_02`-`08`, `CREDIT_CARD_07`-`17` (16 is a partial
  success: the card was saved), `COST_CENTER_01`, `SIGNATURE_11`-`14`.

### Changed
Readers for fields the 2026-12 documentation renamed. Each checks whether the
key is present, so a `false` value is still an answer. The old readers keep
working and warn once per process; removal is planned for **0.4.0**. There are
no camelCase aliases for these (`sale.productId` is nil on a 2026-12
`GET /sale`; use `sale.product_id`).
- `Product#service_category_id` (API: `serviceCategoryId`, falling back to
  `categoryId`). `Product#category_id` is a deprecated alias.
- `Person#is_company_partner` (API: `isCompanyPartner`, falling back to the old
  misspelling `isCompanyPertner`). `Person#is_company_pertner` is deprecated.
- `ServiceCategory#municipal_benefit_code` is deprecated: it returns the legacy
  `municipalBenefitCode` if sent, else `municipal_benefit.code`. The new object is
  `municipal_benefit { code, type (none|fixed|percent), value }`.
- `Sale#product_id` returns the flat `productId` if present, else `product.id`:
  `GET /sale` now returns a `product` object while `PATCH` still returns
  `productId`.
- `RoomBooking#room_id` returns the flat `roomId`, else `place.id`.
- `Customer.create` rewrites a two-letter `address.country` to
  `address.country_code` (upcased) and warns once; removal in 0.4.0. Names such
  as "United States" are left alone, an explicit `country_code` wins, `PATCH` is
  never rewritten (it still documents `address.country`), and the caller's hash
  is not mutated.

### Fixed
- **Card data no longer leaks through errors.** When
  `Charge#pay_with_credit_card` fails, the number, expiration date, CVC and
  holder name are removed from the exception's `request_params` and from the
  RestClient request kept in `e.error`, so logging or reporting the exception
  does not write a card number to a log.
- `Util.camelize` had a double space that was the repository's only rubocop
  offense.
- YARD corrections found while auditing against the reference: `Charge#paid_at`
  never existed (the API sends `paymentDate`; use `payment_date`),
  `Product#is_active` is `active` in the API, and `CostCenter` `is_active` is a
  filter, not a response field.

## [0.2.1] - 2026-08-13

Found validating 0.2.1 against a live tenant before publishing, and by reviewing
the same release. Folded in rather than shipped separately — 0.2.1 was never
published.

### Fixed — found validating and reviewing
- **`Charge::STATUSES` was the filter list, not the field list.** It shipped with
  nine values, built from the 400 the API returns for an unrecognised filter. The
  field itself can also hold `excluded`, which `?status=` does not accept — two
  different lists, now `STATUSES` (10) and `FILTERABLE_STATUSES` (9).
- **`REFERENCE.md` still documented the pre-0.2.1 behaviour** — `contract.status`,
  `charge.pending?`, and `status` listed as `active, ended, cancelled` /
  `pending, paid, overdue`. A reader following it wrote code against fields and
  values that do not exist. Every doc example filtering charges by
  `status: "pending"` was also rejected by the API; corrected to `unpaid`.
- **Deprecations warn once per process.** `charges.select(&:pending?)` over one
  page emitted a hundred identical lines, which is how a warning stops being read.
- `HANDOFF-0.2.1` §2 offered `Charge.settle(1)` to verify read-only mode. That
  calls `find` first — a GET the guard allows — so it answered `NotFound` and
  never reached the guard; and making it work would require pointing a real
  settlement at a real charge to test the brake. Replaced with a transport call.
  (#26)

### Changed
- `Contract#active?` documents that `ended?` is the safe negation: `!active?`
  reads an unknown contract as closed, because Ruby cannot tell `nil` from
  `false` through `!`.

### Fixed — the original issue #23
- **`Contract#active?` and `#ended?` read `is_active`.** They compared a `status`
  field contracts have never had, so `active?` answered `false` for an active
  contract — the answer that biases a caller toward creating a second one. Both
  return `nil` rather than a guess when the response did not carry `is_active`.
  Deliberately not derived from `end_date`: an active contract can carry a future
  closing date, so a present `end_date` does not mean closed. (#23)
- **`Charge#pending?` and `#overdue?` never matched anything.** API v2 has no
  `pending` or `overdue` status — it rejects both and names the real set in the
  400. The open state is **`unpaid`**. `#unpaid?` and `#cancelled?` are the
  replacements; `pending?` stays as a deprecated alias, and `overdue?` warns and
  returns false, since an overdue charge is `unpaid` with a `due_date` in the
  past. `Charge::STATUSES` records the enum the API named.
- **`Contract`'s attribute documentation** described `status`, `payment_day`,
  `value` and `billing_day`. None of the four exists. Replaced with the real
  fields, verified against a live response rather than the collection alone.

`Sale`'s predicates were checked and left alone — `billed`, `paid` and
`notBilled` are all real values.

### Added
- `PostmanCollection.response_fields`, and specs asserting that the attributes
  the predicates depend on appear in a documented response. The contract layer
  compared verbs and paths only, which is exactly how a predicate could read a
  field that has never existed. It is deliberately a union across examples and
  never an exact set: the collection under-documents responses, so an exact-match
  check would report real fields as missing.

## [0.2.0] - 2026-08-11

Aligns the gem with the published API v2 contract. **0.1.1 is broken**:
`Charge.settle` and `Contract.end_contract` 404 against a live tenant, and a
successful write that answers with an empty body raises `NoMethodError` after
the operation has already taken effect — in a billing integration that invites a
retry. Upgrading is strongly recommended.

Every fix below was verified against `docs/postman-collection.json`, Conexa's own
published documentation, and is now enforced by
`spec/contract/api_contract_spec.rb`.

### Fixed
- **Empty response bodies no longer raise, anywhere.** `Request#run` returns `{}`
  for an empty, whitespace or `null` body at any status. With the Oj adapter
  `MultiJson.decode("")` returns `nil` without raising, so the previous
  `rescue MultiJson::ParseError` / `204` guard never fired — even a documented
  `204` success (`PATCH /charge/settle/:id`) raised `NoMethodError`, which is not
  a `Conexa::ConexaError` and escaped `rescue Conexa::ConexaError`.

  `ConexaObject#update` treats anything carrying no attributes as "nothing to
  merge" — `nil`, `{}`, and the arrays and scalars `Request#run` also produces —
  and `Model#create` does the same. Fixing `Request#run` alone was not enough:
  `Model#save` and `#destroy` fed the result straight into `update`, so **every**
  resource's generic CRUD still raised `NoMethodError` on a documented `204`
  (`DELETE /sale/:id` among them). Only the three action methods were safe, and
  only because they discard their return value.
- **A write answering `200 {}` no longer wipes the object.** `update` removes
  every attribute absent from the incoming hash, which is right for a full
  refresh and destructive for an empty write response — it cleared the whole
  object, primary key included, and reported success.
- **`Model#save` guards a blank id**, as `#destroy` already did. Without it an
  id-less object issued `PATCH /customer/` instead of failing fast.
- **`Result#next_page` raises a `Conexa` error** when pagination carries no
  `limit`, instead of `TypeError` from `nil + Integer`, and survives a
  non-marshallable filter in the original query.
- **`Conexa::ValidationError` is usable.** It rendered as the bare string
  `"Conexa::ValidationError"` and `#to_h` raised `NoMethodError`. It is only
  reachable for an error body with no `message` key — which no documented
  response has — but it now reports what actually arrived.
- **Exception messages read as prose.** The old format appended a dangling
  `"=> Erros: "` to the 75 documented responses that carry no `errors` array, and
  dumped Ruby's `#inspect` of an array of hashes for the ones that do. It now
  uses the same normalisation as `#api_error_messages`:
  `422 … => It was not possible to process your request — CHARGE_11: Only open charges can be settled.`
- **Error bodies that are not JSON objects no longer raise `TypeError`.** An
  array or scalar error body reached `parsed_error['message']` and blew up inside
  the error handler.
- **`Request#run` tolerates a top-level array or scalar body.** Defensive: every
  list endpoint probed on 2026-08-12 used the `{data, pagination}` envelope, so
  this shape has not been observed in the wild — it removes a crash class rather
  than fixing a seen failure.
- **Action endpoints use the documented verb.** `Charge#settle`,
  `Contract#end_contract` and `RecurringSale#end_recurring_sale` send `PATCH`;
  `POST` 404s.
- **`Conexa::Company.all` requests the documented `/companies`.** `Model#url`
  pluralizes by appending `"s"`, which produced `/companys`. A read-only probe of
  a live tenant on 2026-08-12 showed the API routes **both** spellings, so this
  was an undocumented path that worked rather than the 404 first reported — the
  override stands because an undocumented alias can vanish without notice, but
  nothing was broken by it.
- **Nested arrays are camelized.** `Util.camelize_hash` treated an `Array` as a
  scalar, so snake_case keys inside arrays of objects were sent untouched and
  rejected. Affects `complementaryServices`, `productQuotas`, `devices`,
  `extraFields`, `bookingModels`, `visitors` and `costCenters` — ten documented
  endpoints across seven resources.
- **`page`/`size` are converted to `limit`/`offset`** instead of being sent. The
  API validates `page` and then ignores it, always answering `offset: 0`, so a
  loop driven by `hasNext` never terminated and silently re-yielded the same
  batch. Non-positive or non-integer values now raise `Conexa::RequestError`.
- **`Model#id` falls back to `attributes["id"]` again.** `primary_key_attribute`
  aliased `#id` onto the resource key, making the documented fallback dead code —
  write endpoints answer with `{"id": N}`, which is what `Model#create` reads.
- **`ResponseError` no longer raises `NoMethodError` on malformed bodies.** It was
  handed a `RestClient::Response`, which has no `#message`.
- **A broken connection raises `Conexa::ConnectionError`** (issue #11). The
  `rescue RestClient::ServerBrokeConnection` clause was unreachable —
  `ServerBrokeConnection` subclasses `RestClient::Exception`, so the broader
  clause listed above it always matched first, then tried to decode a `nil`
  `http_body` and raised `NoMethodError` from inside the error handler.
  Connection-level failures are now rescued first: `SocketError`,
  `ServerBrokeConnection`, `SSLCertificateNotVerified` and
  `RestClient::Exceptions::Timeout`. A real HTTP 408 stays in the response
  taxonomy, since `RestClient::RequestTimeout` is a *superclass* of
  `Exceptions::Timeout`.
- **An unusable id raises `Conexa::RequestError`, not `URI::InvalidURIError`**
  (issue #12). `find(" 123 ")` leaked a URI error from inside RestClient, outside
  the `Conexa::ConexaError` hierarchy. Surrounding whitespace is now stripped, and
  `Request#full_api_url` validates the URL it builds.
- **`RecurringSale#end_recurring_sale` sends the documented `date`.** The verb was
  corrected but the field was not, so `end_date:` still went out as the rejected
  `endDate`, and its YARD named that field as the example. It now shares
  `Util.normalize_end_date_param` with `Contract`, and gains a `set_end_date`
  alias for symmetry.
- `README.md` configured a non-existent `config.subdomain`; the quick start now
  runs.
- `lib/conexa/resources/supplier.rb` shipped as `0600`, breaking `require` on a
  shared install.

- **`Conexa::CreditCard` is write-only.** API v2 exposes no read for it: `GET
  /creditCard` answers "Unable to resolve the request" and `GET /creditCard/:id`
  "unable to find the requested action" — neither is the permission wording the
  API uses for a resource an account cannot see. `all`/`find`/`find_by` and their
  aliases now raise `Conexa::RequestError` explaining that, instead of a bare
  `NotFound` reading as "no such card", and `#create` skips `Model#create`'s
  re-fetch. The integration spec that asserted those reads worked — against
  stubs of endpoints that do not exist — was rewritten.
- **Listings always answer with a `Conexa::Result`.** An empty body yielded `nil`
  and a bare-array body an `Array`, so `.data`/`.pagination`/`.next_page` failed
  far from the cause.
- **`Model#fetch` raises instead of silently keeping stale attributes** when the
  refresh comes back with no body. The nil-guard that makes an empty *write*
  response harmless must not make an empty *read* look successful.
- **`Result#has_next?` returns a boolean**, not `nil`, when there is no
  pagination at all.

### Added
- **Read-only mode.** `config.read_only = true`, `CONEXA_READ_ONLY=1`, or a
  `Conexa.read_only { ... }` block. Any non-`GET` request raises
  `Conexa::ReadOnlyError` before it leaves the process. Settling a charge moves
  money and can issue an NF-e, so this is a guard worth having when you only mean
  to read.

  The exemption for `POST /auth` is matched on the **path**, not on the caller's
  `auth:` flag — `Request.auth` is public, so keying it off the flag would have
  let any write opt out of the guard. `CONEXA_READ_ONLY` is consulted at each
  check rather than captured at configure time, and an unrecognised value warns
  instead of silently failing open. The block form is fiber-local and does not
  reach a `Thread` or `Fiber` spawned inside it — documented in the READMEs; use
  `config.read_only` for concurrent work.
- **`ResponseError#api_errors`, `#api_error_codes`, `#api_error_messages`,
  `#api_response`** — normalise the API's two error shapes (`{field, messages}`
  and `{code, message}`). Consumers that only handled the first rendered
  business-rule errors as blank strings, which is how
  `CONTRACT_RECURRING_SALE_10` stayed invisible through eight attempts.
  `api_error_codes` makes documented codes such as `CHARGE_11` usable as control
  flow — the way to tell an already-settled charge from a real failure.
- **`Contract#set_end_date`** (with `end_contract` kept as an alias), taking the
  documented `date:`, `reason_id:` and `unlink_customer:`. The endpoint both
  closes a contract and amends its end date, and a future date on a closed
  contract reopens it.
- **Contract-level test coverage**: `spec/contract/api_contract_spec.rb` checks
  every emitted URL and action verb against the vendored collection, with an
  explicit allowlist and a guard that fails when an endpoint is added without one.
  `spec/support/request_capture.rb` asserts the request the gem actually emits
  rather than stubbing the expected one.
- `verify_partial_doubles = true`.
- YARD documentation of `POST /contract`'s fields, including the conditional
  `due_day` rule and the atomic `firstOccurrenceSettleRetroactive` flow.

### Changed
- **Breaking**: `end_contract` sends the documented `date`; `end_date:` still
  works as a deprecated alias and will be removed in 0.3.0.
- **Breaking**: writes that answer with an empty body now return normally instead
  of raising. Callers treating the exception as a signal must be reviewed.
- **Breaking**: `page`/`size` no longer reach the wire.
- Minimum Ruby is now **3.1** (was 2.6, never tested below 3.1). CI covers
  3.1–3.4.
- `rest-client` and `multi_json` are version-bounded. `multi_json`'s adapter
  behaviour is load-bearing — the empty-body defect exists because Oj returns
  `nil` rather than raising.
- The gemspec's development dependencies move to bundler's `:test` group, and
  `debug`/`byebug` to an optional `:development` group, so a native-extension
  failure in `io-console` can no longer stop `bundle exec rspec`.
- **The packaged gem is 48 KB, down from 163 KB.** `spec.files` shipped the whole
  repository — including `docs/postman-collection.json` (1.7 MB) — against 58 KB
  of library code. It now ships `lib/` and the documentation only.
- **`Gemfile.lock` is no longer committed**, as is conventional for a gem: a
  pinned lockfile defeats testing against the range the gemspec allows, and CI
  had been working around it by deleting the file before `bundle install`.
- **`rake` passes again.** The default task is `spec` + `rubocop`, and RuboCop's
  ~2000 pre-existing offences made it fail, which is why CI ran lint with
  `continue-on-error`. A generated `.rubocop_todo.yml` grandfathers them, so new
  code is genuinely linted and CI can gate on it.
- `rake spec:all` runs the suite across every supported Ruby via mise; `rake ci`
  adds RuboCop. CI uses `bundler-cache: true`.
- **Releases publish from CI via Trusted Publishing.** Pushing a `v*` tag runs
  the full gate and then exchanges GitHub's OIDC token for a short-lived,
  push-scoped RubyGems credential — no API key is stored anywhere. Two gates run
  first, both aimed at how 0.1.1 went out: the tag must match `Conexa::VERSION`
  (the `v0.1.1` tag points at code carrying `0.1.0`), and the packaged gem must
  contain only `lib/` and the documentation.

### Removed
- **Breaking**: `Conexa::Client`, `Conexa::Authenticator` and
  `Conexa::TokenManager`. They referenced five `Conexa` module methods that never
  existed (`credentials`, `secret_key`, `access_key`, `client_id`,
  `default_client_key`), so any real use raised `NoMethodError`; their specs
  passed only because they stubbed those methods into being. The `jwt` dependency
  goes with them — `Conexa::Auth` (the v2 `/auth` resource) is unaffected.
- **Breaking**: `Conexa::OrderCommon`. Unlike the three above, this one *ran* —
  it built `/order/:id` and `/order/:id/refund` and issued a real `DELETE`. It is
  removed because **API v2 documents no `/order` endpoint at all**: nothing in
  the gem used it, no spec covered it, and it targets a surface that no longer
  exists. Note that its documented backwards-compatible alias never worked:
  `OrderCommom = self` inside the class body defines
  `Conexa::OrderCommon::OrderCommom`, not `Conexa::OrderCommom`, so the pre-0.1.0
  name has raised `NameError` since the rename.

### Testing
- VCR cassettes recorded against a real tenant are anonymised, and
  `spec_helper.rb` filters the API token out of new recordings. The
  `claude_scripts/sanitize_cassettes/` script does the anonymisation in place,
  keeping the JSON shape so the specs still exercise the same structure.

## [0.1.1] - 2026-03-31

### Added
- Instance methods `Customer#persons`, `Customer#contracts`, `Customer#charges` for idiomatic Ruby usage
  - `customer = Conexa::Customer.find(127); customer.persons` — fetches persons for the loaded customer
- Class methods `Customer.persons(id)`, `Customer.contracts(id)`, `Customer.charges(id)` remain available
  - Useful to save a request when you don't need the customer data itself

### Changed
- Customer sub-resource methods now available in both class and instance forms

## [0.1.0] - 2026-03-31

### Added
- `Result#next_page` — automatically fetches the next page preserving original filter params
- `Result#has_next?` — convenience method to check if more pages are available
- Pagination migration guide added to README (EN/PT-BR) and REFERENCE.md
- Validation for `limit` (must be positive integer) and `offset` (must be non-negative integer) parameters
- `frozen_string_literal: true` pragma added to all Ruby source files
- ActiveSupport compatibility guard for `blank?`/`present?` monkey-patches
- `respond_to_missing?` implemented in `ConexaObject` and `Result` (Ruby best practice)
- Integration tests for all new API v2 resources (24 specs)
- Unit tests for pagination validation and `class_name` camelCase preservation (6 specs)
- Total: 502 specs

### Changed
- **Breaking**: Default pagination is now `limit: 100, offset: 0` (was `page: 1, size: 100`)
  - Calling `.all` or `.find_by` without pagination params now uses the new model
  - Legacy `page`/`size` is only used when explicitly passed (emits deprecation warning)
- `Model.all` simplified — delegates directly to `find_by` without double param extraction
- `Model.class_name` now returns proper lowerCamelCase (e.g. `recurringSale` instead of `recurringsale`)
- `OrderCommom` renamed to `OrderCommon` (backwards-compatible alias kept)
- `Bill#save` now raises `NoMethodError` with descriptive message
- README updated: all examples now use correct method names (`.all`, `.find`, `.destroy`)
- README error handling section rewritten with actual exception classes

### Fixed
- **Concurrency bug**: `DEFAULT_HEADERS` constant was mutated on every request; now uses `.dup`
- **Boolean false bug**: `Result#method_missing` skipped `false` attribute values due to `||` operator
- **ValidationError crash**: undefined variable `error` in block scope — fixed to use `msg`
- **TokenManager typo**: `ShiConexa` → `Conexa` in credentials handling
- **Singularize**: `SINGULARS` patterns were stored as strings, never used as regex — rewritten with proper `Regexp` objects
- **Deep copy**: `Result#next_page` now uses `Marshal.load(Marshal.dump(...))` to prevent param mutation between pages
- Stray `-` character removed from `util.rb`
- Removed dead code: `Hash#except_nested` monkey-patch, commented-out `to_s` method

## [0.0.9] - 2026-03-30

### Added
- **New pagination model**: `limit`/`offset`/`hasNext` — more efficient, avoids calculating total records
  - Pass `limit:` to any `.all` or `.find_by` to use the new pagination
  - Old `page`/`size` pagination emits deprecation warning (deadline: 2026-08-01)
- **New resources:**
  - `Conexa::ReceivingMethod` — Meios de Recebimento (`/receivingMethods`, `/receivingMethod/:id`)
  - `Conexa::PaymentMethod` — Meios de Pagamento (`/paymentMethods`, `/paymentMethod/:id`)
  - `Conexa::BillCategory` — Categorias de Despesa (`/billCategories`, `/billCategory/:id`)
  - `Conexa::BillSubcategory` — Subcategorias de Despesa (`/billSubcategories`, `/billSubcategory/:id`)
  - `Conexa::CostCenter` — Centros de Custo (`/costCenters`, `/costCenter/:id`)
  - `Conexa::Account` — Contas Bancárias (`/accounts`, `/account/:id`)
  - `Conexa::ServiceCategory` — Categorias de Serviço (`/serviceCategories`, `/serviceCategory/:id`)
  - `Conexa::RoomBooking` — Reservas de Sala (`/room/bookings`, `/room/booking`) with cancel, checkout, checkin
- `Product` now supports full CRUD (POST `/product`, DELETE `/product/:id`) per API v2 update

### Changed
- `Model#extract_page_size_or_params` rewritten to support dual pagination modes
- `Customer.persons`, `Customer.contracts`, `Customer.charges` migrated to `limit: 100`

### Fixed
- `Supplier` list URL corrected from `/supplier` to `/suppliers`
- `Supplier` now has `primary_key_attribute :supplier_id`
- `Product` now has `primary_key_attribute :product_id`

## [0.0.8] - 2026-02-19

### Fixed
- `Auth.login` usava `Request.post` (inclui header Authorization) ao invés de `Request.auth`
- `Model#primary_key_name` retornava nomes incorretos para classes compostas (ex: `creditcard_id` ao invés de `credit_card_id`)
- `Model.destroy(id)` falhava para resources com `primary_key_attribute` definido
- `Model#destroy` retornava Hash interno ao invés de `self`
- `Person` tinha `find`, `all` e `find_by` desnecessariamente desabilitados (a API suporta todos os endpoints CRUD)

### Added
- Testes de autenticação com cassettes VCR (13 specs)
- Testes de integração WebMock para Sale, RecurringSale, Plan, Product, Bill, Supplier, Company, CreditCard, Person e InvoicingMethod
- Total de testes: 407 specs

### Changed
- `REFERENCE.md` reescrito com documentação completa de todos os endpoints baseada na collection Postman
- nokogiri atualizado para 1.19.1

## [0.0.7] - 2026-02-12

### Added
- REFERENCE.md - Complete API reference optimized for LLMs/AI agents
- Comprehensive test suite (330+ specs)
- `Model.primary_key_attribute` DSL for cleaner resource definitions
- YARD documentation for all resource attributes (`@!attribute` directives)
- Documentation for `method_missing` behavior in ConexaObject

### Changed
- **Convention**: Use `snake_case` for all Ruby code (gem auto-converts to camelCase for API)
- README updated with snake_case examples and "Convention" section
- Resource methods now use snake_case with camelCase aliases for backwards compatibility
  - `customer.customer_id` (primary) / `customer.customerId` (alias)
- Simplified resources using `method_missing` for attribute access (-280 lines)

### Fixed
- Resource attribute methods now correctly access snake_case keys in `@attributes`
- Compound-named models (RecurringSale, CreditCard, InvoicingMethod) now have correct primary keys
- Array attributes (`phones`, `emails_message`, etc.) return `[]` instead of `nil` when empty

## [0.0.6] - 2026-02-11

### Fixed
- `Result#empty?` now correctly delegates to data array
- `Util.camelize_hash` guards against nil values

## [0.0.5] - 2026-01-15

### Added
- Initial release with core resources
- Customer, Contract, Sale, Charge, Bill resources
- RecurringSale with end functionality
- Charge with settle and PIX methods
- Pagination support

[Unreleased]: https://github.com/guilhermegazzinelli/conexa-ruby/compare/v0.2.1...HEAD
[0.2.1]: https://github.com/guilhermegazzinelli/conexa-ruby/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/guilhermegazzinelli/conexa-ruby/compare/v0.1.1...v0.2.0
[0.1.1]: https://github.com/guilhermegazzinelli/conexa-ruby/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/guilhermegazzinelli/conexa-ruby/compare/v0.0.9...v0.1.0
[0.0.9]: https://github.com/guilhermegazzinelli/conexa-ruby/compare/v0.0.8...v0.0.9
[0.0.8]: https://github.com/guilhermegazzinelli/conexa-ruby/compare/v0.0.7...v0.0.8
[0.0.7]: https://github.com/guilhermegazzinelli/conexa-ruby/compare/v0.0.6...v0.0.7
[0.0.6]: https://github.com/guilhermegazzinelli/conexa-ruby/compare/v0.0.5...v0.0.6
[0.0.5]: https://github.com/guilhermegazzinelli/conexa-ruby/releases/tag/v0.0.5
