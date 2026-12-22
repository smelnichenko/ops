# Plan 114 — masi: each user's own scope (countries, remote work)

**Status:** reviewed 2026-11-11 (architecture: 4 critical, 15 warnings, all merged below). **The operator accepted all six
decisions as proposed the same day,** then amended them: an admin settings page, for admins, configures the countries
list (Estonia to start; people's connections use it too; turning a country on is entering a new market); each user
chooses which data classes - companies, people and the rest - the country filters apply to; every masi entity has a
location, physical or virtual, to sort by; the database's performance is a design concern; Estonia's addresses - cities
and the like, with postal codes - are kept, updated periodically, renames supported; a country an admin clears from the
list keeps its data (the filters change and its subsystems stop updating it); other countries' address sources come
later, following the admin's list; addresses easily searchable, on something we run in place of Elasticsearch.
Phase 0 (Estonia's official places, kept current by masi), then 1-3, are next. Asked for by the operator: the countries'
scope and remote jobs configurable per user account in the app's settings (2026-11-11), after deciding that where a
company posting remote or work-from-home positions is located does not matter (2026-11-10).

> **2026-12-12: masi works at EU level** (the operator: the Estonia-only rule is revoked). The market list is the EU's 27
> member states, Estonia on from the start; collectors for every EU country follow (places, company registers, job
> sources - the ops studies `docs/eu-free-address-data-sources.md` and `docs/eu-free-job-data-sources.md`, masi
> `docs/places-feeds.md`), each switched on with its country. Phase 1 shipped as masi PR 301, amended by its full
> review: below, "A scope", "The admin settings page" and the phase table say what changed.

> **2026-11-12:** jobs', companies' and people's addresses and the search by address and by range moved to
> [plan 115](115-masi-addresses.md): its address model (many addresses per entity with roles, a full level hierarchy,
> Estonia's house level, OpenSearch as the search index) replaces this plan's "Every entity has a location"
> (`loc_*` columns) and phase 3d's distance; travel time (3e) and the per-user reach cache for it stay here. Place
> upkeep guards and self-healing are a later plan.

## Goal

1. **Each user sets their scope in the app,** per kind of data: the countries for jobs (and how remote jobs count), for
   companies, and for people.
2. **Each user sees, is matched to and is told about only the jobs, companies and people in their scope.**
4. **Every masi entity has a location, physical or virtual,** shown and sortable in every list (plan 112's practice).
3. **masi collects for the countries an admin has turned on, and nothing beyond them** (plan 110's rule, generalised:
   the list starts as `{EE}`). Jobs and people alike. **Turning a country on is entering a new market.**

Until this ships, Estonia stays the only scope. A user with no saved scope has the default: every country that is on,
remote open to them counted - today exactly `{EE}`, so the first phases change nothing anyone sees.

## The one choice that shapes the rest

**Collection follows the countries an admin has turned on (the markets); a user's picks only narrow what that user sees.**
- A user can pick only countries that are on. An admin turns a country on in masi's admin settings, and only then does
  masi collect for it: its jobs and its people.
- The gate, `ScopeWatch` and the sweep stamp read the market list, which changes rarely and only by an admin. A user
  editing their settings never restarts a sweep, never widens collection, and never closes anything.
- Why: the union of user picks as the gate (the first draft) let an empty or shrunk union close the registry (any bug, or
  the operator's account disabled), let any user widen collection unasked, restarted every sweep on every settings edit,
  and closed a dropped country's listings at once.

## Where masi is today (HEAD 1c46af9 plus the open timezone PR)

- **The scope is a store-time gate,** fixed in code: `EstoniaScope.posting` and `person`, with `EstoniaReach` and
  `Countries` (pinned by `EstoniaGatePinTest`). It runs in `RegistryService` (`:249` people, `:333` listings of every
  source but `manual`). `ScopeWatch` runs on every pod every 600 s and **closes** open listings the gate rejects, rebuilt
  from the job's first-source-wins fields (`job.country`, `remote`, `remote_scope`); `job_listing` has no such columns.
- **Remote is not a switch:** it is the `openRemote` / `admits` / working-hours branch of the gate.
- **Collectors filter by Estonia in code and config:** `EstoniaReach` in `AtsCollector` (`:146`, `:211`, `:244`, `:405`,
  `:447`, `:507`), `IcimsCollector:86`, `PersonioFeed:74`, `CvKeskusCollector`; GitHub's searches from `PLACE_NAMES`;
  `EstoniaScope.ABROAD` hard-codes Latvia, Finland, Riga...; seed config `country` EE, MeetFrank `countryId`; LinkedIn
  stamps EE. Estonian boards (cv.ee, cvkeskus, cvpro, Töötukassa, TeamDash) and registers (Äriregister, EMTA, ITL) hold
  Estonia's inventory alone.
- **Users:** identity from the gateway JWT (`GatewayUser`); `users` mirrors every platform user (chat and chess too,
  disabled ones included, no JOBS flag). Per-user tables key on `user_uuid` with no FK to `users`. **No per-user settings
  store exists;** `app_flag` is global.
- **Read paths:** `GET /jobs` (filters `country` exactly on `job.country`, often null; `remote` by type), job detail,
  similar, listings, companies and their figures, dashboard, `/stats` and `/stats/daily`, reports and the weekly digest
  (built from the stored global report alone), the partner API.
- **Background lanes ignore scope:** analysis, word scoring (`MatchService`), AI matching (`MatchingLane`), auto-tune and
  retune (`TuningService`, `jobsWithoutPackageIn`). The match alert goes to the operator's channel for any user's CV.

## Design

### A scope

`Scope = (jobs: countries + remote, companies: countries, people: countries)`, each a non-empty set of ISO-2 codes of
countries that are on.
- **jobs.countries:** where the user can work. None (null) follows the list: every country that is on, one turned on
  later included - the default, and what a user with nothing saved has. Otherwise at least one, only countries that are on.
- **companies.countries, people.countries:** default "the same as jobs" (one list for most users, kept in step when the
  jobs list changes); a user may set either separately - Estonian companies but people from every market, say.
- **remote:** `ALSO` (default, today's rule): on-site and hybrid jobs in the countries, and remote jobs that can be done
  from them. `ONLY`: remote jobs alone. `OFF`: on-site and hybrid alone.
- A job of unknown work form counts as on-site or hybrid (it is shown under `ALSO` and `OFF`, not `ONLY`).
- Where the employer sits never matters (the operator, 2026-11-10).

### Judging each listing once, reading per user

Each listing is judged once against the market list, and the verdict is stored **on the row itself** as two small arrays
of ISO-2 codes (design for speed: see "Database performance"):
- `reach_onsite char(2)[]`: the market countries where it is on site, hybrid, or of unknown work form (unknown counts as
  on-site);
- `reach_remote char(2)[]`: the market countries it can be done remotely from - located there and remote, or open to
  them by region, by naming them, or by working hours.

A **job's** arrays are the union of its open listings' (a closed job keeps its last), recomputed under the job lock in
`ingestOne`, `closeListingsOf` and `mergeDuplicates`, and written only when they change. `manual` listings get arrays too
(`EE` when they state nothing). Listings of open and closed jobs alike.

**A user's filter**, one indexed predicate on the job row: `ALSO`: `reach_onsite && :c or reach_remote && :c`; `ONLY`:
`reach_remote && :c`; `OFF`: `reach_onsite && :c`. **When the user's countries cover the whole market list and remote is
`ALSO`, no filter is added at all** - every user today, and most later.

**Listing fields:** a changeset adds `country`, `remote`, `remote_scope` to `job_listing`, filled at ingest, so each
listing is judged on its own words. Until each source's next run fills them, a re-judge uses the job's fields.

**Reads by id stay unscoped:** `/jobs/{id}`, packages, links in alerts and the digest. Removing a country never hides a
user's applications in flight.

### Every entity has a location

`Location = (kind: PHYSICAL | VIRTUAL, country: ISO-2 or null, region: EU | EEA | EUROPE | EMEA | NORDICS | BALTICS |
WORLDWIDE | null, place: text or null)`. **Physical:** a place on the map (an office, a home address, a town). **Virtual:**
a presence with no place - remote work, a website, an online meeting, a mail domain - placed by the country or region it
serves when it says one.

**One primary location per entity, for showing and sorting;** the reach arrays (above) for filtering, since a job or company
can reach several countries. Stored as `loc_kind`, `loc_country`, `loc_region`, `loc_place` on the root entities; the
others take theirs from what they belong to.

| Entity | Its location |
|---|---|
| Listing | its own words: a place (physical) or remote with its scope (virtual) |
| Job | its open listings': the first physical one, else the first virtual one; a closed job keeps its last |
| Company | its registered address (physical; an Äriregister code is `EE`); else its website's country-code domain or its jobs' (virtual) |
| Person | the place they state (physical); else where they were found: a register's country, or GitHub with no place (virtual, no country) |
| Contact | the person's or, failing that, the company's |
| Source | virtual: the board's site and the market it serves (cvkeskus `EE`, Jobicy `WORLDWIDE`); an employer's own board takes the employer's |
| Calendar event | its meeting place (physical), an online meeting (virtual), else the linked job's or company's |
| Inbound mail | virtual: the sender's country-code domain, else the linked company's |
| CV version | virtual: the market its language serves (`et` -> `EE`, `en` -> none) |
| Report | virtual: the market list it covers |
| Package, match, override, activity, run, lifecycle event | the job's, company's, person's or source's they belong to (a join, not a copy) |
| Internal rows (flags, LLM calls, fingerprints, rejections, pictures, register placements) | their parent's; not shown |

**Sorting** (one rule for every list): by the country's English name (a region's label when there is no country, after the
countries; no location last), then physical before virtual, then the place text. Server-side for paged lists, as plan 112
requires; a `Location` column on every list that shows one of these entities.

**Filtering** stays on the reach arrays: the location says where an entity is, the reach says which markets it counts for
("remote, EU" is one virtual location reaching every EU country that is on).

### Distance and travel time from a point

The operator, 2026-11-11: a radius from a point or an address (home, say) to search by distance, generic - which
suburbs can be reached by transport, from a job's location too - on something geospatial. A user's filter can hold a **reach**: an origin, a measure and a limit -
`Reach = (origin, measure: DISTANCE | TIME, limit, unit: km | mi | min, mode: STRAIGHT | CAR | TRANSIT | BIKE | WALK,
depart: weekday 08:30 by default for TRANSIT)`. "Within 30 km of Saku", "within 45 min of Mustamäe by public transport".
It narrows any list of entities with a physical location (jobs by their place, companies by their office, people by their
stated place); remote and virtual locations are untouched by it and follow the remote choice.
- **Points:** each place gets a point (`lat`, `lon`, WGS84): a settlement's from EHAK's own polygons (the shapefile beside
  the DBF the feed already reads; L-EST97, EPSG:3301, converted), a county's and municipality's the same way, a former
  place its successor's; GeoNames' postal points (already in its file) cross-check them (a settlement more than 5 km from
  its postal points is listed in the run's note). Tallinn's and Tartu's districts (LINNAOSA) give finer points than the
  city. Phase 0b/3a resolve each listing's place to a `place_id`; `job.loc_place_id`, `company.loc_place_id`,
  `person.loc_place_id`, each indexed.
- **The origin** is the user's own: a place from the list (settlement, district or postal code, through `/places/search`)
  or a point picked on a map. No street addresses are kept and no address leaves the cluster: no outside geocoder.
  Never shown to another user.
- **Computed once per user, never at read time** (the operator, 2026-11-11: a user's distances cached once the
  filter is used, nothing recalculated): `user_reach_origin(user_uuid, mode, origin_of, computed_at)` (what
  the rows were computed from) and `user_reach(user_uuid, mode, place_id, km real, minutes smallint)`, PK `(user_uuid,
  mode, place_id)`, indexes `(user_uuid, mode, km) include (place_id)`, `(user_uuid, mode, minutes) include (place_id)` and
  `(place_id)`; on `job`, `(loc_place_id) where status = 'OPEN'`; ~5,000 rows (about 1 MB with indexes) a user and mode, written only for a user who sets a reach (lazily, on saving it, in one batch), for the modes they use. A list's
  filter and its sort by distance are then a join on `loc_place_id` with a range on the cached value - no distance or
  route is computed while reading. The cache is rewritten only when its inputs change: the user's origin (all their rows,
  `origin_of` = the origin's digest), a place added or its point moved (that place's rows for every user, nothing else),
  and for TRANSIT the timetable's weekly refresh (only users with a TRANSIT reach). Turning the reach off deletes the
  user's rows (a cache, not data).
- **Distance (km/mi):** filled in Postgres by `cube` and `earthdistance` (contrib, in production's Postgres 18 image;
  PostGIS is not in the CNPG image and is not needed at this scale) - one `insert ... select earth_distance(...)` over
  ~5,000 points, milliseconds.
- **Travel time (min):** filled by a routing engine, self-hosted: OpenTripPlanner (or R5, chosen in a spike) on
  Estonia's OpenStreetMap extract and the national public transport timetable (GTFS, Transpordiamet, daily) - car, bike,
  walk and transit in one service, asked once per origin and mode for the minutes to every place's point (one
  one-to-many request, not 5,000).
- **A job with a coarse place** (only "Harju maakond" or "Estonia") has no point: under a reach it is kept or left out
  by a switch beside the filter ("include jobs with no exact place"), off by default, and counted ("12 more with no exact
  place").

### Companies and people, judged once too

- `company.reach char(2)[]`: the market countries it is registered in (an Äriregister code is `EE`) or hiring in (a job
  of its reaches the country). Rewritten when the company is registered or merged and when its jobs' arrays change.
- `person.reach char(2)[]`: the country of the place the person states (by `CountryReach`), or of a register listing
  them (Äriregister's people are `EE`). Rewritten when the person is captured or merged.
- The user's filter is `reach && :c` on the row, skipped when their list covers the market list. Read paths: `/companies`
  and their figures and contacts, `/persons` and `/persons/of-company`, `/contacts` (the person's array). Reads by id stay
  unscoped, as for jobs.

### Database performance

Measured in production 2026-11-11: `company` 28,953 rows, `person` 11,956, `contact` 11,994, open jobs 1,410, open listings
1,709, `register_company` 371,595 (the register's index). Designed to stay fast at ten times that, when markets are added.
- **No reach tables, no joins:** the arrays live on the row, each with a GIN index (`gin (reach_onsite)`, `gin
  (reach_remote)`, `gin (reach)`); `&&` with a handful of codes is an index scan, and the planner ORs the two job indexes.
  A market list has a few countries, so the arrays stay tiny.
- **The common case costs nothing:** no predicate when a user's lists cover the market list.
- **Sorting by location never computes:** `loc_sort text` is written with the location (the country's English name or the
  region's label, kind, place, lower-cased), with a btree index `(loc_sort, id)`; on `job` a partial one `where status =
  'OPEN'`. Paged lists that can grow large (companies, people, the register) page by key (`where (loc_sort, id) > (...)`),
  not `OFFSET`.
- **Derived locations** (packages, matches, activity, runs) sort through a join to their parent's indexed `loc_sort`: the
  parents are small and the foreign keys are indexed (`SchemaIntegrityTest`).
- **No write churn:** arrays and locations are compared before an update and written only when they differ, so the WAL and
  the GIN indexes see changes, not traffic; a `reach_of text` column holds the market-list digest a row was judged under,
  and only rows whose digest differs are re-judged - once per market change, in batches, never every `ScopeWatch` sweep.
- **masi shares its Postgres** (CNPG `schnappy-production-postgres`, primary + standby, direct to `-rw`, no PgBouncer) with
  monitor, admin, chat and chess: an index on a table that can be large is built `CREATE INDEX CONCURRENTLY` (a Liquibase
  changeset with `runInTransaction="false"`), never locking writes; checks and EXPLAINs run on the standby (`-ro`).
- **Backfill in batches** of 1,000 rows per transaction with a pause between, idempotent and resumable, outside the busy
  collection minutes; the gauge `masi_rows_without_reach{kind}` shows the rest.
- **Every list is paged, everywhere** (the operator, 2026-11-11: paging everywhere, never a result list of
  millions): every endpoint that returns rows takes a page size clamped on the server (default 50, at
  most 200; a larger request gets 200, never more), large or ever-growing tables page by key, not `OFFSET`; a count is
  shown capped ("10,000+") where an exact count would scan; no client loop fetches every page; no service loads a large
  or growing table into a `List` (streamed or batched instead). A reach join is paged like any list (`LIMIT` on the
  joined result). An architecture test fails the build on a list endpoint without a clamped page.
- **Measured before each phase ships:** `EXPLAIN (ANALYZE, BUFFERS)` of every new or changed list query on production's
  standby (read-only), pasted in the PR; budget **p95 under 50 ms** for a list page and its count; after deploy,
  `pg_stat_statements` compared with the week before.

### The gate on the market list

- `EstoniaScope` becomes `ScopeGate(on)`, `EstoniaReach` becomes `CountryReach` per country, from data (below).
  **Kept** = the posting reaches a country that is on. Today that is exactly `{EE}`.
- **ScopeWatch** closes only a posting that reaches **no country ever on the market list** - never one whose country is
  merely off - read from the database after its open-postings query (no per-pod cache). **A market list that is empty or cannot be read closes nothing:** the sweep logs, alerts and leaves the gauge
  stale. `EE` is a floor that cannot be removed without a code change.
- **Turning a country off deletes and closes nothing** (the operator, 2026-11-11): it changes the filters - views,
  matching, reports and digests stop showing its jobs, companies and people - and the subsystems stop updating its data:
  collectors stop asking for it, its places source stops, its listings are neither refreshed nor miss-counted (a sweep
  does not count misses for a country that is off). Its rows stay exactly as they were, open ones open; turning it on
  again resumes from there. No wave of closures and reposts in the reports.
- **Sweep stamp:** a digest of the market list joins `Collector.reading(config)`, snapshotted into `CollectContext` at
  run start; `RegistryService.listings` gates with that snapshot, so a change during a run neither mis-stamps nor half-gates
  it. The gate pin covers the new classes and the country data file.
- **People** follow the same list (the operator, 2026-11-11): the person gate keeps a person whose own stated place is in
  a country that is on; GitHub's place searches come from each country's place names; `masi_out_of_scope_rows{kind="people"}`
  counts against the countries ever on the list; a country turned off hides its people from the views and stops their
  updates - they are never deleted or closed, as today. The runbooks `MasiOutOfScopeRows.md` and `MasiOutOfScopeNotCounted.md` say "the countries that are on".
- **Partner pushes** are gated on the market list. The scope is a relevance filter, not an access boundary: the partner
  API stays unscoped.

### Estonia's official places (phase 0, before the rest)

masi's Estonian places are a hand-made list today; cvkeskus' cards named Laagri and Loo, which it lacked, and their
postings were dropped as abroad (2026-11-10). Replaced by the official data:
- **Settlements: EHAK,** published monthly by Maa- ja Ruumiamet (the Estonian Land and Spatial Development Board) - every
  county, municipality and settlement (city, small town, village, city district) with its type and the units it lies in
  (`asustusyksus` attributes `ANIMI`, `TYYP`, `ONIMI`, `MNIMI`). Use not restricted; credit the Board and the data's date.
- **Postal codes:** assigned by Omniva. Read from GeoNames' Estonian postal file (`download.geonames.org/export/zip/EE.zip`,
  CC BY 4.0), which gives each of its 5,293 codes **with its settlement's EHAK code** (Laagri alevik 76401, Loo alevik
  74201): joined by code, no name matching. Omniva's own file and ADS's extracts as the cross-check.
- **Measured 2026-11-11:** EHAK `asustusyksus` (exported 2026-11-01) holds 4,715 settlements - `TYYP` 3 alev, 4 and 5
  linn, 6 linnaosa, 7 alevik (185), 8 küla (4,459) - each name with its type word ("Loo alevik", "Loo küla"; matched
  without it, compounds like "Mäeküla" whole), 394 names in more than one parish; the DBF is cp1257, not UTF-8.
- **Kept current by masi itself:** a source `places:ee` (a collector like any other: a cron, runs on the Sources page,
  its failures alerted) reads the downloads monthly, after the Board's beginning-of-month release, and updates table
  `place (country, code, kind, name, municipality_code, county_code, successor_id, source_date, retired_on)` - keyed by the
  source's own code (EHAK's `AKOOD`), never by a name - diff-only, every run's added, renamed, merged and removed places on
  its run row.
- **Renames and merges keep every name:** `place_name (place_id, name, search, valid_from, valid_to)` and `place_postal (place_id, code, valid_to)` holds each name a place has
  had. A rename adds the new name and closes the old one's validity, and **the old name still matches**, to the same place:
  boards and people write old names for years. A merged or abolished settlement is a FORMER place with `successor_id` its successor
  (today: the settlement of the same name in its municipality, else in its county, from GeoNames' stale entries; ADS's
  history extract nr 9 when it can be fetched by script), and its names match it. So an update never drops a posting or a person
  by a rename; a name that leaves Estonia's places entirely (none expected) stays as a former name, so it still matches.
  Countries keep their former names the same way (`Countries` aliases: Turkey/Türkiye, Czech Republic/Czechia). Hosts on masi's egress allow-list (`s3.pilw.io` for EHAK, `geoportaal.maaruum.ee` for postal codes - the Land Board's address file, since plan 115 A3b - and `download.geonames.org` for former settlement names; production allows any host, the chart's default list needs all three).
- **A fresh database and the tests** start from a snapshot in masi's resources (the same columns, its source dates in its
  header and in `NOTICE`); the service brings it current. A run that reads nothing changes nothing and fails.
- **No guards (the operator, 2026-11-12: the guards dropped, with no mass retirement after a source's
  failure) - DEFERRED the same day (guards and self-healing left to a later plan): until that plan, masi's places:ee runs WITH
  the guards below and retires a place on one read that lacks it.** The
  "far fewer places", "postal codes" and "mass rename" guards and Force update go: they compared a read with the
  database, so a hand edit looked like a mass rename and the guard protected the damage. Every run writes the source as
  it is. Proposed in their place, no thresholds anywhere, **awaiting the operator's decision** (report of 2026-11-12):
  (A) each place keeps what its source last gave - a source rename becomes a former name, a hand edit is overwritten and
  never becomes history, a row no source gave is removed by masi (or kept retired: operator's choice); (B) a read is
  accepted only when well formed - complete file (zip checksum, DBF record count) and every name in the Estonian
  alphabet plus "å" and "/" (all 4,812 production names pass), so a changed charset fails the run; (C) a retired place
  still counts for matching and the Estonia rule, so a source that misbehaves drops no posting and the next good read
  brings the places back; (D) `TRUNCATE` refused on the place tables (row triggers do not fire on it); (E) rows stamped
  "manual" counted hourly: an alert, or an alert and a Run now of the country's source (operator's choice).
- **Searchable, in Postgres:** nothing like Elasticsearch runs on the platform (logs moved to ClickHouse, an analytics
  store); masi's own database already has `pg_trgm`, and `unaccent` is available. `place_name.search` = the name
  lower-cased and without diacritics (folded in Java, `Places.searchable`, so the index needs no `unaccent`), with a GIN trigram index (`gin_trgm_ops`); postal codes indexed too.
  `GET /places/search?q=&country=&limit=` answers by trigram similarity, a prefix first ("parnu" finds Pärnu, "tallin"
  Tallinn, "10148" its settlement), a former name shown with the current one ("Kohtla-Nõmme -> Toila vald"). One query, in
  the same transaction as everything else, no copy kept in sync. Budget as the lists: p95 under 50 ms, EXPLAIN on the
  standby in the PR. Street-level addresses (ADS's full extract, about a million rows) fit the same table and index if a
  later phase needs them. The gate does not search: it matches through its in-memory lookup.
- **The places' version joins the sweep stamp** (a digest of the names that match, old ones included, read at run start
  like the market list; a rename that only adds a name still changes it, as any reading change does), so an update begins running sweeps again, as a code change does. A settlement the update removes (municipalities
  merge) closes nothing: its names stay as former names of its successor, or of Estonia when none is known.
- The gate's pin test pins the matching code; the data is pinned by its version in the stamp.
- **Matching, without false keeps:** village names are often words ("Kuu", "Ala", "Ida", "Loo" is one too), so the full
  list matches **only in place fields** (a location, an address, a remote scope), never in a title or a description; the
  hand-made list of towns, counties and address words stays for free text. A postal code counts only beside a settlement it
  serves or "Estonia"/"Eesti" in the same field (Finland's codes are five digits too). Matching by lookup (a token and
  bigram map), not one regex of 4,700 names.
- **Measured before it ships:** every open listing and every person in production judged by the old list and the new; the
  difference is listed in the PR (expected: only more kept, each one checked against its posting); `READING` raised.

### One place from several address sources

The operator, 2026-11-11: address duplicates from several address sources resolved with care. A
country's places come from more than one source (Estonia: EHAK, GeoNames' postal file, the Board's own postal codes;
later each market's own). They are never stored as separate places that happen to share a name.
- **One source is the country's authority** (Estonia: EHAK): its code is the place's identity (`place.country, code`).
  Every other source only adds to a place - postal codes, a point, a name - through
  `place_source_ref(place_id, source, source_code, method, score, seen_at)`, unique on `(source, source_code)`, so a
  source's own record maps to one place and its next run finds the same one without matching again.
- **Matching a record to a place, strongest first, and recorded:** (1) the authority's code when the record carries it
  (GeoNames' admin3 = EHAK); (2) a code it carried before, through the place's history (a renumbered code: Saku); (3) the
  searchable name without its type word ("Loo alevik" = "Loo") within the same municipality, else the same county;
  (4) with points, the nearest place of that name within 5 km; (5) a postal code that place already holds. A step
  decides only when it leaves exactly one place: two candidates are a tie, never a guess.
- **Resolving an entity's address to a place** (a company's registered address, a posting's location, a person's stated
  place; the operator asked whether nearest-neighbour search is the way, 2026-11-11): text first, never a nearest point
  for text. (1) A code the source gives: the Business Register's addresses carry their EHAK code (and the ADS address
  id) - a company's place is a lookup, no matching; a postal code through `place_postal`. (2) Text parsed into its levels
  (settlement, municipality, county, country: "Tallinn, Harjumaa, Estonia", "Peetri alevik, Rae vald") and each level
  looked up exactly - searchable name, type word aside - inside the level above it; a tie stays unresolved. (3) Only
  then trigram similarity (pg_trgm, the search's index) for a misspelling ("Tallin", "Parnu"), inside the same parent
  and above a threshold. (4) A point (a map pick, an ATS's coordinates): the settlement whose EHAK polygon contains it
  (JTS in the service; nearest points only to pick the candidate polygons), never the nearest centre - a point near a
  boundary is often nearer the neighbour's. Each resolution keeps its method (`CODE`, `POSTAL`, `EXACT`, `FUZZY`,
  `POINT`, `MANUAL`) and score on the entity, so fuzzy and tied ones can be listed and fixed.
- **Address levels with weights** (the operator, 2026-11-11: levels of address parts, each with its own
  weight). Each part of an address text gets a level - generic, mapped per country by its profile - and each level a
  weight for agreeing and a penalty for contradicting a candidate place: macro-region (scope, out of scope = veto),
  country 1 (contradiction = veto), region 3 (-6), municipality 4 (-6), **settlement 6** (the anchor), district 3 (-4),
  postal code 4 (-3: codes get renumbered, sources lag), street 2 where streets are held (-1), house number 0. Times how the part
  matched: exact 1.0, alias/form 0.95, stem 0.9, exonym 0.9, one edit 0.7, two 0.5 (fuzzy only for names of 5+ letters).
  Plus priors: kind for a bare name (city 1.0, alev 0.6, alevik 0.5, küla 0.3), the source's market +1, the company's
  own place agreeing +2, on the market list +0.5. Accepted when the best scores at least 6 and leads the next by 2;
  else a tie for review with every candidate and its breakdown. OpenSearch finds the candidates (a boosted clause per
  level); masi scores them with these explicit weights and stores level, score, margin and breakdown with the
  resolution. Weights are data in the country profile (Estonia's many namesake villages weigh the municipality more),
  tuned on the hand-checked set (precision, review share); a change bumps the resolver version and re-resolves the
  cached strings. The deepest level resolved is the location's precision: shown ("Jüri, Rae vald" or "Harju maakond"),
  and only settlement or finer has a point for the distance filter.
- **Never merged:** two places with different authority codes (two villages named Mäeküla are two places); a record
  that matches none is kept apart as a candidate (`place_candidate`, with the reason), never added as a place; a
  former name stays a former place with its successor.
- **Disagreements are kept, not overwritten:** a point or postal code from two sources that disagree keeps both with
  their source; the place shows the authority's, else the more precise; a point more than 5 km from another source's
  is listed in the run's note.
- **Shown to the admin:** per country, the unmatched candidates and the ties, with the reason and the nearest places,
  each resolvable by hand (link to a place, or dismiss); a hand resolution is a `place_source_ref` with method MANUAL,
  which no run overwrites.
- **Tests:** the same village from each source joined once; namesakes in two municipalities kept apart; a renumbered
  code joined through history; a tie left unmatched; a hand link survives the next run.

### Search: OpenSearch

Accepted 2026-11-11 (decision 8). Postgres stays the source of truth; OpenSearch holds derived indexes, rebuilt from
Postgres at will (a full rebuild of ~5,000 places and ~30,000 companies takes seconds), so it needs no backup.
- **Service:** in the schnappy-data chart, off by default; one node (StatefulSet, local-path volume, heap 2 GB, request
  3 Gi, limit 4 Gi), indexes with 0 replicas (one node: green, not yellow), the security plugin off - reached only by masi
  through the mesh (Istio STRICT mTLS) and a NetworkPolicy; its own metrics to Prometheus. An exact image version, pinned.
  Rehearsed in Vagrant (`task test:opensearch`) before production.
- **Index `places`:** one document per place and name form: `name.<lang>` per language with that language's analyzer
  (`estonian`, `finnish`, `swedish`, `latvian`, `lithuanian`, `german`, `russian`...) plus `asciifolding`, an edge
  n-gram field for typing, the synonym graph of the country profiles' forms ("Harju maakond" = "Harjumaa" = "Harju"),
  level, kind, parent codes, population prior, `geo_point` (the place's point) and `geo_shape` (its EHAK polygon).
- **Inflected forms are data, not the stemmer's job** (measured in the Vagrant rehearsal, 2026-11-12, OpenSearch 3.9.0):
  the `estonian` analyzer gives "Tallinnas" `tallinna` but "Tallinn" `tallinn` - a place's case forms do not meet its
  name. So the places index carries each place's forms itself: the Estonian case forms of every name (inessive -s,
  elative -st, illative, adessive -l, allative -le, genitive), generated offline from the names (EKI's Vabamorf
  synthesizer, checked by hand on a sample) and stored as `place_name` rows of kind FORM, indexed like any name. The
  language analyzers stay for free text; the rehearsal reports, per market language, whether its analyzer brings an
  inflected form to the name's token.
- **Sync:** an outbox table written in the same transaction as each place/entity change; a masi lane drains it in
  batches; a full rebuild into a new index behind an alias, switched atomically, on start when the alias is missing and
  on a mapping version change. A gauge of the outbox's age, alerted.
- **Resolver:** masi parses the text into parts (the lexicon parser above); OpenSearch finds each part's candidates
  (a bool query with one boosted clause per level, fuzziness only for names of 5+ letters, filtered to the market
  countries' places); masi scores them with the level weights and decides on score and margin.
- **Later indexes:** companies, jobs, people for the search box (BM25, facets, highlighting) and the `geo_distance`
  filter beside the per-user reach cache.
- **Phases:** (S1) the chart and its Vagrant rehearsal; (S2) production; (S3) masi's client, the places index and its
  sync; (S4) the resolver on the 171 production strings, measured; (S5) entity indexes and the search box.

### Country data and matching

- **Per country, small and stable, in code:** its names (English and own language), ISO codes, regions (EU, EEA, Europe,
  EMEA, Nordics, Baltics...), UTC offsets (standard and summer) - pinned by the gate's pin test.
- **Places, in table `place`, kept current by a periodic source per country** (as `places:ee`, phase 0): a country's
  official feed where one exists, else GeoNames `cities15000` filtered to cities of 100k or more plus capitals (CC BY 4.0:
  attribution in `NOTICE` and on the settings page), monthly; a snapshot in masi's resources seeds a fresh database.
- **Address sources follow the market list:** a country's places source (`places:ee`, later `places:lv`...) runs only for a
  country on the list or being turned on. Turning a market on is staged, on the admin page: (1) the admin picks the
  country; its places source is enabled and loads; (2) when it has loaded (a complete, well-formed read applied), the
  country is ready; (3) only then is it on, and collectors ask for it. Turning a market off stops its places source; the
  places already loaded stay, and so do its postings and people, hidden by the filters and no longer updated. A country with no
  places source cannot be picked.
- **Matching by lookup, not regex alternations:** a token and bigram map `name -> countries`, linear, no ReDoS.
- **Ambiguity guards:** ISO codes match case-sensitively and only in country or remote-scope fields ("IN", "IT", "NO",
  "BE" are English words); foreign city names match only in location fields, never free text, with a stop-list ("Reading",
  "Split", "Nice", "Mobile"); a name shared by countries (London, Valencia, Hamilton) resolves only with a qualifying country
  or region beside it. `ABROAD` becomes "places of countries outside the market list".

### Collecting for a new market

Everything that filters by Estonia in code or config takes the market list: `AtsCollector`'s regions and location
regexes, `IcimsCollector`, `PersonioFeed`, SmartRecruiters/Teamtailor/Eightfold `country`; MeetFrank `countryId`, Phenom
`country` and Workday `countryFacet` are one row per country (`docs/sources.md` in masi states the rule). Estonian boards and registers stay Estonian. A country's own boards, and the remote-job boards of
`docs/remote-sources-investigation.md` (being built separately, open to any market country by their own place fields),
are each their own collection path.

### Per-user lanes

- **Word scoring, AI matching, auto-tune and retune:** a CV is matched and tuned only against jobs in its owner's scope
  (`MatchService.refresh`, `MatchingLane.matchSome`, `TuningService.autoCreate`, `retune`, `retuneEstimate`).
- **Posting analysis** stays global, limited to jobs that reach a market country.
- **Match alerts:** sent only for the operator's own CVs (the operator's uuid in config), in the operator's scope. Other
  users' matches stop reaching the operator's channels.
- **Weekly digest and reports:** the stored report gains per-reader figures (new, closed, open, top companies in each
  reader's scope), as the funnel already is, with a payload version; the digest reads them. Drill-down links
  (`GET /jobs?event=`) pass the reader's scope so the list keeps exactly the jobs the figure counts.

### The settings page

`/masi/settings` (tab "Settings"): three blocks - Jobs (countries, the remote choice as three radio buttons, a line on
what remote means), Companies and People (each "same as jobs" or their own countries) - each a searchable multi-select
of the countries that are on; and the GeoNames attribution. API: `GET/PUT /me/scope`, the
caller's own only; refused: no countries, a country that is off. Countries are never shown with their owners.

### The admin settings page

`/masi/admin` (tab "Admin", shown only to admins): the markets - the list of countries masi collects for, bootstrapped
as `{EE}`. Admin = the platform's `MANAGE_USERS` permission (the site's own Admin page uses it); the API
`GET /admin/countries`, `PUT /admin/countries/{code}` (on / off), `@RequirePermission(MANAGE_USERS)`, every change written
to the activity log with who and when.
- **Turning a country on** shows what follows before it is confirmed: the sources that will ask for it, its place data,
  the sweeps that begin again, and (once measured) the postings it adds. A country can be turned on only when its country
  data exists (phase 4); before that the page lists the countries and refuses with "not ready: its places are not in masi
  yet".
- **Turning a country off** hides it and stops its updates (above) - nothing is deleted or closed. For the users it is as if
  every user's list lost that entry (the operator, 2026-11-11): **a user's effective scope = their saved countries ∩ the
  market list**, computed at read time; their saved choice is never rewritten, so the country comes back to everyone who had
  it when it is turned on again. One whose effective list is empty sees the floor country (Estonia, always on) until they choose. **A save keeps the saved
countries that are off** (the user could not see them to keep them): the new list plus the old one's countries that are
off, merged in the database's one upsert (`user_scope_merge`), so a concurrent save by the same user is never lost.
- At least one country stays on: Estonia, the floor - refused by the API (409) and by the database (a CHECK), so not even
  a hand edit turns it off. A code that is no EU member state's: 404.
- **A country ever on keeps its row for good** (`first_on_at` says since when; a delete is refused by a trigger) - "ever on"
  is what ScopeWatch closes against. A country ever on may be turned on again at once; one never on is refused (409)
  until its places are in masi. Each change is kept in `market_country_change` with who (the admin, from `masi.actor`;
  "a migration"; "manual") and when (`clock_timestamp()`). On and off run in one transaction under the country's own
  advisory lock (`masi.market:<code>`).
- **What a user may pick** is in their own scope's answer (`available`: the countries on, code and name), so the settings
  page needs no admin call.
- **Each country's address source, on the same page** (the operator, 2026-11-11: admin settings in the UI for each
  country's address collector - how often it runs, a manual update and a reset): per market country
  its places source's schedule (how often: monthly by default, a day of the month and a time, shown in words and saved as
  the source's cron, Tallinn time), its last run (when, what changed, the note), **Run now** (one run at once, through the
  same runner and claims as any run - never two at a time). No Force update: with no guards (2026-11-12) every run
  replaces and marks (deferred with the guards to the upkeep plan: today the guards stand). Replace and mark, never delete: a renamed
  place keeps its old names, a place no longer carried is marked retired, a postal code no longer given is marked with
  the date it stopped. Endpoints under `/admin/countries/
  {code}/places` (`MANAGE_USERS`), each action written to the activity log with who and when.
Rendered sample to the operator before either page ships.

**Who has a scope:** a missing row is the default. `user_scope` keys on `user_uuid` (no FK to `users`: a JOBS user not yet
mirrored can still save). Only users with masi access ever write one.

## Phases (one PR each, in order; failing test first in each)

| # | What | Visible change |
|---|---|---|
| 0a | Tables `place` and `place_name` (trigram index built concurrently), the snapshot seed, the monthly source `places:ee` (EHAK + GeoNames postal codes, diff-only, renames kept), `/places/search` | place search; a new run row each month |
| 0a' | The source row `places:ee` (disabled, the 12th of each month) and its collector bean - one deploy after 0a, so every pod knows `SourceScope.PLACES` (an older build cannot load a row of an unknown scope); the chart's allow-list default; alerts `MasiPlacesEmpty` and `MasiPlacesNotChecked` with a runbook; then Estonia's postal codes from the Board's own `sihtnumbrid.zip` (streamed; joined by settlement and municipality name), GeoNames kept for former names | the source on the Sources page |
| 0b | The gate reads the places in place fields (postings and people), the places' version in the sweep stamp, `READING` raised; the old-vs-new verdict difference over production listed and checked in the PR | postings in Estonian villages no longer dropped |
| 1 | **Shipped as masi PR 301 (2026-12-12).** `market_country` (seeded `EE`; never deleted; history; the floor a CHECK) and `user_scope` (changeset 134), `GET/PUT /me/scope` (with `available`), `GET /admin/countries`, `PUT /admin/countries/{code}` (`MANAGE_USERS`; a country never on refused until phase 4, one ever on may come back), refusal of a country that is off. **ScopeWatch closes and counts nothing while any country but Estonia is on** - so any build from phase 1 on is safe to be left behind in a rollout or reverted to once phase 4 turns a country on. | none |
| 2 | **Shipped as site PR 110 (2026-12-22).** Settings (every user: the countries for jobs and the remote choice; since site PR 111 the countries for companies and people too, each "the same as jobs" or its own) and Admin (admins only: countries on and off) | the pages |
| 3 (first slice) | **Shipped as masi PR 337 (2026-12-22).** `job.reach_onsite` and `job.reach_remote` (changeset 183), written by the ten-minute scope sweep where they changed, null until judged and then in everyone's scope; the job list and the AI matching follow the reader's saved countries and remote choice. A figure's rows stay the whole registry's, and a job the reader has a package on is found wherever it is. No backfill, no index, no gauge: 4,300 jobs. The rest of 3a and 3b stays for when companies' and people's lists follow | remote `OFF`/`ONLY` and the countries work for jobs |
| 3 (second slice) | **Shipped as masi PR 338 and site PR 111 (2026-12-22).** The companies' and people's lists and the overview's "companies hiring" follow the reader's countries. A company is in when its register's country is one of them or a judged job of it reaches one; a person by their stated place (`contact.reach`, changeset 184, written by the same sweep) or their ties to such a company; whoever masi cannot place stays in. A company's own page and its people stay whole | the countries work for companies and people |
| 3a | location columns and `loc_sort` on the root entities; `job_listing` place columns; reach arrays on listings, jobs, companies and people with GIN indexes, written at ingest, registration, close and merge only when changed; batched idempotent backfill of every row (open, closed, manual); gauge `masi_rows_without_reach{kind}` with an alert and runbook; EXPLAIN on the standby | none |
| 3b | a sortable `Location` column on every list (plan 112's header and server-side sort); read filters on every list path (jobs, similar, listings, companies and their figures and contacts, persons, contacts, dashboard, stats), scoped lanes (scoring, matching, tuning), match alerts owner-only; an architecture test that every `Job` list query goes through the scope spec. Only after 3a is fully rolled out and the gauge is 0 | remote `OFF`/`ONLY` work; nothing else while all scopes are `{EE}` |
| 3c | Per-reader report figures and the scoped digest | each reader's own figures |
| 3d | Points on every place (EHAK polygons, converted; GeoNames cross-check), `loc_place_id` on job, company, person; `cube` + `earthdistance`; `user_reach_origin` and `user_reach` (the per-user cache) and the reach filter by distance (km/mi) from a place or map point, with the coarse-place switch; Settings: the origin and radius | "within N km of ..." |
| 3e | The routing engine as a cluster service (after its spike; the service OK'd 2026-11-11), its minutes in `user_reach`, the travel-time reach by mode | "within N min by transit/car/bike/walk" |
| 4 | **Ship "a country never on may be turned on" one deploy AFTER the gate that reads the list** (as 0a and 0a' were split), and the staged turn-on (picked, its places loading, ready, on) never sets `first_on_at` before the country is on - its pick and readiness live on its places source row. Country data, `CountryReach`, `ScopeGate` on the list for postings AND people; the EE verdict replay over production's open postings and people pinned against the merged gate; ScopeWatch closing only what reaches no country ever on the list, with the empty-list guard; off = filtered and not updated, never closed; list digest in the sweep stamp, snapshotted per run; the admin page may turn countries on | none until an admin turns a country on |
| 5 | **Shipped as masi PR 335 (2026-12-22).** Every Estonia filter in collector code takes the list: the boards read whole, SmartRecruiters and Eightfold (one search a country), Bolt, GitHub's people. **To add by hand when a country is turned on, one row each:** Phenom (`ats:kuehnenagel`, `country`), Workday (`ats:telia`, `countryFacet`), MeetFrank (`countryId`). Latvia: MeetFrank's row is in PR 336; Kuehne+Nagel and Telia have no jobs there (2026-12-22) | a new market's jobs and people from global sources |
| 6+ | A market's own boards and registers (its job boards, its company register), one by one, each with numbers and the operator's OK | per source |

**Tests named now:** the EE verdict replay; a reach invariant (every row has its arrays; a job's are the union of its open listings');
the reach arrays' GIN and `loc_sort` indexes present (`SchemaIntegrityTest`); a list-query plan test (no sequential scan on `job`, `company`, `person` for a scoped list); `TwoInstancesTest` for ScopeWatch and reach writes; a run whose market list changes
mid-run keeps its stamp and gate; the empty-set guard closes nothing; the scoped-read architecture test; vitest for the
settings page; Sonar complexity checked by eye on `CountryReach`.

## Decisions (accepted 2026-11-11, decision 5 amended, an admin page added)

1. **Collection follows the market list (admins turn countries on), user picks only narrow** (the shape above). Proposed: yes.
2. **Build phases 1-3 now, 4-5 when a second country is wanted.** Proposed: yes.
3. **Remote choices:** `ALSO` / `ONLY` / `OFF`, unknown work form counted as on-site. Proposed: yes.
4. **Each user sets only their own scope.** Proposed: yes.
5. ~~People stay Estonia-only~~ **People follow the market list** (the operator, 2026-11-11).
6. **The partner API stays unscoped** (a relevance filter, not access control). Proposed: yes.

7. **Travel time needs a new service** (the routing engine, ~2-3 GB of memory for Estonia, its data refreshed daily
   from Transpordiamet and Geofabrik): accepted by the operator, 2026-11-11; distance by km needs nothing new.

8. **OpenSearch for places, address resolution and search** (the operator, 2026-11-11: Postgres is not enough,
   libpostal too primitive (tried), OpenSearch proposed and agreed). One node on ten (~3-4 GB; ten has 64 GB,
   63% requested), Postgres stays the truth and the index is derived - rebuilt from Postgres, so no snapshots and no
   Velero; `vm.max_map_count` is 524288 on ten already (setup-kubeadm.yml). See "Search: OpenSearch" above.
9. **Production Postgres restart for statement statistics and the exporter's metrics**: yes (the operator,
   2026-11-11), after `task test:cnpg-stats` passes, at a quiet minute (no masi source run, no deploy).
10. **masi works at EU level** (the operator, 2026-12-12): the Estonia-only rule revoked; the market list is the EU's 27
    member states; collectors for every EU country follow, each switched on with its country.

## Risks

- **A wrong verdict for a new country** (coarse place names, shared names): matching only in place fields, case-sensitive
  codes and the ambiguity rule keep false keeps rare; misses are shown on the Sources page per country.
- **Spend:** a new market adds postings to analyse; the AI lanes keep their daily budgets, and the Sources page
  shows what each market adds.
- **A row without reach** hides a job from every user: the gauge and its alert, and ScopeWatch filling gaps it finds.
