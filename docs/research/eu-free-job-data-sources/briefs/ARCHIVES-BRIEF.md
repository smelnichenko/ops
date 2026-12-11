# Brief: the list of archives of past adverts

The fifth list. Old adverts show which companies hire in a given skills area, so every archive of
past adverts gets a row here, whatever its access. An archive ALSO keeps its row on the list that
matches its access (included, for future investigation, prohibited or paid): the overlap is
intended, this list is the place where all archives are seen together with what they offer for
finding employers by skill. The rule "not on the include list = excluded" is unchanged.

## What goes in

Any dataset, file series or API of job adverts that are no longer live: an employment service's
historical files, a register's change files kept over time, a research corpus, a commercial
archive. Also a source of live adverts that keeps and serves the withdrawn ones.

## What stays out

- Sources of live adverts only (the other lists).
- Statistics: counts of vacancies with no adverts behind them.

## File: `archives/<CC>-<Name>.md` (same `<CC>-<Name>` as the country's other files; `00-EU-wide` for cross-border archives)

```
# <Name> (<CC>) - archives of past adverts

Date: <date of the check>

| Hosts | Archive | Years and size | Names the employer | Occupation or skills | How to get it | Terms or price | Access |
|---|---|---|---|---|---|---|---|
```

- **Hosts**: host names a program would contact, lower case, no scheme, no path, comma-separated.
- **Archive**: its name and publisher.
- **Years and size**: "2006 to 2026-Q3; 7.8 million adverts; files of 0.1-1.5 GB a year", as far
  as known; "not stated" where it is not.
- **Names the employer**: `yes, with registration number`, `yes, name only`, `no`, or `not
  established`. This decides whether employers can be picked out, so be exact.
- **Occupation or skills**: which fields - "occupation code (SSYK) and free text", "ESCO skills",
  "title only", `not established`.
- **How to get it**: "bulk files, no key", "JSON API, no key", "by application".
- **Terms or price**: the licence or deciding clause in a few words, or the price exactly as
  published.
- **Access**: which of the other four lists the archive is also on -
  - `included` - the independent check confirmed it, its terms allow reading, and no one's
    approval is needed; it must have a row in `included/` too (Kind `archive`);
  - `investigate` - excluded today because terms are unclear, access needs approval, the host
    refused, or the check could not confirm it; say which in "Terms or price"; row in `pending/`;
  - `prohibited` - its terms or robots.txt forbid it; row in `prohibited/`;
  - `paid` - sold, price in "Terms or price"; row in `paid/`.
- One row per archive. If the country has none, write the header lines and the single line
  `None found.`, and where was searched in one more line.

No web requests when writing the file from existing research and check files.
