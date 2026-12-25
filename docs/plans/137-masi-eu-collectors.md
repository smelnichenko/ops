# Plan 137 — masi: collectors for every EU country

**Status:** proposed 2026-12-12. Asked for by the operator the same day: collectors for the addresses, companies and the
rest that the two EU studies found, masi working at EU level (the Estonia-only rule revoked). Follows plan 114 (the
market list - phase 1 live, masi PR 301) and plan 115 (Estonia's address model, A1-A4 live); plan 115's own note says the
next plan is "other EU countries' address collectors" - this one.

**Progress (2026-12-13):** P1 live (masi PR 302); D1 live (PR 303); P2 Latvia live (PR 304, 8,610 places); Lithuania
live (PR 305, 24,132 places); Czechia live (PR 306, 21,614 places, seeded in 15 s); Austria live (PR 307, 19,565
places, 14 s); France live (PR 308, 43,756 places, 27 s); Luxembourg live (PR 309, 752 places: cantons, communes by
their LAU2 - the code most of their addresses carry - localités, Luxembourg City's quartiers); Malta live (PR 310, 91
places: regions, local councils, localities); Slovakia live (PR 311, 4,774 places: okresy, obce, their parts; the
address register read in keyset pages). Each source seeded off.
**R0 live 2026-12-13 (masi PR 313):** a company's identity is country + register code, the partner API included;
changeset 144 ran in production in 2.7 s. Reverting its merge would not roll 144 back: its way back is forward. Search: a
handed-over frame row answers as the place it is (PR 312, live).
**Built 2026-12-13, merged in batches** (one PR, one CI run and one deploy per batch; the shared files joined once):
- batch 1, the Netherlands (3,099 places) and Romania (16,978): PR 314;
- batch 2, Spain (75,575; www.ine.es sends no intermediate certificate - it fetches once INE fixes its chain), Italy
  (67,267), Finland (2,848), Denmark (3,783, Statistics Denmark only - every other Danish service needs a key), Belgium
  (5,225), Poland (70,414; its long codes make changeset 135 one-way once seeded): being integrated.
- R1, Finland's company register (354,629 rows from PRH's YTJ): its review findings being fixed.
Every country's hosts are allowed (platform PRs 135-137).
**Built 2026-12-23, all live, every source seeded off** (masi PRs 348-350, 355): the job sources of the 14 countries that had none, the
global boards, three board vendors, six registers - rows R1 and J1 below. Each source has a report in masi `docs/source-reports/`:
its colour (38 green, 20 questionable, 3 red), what decided it by links and exact passages, and where the documents contradict each
other. The study's include list had not looked at robots.txt for jcyl, aragon, csp, iledefrance, infrabel and forem: an open licence on
the data, the download's own path closed to programs.

**2026-12-23 23:40: all 27 countries on** (the operator's order): the market list, each country's `places:<cc>` and the 24 new job
sources; the registers' first reads stay the operator's "Run now". Way back: `is_on = false` (postings held, nothing deleted).

**2026-12-24: a source's pause between requests is a setting of the source** (the operator's decision; masi PR 361, changeset
275, live 14:11). Changeset 192 of 2026-12-23 had removed the pauses altogether; Himalayas and Arbeitnow then answered 429 at
their first runs. The six pauses are back where the settings held none (eucareers 3000 ms, himalayas 3000, hnhiring 1000,
jobicy 2000, nva 2000, workingnomads 2000) and Arbeitnow has 1200; a source's answer shows its pause and a PATCH saves
another. The Sources page's field for it is live since 2026-12-24 16:08 (site PR 113). Thirteen other new sources whose
sites name a rate have none: the operator's to set there. At 3 s a page Himalayas reads about five countries in its hour -
a key (the operator's to get) or a longer run. Himalayas' and Arbeitnow's first runs with their pauses are those of
2026-12-25, 06:45 and 07:50.

**House addresses, 2026-12-24** (row H; the operator's order of 2026-12-23: every EU country's, as the job sources were done).
A kind of source of its own, `houses:<cc>`, one feed a country into the table `house_address` (key country + the register's
own id; street, house, postcode, locality, the code of the place it lies in, point) - beside Estonia's `addresses:ee` and
`official_address`, which are untouched by the operator's order, as are all `places:*`. masi PRs 351 (Czechia), 354 (15
countries), 356 (a read is held by the database - a temporary table of the read's own session - and four statements write
what differs: Czechia's 3,024,881 in 34 s where it took 238 s, the program holding 5,000 addresses at most).
- **On and read, all 15** (2026-12-24 01:31-10:11): IT 27,427,853, FR 26,118,583, DE 16,753,898 (14 of 16 Länder: Bavaria
  sells its, Lower Saxony has none), ES 15,662,297, NL 10,091,102, PL 8,645,850, BE 4,640,986, CZ 3,024,881, AT 2,529,222,
  SK 1,746,412, HR 1,684,456, LT 1,134,252, SI 580,830, LV 551,450, LU 203,485 - **120,795,557 addresses**, 14 GB of rows
  and 8.5 GB of key. Each source is on with its own monthly time. Italy's file gives no postcode or locality and no point for
  6.7 million; Germany 66,360 and Belgium 96,362 without a point.
- **The write, corrected the same morning (masi PR 359):** Poland's first read took 41 minutes, 11 of them in one statement that
  went through the 8.6 million rows it had just written, by their ids, which lie in no order in Poland's file - on a database of
  2 GiB that cannot hold the table. Now what the read no longer has is retired before the new rows are added, and those are
  added in the order of their ids: Spain's 15.7 million were written in 90 s, Belgium's re-read cost the database 24 s. The same
  PR asks again for an answer lost on its way (six times, 30 s apart; an order that starts work at the source is sent once).
- **Places the addresses name and masi did not hold:** France 77,406 addresses in 15 communes of five overseas
  collectivities, Poland 19,649 (956 parts of villages and towns, 175 rows without a code), Germany 553 (69 in four
  uninhabited areas, 484 in four Thuringian municipalities dissolved on 2026-01-01), Spain 508 in 39 lands held in common,
  the Netherlands 1. The houses are kept as read. **The operator's decision of 2026-12-24 12:35: add them to the place
  sources, additions only** - the one change allowed to `places:fr`, `places:pl`, `places:de`, `places:es`; every other
  existing address source stays as it is. **Done** (a time without a date is of 2026-12-24; each source's switch and
  schedule are as before):
  - Germany: its 194 uninhabited areas (masi PR 362, live 16:19); `places:de` read 16:22-16:23, 49,576 places. Units of
    Germany's houses without a place 8 -> 4, addresses 553 -> 484. The 69 in four areas have their place (Gutsbezirk
    Münsingen 61, Rheinau 6, Reinhardswald 1, Spessart 1); the 484 wait for Thuringia's next house file - the one read is
    older than the merger, and the four dissolved municipalities are not added again.
  - France and Spain (masi PR 363, live 18:22): `places:fr` read 18:25 in 36 s, 90 added - the five overseas
    collectivities and their 85 communes - units without a place 15 -> 0, addresses 77,406 -> 0; `places:es` read 18:29
    in 107 s, the 81 lands held in common added, units 39 -> 0, addresses 508 -> 0. Two checks came with them and stay
    (the operator, 15:25): an answer holding none of the added units fails the read instead of retiring them.
  - Poland (decided 15:25): the 956 are parts of villages and towns; its register lists 41,523 of them, under 12,591
    localities masi holds. A house in a part counts under that locality; the parts do not become places. A table beside
    the places, `place_part` (changeset 279, masi PR 364, live 21:35): a part's code to its locality's, filled by
    `places:pl` from the SIMC file it already reads; no row of `place` and no house address changes. It was filled at
    the source's third read, 2026-12-25 00:25 ("The places' points" below): units without a place 956 -> 0, their
    addresses 19,474 -> 0.
  - The Netherlands' one address stays as the register has it: it names a town the register's own list of towns does
    not hold.
  - No text of a job, a company or a person, and no address's town, is read as an added place; the pinned answers of the
    search and the scope gate stay as they were. So a whole address in an added place leads to no house ("Left" below).
- **Built, off:** FI 3,883,553 - its publisher asks for an application's identifier, got by an e-mail of the operator's.
- **Not built:** GR (points without an id, a town or a postcode), BG (5,107 files of buildings, "all rights reserved"), PT (the
  server shut, dwellings without a house's id), DK and SE (an account, a key, an approved purpose). **No open national file:**
  IE, HU, RO, MT, CY.
- **Reports:** masi `docs/source-reports/places-<cc>.md` for all 28 sources of places (9 green, 19 questionable, none red),
  each with a table of every house-address source of the country, the refused and doubtful ones named. What only the operator
  can do - accounts, keys, applications, decisions - is in masi `docs/sources-waiting-for-owner.md`, with the texts to send.
- **Memory review, 2026-12-24 03:20:** the pods' danger was not the heap (0.3 GB of live data in 3 GB) but direct buffers,
  up to 1.9 GB a pod, made one a picture by the face recognition and freed only by a collection. infra PR 131 bounds them
  (`-XX:MaxDirectMemorySize=768m -XX:SoftMaxHeapSize=2g`: a pod at 3.5 of 6.5 GiB where it stood at 5.8); masi PR 357 keeps
  the buffers between runs.

**The places' points, 2026-12-24 evening to 2026-12-25 02:00.** On the morning of 2026-12-24 only Estonia's places had a
point (4,800; none of the other countries' about 470,000), so "within N km of a town" could work in Estonia alone (plan
115). Three things changed that. A time without a date is of 2026-12-24.
- **Every place source was read once.** Outside Estonia the places had come from the snapshots shipped in the image, which
  hold no point, and no `places:<cc>` had ever run in production. `places:de`, `places:fr` and `places:es` ran first, with
  their added places (above), and gave Germany 47,008, France 35,003 and Spain 58,068 places "a new point or boundary".
  The other 23 - each runs on the 11th of the month and went live after 11 December - were read once each, one after
  another, 22:09-23:28 (the operator's go, 21:50): 20 OK, 3 failed - Denmark, Italy, Poland. Every source's switch and
  schedule are as they were, compared line by line; the 23 run next on 2027-01-11.
  - Places with a point of their own after these reads: 291,684, from 4,800 that morning. AT 19,117 of 19,613; BE 5,188
    of 5,288; BG 5,586 of 8,133; CY 641 of 749; CZ 21,606 of 21,638; DE 47,463 of 50,031; EE 4,808; ES 66,286 of 75,742;
    FI 2,684 of 2,875; FR 35,146 of 43,989; GR 15,010 of 15,544; HR all 7,363; HU 3,210 of 4,438; IE 2,256 of 2,312; LU
    685 of 756; LV 6,885 of 8,618; MT 73 of 96; NL 2,914 of 3,156; PT 3,635 of 5,542; RO 16,991 of 17,033; SE 2,332 of
    2,409; SI 6,330 of 6,494; SK 4,685 of 4,791.
  - Poland: `places:pl` failed at 21:39 (37 s) and at 23:28 (42 s) with "Read timed out", first on a 377 MB file of
    opendata.geoportal.gov.pl, then on a table of stat.gov.pl - masi gives up a stream that sends nothing for 30 s, and
    both servers were slow at that hour. Read a third time 2026-12-25 00:25, when both answered quickly: OK in 24
    minutes, nothing of the source changed. Poland's places with a point 2,575 -> 56,773 of 70,512; `place_part` holds
    its 41,523 parts.
  - Denmark and Italy cannot be read: `places:dk` and `places:it` ended in a connection reset (www.dst.dk, as on
    2026-12-23; www.istat.it), and at 2026-12-25 00:20 neither host accepted a connection from this network at all -
    port 443 timed out, the front page too; production goes out by the same address. Their places have the frame's
    points alone, Denmark 117 and Italy 8,024.
  - Lithuania's source gives no point: 74 of its 24,146 places have one, the frame's.
- **`places:eu` keeps each municipality's point** (the operator's yes of 15:25; masi PR 364, live 21:35). Its first run in
  production, 12:55-13:23, added 1,501 regions with point and outline (NUTS 1: 92, NUTS 2: 244, NUTS 3: 1,165), gave the
  27 countries' rows theirs and put every country's own places under their regions (Germany 11,950 placed, 54,638
  linked): places 475,417 -> 476,918, with a point 4,800 -> 6,328. It gave no town a point: it read a point inside each
  of the EU's 95,066 municipalities and used it only to find the municipality's region. Since PR 364 it keeps that point
  where a place of municipality level has none. It is masi's own point, inside the outline's largest part - not a centre
  and not the publisher's (the file holds outlines only), and it can lie on water; written once, not moved by a later
  file, and replaced by a place source only where that source writes a point of its own. Run again 21:42-22:09, OK:
  39,705 municipalities got theirs (Spain 8,132, Italy 7,890, Czechia 6,258, Romania 3,181, Hungary 3,155, Slovakia
  2,927, Poland 2,477, Austria 2,092 ...). 85,321 had been foreseen; Germany's and France's 45,616 had theirs from their
  own sources that afternoon. Greece and Portugal are held out, as before. The source is off again, its schedule (the
  13th, 06:40) as it was.
- **A place still without a point stands at the middle of its houses** (the same PR, changeset 282): the mean of their
  points, for a place above them the mean of every house under it, in a table of its own beside the places,
  `place_point`; no row of `place` and nothing a `places:*` source writes changes. Written with each read of a country's
  houses and once for the countries read before: that first fill, about two minutes for the 15 countries, put 200,120
  places at the middle of their houses (PL 54,496, FR 35,147, CZ 21,447, LT 19,460, AT 19,216, DE 8,834, ES 8,269, HR
  7,346, LV 6,639, SI 6,302, IT 5,749, SK 3,020, NL 2,864, LU 673, BE 658). A house in a part of a Polish village counts
  into its village's middle. The search takes a place's own point first, else this one; its indexes' form is 3 (plan
  115).
- **The database has 4 GiB** (the operator's decision of 12:35; 2 GiB could not hold Poland's table, above): limits 4Gi,
  shared_buffers 1GB, effective_cache_size 3GB. Proved on the copy 22:42-23:08 - the copy's saved base had never been
  proven and was built anew first (21:40-22:40), its Postgres asks 1Gi an instance since ops PR 206, its node had 1.99
  GiB of requests left before the change - and in production since 2026-12-25 00:58 (infra PR 133, merged 00:57 once
  Poland's read had ended): each instance restarted once, the primary handed over, masi's pods kept running, no alert.
- **Tests.** masi's local tests start Postgres 19 since PR 364, as CI and production run; on 17 a test passed locally and
  failed in CI. One test that judges by the clock failed main's build once (20:13-20:52; nothing was deployed, the build,
  restarted, was green): masi PR 365 judges it by what the request did (live 2026-12-25 01:44), PR 366 does so for eight
  more (open).
- **Left**, as of 2026-12-25 02:00:
  - For the operator:
    - Denmark's and Italy's places cannot be read from this network (above); no retry mends that.
    - The house addresses of Greece, Bulgaria and Portugal (no usable id) and of Denmark, Sweden and Finland (an
      account, a key or an identifier): masi `docs/sources-waiting-for-owner.md`.
    - The credits page on the site: the credits stand in masi's NOTICE alone, and IGN, ELSTAT, Eurostat and the CC BY
      licence ask for them where the data is shown.
    - The finder for added places: a whole address in an added place ("12 Rue de Sébastopol, 98800 Nouméa") leads to no
      house (France 77,406 addresses, Spain 508, Germany 69); the place and its streets are offered in the suggestions.
      Not built: it changes existing answers.
  - For later, nobody's order: Lithuanian villages in the genitive stop at the eldership; Bratislava and Košice have no
    row of their own, only their boroughs.
  - Waiting, nothing to decide: the 484 Thuringian addresses, for Thuringia's next house file; masi PR 366, open.

Sources: the ops reports `docs/eu-free-address-data-sources.md` and `docs/eu-free-job-data-sources.md` (with their
include, investigate, exclude, paid and archive lists in `docs/research/eu-free-job-data-sources/`), and masi
`docs/places-feeds.md` (one places feed per country, judged ready / needs work / GeoNames only).

## Goal

For every EU member state masi turns on: its places (municipalities, settlements, postal codes), its companies (the
company register where it is free), and its job sources (the include list) - each collector seeded off and running only
for a country on the market list, its storage cost said before it is built.

## Where masi is today

- Market list: `market_country` (EE on), the admin's switch, users' scopes (plan 114 phase 1, live 2026-12-12).
- Places: Estonia's (`places:ee`: EHAK, the Land Board's postal codes, GeoNames' former names; 4,812 places), the EU frame
  (`places:eu`, seeded off: every EU country's row and its NUTS 1-3 regions from GISCO).
- Addresses: Estonia's 1,369,879 official addresses (`addresses:ee`), the resolver on every level (plan 115 A4).
- Companies: Estonia's register (`register_company`, 371,595 rows), Estonian only.
- Jobs: Estonian boards and the global sources (ATS feeds, remote boards, GitHub), gated to Estonia in code.
- Production's Postgres: 1.4 GB for masi; the volumes are `local-path` on ten (no size enforced; 406 GB free of 530 GB).

## Design

### Places, in three layers

1. **Municipalities of all 27 from one source: GISCO's LAU 2024** (Eurostat; 95,066 units in the EU-27 - 43 in Latvia,
   60 in Lithuania, 34,946 in France; names, population, area, boundaries in a 1:1M shapefile or a 150 MB GeoJSON). Added
   to the EU frame (`places:eu`), each LAU under the NUTS 3 that holds its point (the frame's own rule for a country's
   regions), kind `LAU`, level MUNICIPALITY - **points only, no boundary** (so layer 2 places settlements by code, or by
   NUTS 3, or loads LAU boundaries then). **Not for Greece, Ireland and Portugal:** their LAU units are not municipalities -
   Greece's 6,142 local communities (332 municipalities), Ireland's 166 local electoral areas, Portugal's 3,092 parishes
   (308 municipalities) - held out: by D1 they are subdivisions, filed when the municipalities they lie in are known. 85,587 municipalities in all; on the real files 1 of
   them (Île-d'Aix) lies in no NUTS 3 of its country and hangs under it; Eurostat's own LAU-NUTS table agrees with every other
   placement (the review, 2026-12-12). Guards: a run reading fewer than 90% of a country's current municipalities, or
   renaming more than 5%, applies nothing; a run without the LAU file touches none. Cost, measured on the real files against the test database: the first run
   writes 85,587 municipalities in 1,001 s (the source's deadline raised to 3600 s), a run after it 54 s; `place` about 64
   MB and `place_name` 22 MB after it; once written, changeset 135's rollback is refused (code before it
   cannot file kind LAU). GISCO's administrative units are "© EuroGeographics", non-commercial use
   - the terms the NUTS frame already runs under. A country whose own feed carries its municipalities with their LAU
   codes (Estonia's EHAK codes are its LAU codes) keeps its own rows; the frame does not write a second one.
2. **Settlements and postal codes per country** (`places:<cc>`, one feed each, as `places:ee`): the official files where
   `places-feeds.md` judges them ready - AT, CZ, FR, LV, LT, LU, MT, SK - then the "needs work" ones; GeoNames' postal file
   (CC BY 4.0, 26 countries, none for Greece) where nothing official is open: DE, IE, PT, SE. Each settlement under its
   LAU municipality - and under its subdivision where the country has one (D1) - by code where the country's file gives
   it, else by the point inside the LAU boundary.
3. **House-level addresses last**, per country turned on, only where plan 115's connections need them: Estonia's
   1,369,879 addresses take part of a 1.4 GB database; the EU's national files, scaled by population, are 100-300 times
   that - tens of GB a copy, two copies, and every base backup on the Pi store. Measured per country before each.
   **Measured 2026-12-24:** 157 bytes a row with the key, so the 16 countries' 126 million addresses are about 20 GB a copy;
   the finder's index adds 8 to 12 bytes a row. The volumes are thin: 344 GB of the databases' disk were free.

### Companies

The 13 registers free in bulk (the job study's "Yes"): Croatia, Cyprus, Czechia, Estonia (in masi), Finland, France,
Ireland, Latvia, Lithuania, Malta, Romania, Slovakia, Sweden - one `register:<cc>` source each, into a register table
that carries its country (today's `register_company` is Estonia's alone). What each gives of website and e-mail is in the
study's "Company registers by country" table (most give neither). The other 14 allow one company per request or a key
on application: read per company, when masi meets one.

**Researched 2026-12-12** (each register requested and measured; notes kept with the session's research):

| Country | Bulk source | Format, size | Live companies | Website in it | Activity code | Storage | Readiness |
|---|---|---|---|---|---|---|---|
| FI | PRH YTJ open data (all companies) | zip of one JSON, daily, 99 MB | 354,630 | 20.9% (the only bulk register with websites) | TOL 2008 main, 99.8% | ~160 MB | ready, Estonia's shape |
| SE | Bolagsverket / SCB bulk file | zip of one TSV (cp1252), weekly, 71 MB | 758,651 | none | SNI main, 99.5% | ~340 MB | ready; sole traders (JurForm 10, personal ID) dropped |
| IE | CRO companies.csv | zip of one CSV, daily, 48 MB | 321,571 | none | NACE v2, 64% | ~145 MB | ready |
| CZ | CSU RES (res_data.csv) | CSV, twice a month, 546 MB raw | 803,395 | none | CZ-NACE, 100% | ~360 MB | ready; 2.08 M natural persons dropped |
| LV | data.gov.lv register + VID tax file (main NACE, CC0) | CSV, daily, 129 + 46 MB | 173,994 | none | from VID, 86% | ~80 MB | ready |
| MT | MBR open data CSV | 22.5 MB | 52,676 | none | NACE titles, 69% | ~24 MB | ready |
| CY | data.gov.cy (2 CSVs joined) | monthly, 93 + 21 MB | 216,314 | none | none | ~100 MB | ready with a join |
| RO | ONRC on data.gov.ro (3 CSVs, a new slug a month) | 699 + 93 MB | 1,316,937 | 0.46% (and junk) | CAEN, all authorised, no main | ~590 MB | ready with joins |
| LT | Register of Legal Entities CSV | monthly, 146 MB | 221,742 | none | none | ~100 MB | partly: no address, 10 weeks old |
| FR | Sirene (legal units + establishments) | 1 GB + 2.9 GB zipped | 1.25-2.5 M companies (publisher) | none | NAF main | ~0.6-1.1 GB | heavy: a decision on size |
| HR | Sudski registar API (OAuth2) | paged API | 182,724 (publisher) | e-mail table | NKD main | ~80 MB | blocked: needs the operator's registration |
| SK | RÚZ API, one call per company | API only | ~1.95 M ids ever | none | SK NACE main | ~150 MB (est.) | a decision: ~1.95 M calls |

About 6-7.5 M rows and 3-3.5 GB with Estonia. Every register: the key becomes country + code (a Czech or Slovak 8-digit
IČO looks like an Estonian code); natural persons are dropped by legal form before storing. Build first: Finland, Sweden,
Ireland; then Czechia, Latvia.

### Job sources

The include list's rows per country (`include-list.tsv`, 97), each its own collection path; a host on the exclude list is
never read. The global sources masi already reads take the market list since masi PR 335 (plan 114 phase 5, 2026-12-22).

### The gate

Plan 114 phases 4 and 5 turn masi's Estonia gate into the market list's: a country turned on is collected, one off is
not updated (nothing closed or deleted). Until then every new collector is built and tested but runs for Estonia only.

## Phases (one PR each, failing test first; each source seeded off)

| # | What |
|---|---|
| P1 | **masi PR 302.** The LAU frame, as above. Run in production 2026-12-24, 12:55 and 21:42; since masi PR 364 it keeps each municipality's point where the place has none ("The places' points" above) |
| P2 | **masi PR 304, live 2026-12-13.** Latvia's places (`places:lv`: VZD's cities, municipalities, parishes, villages, former names from the historic files, postal codes from the building addresses) - the pattern for the others |
| P3... | The other ready countries, one each: **LT (PR 305), CZ (PR 306), AT (PR 307), FR (PR 308), LU (PR 309), MT (PR 310), SK (PR 311), all live 2026-12-13**; **NL + RO (PR 314, live 2026-12-13 22:19), ES IT FI DK BE PL (PR 317, live 2026-12-14 01:14: search folds Danish æ/ø/å, Polish ł, ß, ’ and keeps the å→a / ø→oe spellings in `place_name.search_alt`), Bratislava and Košice as their Staré Mesto's other names (PR 318, live 2026-12-14 02:29) - 17 countries hold places**; **the "needs work" five, HR BG CY HU SI (PR 319, live 2026-12-14 08:59: Croatia from DGU's INSPIRE units and addresses, Bulgaria from NSI's EKATTE with 2,512 former names, Cyprus's 2024 reform joined to the frame's 615 old codes, Hungary from KSH's gazetteer, Slovenia from GURS's WFS; search folds đ and ς, changeset 162) - 22 countries hold places**; **the last five, DE GR IE PT SE (PR 320, live 2026-12-14 17:26; each had been judged "GeoNames only" and each has an official open source: Destatis + BKG's GN250, ELSTAT, CSO/Tailte Éireann (Ireland's LAU units are its 166 LEAs), DGT's CAOP, SCB) - ALL 27 EU COUNTRIES HOLD PLACES (Greece without postcodes: GISCO's are CC BY-SA, the operator's call)**. **Outside Estonia each source first ran in production on 2026-12-24: DE, FR, ES at 16:22-18:29, the other 23 at 22:09-23:28 (20 OK); PL OK at its third read, 2026-12-25 00:25; DK and IT cannot be reached ("The places' points" above)** |
| G | Plan 114 phases 4-5: the gate reads the list; a country can be turned on once its places are in |
| R0 | **masi PR 313, live 2026-12-13 20:27.** The registers' foundation: the register table carries its country, a company's key is (country, register code) - Estonia's rows EE - and the partner API takes and gives a company's country with its code. Changeset 144; its rollback refuses (RAISE) while any row of another country is held - past the first foreign register it is one-way. The 12 bulk registers' notes go in masi `docs/register-research/` with it |
| R1... | Company registers, one country each, all seeded off, the first read the operator's Run now: Finland (**PR 316**, read 2026-12-14), Sweden, Ireland, Czechia (its licence found 2026-12-23: CC BY 4.0), Latvia; **Malta, Cyprus, Lithuania, Romania (PR 349), Slovakia, France (PR 350; 7.5 M companies, ~1.8 GB)**. Left: Croatia - a free key in the operator's name |
| J1... | Job sources per country, by the source's key; IT adverts open on 2026-12-23. **LV** `nva` 26, `meetfrank:lv` (PR 336). **PR 349:** SE `jobtech` ~3,400, CZ `mpsv` 966, SK `mpsvr` 166, FI `vantaa` 0, NL `werkenvoornederland` 359, FR `csp` 491 and `iledefrance` 7, BE `infrabel` 1, ES `feinaactiva` 62, `jcyl` 10, `madridempleo` 0, `aragon` 28, IT `inpa`, GR `diavgeia` 5 a month. **PR 350:** DE `servicebund` 608, `karrierenrw` 76, `stellenmarkt` 7, AT `brz` 38, `linz` 2, BG `devbg` 1,350, `iisda` 0, PL `rekrutacjegov` 12; EU-wide `arbeitnow`, `jobdata`. **PR 355, live 2026-12-24:** BE `forem` 308 offers, 197 jobs at its first run (the Forem's open list of every offer on its site). Not built: `adzuna` and `labonnealternance` (a free key in the operator's name each), `ktn` (3 notices, none IT, written permission asked), GovData and data.gv.at (catalogues), `nabory` (replaced by `rekrutacjegov`). The study found no open national source for CY DK HR HU IE LT LU MT PT RO SI. cv.lv and Visidarbi.lv are not built. **Private employers' own boards need no list of ours:** the monthly board census reads every public board of nine vendors (Greenhouse, Lever, Ashby, Teamtailor, Personio, BambooHR; Pinpoint, HireHive, Traffit since PR 349) and judges it by the market list since PR 349 - by Estonia alone before, so Latvia counts from January's census |
| H... | **masi PRs 351, 354, 356, 359 (2026-12-24).** `houses:<cc>`: 16 countries built, 15 on and read (120,795,557 addresses), Finland off; see "House addresses" above. Used by plan 115's A5-A7 (live 2026-12-24 12:37): an address of the 15 countries is found to its house. The places they name and masi lacked: added to `places:de`, `places:fr`, `places:es` (masi PRs 362, 363), Poland's parts counted under their localities (PR 364), all live 2026-12-24 |

## Handing a country's municipalities from the frame to its own feed (P2 on)

A country whose own feed carries its municipalities with their LAU codes (Estonia's does; Latvia's will, by its ATVK
codes) gets none from the frame. When such a feed lands for a country the frame already filled, the frame's next run
retires that country's `LAU-<code>` rows, each with its successor the feed's municipality of the same LAU code - so
anything pointing at the old row follows it, and a retired row ranks below the current one in search. Rollout order: the
feed's PR seeds `places:<cc>`, then places:eu is run by hand once.

## Seeding a country from its snapshot (found 2026-12-13)

A fresh country is seeded at masi's start from its feed's snapshot. Latvia's 8,610 places took 4 min 45 s on the cluster
(the pod unready, its rollout 547 of its 600 s), against 7 s on a workstation. The cause, proven with EXPLAIN: inside the
seed's transaction the table's statistics still counted none of the country's rows, so the planner took the new rows
for one and ran the hierarchy link's self-joins as nested loops. masi PR 305 analyzes the table after a write of 1,000
or more new places (in the same transaction, before the link), and seeds in a background thread. A country's
`masi_places` reads NaN while it is being seeded (for 45 minutes at most), not 0 - only before a pod's first count, 60 s
after its start, does every country read 0. Every empty country is marked as
being seeded from the start (PR 306), so none reads empty while the countries before it seed. Lithuania's 24,132 places
then seeded in 14 s in production (write 10.1 s, link 3.7 s), Czechia's 21,614 in 15 s (write 10.7 s, link 3.6 s).

The hand-over's order, from masi PR 308 on: the unit's code, then its code's latest former name (F + code, or F + code
+ . + n numbered in the order they ended), then the one municipality of its name - the name came first before, and would
have given LAU 2024's Filain (Aisne, merged into Pargny-et-Filain) to the Filain of Haute-Saône. It is one set-based
statement: France's 34,946 units took 347 s as a subquery a row, 0.35 s so.

The hand-over above has had nothing to hand over in test: places:eu is seeded off and has never run there (no NUTS or LAU
rows on 2026-12-13), so each country's regions sit directly under the country. Production's places:eu is seeded off too
(its rows not read - no database read there). The frame's first run places the own municipalities by their LAU codes.
Production's first run was on 2026-12-24, 12:55-13:23 ("The places' points" above).

## Decisions

**R0. A company's identity - DECIDED 2026-12-13: country + register code, the partner API included** (the operator's
answer). A Czech or Slovak 8-digit IČO looks like an Estonian registry code: a code alone would merge two countries'
companies. Every register row, company and figure carries its country; the partner API names a company by both.

**D1. Places between a municipality and a settlement - DECIDED 2026-12-12: a new level, SUBDIVISION** (the operator's yes to the
proposal below; Latvia's parishes, Lithuania's elderships; Eurostat's LAU units of Greece and Portugal belong here too,
filed when their municipalities are known; Ireland's local electoral areas cut through towns - Dublin and Cork span
several - so a settlement cannot lie under one: Ireland's are decided when it is filed). **Built:** masi PR 303 -
changeset 136 (`place.subdivision_code`, SUBDIVISION in the level check), a settlement under its subdivision where it names
a current one of its own municipality, else its municipality. Latvia's 511 parishes (pagasti) lie inside its 43 municipalities
and hold its 6,255 villages; Lithuania's elderships (seniūnijos) are the same; and Eurostat's LAU units of Greece, Ireland
and Portugal are this level too (communities, electoral areas, parishes). Plan 115's levels (country, NUTS 1-3,
LAU, settlement, district) have no level for them. Proposed: a new level, SUBDIVISION, between MUNICIPALITY and
SETTLEMENT - a settlement under its subdivision where the country has one, so "anywhere in Kaunatas pagasts" holds its
villages. The alternative: parishes as settlements beside their villages (no new level; a parish then holds nothing).
