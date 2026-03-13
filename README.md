# Siftly::Email

`siftly-email` applies heuristics to an email address. Use it on email fields. Do not point these filters at a whole message body and expect sensible results.

## Installation

```ruby
gem "siftly"
gem "siftly-email"
```

```ruby
require "siftly"
require "siftly/email"
```

Requiring the gem registers its filters. It does not enable them.

## What This Gem Registers

- `:disposable_email_domain`
- `:suspicious_email_localpart`
- `:role_account_email`

All three filters inspect `value:` only.

## Quick Start

```ruby
Siftly.configure do |config|
  config.aggregator = :score
  config.threshold = 1.0

  config.use :disposable_email_domain
  config.use :suspicious_email_localpart

  config.filter :suspicious_email_localpart do |filter|
    filter.weight = 0.25
  end
end

result = Siftly.check(
  value: "seo-growth-9999-team@mailinator.com",
  attribute: :email
)

result.spam?                  # => true
result.matches.map(&:filter)  # => [:disposable_email_domain, :suspicious_email_localpart]
```

## Runtime Contract

The filters normalize the email by stripping whitespace and lowercasing it. If the string does not contain a usable `localpart@domain`, the filters quietly return a non-match.

## Filter Reference

### `:disposable_email_domain`

Use this when you want to block known throwaway inbox providers.

It matches when:

- the email domain exactly equals one of the configured blocked domains

Default behavior:

- blocked list includes `guerrillamail.com`, `mailinator.com`, `sharklasers.com`, `temp-mail.org`, and `yopmail.com`
- score = `weight`
- `weight` = `0.9`

Configuration keys:

- `blocked_domains`
- `weight`

Important behavior:

- matching is exact domain comparison, not suffix matching
- `user@mail.mailinator.com` does not match unless you add that exact domain

### `:suspicious_email_localpart`

Use this for auto-generated or campaign-looking localparts such as `seo-growth-9999-team`.

It matches when any suspicious signal fires:

- digit count is at least `min_digits`
- length is at least `min_length`
- separator count is at least `max_separators`
- localpart contains any configured spam token
- localpart matches any configured regex pattern

Default behavior:

- `min_digits` = `4`
- `min_length` = `18`
- `max_separators` = `3`
- spam tokens include `seo`, `growth`, `hack`, `crypto`, `casino`, `loan`, `payday`, `backlinks`, and `guestpost`
- score = `signal_count * weight`
- `weight` = `0.35`

Configuration keys:

- `min_digits`
- `min_length`
- `max_separators`
- `spam_tokens`
- `patterns`
- `weight`

Important behavior:

- the threshold for separators is inclusive: `3` separators already matches
- string patterns are compiled case-insensitively
- assigning `spam_tokens` replaces the shipped list

### `:role_account_email`

Use this when generic shared inboxes are a useful signal in your workflow.

It matches when:

- localpart exactly equals one of the configured role accounts

Default behavior:

- role accounts include `admin`, `contact`, `hello`, `info`, `marketing`, `sales`, `support`, and `team`
- score = `weight`
- `weight` = `0.4`

Configuration keys:

- `role_accounts`
- `weight`

Important behavior:

- matching is exact localpart comparison
- `sales+uk@example.com` does not match because the localpart is `sales+uk`, not `sales`

## Practical Advice

- Do not use this gem as your whole spam strategy. Plenty of spam comes from ordinary-looking inboxes.
- If you only want hard blocks, `:disposable_email_domain` is the cleanest signal here.
- Treat `:role_account_email` as a soft signal unless your product truly expects only personal inboxes.
