# Brief: the list of paid products

The fourth list. The operator may consider paying, so a source that is sold is not dropped: it
gets a row here, with its price as published.

## What goes in

A product that would serve one person's own job search - live vacancies, past adverts, employers'
feeds, company data that helps find employers - and that is offered for money: a paid API, a data
licence, a subscription, a per-query fee, a paid tier of a free service. It goes in whether or not
the price is published ("on request" is a price statement too).

## What stays out

- Free sources (include list), sources still to be settled (investigation list).
- A source that is only forbidden and sells nothing (exclude list). A source may be on the exclude
  list for free reading AND here for its paid product: that is normal.
- Recruiting software sold to employers (posting adverts, managing applicants): not job data.

## File: `paid/<CC>-<Name>.md` (same `<CC>-<Name>` as the country's other files; `00-EU-wide` for cross-border products)

```
# <Name> (<CC>) - paid products

Date: <date the prices were read>

| Hosts | Product | What it gives | Price as published | Who can buy | Where the price is stated | Sold by | Check |
|---|---|---|---|---|---|---|---|
```

- **Hosts**: the seller's host names, lower case, no scheme, no path, comma-separated.
- **Product**: its name and seller.
- **What it gives**: a few words - "named company data by API", "all vacancies of the country,
  daily feed", "past adverts since 2019".
- **Price as published**: the figure, its unit and its date, exactly as the page gives it
  ("EUR 6.40 a month plus EUR 0.02 per query, 2026"), or "on request", or "not published".
  Never estimate, convert or round.
- **Who can buy**: "anyone", "companies only", "by contract", "not stated".
- **Where the price is stated**: the exact URL; for "on request" the product page.
- **Sold by**: `owner` when the seller is the publisher of the data itself (a register selling
  its own records, a board selling its own adverts), `third party` when the seller collects
  adverts or records from other parties' sites. For a third party, say in "What it gives" which
  sites it names as its origin: buying such a product does not change what those sites' own
  terms say.
- **Check**: `confirmed` when the independent check saw the price or product page itself,
  `first pass` otherwise.
- One row per product. If the country has none, write the header lines and the single line
  `None found.`

No web requests when writing the file from existing research and check files.
