---
type: Component
title: Pagination and the Result object
description: Listing calls paginate with limit/offset only. The page/size model was removed in 0.3.0 because the live API ignores it.
tags: [pagination, api-contract]
timestamp: 2026-12-19T12:00:00Z
---

# Overview

Any listing call (`all`, `where`, `find_by`) returns a `Conexa::Result`, not an
Array. `Result` delegates unknown methods to its `data` array, so `each`/`map`
mostly behave as if it *were* one — but `empty?` is overridden to consult `data`
rather than `@attributes`, because a response with zero rows still carries a
`pagination` object.

## One model since 0.3.0

`Model.extract_pagination_params(**params)` validates `limit` and `offset`:

| Caller passes | Result |
|---------------|--------|
| `limit:` (and optional `offset:`) | validated |
| nothing | defaults to `limit: 100, offset: 0` |
| `page:` / `size:` (symbol or string key) or extra positional arguments | **`Conexa::ParamError`** before any request (`parameter_name` `"page"`/`"size"`, `type` `"removed"`) |

The error message gives the conversion, `limit: size, offset: (page - 1) * size`.
The method was `Model.extract_page_size_or_params` until 0.2.x, where legacy
arguments were converted with a warning. That kept legacy callers working, but it
could not stay forever: [the API accepts `page` and ignores
it](../defects/page-param-silently-ignored.md), and sending it would silently
re-yield the first page. See
[the pagination migration decision](../decisions/pagination-migration.md) and
`docs/MIGRATING-0.3.0.md`.

## Walking pages

`Result#next_page` is the supported way forward. It reuses the `query_context`
that `Request#call` attached to the result (the originating class plus the
params), deep-copies the params, advances `offset` by `limit`:

```ruby
page = Conexa::Charge.all(limit: 50)
while page.has_next?
  page.data.each { |c| … }
  page = page.next_page
end
```

`next_page` raises `StopIteration` when `pagination.has_next` is false, so it is
safe inside a `loop do … end`. It raises a bare `RuntimeError` if the result did
not come from a `find_by` — e.g. a `Result` you built yourself in a test.

# Citations

[1] `lib/conexa/model.rb` (`extract_pagination_params`), `lib/conexa/resources/result.rb` — gem 0.3.0 (unreleased).
[2] `CHANGELOG.md`, v0.1.0.
