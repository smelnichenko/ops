# Plan 115: masi addresses - one model, every connection, search by any level and by range

Written 2026-11-12 from the operator's decisions of that day. Builds on plan 114 (places, the resolver's weighted
levels, OpenSearch) and replaces its single "one location per entity" model for jobs, companies and people.

## Goal

The operator, 2026-11-12: a thorough redesign, so jobs, companies and people can be searched by address or its parts
(country, city, other levels) or by range from a point or an address; the whole world covered, the EU countries first;
addresses held both in the database and in OpenSearch, OpenSearch for the searches alone; the other countries' address
collectors the step after this redesign; saved as a plan and implemented.

A job, a company or a person can be found by any part of an address - country, region, municipality, settlement,
district, street, postal code - and by range from a point or an address. One address model serves all three.

## Where masi is today (production, 2026-11-12)

- **Companies:** `company.address` text and `hq_city`: 27,348 of 28,971 have an address, all from the business
  register ("Harju maakond, Tallinn, Kesklinna linnaosa, Luise tn 1, 10142"); the 429 without a registry code have none.
- **Jobs:** `job.location` as the board wrote it - 140 distinct strings over 1,488 open jobs ("Tallinn" 247, "Tallinn,
  Harjumaa" 105, "Europe" 143, "Worldwide" 70, "Amsterdam, Netherlands; Remote - Europe" ...), 291 empty; `job.country`
  for 1,439; `remote_scope` derived from the text; `job_listing.location_raw` per posting.
- **People:** no address of any kind (11,985 people); tied to companies only.
- **Places:** `place` / `place_name` / `place_postal` (plan 114 phase 0a): Estonia's 4,812 places (counties,
  municipalities, settlements, districts, former places) from the bundled snapshot, searchable by name and postal code;
  no points, no parent links, nothing points at them.
- **OpenSearch 3.9.0** runs in production since 2026-11-12 (one node, green), not used by masi yet.

## Decisions (the operator, 2026-11-12)

1. **One level model for every country:** country -> regions (any depth: the EU's NUTS 1/2/3, then a country's own,
   such as Estonia's maakond, which sit inside NUTS 3) -> municipality (the EU's LAU) -> subdivision where a country has one
  (Latvia's parishes; added 2026-12-12, plan 137 D1) -> settlement -> district -> street
   -> house. Each country maps its own units onto it (Estonia: EE0 -> EE00 -> EE001..EE00A -> maakond -> vald or a city
   that is its own municipality -> küla / alevik / alev / linn -> linnaosa). A place's path holds every ancestor, so any
   level is one containment test. Every address carries a point or an area and its precision. (Refined 2026-11-12 while
   building A1: Estonia's five NUTS 3 regions are groups of counties, so regions take any depth.)
2. **Data sources per country** as researched in masi's `docs/places-feeds.md` (GeoNames where no official route
   works); Eurostat GISCO for the NUTS / LAU frame and boundaries.
3. **Estonia's house level** from the Land Board's official address file (`sihtnumbrid.zip`: every valid address, its
   full text, postcode and reference point; keyless, monthly on the 5th). No outside geocoder, no address leaves the
   cluster.
4. **Many addresses per entity, each with a role:** a company's registered address and offices; a job's locations (one
   per place it names) and its remote reach; a person's work address (through a company tie) and own address when a
   source gives one.
5. **People's own address** from GitHub's location field and the business register (board members); nothing else now.
6. **Range search by distance first** (points and areas); travel time later (plan 114 phase 3e).
7. **Postgres is the truth, OpenSearch only searches:** an outbox written in the same transaction as each change, an
   indexer lane draining it, every index rebuildable from Postgres; if OpenSearch is down only address search says so.
8. **Order:** this plan on Estonia's data first; then the address collectors of the other EU countries (the next plan,
   from `docs/places-feeds.md`); place upkeep guards and self-healing are a later plan still (the operator: a later
   plan).

## Model (Postgres)

### Places become a hierarchy
- `place` gains `level` (COUNTRY, REGION, MUNICIPALITY, SUBDIVISION - from 2026-12-12 - SETTLEMENT, DISTRICT), `parent_id`, `path` (`bigint[]` of every
  ancestor's id, the place's own last; GIN-indexed - "anywhere in Harju" is `path @> {harju}`), `nuts_code`, `lau_code`,
  and its location: `lat`, `lon` (its representative point) and `area` (its boundary as GeoJSON text, simplified;
  no PostGIS - the CNPG image has none, and OpenSearch does the geometry).
- Each feed's country gets its own row (A1); every country's row and Estonia's NUTS 1/2/3 rows come in A2b, and EHAK's
  county and municipality rows take their LAU and NUTS 3 codes from GISCO; settlements and districts hang under their
  municipality. A city that is its own municipality (Keila, Narva, Tallinn) has no settlement row: a search by settlement
  matches it at municipality level.
- Points and areas: EHAK's own polygons (the shapefile beside the DBF the feed reads; L-EST97, EPSG:3301, converted to
  WGS84 in masi with a pinned transform) for settlements, municipalities and counties; GISCO's for NUTS.

### Official addresses (Estonia's house level)
- `official_address(id, country, source, ref, street, house, postcode, full_text, lat, lon, source_date, retired_on)`
  (as built in A3: `source` a key of `source(key)`, `ref` the register's id - Estonia's ADR_ID - `retired_on` as
  `place`'s), unique `(source, country, ref)` (led by the source: its foreign key's index); 1.37 million Estonian rows,
  read monthly from `sihtnumbrid.zip` (148 MB of CSV), diff-only by `ref`, never deleted (an address gone from the file
  is retired). **No place is stored with it** (changeset 131, the operator 2026-11-13: no dependency on the order
  the collectors run in): the place an address lies in is found when it is read (`AddressResolver.Resolver.placeOfAddress`),
  among the places current then, by the join `places-feeds.md` section 3 describes (component 2 = municipality,
  component 3 = settlement when EHAK has it there). `addresses:ee` and `places:ee` run in either order. Former names
  never place an address (the operator declined them, 2026-11-13): an address the Board's file still writes with a village's
  old name lies in its municipality until the file has the new one.
- Settlements' postal codes come from the same file, read by `places:ee` itself (`addressesUrl`, by the same join) -
  independent of `addresses:ee`. GeoNames stays for Estonia's former names.

### Addresses and connections
- `address(id, country, raw, source, place_id, official_address_id, street, house, postcode, lat, lon, precision,
  method, score, resolver_version, resolved_at)`:
  - `raw` - the text as the source gave it, kept as is;
  - `place_id` - the deepest place resolved (its `path` gives every level above);
  - `precision` - HOUSE, STREET, DISTRICT, SETTLEMENT, MUNICIPALITY, REGION, COUNTRY, NONE;
  - `method` - CODE, POSTAL, EXACT, FUZZY, POINT, MANUAL (plan 114's resolver), with its score;
  - one row per distinct raw text and source, shared by every entity that uses it (27k company addresses are 27k
    rows; 140 job location strings are 140).
- `address_link(entity_type, entity_id, address_id, role, ordinal, since, until)`, PK `(entity_type, entity_id, role,
  address_id)`, index `(address_id)`:
  - company: REGISTERED (the register), OFFICE (its site, its postings' places);
  - job: LOCATION (each place it names; "Tallinn; Tartu" is two), from its open listings;
  - person: WORK (through a company tie: the company's REGISTERED or OFFICE, derived, not copied), OWN (GitHub, register).
- `reach` stays separate from addresses: a job's or company's remote reach is a set of countries (plan 114's reach
  arrays), never an address and never matched by distance.
- The old columns (`company.address`, `hq_city`, `job.location`, `country`, `remote_scope`, `job_listing.location_raw`)
  stay as the raw input; plan 114's `loc_*` columns are not built - this model replaces them.

### Outbox
- `search_outbox(id, entity_type, entity_id, changed_at)` written in the same transaction as any change to an entity's
  addresses, connections or searched fields; drained by the indexer; a gauge of its oldest row, alerted.

## Resolution: raw text to an address

Plan 114's resolver, extended to all levels and to the house:
1. **A code the source gives** - the business register's address carries its ADS id: an exact `official_address`.
2. **An official address by its text** - the register's and boards' Estonian addresses in the Land Board's own format
   ("Harju maakond, Tallinn, Kesklinna linnaosa, Luise tn 1"): matched to `official_address.full_text` (normalised).
3. **Levels parsed and looked up** - "Tallinn, Harjumaa, Estonia", "Peetri alevik, Rae vald": each part a level, looked
   up inside the level above it, with plan 114's weights, score and margin; a tie stays unresolved, never guessed.
4. **Fuzzy** (a misspelling) only inside the resolved parent, above a threshold.
5. **Regions and reach** ("Europe", "Remote, Global", "EMEA") are reach, not addresses.
6. **Several places in one text** ("Amsterdam, Netherlands; Remote - Europe") split first: each part its own address
   or reach.
Candidates come from OpenSearch's gazetteer index (places and official addresses); masi scores and decides; every
resolution keeps method, score and resolver version, so a new version re-resolves the stored raw texts.

## Search (OpenSearch)

- **Gazetteer index** `gazetteer`: places (every name and form, level, path, point, area) and Estonia's official
  addresses (full text, street, house, postcode, point) - the resolver's candidates and the address picker's
  suggestions.
- **Entity indexes** `jobs`, `companies`, `people`: one document per entity with its fields (title, name, status ...)
  and its addresses flattened by role: every ancestor place id and name, street, postcode, `geo_point` (house or place
  point), `geo_shape` (the area of a coarse place), precision; its reach countries.
- **Queries**, one shape for the three lists:
  - by level: `path` contains a place id (country, region, municipality, settlement, district);
  - by text: an address typed ("Teaduspargi 11, Tartu") resolved first, then as a level or a point;
  - by postal code, by street;
  - **by range:** within N km of a point or an address - `geo_distance` on points, `geo_shape` within-distance on areas
    (a "Tallinn" job is in range when Tallinn's area comes within N km); remote reach in or out by a switch;
  - combined with each list's own filters, sorted (distance when a range is set), paged as every masi list.
- **Sync:** the indexer drains the outbox in batches; a full rebuild into a new index behind an alias, switched
  atomically, on start when an alias is missing and on a mapping version change.
- **Distance is computed by the index at query time:** OpenSearch's geo queries over indexed points and shapes, no
  per-user table. Plan 114's per-user `user_reach` cache stays for travel time (routing is the expensive part).

## Phases (one PR each, in order; failing test first in each)

**Status 2026-12-25 02:00 (Tallinn): A5 to A8 are live, and the operator's decisions of 2026-12-24 are carried out.**
A time without a date is of 2026-12-24.
- **A5, A6, A7 live 12:37** (masi PRs 358 and 360, changesets 260-273; reviewed by three reviewers, their findings fixed
  first). A5: `address` and `address_link` written with every change of a company, a job or a person, a lane reading what
  was already there; Estonia by its resolver, unchanged, the other 26 countries to the town by the places masi holds and to
  the house by `HouseLookup` (2,999 of 3,000 random Czech houses found, 1 tie, never a wrong one). The lane's first pass in
  production: about 21,200 addresses, 80,500 links, 13,700 of them to a house. The houses' index (`country||' '||unit`,
  street, house; 1.1 GB) was built in 268 s; street names of 15 countries, 3,069,326. A6: the indexes `jobs` (20,456),
  `companies` (32,766), `people` (19,878) and `gazetteer` (450,786; 451,151 with the places added that evening) in
  OpenSearch through an outbox, switched on 12:43 (infra PR 132: `masiService.search.enabled`; platform PR 150: the
  address, the egress rule, the alerts MasiSearchBehind and MasiSearchNotReady, their runbooks). A7: the three lists take
  `place`, `postal`, `street`, `house`, `near`, `km`, `sort`; `/addresses/suggest`.
- **A8 live 13:11** (site PR 112, `520903a`): the filter by place on the three lists and the top bar, as on the second
  samples page the operator approved 12:20 (a place typed, "in this place" or "within N km", any number).
- **Other than this plan said:** the other countries' houses are in `house_address` (plan 137, row H), not in
  `official_address`; houses are not put into OpenSearch (47 to 470 bytes each, 4.7 to 65 GB for all, against a 10 Gi
  volume) - their suggestions come from Postgres; boundaries are in the gazetteer alone, entities are asked by place id.
- **The operator's decisions of 12:20-12:35 and of 15:25**, each done:
  1. The filter and the top bar ship as on the samples - above.
  2. A source's pause between requests is a setting of the source, not gone: the six pauses changeset 192 had removed are
     back and Arbeitnow has one (masi PR 361, changeset 275, live 14:11); a source's answer shows its pause and a PATCH
     saves another. The Sources page's field for it is live since 16:08 (site PR 113).
  3. Towns' points, both ways: `places:eu` is run and keeps each municipality's point, and a town left without a point
     stands at the middle of its own houses - "The towns' points" below.
  4. The database gets 4 GiB (shared buffers 1 GB), a copy run first - "The database" below.
  5. The places the house addresses name and masi lacked are added to the four place sources, additions only - "The
     added places" below. The two checks that came with France's and Spain's stay (an answer holding none of the added
     units fails the read instead of retiring them).
- **The towns' points, live 21:35** (masi PR 364, one joined change, merged 20:13; changesets 279 and 282 ran, both pods
  without a restart or an error line):
  - `places:eu` had run once 12:55-13:23 (1,501 regions with point and outline; places 475,417 -> 476,918, with a point
    4,800 -> 6,328) and given no town a point: it read a point inside each municipality's outline only to find the
    municipality's region. Now it keeps that point where the place has none. It is masi's own point - inside the
    outline's largest part, not a centre and not the publisher's, and it can lie on water - written once and not moved
    by a later file. Run again 21:42-22:09: 39,705 municipalities got theirs (plan 137 has the countries); the source is
    off again, its schedule as it was.
  - A place still without a point stands at the middle of its houses: the mean of their points, and for a place above
    them the mean of every house under it. A table of its own beside the places, `place_point` (changeset 282); no row
    of `place` changes. It is written with each read of a country's houses, and once by masi itself for the countries
    read before: that first fill took about two minutes for the 15 countries with houses (the longest: Italy 24 s,
    France 23 s, Poland 16 s) and put 200,120 places at the middle of their houses (PL 54,496, FR 35,147, CZ 21,447, LT
    19,460, AT 19,216, DE 8,834, ES 8,269, HR 7,346, LV 6,639, SI 6,302, IT 5,749, SK 3,020, NL 2,864, LU 673, BE 658).
  - The search takes a place's own point first, else the middle of its houses. "Within N km" of a municipality that has
    a point and no outline is the radius from that point (an error 400 before): the far corners of a large one are
    left out.
  - The search indexes' form is 3. Its number stands in each index and its alias; it went to 2 with the added places'
    rank (PR 363) and to 3 with the middles. A pod of form 1 or 2 is an old pod to it: it leaves the newer indexes alone
    and answers 503 to a search by address. The search was told of the first fill once and built its four indexes anew
    (the gazetteer's 451,151 documents in 56 s).
- **The places' own points, found on the way.** Outside Estonia the places had no point only because their sources had
  never run in production: the places came from the snapshots shipped in the image, which hold no point. `places:de`,
  `places:fr` and `places:es` ran for the first time with the added places (below) and gave Germany 47,008, France 35,003
  and Spain 58,068 places "a new point or boundary"; the other 23 were read once each 22:09-23:28 (the operator's go,
  21:50), 20 of them OK. Places with a point of their own: 4,800 that morning, 291,684 after these reads; Poland's third
  read (below) then took Poland's from 2,575 to 56,773 of 70,512. Denmark's and Italy's sources cannot be reached and
  Lithuania's gives no point: "Left" below, and plan 137, which has the numbers by country.
- **The added places (decision 5).** No text of a job, a company or a person, and no address's town, is read as an
  added place; the suggestions call Germany's "area" and Spain's "common land".
  - Germany's 194 uninhabited areas (masi PR 362, live 16:19; `places:de` read 16:22-16:23, 49,576 places): the 69
    addresses in four of them have their place. Addresses without a place 553 -> 484: the 484 lie in four Thuringian
    municipalities dissolved on 2026-01-01 and wait for Thuringia's next house file.
  - France's five overseas collectivities with their 85 communes and Spain's 81 lands held in common (masi PR 363, live
    18:22; `places:fr` read 18:25, `places:es` 18:29): addresses without a place 77,406 -> 0 and 508 -> 0.
  - Poland's 956 are parts of villages and towns (41,523 in the register). Decided 15:25: a house in a part counts
    under the locality the register names for it; the parts do not become places. Built as a table beside the places,
    `place_part` (changeset 279, in PR 364): a part's code to its locality's, filled by `places:pl` from the register's
    file it already reads. No row of `place` and no house address changes; everyone who goes from a house's unit to a
    place reads through it. `places:pl` had never run in production: its reads of 21:39 and 23:28 failed on a slow
    file of one Polish server, then of another (masi gives up a stream that sends nothing for 30 s; nothing of the
    source was changed). Its third, 2026-12-25 00:25, was OK in 24 minutes: 41,523 parts; units without a place 956 ->
    0, their addresses 19,474 -> 0.
- **The database (decision 4) has 4 GiB** - limits 4Gi, shared_buffers 1GB, effective_cache_size 3GB, on Postgres 19.0.
  Proved on the copy 22:42-23:08: both instances restarted once, the primary handed over, the data check the same on
  both. Two things had to come first. The copy's Postgres asked 512Mi an instance and CNPG refuses a cluster whose
  request is below shared_buffers: it asks 1Gi now, as production (ops PR 206). And the copy's saved base had never been
  proven, so the copy was built anew (21:40-22:40). The copy's node had 1.99 GiB of its 17.47 GiB left to give before
  the change, which asks for no more. In production since 2026-12-25 00:58 (infra PR 133, merged 00:57 once Poland's
  read had ended): the two instances restarted one after the other within a minute, the primary handed over, masi's two
  pods kept running, no alert.
- **Tests.** masi's local tests start Postgres 19 since PR 364, as CI and production run (19.0). They ran on 17, and one
  test of that PR passed locally and failed in CI (from 18 on each NOT NULL is a constraint row). The whole suite ran on
  the joined tree before its push: 8,441 tests, 0 failed. Main's build after the merge (20:13-20:52) failed once all the
  same, on one test of the registry's that judges by the clock: it asks that a request waits under 2.7 s, and the request
  took 2.75 s while another build ran on the node. Nothing was deployed; the build, restarted, was green. masi PR 365
  judges that test by the bound each lock was given, not by the clock (live 2026-12-25 01:44); PR 366 does so for eight
  more tests that had under a second to spare (live 2026-12-25 03:44; the Sonar gate refused its first build on two
  assertions written as two statements, joined into one chain each).
- What the work found, each with its state: masi `docs/address-work-found.md`.
- **Built otherwise than this plan says** (the design review of 2026-12-24 asked for these to be written down):
  - A company's REGISTERED address is found by its text, not by the register's ADS id (the phases' row A5): the id is in the
    register's dump (`aadress_ads__adr_id`) but no collector reads it, and Estonia's answers were to stay as they are.
  - A person's OWN address comes from GitHub's location alone: the register's people carry none in what masi reads.
  - A person's WORK address has no rows of its own: the view `entity_address` derives it from the person's companies.
  - Nothing lists the `tied` addresses yet (two candidates answered one text; kept as a tie, never guessed).
  - The "address stamp" is not one component: `AddressStamps` (the links' re-reading) and the search's places state are two.
  - The gazetteer holds places only, no official addresses; an entity's document holds place ids and points, no names of the
    places above it and no shapes - a name is resolved in the gazetteer first, then entities are asked by place id.
  - OFFICE keeps the places of a company's closed jobs too: a posting that closes does not say the office closed.
  - A place's point is not always its own source's (the model above knew no other): where the source gives none it is
    the point `places:eu` reads inside the municipality's outline, and where there is neither, the middle of the place's
    houses, held beside the place in `place_point`.
- **Left**, as of 2026-12-25 02:00:
  - For the operator:
    - Denmark's and Italy's places cannot be read. The runs of `places:dk` and `places:it` ended in a connection reset,
      and at 2026-12-25 00:20 www.dst.dk and www.istat.it accepted no connection from this network at all (port 443
      timed out, the front page too; production goes out by the same address). No retry mends that. Their places have
      the frame's points alone, 117 and 8,024.
    - The house addresses of Greece, Bulgaria and Portugal (no usable id) and of Denmark, Sweden and Finland (an
      account, a key or an identifier): masi `docs/sources-waiting-for-owner.md`.
    - The credits page on the site: the credits stand in masi's NOTICE alone, and IGN, ELSTAT, Eurostat and the CC BY
      licence ask for them where the data is shown.
    - The finder for added places: a whole address in an added place ("12 Rue de Sébastopol, 98800 Nouméa") leads to no
      house, because no text is read as an added place and that rule covers the finder (France 77,406 addresses, Spain
      508, Germany 69). The place and its streets are offered in the suggestions. Not built: it changes existing answers.
  - For later, nobody's order: Lithuanian villages in the genitive stop at the eldership; Bratislava and Košice have no
    row of their own, only their boroughs.
  - Waiting, nothing to decide: the 484 Thuringian addresses, for Thuringia's next house file.

**Status 2026-11-13 06:30 UTC:**
- **Live:** A2b `3b0ece2`, A3 `de9ba45`, A3b `8b7f892`, A4a `03923e4`, A4b `3a20548` (masi #242-#246). Production container
  limit 6.5 GiB with the 3 GiB heap (5 GiB was killed by the kernel in the boot's picture pass, infra 04e3b8ff).
- **`places:ee` run once more 2026-11-13 05:30 UTC** (run 17300, 37 s): 2,747 places took the Board's postal codes.
  `addresses:ee` still off (the operator switches it on); `places:eu` on hold.
- **No order between `addresses:ee` and `places:ee`** (the operator, 2026-11-13): masi #247 - changeset 131 drops
  `official_address.place_id`; an address's place is found when it is read; gauge `masi_official_addresses_unplaced`
  and alert `MasiAddressesUnplaced` (platform e6acffe).
- **Next:** A5.

**Status 2026-11-12 (evening, UTC):**
- **A1 live:** masi #237 + #238, `c9da8e0` / `6fd7c90`. Estonia is one hierarchy, every path set.
- **A2 live:** masi #239, `8a71b78`.
- **Plan 114 phase 0a' live:** masi #240, `7067604`. The `places:ee` row and its collector bean.
- **`places:ee` switched on and run once, 2026-11-12 17:11 UTC** (the operator's choice): run 16358 OK in 33 s; 4,800
  places with a point and boundary (4,694 settlements, 13 districts, 78 municipalities, 15 counties). Monthly on the 12th
  at 06:30 from then on.
- **Production heap:** 3 GiB in a 5 GiB container (the run's heap peaked at 2.2 GiB).
- **Next:** A2b (PR 242), then A3 (built, 119a0d8), A3b.

| # | What | Visible |
|---|---|---|
| A1 | Schema: `place` hierarchy columns (level, parent, path, NUTS/LAU codes, point, area) with CHECKs; `address`, `address_link` (with `since`/`until`), `search_outbox`; each feed's country row and its places linked into the hierarchy by their codes (diff-only, at each apply and at a start); an unknown kind fails closed; a former name under the place it is today | none |
| A2b | The EU frame: every country's row, NUTS 1/2/3 regions from GISCO (names, boundaries; read in a metric grid, EPSG 3035 - the simplifier's tolerance is metres), Estonia's LAU/NUTS 3 codes on its county and municipality rows, a country's own regions hung under their NUTS 3 (the REGION parent rule takes any depth; the frame rows join the country row outside every feed's diff) | none |
| A2 | Points and areas: EHAK's settlement, municipality and county polygons from their shapefiles (each file simplified as one coverage, converted, snapped valid; the `.prj` must be EPSG 3301); a place's point and area kept current by `places:ee`. GISCO NUTS/LAU codes and boundaries for Estonia moved to A2b. The snapshot carries no points: a fresh database has them after the first `places:ee` run (A4's tests may need points in the snapshot) | none |

**A2b as built (design, 2026-11-12):**
- **The source:** GISCO's NUTS 2024, `NUTS_RG_01M_2024_3035.geojson`.
  - 61 MB; 1,798 features in 39 countries; 1.6M vertices; EPSG 3035, which is metric.
  - Updated 2026-09-25, © EuroGeographics. masi is non-commercial; credit in NOTICE.
- **Countries:** the EU 27 (`EU_STAT = 'T'`). GISCO's `EL` is stored as ISO `GR`.
- **Read:** streamed feature by feature (Jackson), never parsed whole; only the EU countries' features are kept.
- **The source row:** `places:eu` (`"frame": "eu"` in its config), seeded off, monthly on the 13th; kind DETERMINISTIC, scope PLACES. It goes through the places collector to its frame reader, not a collector of its own. masi's architecture rules keep one source package from using another, and name a collector's package by its key.
- **Rows:**
  - each country gets its COUNTRY row (named by Locale), with its level-0 boundary;
  - NUTS 1/2/3 become places of kinds `NUTS1`/`NUTS2`/`NUTS3` at level REGION, coded by `NUTS_ID`, named by `NAME_LATN`, with `nuts_code` set;
  - boundaries are simplified per level as one coverage across the EU, at 100 m, since the file is already generalised to 1:1M. Five rings in it cross themselves (German regions); they are fixed first.
- **Parents:**
  - NUTS1 under the country, NUTS2 under its NUTS1, NUTS3 under its NUTS2, each by `NUTS_ID` prefix;
  - a country's own top regions (Estonia's counties) under the NUTS 3 that holds their point, written as the county's `nuts_code`.
- **Outside every country feed's diff:** the NUTS kinds join COUNTRY in the rows a country feed never retires. A NUTS revision retires a code that GISCO no longer carries.
- **LAU and placement, per feed:** a feed declares what holds for its country (`PlacesFeed.regionsInNuts3`, `lauIsOwnCode`).
  - Estonia: its counties are NUTS 3 parts, placed by their point; its municipalities' codes are their LAU codes (GISCO's
    LAU 2023 are the EHAK codes), and each takes its county's NUTS 3.
  - A feed whose regions are NUTS regions or span several (a French région is a NUTS 1) declares nothing and maps its own.
- **Names:** a NUTS region's names are searchable unless they only repeat its parent's (Estonia's NUTS 1 and 2 are both
  "Eesti"). The country row also carries its own-language names, native scripts included.
- **Rollback limit:** once `places:eu` has run, an image older than masi 27bdc3f crash-loops on start. Its start-time link
  meets kinds it does not know. From 27bdc3f on, a failed start-time link is logged, shown on `masi_places_link_failed` and
  alerted (`MasiPlacesNotLinked`); masi still starts. So switch `places:eu` on only once rolling back below 27bdc3f is off the table.
- **Later:**
  - A6: a place's change (a re-parent rewrites every place's flattened ancestors below it) must reach the indexes, by the
    outbox or a rebuild. The gazetteer's official-address documents carry ancestor place ids computed at index time
    (nothing stored to diff against since 131): rebuild the gazetteer behind its alias whenever the address stamp
    changes (monthly), or - if A6 wants diff-only reindexing - a derived placement column re-derived on every stamp
    change, never at address load.
  - Rollback limit (131): an image older than masi PR 247 fails every `addresses:ee` run ("column place_id does not
    exist") until 131's rollback is applied; the source is off and nothing live reads official addresses, so it is
    the source's runs only.
  - A8: where the site draws these boundaries, "© EuroGeographics for the administrative boundaries" in the map legend
    (GISCO's condition).
  - The guards plan: a NUTS code missing from one read is retired at once; retire it only after two misses, as there.
| A3 | `official_address` from `sihtnumbrid.zip` (streamed, diff-only), its places found when read (since 131); Estonia's postal codes from the same file (read by `places:ee`) | none |

**A3 as built (2026-11-12, masi 119a0d8, after PR 242):**
- **The file, measured whole** (masi `docs/places-feeds.md` §3): 1,369,879 addresses on 2026-11-05, every ADR_ID once,
  every one with a postcode; `VIITEPUNKT_X` is the easting. 38% carry an apartment ("Luise tn 1-5"); 414k are a name
  alone (a farm). Not in ADR_ID order.
- **The source:** `addresses:ee` (collector `addresses`, scope PLACES), seeded off, monthly on the 6th at 07:00; deadline
  1800 s. The zip is downloaded whole, then read a line at a time; each line is decoded strictly as UTF-8 and checked
  (6 fields, numeric ADR_ID, 5-digit postcode, a point inside Estonia in L-EST97): a file of another shape fails at its line.
- **`official_address`:** `ref` (ADR_ID, varchar for other countries' ids), `place_id` (the deepest place: settlement or
  district, else municipality - one column, its `path` gives the levels; **dropped by changeset 131**: found when read),
  `street`/`house` (an address without a number
  has its name as the house), `postcode`, `full_text`, point (1e-6°), `source_date`, `retired_on` (not a `valid` flag:
  as `place`). The places' stamp and keep triggers. `address.official_address_id` added for A4.
- **The join:** component 2 the municipality, component 3 the settlement or district when EHAK has one of that name
  there, else the municipality; a name two current places share answers at the level above. Measured on the real file
  against the same month's places: every address has a place (1,257,804 in a settlement or district). Since 131 the
  resolver applies it when an address is read.
- **Writes:** batches of 1,000, each one transaction under the source's advisory lock, only what differs written. An
  address a complete read no longer holds is retired; a failed read retires nothing. No thresholds (the operator,
  2026-11-12): the deferred upkeep plan's missing-twice and retirement brake cover addresses too.
- **A3b (masi PR after 243): Estonia's postal codes from this file instead of GeoNames.**
  - `places:ee` gains `addressesUrl` (changeset 129, which also updates the row's name and terms where they are still the
    seeded texts). Each place gets every code its addresses carry, joined by the same rule as A3 (`EstoniaAddressJoin`,
    one class for both). GeoNames only names former settlements.
  - Measured: 4,715 places; 9,585 place-code pairs against GeoNames' 5,397; 5,436 distinct codes against production's
    5,292, so the postal guard passes. Reading the file adds 18 s to the run.
  - **The switch rewrites history, decided:** the first run expires 48 of today's 5,385 pairs (34 codes the file has
    nowhere, 14 now another place's) and adds 4,248. Plan 114's "two sources that disagree keep both" does not apply: the
    Board's file is the authority on which codes a place's addresses carry, and GeoNames was an approximation of it. An
    expired code still matches, ranked after the current ones (`PlaceSearch`).
  - A file that joins no address to any settlement is refused (a zero check, not a threshold). The file's date is said in
    the run's note; a file over 45 days older than EHAK's export is said too.
  - **The deploy switches a live source** (`places:ee` is on): run it once by hand right after the deploy and watch the
    run time, the heap, and the note's "with other postal codes".
  - The snapshot keeps GeoNames' codes: the 148 MB file cannot be a fixture. A fresh database gets the file's codes at
    its first `places:ee` run. Test and fresh databases therefore differ from production until then - A4/A7 tests must not
    depend on which.
- **Allow-list:** `geoportaal.maaruum.ee` on test's list (platform 9375f19); production's is `*`.
- **After the reviews (masi dad96ee, 85565d7):** the file is read and checked whole before a row is written (another
  grid of the region - UTM 34N - passes the box line by line; written as it came, batches 170 km off would have
  stayed); an empty file is refused (an empty read never counts against an address); retiring goes a page at a time,
  stopped by the run's deadline; `source` references `source(key)`; the source runs on the **13th at 07:30**, after
  the Board's refresh on the 5th (written as "after the month's places": no order remains since 131). Gauges
  `masi_official_addresses{state}`, `..._checked_timestamp_seconds` and (since 131) `..._unplaced` (current addresses
  naming no place held now, counted again when the stamp changes); alerts `MasiAddressesNotChecked` (35 days, once
  read), `MasiAddressesDropped` (a twentieth fewer in a day) - platform 0f98c6b - and `MasiAddressesUnplaced` (some
  for two days, platform e6acffe), visibility only.
- **"A renumbered settlement" (a test named above):** moot for this file - the join is by name (`ONIMI`, `ANIMI`), never
  by EHAK code, so a renumbering changes nothing here; it matters to extract no. 9 (codes) if that is ever read.
- **For the next plan's countries:** the run holds the refs it read in memory (Estonia: ~125 MB for 1.37 M). Austria's
  2.5 M fit; France's BAN and the Netherlands' BAG (several times more) do not in a 3 GiB heap - decide a database-side
  comparison (refs staged per run, a chunked anti-join to retire) before copying this design.
- **Open for A4/A5:** OpenSearch comes in A6, after A4 - so A4's resolver finds an official address in Postgres: by
  ADS id on `(source, country, ref)`, and by text on a normalised `full_text` (an expression index in A4's changeset;
  only the monthly run writes the table). A5: an address resolved to an official one that is later retired keeps its
  link (the row stays); a new resolver version re-resolves it.
| A4 | The resolver on all levels and the house; measured on production's 27k company addresses and the job location strings, the hand-checked set, precision and review share in the PR | none |

**A4 measured first (2026-11-12, production's company addresses against the Land Board's file of 2026-11-05):**
- The register's addresses are the Board's own full text plus `, <postcode>`. Stripping the postcode, an **exact** text
  match finds the official address for **13,405 of 13,906 distinct addresses (96.4%)**, covering **26,515 of 27,349
  companies (97%)**. 440 of those carry a postcode the file gives differently (the register's is stale: the file's
  wins). Case and whitespace normalising adds nothing.
- The 501 misses (834 companies) are mostly foreign addresses (e-residents' companies: Montréal, Plovdiv, Bratislava,
  Tehran) - country, not house - and a few Estonian ones in an older form that repeats a component ("Tartu maakond,
  Tartu linn, Tartu linn, Tamme pst 132").
- So A4's first step - the official address by its text - needs an index on `official_address.full_text` (A4's
  changeset) and the file loaded (`addresses:ee` on). Levels, weights and fuzzy are for the rest: job locations (167
  distinct strings, mostly "Tallinn", "Tallinn, Harjumaa", and reach such as "Europe", "Remote, Global") and the
  repeated-component Estonian forms.
- Two more rules for the official step, measured: a corner building's two addresses ("Kadaka tee 7 // Laki tn 20",
  "Parda tn 3 // 5 // 7": each alternative tried, a bare number continuing the street before it) and a repeated
  component collapsed ("Tartu linn, Tartu linn") recover 28; an apartment the file does not list falls to its house
  ("Estonia pst 5-410a" -> "Estonia pst 5") for 6. Together **13,439 of 13,906 (96.6%) at house level**; 15 Estonian
  texts fall to a place ("Harju maakond, Tallinn"; "..., Rõõmu küla"), 452 are foreign.
- **A4a built (masi branch feat/address-resolver, 117c045a):** `AddressResolver`, version 1. Measured on the real data by
  an env-gated test: the Land Board's file loaded through `addresses:ee`'s own collector in **103 s** (1,369,879 added -
  the first run's cost in production, about), then production's 13,906 distinct registered addresses resolved in 2.2 s:
  13,439 at house level (26,879 of 27,349 companies, **98.3%**), 15 at an Estonian place, 12 a country, 440 foreign and
  unknown. Changeset 130 indexes `official_address (country, full_text)`.
- **A4b, designed from production's 166 distinct job location strings (2026-11-13):**
  - Shapes seen: a single place ("Tallinn" 375, "Tartu"); a hierarchy ("Tallinn, Harjumaa" 218, "Tallinn, Harju, Estonia",
    "Tartu, Tartumaa", "Harju maakond, Lääne-Harju vald, Ämari"); a list ("Tallinn, Tartu", "Tallinn / Tartu", "Tallinn,
    London", "Tallinn, Stockholm, Hämeenlinna, ..."); reach ("Europe" 147, "Worldwide", "Remote, Global", "EMEA", "Nordics",
    "Baltics", "Anywhere in France"); a foreign city with its country ("London, United Kingdom", "Kyiv, Ukraine", "San
    Francisco, CA"); mixtures ("Amsterdam, Netherlands; Remote - Europe", "Tallinn, Spain (Remote)", "Europe I Netherlands
    (remote)").
  - Order of work: split on the list separators (";", " / ", " | ", " or ") -> take reach out of each part (the gate's own
    reading of remote and regions, read-only) -> decide hierarchy or list for the commas (a part that is a level above the
    one before it - a county form, a country - continues one place; two parts of one level are two places) -> resolve each
    place: Estonian names by their searchable form with the type word optional ("Tartu" = "Tartu linn", "Harjumaa" =
    "Harju" = "Harju maakond"), inside the level above when given, scored by plan 114's level weights and kind priors on
    the 0-1 scale, a tie kept unresolved; a foreign city at its country's precision (no foreign gazetteer yet).
  - Measured on a hand-checked set: the 166 strings labelled (place or reach, at which level), precision and the
    review share reported in the PR.
- **A4b as built (masi branch feat/free-text-locations, after its architecture review):**
  - **The scoring is a simplification of plan 114's, on the 0-1 scale.** The level weights and the accept-at-6 rule are
    dropped. A bare name's likelihood by kind is its score (town 1, alev .6, alevik .5, rural municipality .5, county .5,
    city district .4, village .3). A form only one place answers is certain (1), and each level that agrees adds .1.
  - **Decisions, against the plan's letter:**
    - A town beats a namesake village (plan 114 literally gives a tie for 12 such stems - Jõhvi, Maardu, Paide...). A small
      town beats a namesake village (46 stems - Kose, Loo, Kuusalu...). The margin (.15) equals no gap between two kinds'
      likelihoods, so this is decided, not left to rounding.
    - A contradicting level starts a place of its own ("Tallinn, Tartumaa" is two) rather than a penalty: never merged
      away.
    - A village by its bare name with nothing around it stays unresolved ("Pori" in a list of Finland's towns matched an
      Estonian village). This replaces the threshold of 6.
    - A tie returns what holds them all (their county, else the country), certain, and marked tied.
  - Reach is typed: regions (EEA kept apart from the EU), countries said remote, and remote with no scope. Every region
    word of masi's Estonia gate is among its forms (a test holds them; the gate itself untouched).
  - `locate(raw, countryHint)`: another country's source names no Estonian place. Each place carries whether it is said
    remote ("Tallinn (Remote)").
  - **An address's text for free text is the part the place was named by**, its words as written (filler is taken out
    only beside a remote or hybrid word), not the whole source text. A new resolver version must re-locate the source's
    own text (`job_listing.location_raw`) and rewrite the LOCATION links, not re-resolve address rows in place. The
    comment on changeset 124 now says so. A pin test holds the resolver's reading to its VERSION.
  - Done here as well: the county-last form masi writes when the register gives no full text (turned round to the Board's
    order).
  - **After the test-quality review** (160 single-mechanism reverts, 59 survived; masi PR 246):
    - Free text is in the register's form only when a municipality follows the county. "Harju maakond, Töö toimub
      klientide juures, üle Eesti" had been read as one exact Harju address. It is now Harju, then Estonia.
    - A remote phrase that names nothing as a whole takes the region or country its first words name ("Remote in Europe
      with preference for Germany" is Europe). A sentence's end separates parts ("St. Louis" stays one).
    - A text's parts split on `;` outside brackets only.
    - Nine gap tests cover ties broken whichever namesake came first, an alev and an alevik of one name tied, the
      score's cap, the larger place first, and a real tie (Kose). The checked set: 212 places, review share 20.8%.
    - Left for A5: a stored-version re-resolution test (unit tests cannot reach it), and a re-extraction of production's
      location strings with a diff against the set, as a job.
  - **Moved to a later step:** the Estonian case forms ("Tallinnas") and fuzzy matching of misspellings - neither occurs
    in production's 166 job strings.
  - **For A5:**
    - Deduplicate identical place texts of one posting (the `address_link` key).
    - Locate outside the write transactions (the register's form queries).
    - Keep one resolver per pod, refreshed on a place stamp.
    - The checked set's place-level answers for register-form lines would be house level in production once
      `addresses:ee` is loaded; the PR's shares are the test database's.
- **From A4a's review, for the steps after it:**
  - A5's changeset: a `tied` column (a text two candidates answered: never guessed, listed for review) and
    `resolved_country` (the resolver's country when no country row is held, a foreign one); `address.country` stays the
    source's hint and part of the text's key, never the answer. `address.street/house` already widened to the official
    widths (changeset 130).
  - A5 re-resolves on the **address stamp** - `AddressResolver.VERSION`, the country's places' last change and its
    official addresses' last change (as `OfficialAddressMetrics` keys its unplaced count; extract it into one component
    for A5 and A6) - **every stored row**, writing only what differs and putting the changed entities in the outbox.
    Not only the rows below house level or on a retired place: since 131 a HOUSE resolution's `place_id` comes from the
    join when it was resolved, so a village added after it would otherwise stay its municipality - the order dependency
    again, one level up (13,906 distinct texts resolved in 2.2 s: a full pass is cheap). Resolve outside the write
    transactions; one resolver snapshot per pod, refreshed on the stamp, for ingest.
  - The ADS id: the register's open data in masi's fixtures carries only the normalised full text - confirm the id is
    in the dump before A5 relies on step 1 (CODE). The resolver's `resolve` gains the code and the source's country hint.
  - A4b: the county-last form masi itself writes when the register gives no normalised text ("Uusküla, Narva linn,
    Ida-Viru maakond, ..."); its weighted score normalised to the same 0-1 scale (`AddressResolution.score`), the
    margin kept apart (`tied`).
  - The method list is CODE, OFFICIAL, POSTAL, EXACT, FUZZY, POINT, MANUAL, NONE (changeset 124); the text index is plain
    (normalising added nothing, measured), partial on current rows.
- **A4 in two PRs:** A4a - the official step (index, the rules above), the place-level fallback for the register's
  Estonian form, foreign text marked NONE (country only when it names one), the resolver version; measured on the real
  file by an env-gated test. A4b - free text (job locations, people's): the lexicon parser, case forms, levels with
  weights and margin, reach split off.
| A5 | Connections written: companies (REGISTERED from the register's ADS id), jobs (LOCATION per place named, reach apart) at ingest, register import and merge; people (OWN from GitHub's location, the register; WORK derived); batched backfill of every row; a gauge of entities without addresses | none |
| A6 | OpenSearch: masi's client, the gazetteer and entity indexes, the outbox indexer, the alias rebuild, its alerts | none |
| A7 | Search API: `/jobs`, `/companies`, `/persons` take `place`, `postal`, `street`, `near` (a point or an address) and `km`; the address picker's `/addresses/suggest`; paging and sorting as every list | the API |
| A8 | Site: the address filter and picker on the three lists, the location column; rendered samples and the operator's OK first | the filter |

Then: the other EU countries' address collectors (next plan, per `docs/places-feeds.md`); travel time (plan 114 3e);
place upkeep guards and self-healing (a later plan).

## Tests named now

- the hierarchy: every Estonian place's path ends at EE; "anywhere in Harju" finds a Rae vald village's job;
- official addresses: the Land Board's sample rows placed in their EHAK settlement when read, in either order of the
  two sources (`AddressesPlacesOrderTest`); a renumbered settlement; a row whose third component is no settlement
  ("raudteeharu") goes to the municipality;
- the resolver: the register's address to its official address by ADS id; "Tallinn, Harjumaa" and "Tallinn, Estonia" one
  place; "Amsterdam, Netherlands; Remote - Europe" one address plus reach; a namesake village tie unresolved;
- range: a house within 5 km found, one at 6 km not; a "Tallinn" job in range of a point 3 km outside the city's
  boundary; remote jobs in or out by the switch;
- sync: a change reaches the index through the outbox; a rebuild behind the alias leaves search answering throughout;
  OpenSearch down - address search says so, ingest and edits go on;
- every list path pages (plan 112 / the paging rule) with an address filter set.

## Risks

- **1.5 million official addresses in Postgres:** about 0.5 GB with indexes; read monthly, diff-only, streamed; the
  ResultSizes guard sees each batch (declared).
- **Areas without PostGIS:** geometry lives in OpenSearch; Postgres keeps GeoJSON text and points only. A point-in-polygon
  in masi (JTS) only for a map pick.
- **Business register address formats** other than the Land Board's: measured in A4 before A5 writes anything.
- **People's GitHub locations** are free text in any language ("Tallinn, Estonia", "EE", "Earth"): resolved like job
  locations, unresolved kept as raw.
