# Lithuania (LT) - free online job data sources: research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (one capped GET per URL), the Claude Code
WebFetch tool with its own default client, and web search. No account, key or login was used.

## Takeaway

The best free source is the open dataset "Užimtumo Tarnybos skelbiamos laisvos darbo vietos" on the national
open data portal: every vacancy the Employment Service has registered since the 1990s (3 254 957 records
today), one record per vacancy with occupation, description, salary, validity dates, workplace address, the
employer and its requirements. It is served by the portal's API (JSON, JSON lines, CSV, RDF) with no key, under
CC BY 4.0, and declared daily; the newest records seen were loaded on 2026-11-25. Its "current today" flag
cannot be trusted (it marked only 114 records), so live vacancies must be picked by status and validity dates.
The Employment Service's own website and the new state job portal both refused this client with a Cloudflare
challenge (403), as did the statistics portal. The largest commercial board, CVbankas, forbids bots, scraping
and text and data mining in terms revised on 2026-09-03.

## Sources

### Užimtumo tarnyba - open dataset of vacancies (data.gov.lt)
- Publisher: listed publisher Valstybės duomenų agentūra (State Data Agency), which opened the data; source
  Užimtumo tarnyba prie Socialinės apsaugos ir darbo ministerijos (Employment Service).
- Documentation: dataset 2894 on https://data.gov.lt (record on data.europa.eu:
  https://data.europa.eu/data/datasets/https-data-gov-lt-datasets-2894-~~1); model page
  https://get.data.gov.lt/datasets/gov/uzt/ldv
- Data or endpoint: `https://get.data.gov.lt/datasets/gov/uzt/ldv/Vieta` (JSON; query functions such as
  `?limit(2)`, `?count()`, `?select(...)`, `?sort(-ikelimo_data)`); bulk forms
  `https://get.data.gov.lt/datasets/gov/uzt/ldv/Vieta/:format/csv`,
  `https://get.data.gov.lt/datasets/gov/uzt/ldv/:all/:format/jsonl`, `.../:all/:format/json`,
  `.../:all/:format/rdf`.
- Holds: per vacancy - darbo_vietos_id, statusas, ikelimo_data (load date), salary fields
  (prelim_darbo_uzmokestis, vid_darbo_uzmokestis, maks_darbo_uzmokestis, valiuta, uzmokescio_komentaras_lt),
  occupation (profesijos_grupes_kodas and name, profesijos_kodas, profesijos_pareigybes_pav), kontrakto_tipas,
  darbo_aprasymas_lt (description), galioja_nuo / galioja_iki (valid from / to), ar_aktuali_siandien (current
  today), ar_uzpildyta (filled), pageidaujama_darbo_pradzia, darbo_vietu_skaicius (number of posts),
  darbo_vietos_adresas and municipality, registration channel, benefits flags (travel, housing, meals), risks,
  employer (jar_kodas registry code, darbdavys name, legal form and status, registration date, office address,
  contact person, phone numbers, e-mail), requirements (experience, competences, abilities, education, study
  programme) and target-group flags (pupils, under 18, students, soldiers, Ukrainians, people with disability).
  The description says ISCO-08 fields were added on 2026-04-24 and salary, advert status and employer contact
  fields on 2026-02-10.
- Access: API and bulk download.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): the record carries the licence
  https://creativecommons.org/licenses/by/4.0/deed.lt (CC BY 4.0).
- Volume: `{"count()":3254957}` records in all on 2026-11-28; "nuo 1990m. iki šių dienų" (from 1990 to today)
  per the description; the oldest records seen are from 1995-1996.
- Update cycle: declared daily. The three newest records carried ikelimo_data 2026-11-25.
- Seen on 2026-11-28: GET ...Vieta?limit(2) -> 200, application/json, 3 601 bytes, 2 records (archived posts
  from 1995-1996, salary currency LTL); GET ...?ar_aktuali_siandien="1"&count() -> 200, `{"count()":114}`; GET
  ...?count() -> 200, `{"count()":3254957}`; GET ...?select(...)&sort(-ikelimo_data)&limit(3) -> 200, 932
  bytes (three posts loaded 2026-11-25, status "sukurta", valid to 2026-12-03 and 2026-12-07, average salary
  576.5 to 1 160 EUR, employer names).
- Caveats: the flag ar_aktuali_siandien was "0" on posts created three days earlier and valid into December, and
  counted only 114 records - it does not identify the live stock. The whole dataset is very large; do not pull
  `:all` without need. The records carry employers' contact persons, telephone numbers and e-mail addresses,
  which are personal data: the open licence does not lift data-protection law. The record's metadata date
  (2026-05-06) is older than the data.

### Užimtumo tarnyba - website and vacancy search
- Publisher: Užimtumo tarnyba.
- Documentation: not readable.
- Data or endpoint: https://uzt.lt
- Holds: the service's vacancy search for jobseekers (not examined).
- Access: web; refused to this client.
- Registration or key: not established.
- Cost: free.
- Licence or terms (exact wording, with URL): not readable.
- Volume: a search summary cites the service's figure of 172.4 thousand vacancies announced by employers in
  2024 (third-hand).
- Update cycle: continuous.
- Seen on 2026-11-28: GET https://uzt.lt/robots.txt -> 403, text/html, 5 317 bytes, a Cloudflare "Just a
  moment..." challenge page. No further request to this host.
- Caveats: blocked for a plain client; the open dataset above is the way to the same data.

### Older Employment Service file on data.gov.lt
- Publisher: Užimtumo tarnyba.
- Documentation: dataset 241 on https://data.gov.lt ("Darbdavio Lietuvos Respublikoje (numatoma darbo vieta)
  duomenys").
- Data or endpoint: https://data.gov.lt/media/filer_public/42/37/42377bdb-f10d-48e4-8591-fb4011387a62/45.csv
- Holds: data on the employer in Lithuania (the intended workplace); content not examined.
- Access: bulk CSV.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): https://creativecommons.org/licenses/by/4.0/deed.lt
- Volume: not read.
- Update cycle: declared monthly; issued 2020-05-18.
- Seen on 2026-11-28: the catalogue record only; the file was not requested.
- Caveats: what the file actually holds was not checked; it may concern work permits rather than vacancies.

### Dirbu valstybei (public-sector job portal)
- Publisher: Viešojo valdymo agentūra, VVA (Public Management Agency), per search summaries of VVA documents;
  its 2025 work plan set the new public-sector job advert portal for the third quarter of 2025. Older notices
  point to the former portal portalas.vtd.lt.
- Documentation: not readable.
- Data or endpoint: https://dirbuvalstybei.vva.lt/
- Holds: civil-service competitions and public-sector job adverts (not examined).
- Access: web; refused to this client.
- Registration or key: not established.
- Cost: free.
- Licence or terms (exact wording, with URL): not readable.
- Volume: not read.
- Update cycle: continuous.
- Seen on 2026-11-28: GET https://dirbuvalstybei.vva.lt/ -> 403, text/html, 5 358 bytes, a Cloudflare "Just a
  moment..." challenge page. No further request.
- Caveats: civil-service adverts also appear on lrvalstybe.lt under "darbas valstybės tarnyboje" (seen in
  search results; not requested). Whether either offers a feed is not established.

### CVbankas.lt
- Publisher: UAB "Diginet LTU".
- Documentation: none for reading vacancies. Terms: https://www.cvbankas.lt/naudojimosi-taisykles.html
  ("Naudojimosi cvbankas.lt portalu taisyklės (REDAKCIJA 2026-09-03)").
- Data or endpoint: https://www.cvbankas.lt ; sitemap https://www.cvbankas.lt/sitemap.xml (not requested).
- Holds: job adverts (not examined).
- Access: web only; automated reading forbidden by the terms.
- Registration or key: not applicable.
- Cost: free to browse.
- Licence or terms (exact wording, with URL - the terms page above): the user undertakes "neatgaminti,
  nekopijuoti ir nenaudoti Svetainių turinio tekstų ir duomenų gavybos, dirbtinio intelekto sistemų kūrimo,
  apmokymo, tobulinimo, testavimo, analizės bei panašiais tikslais" and "nenaudoti automatizuotų priemonių,
  įskaitant interneto robotais (angl. bots), duomenų nuskaitymo (angl. scraping), indeksavimo ar bet kokio
  kito tipo kompiuterinėmis programomis, skirtomis kopijuoti, apdoroti, analizuoti, saugoti ar perkelti
  Svetainių turinį"; and again, "Naudojantis Svetainėmis, draudžiama: [...] naudoti automatizuotas priemones
  („botus", „scraping" ir kt.); naudoti Svetainių turinį dirbtinio intelekto sistemoms apmokyti". Section 6:
  all intellectual property rights in the sites, their content and databases belong to the operator. robots.txt
  (https://www.cvbankas.lt/robots.txt): for all agents only account and apply paths are disallowed; under
  "#Block AI bots" it sets "Disallow: /" for anthropic-ai, Claude-Web, Applebot, Bytespider, CCBot, cohere-ai,
  Diffbot, FacebookBot, GoogleOther, PerplexityBot, Amazonbot, Google-Extended, PetalBot, ChatGPT-User, GPTBot,
  OAI-SearchBot and others.
- Volume: not read. The site calls itself the most visited job portal in Lithuania.
- Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 2 744 bytes; GET /naudojimosi-taisykles.html -> 200,
  text/html, 430 925 bytes.
- Caveats: the lead that CVbankas could be read was checked against its current terms: it may not. No RSS feed
  was found or looked for on the site.

### CV-Online (cvonline.lt), cv.lt and CVMarket.lt
- Publisher: cvonline.lt - Alma Career (not confirmed on a page read; its robots file matches cv.lv's);
  cvmarket.lt - CV Keskus OÜ; cv.lt - not confirmed (its robots file follows the CVMarket pattern).
- Documentation: none found for reading vacancies.
- Data or endpoint: https://www.cvonline.lt ; https://www.cv.lt ; https://www.cvmarket.lt
- Holds: job adverts (not examined).
- Access: web only.
- Registration or key: none to browse.
- Cost: free to browse.
- Licence or terms (exact wording, with URL): cvmarket.lt falls under the CV Keskus terms
  (https://www.cvkeskus.ee/kasutustingimused, clause 1.1 names www.cvmarket.lt), whose clause 2.10 forbids
  automated queries on pain of 10 000 euros per breach (quoted in the Estonia and Latvia files). robots.txt:
  https://www.cvonline.lt/robots.txt, whole file "Sitemap: https://www.cvonline.lt/sitemap.xml";
  https://www.cv.lt/robots.txt "User-agent: * Disallow: /cv/*/pdf Disallow: /login* Sitemap:
  https://www.cv.lt/sitemap_cvl.xml"; https://www.cvmarket.lt/robots.txt disallows account, login and CV paths
  and lists listing sitemaps. Terms pages of cvonline.lt and cv.lt were not read.
- Volume: not read.
- Update cycle: continuous.
- Seen on 2026-11-28: three robots.txt requests, each 200 (45, 95 and 723 bytes). No other request.
- Caveats: one request per host only.

### Official statistics - job vacancies
- Publisher: Valstybės duomenų agentūra (State Data Agency, Statistics Lithuania).
- Documentation: Official Statistics Portal https://osp.stat.gov.lt ; API description
  https://osp.stat.gov.lt/rdb-rest (refused, see below).
- Data or endpoint: the Database of Indicators on osp.stat.gov.lt.
- Holds: quarterly numbers of job vacancies and the vacancy rate from the employer survey (per the portal's
  "Labour Market in Lithuania" pages, seen in search results).
- Access: web tables and an API, per the page titles; not confirmed.
- Registration or key: not established.
- Cost: free.
- Licence or terms (exact wording, with URL): not read.
- Volume: not read.
- Update cycle: quarterly.
- Seen on 2026-11-28: WebFetch of https://osp.stat.gov.lt/rdb-rest -> 403 Forbidden. No further request.
- Caveats: a second data.europa.eu search (country Lithuania, vacancy number and rate) found no statistical
  vacancy table on the open data portal, only the Employment Service dataset above.

## Not free or not allowed

- CVbankas: bots, scraping, indexing programs, text and data mining and AI training all forbidden by its terms
  of 2026-09-03; AI agents disallowed in robots.txt.
- CVMarket.lt: automated queries forbidden, 10 000 € per breach (CV Keskus terms, clause 2.10).
- uzt.lt, dirbuvalstybei.vva.lt and osp.stat.gov.lt: not forbidden as such, but closed to a plain client by a
  bot challenge or a 403.
- No paid vacancy data product was found described on any page read.

## Gaps

- Which `statusas` values mark a live vacancy in the open dataset, and the size of the live stock: not
  established (the flag meant for it counted 114).
- The licence text on data.gov.lt itself: taken from the data.europa.eu copy of the record; data.gov.lt was not
  requested.
- Užimtumo tarnyba's website, its terms and robots.txt: blocked (403 challenge).
- The public-sector portal Dirbu valstybei: blocked (403 challenge); feeds and terms unknown.
- Statistics Lithuania's vacancy tables, API and licence: blocked (403).
- Whether Užimtumo tarnyba sends its vacancies to EURES: not established.
- Terms of cvonline.lt and cv.lt; who operates cv.lt: not read.
- Content of the older file (dataset 241): not examined.
- Other boards (darbo.lt, skelbiu.lt jobs, LinkedIn): not checked.

## Through the employers

Added 2026-11-28 in a later pass; not covered by the first check of this file.

Client for this pass: curl 8.14.1 with its default User-Agent, one capped GET per URL, one at a time, and web
search for leads. No account, key or login. Six small requests went to `get.data.gov.lt` (three single
records or lists, three `count()` queries); none to `data.gov.lt`, which had answered 429 to this file's check.
No person's details were read out of the data: contact fields were looked at by name only.

### Business register
- Publisher: valstybės įmonė Registrų centras (State Enterprise Centre of Registers), keeper of the Juridinių
  asmenų registras, JAR (Register of Legal Entities).
- Documentation: the records on data.europa.eu (catalogue "data-gov-lt"), e.g. data.gov.lt dataset 1484
  "Juridinių asmenų registre įregistruoti juridiniai asmenys (RAW data)". The register's own page
  https://www.registrucentras.lt/atviri-duomenys-ir-statistika/jar-pirminiai-duomenys-raw-data could not be
  read (see Seen).
- Data or endpoint: `https://get.data.gov.lt/datasets/gov/rc/jar/iregistruoti/JuridinisAsmuo` (JSON; query
  functions such as `?limit(1)`, `?count()`); bulk forms
  `https://get.data.gov.lt/datasets/gov/rc/jar/iregistruoti/JuridinisAsmuo/:format/csv` and
  `.../iregistruoti/:all/:format/jsonl` (also `json`, `rdf`).
- Holds, per legal entity: `ja_kodas` (code), `ja_pavadinimas` (name), `pilnas_adresas` and `adresas` (both
  empty in the record seen), `reg_data` (registration date), `isreg_data` (deregistration date), `forma` (legal
  form, as a reference), `statusas` (status, as a reference), `stat_data` (status date). Against the eight
  minimum attributes: name, status, registration date, legal form and registration number are there; the address
  fields exist, and a separate dataset (1562) holds registered offices; **no activity code** and no Member State
  field. **No website, e-mail, telephone or number of employees.**
- Access: API and bulk download.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): the record gives every distribution
  https://creativecommons.org/licenses/by/4.0/deed.lt (CC BY 4.0).
- Usable for own job search: yes - CC BY 4.0, no key, API and bulk.
- High-value dataset: yes. data.europa.eu lists 28 Lithuanian records in the category "Companies and company
  ownership", most of them the register's, each with Regulation (EU) 2023/138 as applicable legislation:
  registered entities (1484), deregistered entities (1485), registered offices (1562), management bodies
  (1564), authorised capital (1570), participants (1710, 1731-1734), balance sheets (1806) and profit and loss
  statements (1666) from filed financial statements, state and municipal entities (1711), and others.
- Volume: `{"count()":550482}` legal entities in the model on 2026-11-28.
- Update cycle: declared monthly; the record was modified 2026-01-05. Not checked against the data.
- Seen on 2026-11-28: GET `...JuridinisAsmuo?limit(1)` -> 200, application/json, 635 bytes, one record (a
  company registered 1991-03-11, deregistered 2002-03-22); GET of the dataset address with `Accept:
  application/json` -> 200, 118 bytes, one model ("Juridinis asmuo"); GET `...?count()` -> 200, 30 bytes.
  **Not readable:** https://www.registrucentras.lt/p/1094 -> 301 to the raw-data page, which answered 200 with
  an application shell of 698 bytes (text loaded by script).
- Caveats: the record's description says the names of individual enterprises and partnerships are
  depersonalised. `forma` and `statusas` are identifiers of code-list entries that were not fetched. The
  employer's legal form, status, registration date and office address are also carried on every record of the
  Employment Service's vacancy dataset (below), so for employers that have advertised there the register adds
  little.

### Applicant-tracking vendors seen in the country

| Vendor | Local or international | Public feed for an employer's board (format, key?) | Documentation URL | Basis for "used here" |
|---|---|---|---|---|
| Teamdash | International for Lithuania (an Estonian vendor, Tallinn) | None documented: the help article describes a "Teamdash Feed" only as an export channel inside the product that fills a "Careers" block on the employer's page. Terms not read | https://support.teamdash.com/en/articles/881880-career-pages-in-teamdash | The production system's source list (`/home/sm/src/masi/docs/sources.md`): Helmes' Teamdash page showed 4 jobs on 2026-09-22, "all Latvia/Lithuania today". A search summary of a post by the vendor says it works in Lithuania under the name Elesen (not opened) |

No Lithuanian vendor is listed: no vendor's documentation or customer page for Lithuania was opened. A search
summary says CVbankas lists "Individualūs integracijos sprendimai" among its extra services for employers; not
opened.

### Links to employers' own pages
- The Employment Service's vacancy dataset (in this file) has no address of the employer's website, but it does
  carry the employer's registry code, name and office address on every record, and an e-mail field
  (`darbdavio_el_pastas`, personal data where it is a person's address) whose domain often is the employer's.
- "Vilniaus miesto savivaldybės darbo skelbimai" (this file's check) has an advert-address field.
- The Register of Legal Entities' open data carry no websites.

### Employer directories
- Infobalt (the ICT industry association), https://infobalt.lt/nariai/ : a plain list of member names (some
  180 lines); no links to members' websites in the HTML received. GET -> 200, text/html, 295 894 bytes. No terms
  on the page; robots.txt not requested.
- Startup Lithuania (Innovation Agency Lithuania): its menu links a "Unicorns database"
  (`https://www.startuplithuania.com/startup/`) and a "Dealroom database"
  (`https://www.startuplithuania.com/dealroom-database/`); neither was opened (one request, to a guessed
  address, answered 404).
- The vacancy dataset itself is the largest free list of Lithuanian employers that hire: registry code, name
  and address, by occupation.

### Archives of past adverts
- **The Employment Service's dataset "Užimtumo Tarnybos skelbiamos laisvos darbo vietos" is the archive** (this
  file's check: 3 254 766 of 3 254 974 records archived, from the 1990s to November 2026; CC BY 4.0; no key).
  Added here, from one recent record and two counts:
  - **Every record names the employer with its registration number**: `jar_kodas` is filled in all
    3 254 974 records (`?jar_kodas!=null&count()`), beside `darbdavys` (name), `teisines_formos_pav` (legal
    form), `teisinio_statuso_pav` (status), `imones_iregistravimas` (registration date) and `darbdavio_bustine`
    (office address).
  - Occupation: `profesijos_grupes_kodas` and `profesijos_grupes_pav` (group), `profesijos_kodas` (a six-digit
    code, "911202" in the record seen) and `profesijos_pareigybes_pav` (job title); the code is filled in
    3 233 027 records. Skills and requirements: `reik_kompetencijos_lt`, `reik_gebejimai`,
    `reik_darbo_patirtis`, `reik_issilavinimo_pav`, `reik_mok_progr_pav` (empty or "nenurodoma" in the record
    seen), and the free-text `darbo_aprasymas_lt`.
  - Place and dates: `darbo_vietos_adresas`, `darbo_vietos_sav_pav` (municipality); `ikelimo_data`,
    `galioja_nuo`, `galioja_iki`; pay in `prelim_`, `vid_` and `maks_darbo_uzmokestis` with `valiuta`.
  - So employers can be picked out by occupation code and place, with their registry codes, over three decades.
  - Seen on 2026-11-28: GET `...Vieta?sort(-ikelimo_data)&limit(1)` -> 200, application/json, 2 070 bytes (a
    cleaning post in Šiauliai loaded 2026-11-25); the two counts -> 200, 31 bytes each.
  - Caveat: the records also hold a contact person, a contact method, telephone numbers and an e-mail address;
    the open licence does not lift data-protection law.
- Two smaller frozen sets found by this file's check: "Aktualūs darbo skelbimai viešajame sektoriuje" (211
  records, newest 2024-02-05, with the institution's registry code) and "Vilniaus miesto savivaldybės darbo
  skelbimai" (9 581 records, none current), both CC BY 4.0.

## Paid products

Added 2026-11-28 in a later pass; not covered by the first check of this file.

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| Data, extracts and copies of documents from the Register of Legal Entities (Registrų centras) | Register data and information beyond the open datasets, certified extracts, copies of filed documents | Not published on a page that could be read. The EU e-Justice page (last updated 07/04/2023) says: "Už Registro duomenų, informacijos ir dokumentų kopijų teikimą imamas Lietuvos Respublikos Vyriausybės nustatyto dydžio atlyginimas" (a fee of the size set by the Government) and "Nemokai dokumentų gauti negalima"; no amounts | Anyone, through the self-service system, by e-mail, post or in person (same page) | https://e-justice.europa.eu/topics/registers-business-insolvency-land/business-registers-eu-countries/lt_lt ; the register's own site (script shell, not readable) |
| Lursoft IT's database of Lithuanian companies (SIA Lursoft IT, Latvia) | "Lietuva - pamatdati, finanšu dati, apdrošināto personu dati, sociālās apdrošināšanas parāda informācija, transportlīdzekļi" (basic data, financial data, insured persons, social-insurance debt, vehicles), inside its 24-hour and permanent subscriptions | "9 .90 EUR" for 24 hours; permanent packages "no 21 .00 EUR" a month (see this study's Latvia file). Page read 2026-11-28 | By subscription; automated access forbidden without written agreement | https://www.lursoft.lv/lv/abonesana |
| Rekvizitai.lt and Okredo (Lithuanian sellers of company data) | Not read | Not read: `https://rekvizitai.vz.lt/` answered 403 with a "Just a moment..." challenge page and `https://okredo.com/` 403 "Sorry, you have been blocked"; both hosts were dropped | Not read | Not read |

Checked and nothing sold: (2) Užimtumo tarnyba sells no feed; its vacancy data are open (this file). (3)
CVbankas: one web search found no official data, feed or API product for reading adverts; the host was not
requested again. Third-party scrapers of cvbankas.lt are sold on apify.com (search results; not offers of the
source). Cross-border data vendors are in the EU-wide file.

Gaps of this pass: the register's own description of its open data and its price list (site not readable by
this client; the amounts are in a Government resolution that was not looked up); the code lists behind `forma`
and `statusas`; whether any open dataset carries activity codes of Lithuanian companies; a lead not opened -
the social insurance fund's open data on employers (insured persons per company; seen only on third-party
pages); recruitment systems used by Lithuanian employers; a directory with members' websites; the two startup
databases.
