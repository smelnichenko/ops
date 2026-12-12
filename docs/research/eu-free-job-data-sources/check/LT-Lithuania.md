# Lithuania (LT) - check of the research

The research file's sections on the employer route and paid products were added later; they are checked in "Check of the added sections, 2026-12-12" at the end of this file.

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent, one capped GET per URL, one at a time;
web search for leads. No account, key or login. At most three requests per job-board host. The open data API
`get.data.gov.lt` got 21 small requests (two single records, three short selections, the rest `count()`
queries of under 40 bytes each); no bulk file. `data.gov.lt` answered 429 on its third request; one more request
to it was already under way in the same command (answered 302) and the host was then left alone. `uzt.lt` and
`dirbuvalstybei.vva.lt` each answered 403 with a challenge page to one request and were left alone. No person's
details were read out of the data: contact fields were checked by name and by `count()` only. Statistics were
not requested: out of purpose. The second table has one verdict per source, as the brief was simplified.

## Corrections and unverified claims (apply these first)

- WRONG: the dataset as "the best free source", from which "live vacancies must be picked by status and validity
  dates". It is an archive. On 2026-11-28, of 3 254 974 records, 3 254 766 have `statusas` "archyvuota" and 206
  "sukurta"; 145 have `galioja_iki` on or after 2026-11-28; 115 carry the "current today" flag. Records by load
  date (`ikelimo_data`): 97 375 in 2026, of them 6 647 since 1 September, 1 470 since 1 October, 483 since
  1 November, 54 since 20 November. Status and validity dates find about 150-200 live records, not the live
  stock of a national employment service.
- ADDITION (claim 10, confirmed): the "current today" flag is not far off the validity dates as a count (115 against 145); it is still
  wrong on single records (the three newest, valid into December, carry "0"). The real fault is that current
  vacancies are mostly not in the dataset yet.
- ADDITION (claim 3, confirmed; a gap closed): the licence IS stated on data.gov.lt itself: "Licencija Creative Commons Attribution 4.0"
  (`https://creativecommons.org/licenses/by/4.0/deed.lt`), with "Atnaujinama Kasdien" and "Prieigos teisės Vieši".
- CORRECTED: on data.gov.lt the organisation assigned to the dataset is "Duomenų rengėjas: Užimtumo tarnyba prie
  Lietuvos Respublikos socialinės apsaugos ir darbo ministerijos"; "Valstybės duomenų agentūra" is the publisher
  only in the data.europa.eu copy.
- CORRECTED: data.europa.eu does list other Lithuanian job advert datasets: "Aktualūs darbo skelbimai viešajame
  sektoriuje" (data.gov.lt 1241) and "Vilniaus miesto savivaldybės darbo skelbimai" (3851), both CC BY 4.0.
  Neither is live today (see "Found beyond the research").
- CONFIRMED, with numbers (the point asked about): the dataset holds employers' contact data. Fields
  `darbdavio_kontaktinis_asmuo`, `susisiekimo_budas`, `darbdavio_tel_nr`, `darbdavio_mob_nr`,
  `darbdavio_el_pastas`; filled in 2 711 784 (contact person), 1 613 227 (telephone) and 1 875 104 (e-mail)
  records.
- UNVERIFIED: Užimtumo tarnyba's website, its terms and robots.txt - 403 with a Cloudflare "Just a moment..."
  page; not tried further.
- UNVERIFIED: Dirbu valstybei (publisher, content, feed, terms) - 403 with the same challenge page.
- UNVERIFIED: whether Užimtumo tarnyba sends its vacancies to EURES - its site is closed to this client and a web
  search found no statement of its own.
- UNVERIFIED: the publishers of cvonline.lt and cv.lt and their terms - only robots.txt was requested.
- UNVERIFIED: the content of the older file (dataset 241) - not requested.
- UNVERIFIED: the official statistics block (osp.stat.gov.lt, 403) - not requested: statistics.

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | The dataset "Užimtumo Tarnybos skelbiamos laisvos darbo vietos" is dataset 2894 on data.gov.lt, served at `https://get.data.gov.lt/datasets/gov/uzt/ldv/Vieta` | CONFIRMED | GET `https://data.gov.lt/datasets/2894/` -> 302 to `?resource_version=211` -> 200, text/html, 59 140 bytes; resources "uzt - Saugyklos API", "ldv - JSON", "ldv - JSONL", "ldv - RDF", "Vieta - CSV" (published 2026-04-03, updated 2026-10-26) | - |
| 2 | It answers without a key | CONFIRMED | GET `https://get.data.gov.lt/datasets/gov/uzt/ldv/Vieta?limit(1)` -> 200, application/json, 1 825 bytes, no credentials sent; so did every query below | - |
| 3 | Licence CC BY 4.0 (taken from the data.europa.eu copy) | CONFIRMED | data.gov.lt page: "Licencija Creative Commons Attribution 4.0", link `https://creativecommons.org/licenses/by/4.0/deed.lt`; "Prieigos teisės Vieši" | Stated on data.gov.lt itself |
| 4 | Listed publisher Valstybės duomenų agentūra; source Užimtumo tarnyba | CORRECTED | data.gov.lt: "Priskirtos organizacijos ... Duomenų rengėjas Užimtumo tarnyba prie Lietuvos Respublikos socialinės apsaugos ir darbo ministerijos"; questions go to atverimas@stat.gov.lt. data.europa.eu shows publisher "Valstybės duomenų agentūra" | The portal names the Employment Service as the data's preparer |
| 5 | One record per vacancy with the fields listed (status, load date, salary, occupation, description, validity, flags, address, employer, requirements, target groups) | CONFIRMED | The record has 57 fields, among them every one named in the research | - |
| 6 | The records carry employers' contact persons, telephone numbers and e-mail addresses | CONFIRMED | Field names `darbdavio_kontaktinis_asmuo`, `susisiekimo_budas`, `darbdavio_tel_nr`, `darbdavio_mob_nr`, `darbdavio_el_pastas` (empty in the one record read, of 1996). `?darbdavio_kontaktinis_asmuo!=null&count()` -> 2 711 784; `?darbdavio_tel_nr!=null&count()` -> 1 613 227; `?darbdavio_el_pastas!=null&count()` -> 1 875 104. The portal's description: "2026-02-10: Į rinkinį įtraukti nauji laukai apie darbo užmokestį, darbo skelbimo statusą ir darbdavio kontaktiniai duomenys." | - |
| 7 | ISCO-08 fields added on 2026-04-24; salary, status and contact fields on 2026-02-10 | CONFIRMED | Description on data.gov.lt, both dated notes | - |
| 8 | 3 254 957 records; "nuo 1990m. iki šių dienų"; oldest seen from 1995-1996 | CONFIRMED | `?count()` -> `{"_data":[{"count()":3254974}]}`; description "nuo 1990m. iki šių dienų"; the first record: `ikelimo_data 1996-04-10`, `valiuta LTL`, `statusas archyvuota` | 3 254 974 at the time of this check |
| 9 | Declared daily; the three newest records carry ikelimo_data 2026-11-25 | CONFIRMED | "Atnaujinama Kasdien"; `?select(...)&sort(-ikelimo_data)&limit(3)` -> three records with `ikelimo_data 2026-11-25`, `statusas sukurta`, valid to 2026-12-07 and 2026-12-03, average salary 1154.0 and 576.5 EUR | - |
| 10 | The "current today" flag counted 114 and was "0" on fresh posts valid into December | CONFIRMED | `?ar_aktuali_siandien="1"&count()` -> 115; the three newest records all have `ar_aktuali_siandien "0"` | - |
| 11 | The flag cannot be trusted, so live vacancies must be picked by status and validity dates | WRONG | `?galioja_iki>="2026-11-28"&count()` -> 145; `?statusas="sukurta"&count()` -> 206; `?statusas="archyvuota"&count()` -> 3 254 766 | Status and validity dates find no more live records than the flag does: about 150-200 |
| 12 | Every vacancy the Employment Service has registered; the best free source | WRONG | `?ikelimo_data>="2026-01-01"&count()` -> 97 375; `>="2026-09-01"` -> 6 647; `>="2026-10-01"` -> 1 470; `>="2026-11-01"` -> 483; `>="2026-11-20"` -> 54. January-August average about 11 300 a month; September 5 177; October 987; November 483 | A historical archive: recent months are thin and almost nothing in it is live |
| 13 | The record's metadata date (2026-05-06) is older than the data | CONFIRMED | "Paskutinio metaduomenų atnaujinimo data 2026-05-06"; resources "Atnaujinta 2026-10-26" | - |
| 14 | Bulk forms `.../Vieta/:format/csv`, `.../:all/:format/jsonl`, `/json`, `/rdf` | CONFIRMED | Listed as download addresses in the data.europa.eu record and as resources on data.gov.lt; not requested (size) | - |
| 15 | https://uzt.lt/robots.txt -> 403, 5 317 bytes, Cloudflare "Just a moment..." | CONFIRMED | GET -> 403, text/html, 5 317 bytes, title "Just a moment..." | - |
| 16 | The service announced 172.4 thousand vacancies in 2024 (third-hand) | UNVERIFIED | Not re-read | - |
| 17 | Older file, dataset 241 "Darbdavio Lietuvos Respublikoje (numatoma darbo vieta) duomenys": CSV, CC BY 4.0, monthly, issued 2020-05-18 | CONFIRMED | data.europa.eu record `https-data-gov-lt-datasets-241-`: publisher Užimtumo tarnyba, that licence, "monthly", issued 2020-05-18, address `.../45.csv`. Content not examined | - |
| 18 | https://dirbuvalstybei.vva.lt/ -> 403, 5 358 bytes, Cloudflare challenge | CONFIRMED | GET -> 403, text/html, 5 358 bytes, title "Just a moment..." | - |
| 19 | Dirbu valstybei is VVA's public-sector job portal, successor of portalas.vtd.lt | UNVERIFIED | Blocked. The open dataset 1241 still points to `https://portalas.vtd.lt` and stopped on 2024-02-05 | - |
| 20 | CVbankas: publisher UAB "Diginet LTU"; terms "Naudojimosi cvbankas.lt portalu taisyklės (REDAKCIJA 2026-09-03)" | CONFIRMED | GET `https://www.cvbankas.lt/naudojimosi-taisykles.html` -> 200, text/html, 430 926 bytes: that title; "Mes esame UAB Diginet LTU, juridinio asmens kodas 126222639" | - |
| 21 | CVbankas terms forbid text and data mining, AI training and automated means (bots, scraping, indexing programs) | CONFIRMED | "Jūs įsipareigojate: ... neatgaminti, nekopijuoti ir nenaudoti Svetainių turinio tekstų ir duomenų gavybos, dirbtinio intelekto sistemų kūrimo, apmokymo, tobulinimo, testavimo, analizės bei panašiais tikslais; nenaudoti automatizuotų priemonių, įskaitant interneto robotais (angl. bots), duomenų nuskaitymo (angl. scraping), indeksavimo ar bet kokio kito tipo kompiuterinėmis programomis, skirtomis kopijuoti, apdoroti, analizuoti, saugoti ar perkelti Svetainių turinį"; community rules: "Naudojantis Svetainėmis, draudžiama: ... naudoti automatizuotas priemones („botus“, „scraping“ ir kt.); naudoti Svetainių turinį dirbtinio intelekto sistemoms apmokyti" | - |
| 22 | All intellectual property rights in the sites, their content and databases belong to the operator | CONFIRMED | "Visos intelektinės nuosavybės teisės į Svetaines, jų turinį, duomenų bazes, pavadinimus, prekės ženklus ... priklauso mums arba yra naudojamos teisėtai pagal trečiųjų asmenų suteiktas licencijas." | - |
| 23 | CVbankas robots.txt: only account and apply paths disallowed for all agents; "#Block AI bots" with "Disallow: /" for named agents | CONFIRMED | GET `https://www.cvbankas.lt/robots.txt` -> 200, text/plain, 2 744 bytes; ten path rules under "User-agent: *"; "#Block AI bots" and 19 agents with "Disallow: /" | - |
| 24 | The site calls itself the most visited job portal in Lithuania | CONFIRMED | Page header: "Nr.1 LANKOMIAUSIAS DARBO PORTALAS" | - |
| 25 | cvmarket.lt falls under the CV Keskus terms, whose clause 2.10 forbids automated queries, 10 000 EUR per breach | CONFIRMED | Read today on `https://www.cvkeskus.ee/kasutustingimused` (see the Estonia check): clause 1.1 names www.cvmarket.lt; 2.10 as quoted there | - |
| 26 | robots.txt of cvonline.lt (45 bytes, sitemap only), cv.lt (95 bytes) and cvmarket.lt (723 bytes) | CONFIRMED | Each GET -> 200: cvonline.lt "Sitemap: https://www.cvonline.lt/sitemap.xml"; cv.lt "User-agent: * / Disallow: /cv/*/pdf / Disallow: /login* / Sitemap: https://www.cv.lt/sitemap_cvl.xml"; cvmarket.lt account, login and CV paths, listing sitemaps and `rss-listings.xml` | - |
| 27 | cvonline.lt is Alma Career's; cv.lt's operator not confirmed | UNVERIFIED | No page of either read beyond robots.txt | - |
| 28 | Official statistics on osp.stat.gov.lt; API page refused with 403 | UNVERIFIED | Not requested: statistics | - |
| 29 | No statistical vacancy table on the open data portal, only the Employment Service dataset | CORRECTED | data.europa.eu, country lt, "laisvos darbo vietos darbo skelbimai konkursai": the first results are datasets 2894, 1241 ("Aktualūs darbo skelbimai viešajame sektoriuje"), 3851 ("Vilniaus miesto savivaldybės darbo skelbimai") and 241 | Two more advert datasets exist |
| 30 | No paid vacancy data product was found on any page read | NOT DISPROVED | None on the pages read today | - |
| 31 | Whether Užimtumo tarnyba sends its vacancies to EURES: not established | UNVERIFIED | uzt.lt blocked; search results held only general EURES pages | - |

## For a personal job search and applications

| Source | Usable for own job search | Why (deciding clause if "no") |
|---|---|---|
| Užimtumo tarnyba open dataset (get.data.gov.lt) | no | Not for its terms (CC BY 4.0, no key) but for its content: an archive - 206 records with status "sukurta" and 145 valid today or later among 3.25 million; 483 loaded in November. It also carries contact persons' details |
| Užimtumo tarnyba website (uzt.lt) | unclear | Could not be read: 403 with a Cloudflare challenge page to a plain client |
| Dirbu valstybei (dirbuvalstybei.vva.lt) | unclear | Could not be read: 403 with a Cloudflare challenge page |
| Open dataset "Aktualūs darbo skelbimai viešajame sektoriuje" (1241) | no | Stale: 211 records, the newest `atnaujinimas` is 2024-02-05 (licence CC BY 4.0, no key) |
| Open dataset "Vilniaus miesto savivaldybės darbo skelbimai" (3851) | no | 9 581 records since 2021, none with `galiojimo_pabaiga` on or after 2026-11-28 (licence CC BY 4.0, no key, declared weekly) |
| CVbankas.lt | no | Terms of 2026-09-03: "nenaudoti automatizuotų priemonių, įskaitant interneto robotais (angl. bots), duomenų nuskaitymo (angl. scraping), indeksavimo ar bet kokio kito tipo kompiuterinėmis programomis, skirtomis kopijuoti, apdoroti, analizuoti, saugoti ar perkelti Svetainių turinį" |
| CVMarket.lt | no | CV Keskus terms 2.10: "Kasutajal on keelatud kasutada Veebikeskkonda tarkvara või vahendite abil, mis võimaldavad teha ilma inimese sekkumiseta automaatseid päringuid." (10 000 EUR per breach) |
| cvonline.lt | unclear | Terms not read; robots.txt has no rules |
| cv.lt | unclear | Terms not read; robots.txt disallows only `/cv/*/pdf` and `/login*` |
| Older Employment Service file (dataset 241) | unclear | Content not examined; by its title it is about employers of intended workplaces, not adverts |
| Official statistics | no | Counts only, no adverts |

## Found beyond the research

- The dataset's make-up, by `count()` queries: 3 254 766 archived, 206 "sukurta", 145 valid today or later; load
  dates thin out from September 2026 (5 177 in September, 987 in October, 483 in November) against about 11 300 a
  month earlier in the year. Vacancies seem to reach the open data mostly after they have closed.
- "Aktualūs darbo skelbimai viešajame sektoriuje" (data.gov.lt 1241, CC BY 4.0, declared daily) at
  `https://get.data.gov.lt/datasets/gov/ird/vataras_vatis/DarboSkelbimas` answers without a key: 211 records, 20
  fields (validity dates, type of position, title, gross pay, town, institution, registry code, an information
  e-mail field, advert number, `https://portalas.vtd.lt`); newest update 2024-02-05. Its description promises only
  valid adverts, updated daily; it stopped with the old civil-service portal.
- "Vilniaus miesto savivaldybės darbo skelbimai" (data.gov.lt 3851, CC BY 4.0, declared weekly) at
  `https://get.data.gov.lt/datasets/gov/vilniaus_m_sav/laisvos_darbo_vietos/Skelbimas` answers without a key:
  9 581 records with title, description, requirements, pay, institution, address, a contact field and an advert
  address field; none valid on or after 2026-11-28.
- CVbankas's candidate terms say applying runs through the site: "Darbo skelbimų naršymas ir paieška, CV kūrimas
  ir talpinimas bei kandidatavimas per Svetainės sistemą - Jums yra neatlygintinas."
- CVMarket.lt's robots.txt lists `https://www.cvmarket.lt/rss-listings.xml` (not requested; clause 2.10 forbids
  automated queries regardless).
- Still unchecked, as in the research: darbo.lt, skelbiu.lt jobs, LinkedIn.

## Check of the added sections, 2026-12-12

The research file's sections "Through the employers" and "Paid products" (added 2026-11-28 in a later pass)
checked claim by claim. Client: curl 8.14.1 with its default User-Agent, one capped GET per URL, one at a time, no
account, key or login; web search for leads and for trying to disprove the negative claims. At most three requests to
any vendor host; none to an employer's board or a vendor's data endpoint. `get.data.gov.lt` got eight small requests
(two single records, six `count()` queries); `data.gov.lt` none. No person's details were read out of the data:
contact fields were looked at by name only. Every request is in `evidence/request-logs/nordics-baltics-addon-check.tsv`.

### Corrections and unverified claims of the added sections (apply these first)

- UNVERIFIED: the bulk forms of the register's data (`.../JuridinisAsmuo/:format/csv`, `.../iregistruoti/:all/:format/jsonl`)
  - not requested.
- UNVERIFIED: Teamdash working in Lithuania under the name Elesen, and CVbankas's "Individualūs integracijos
  sprendimai" - search summaries in the research; neither page opened.

### Claims of the added sections

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| A1 | Publisher: valstybės įmonė Registrų centras, keeper of the Register of Legal Entities (JAR) | CONFIRMED | data.europa.eu records 1484 and others: publisher "Valstybės įmonė Registrų centras" | - |
| A2 | Documentation: the data.europa.eu record of data.gov.lt dataset 1484 "Juridinių asmenų registre įregistruoti juridiniai asmenys (RAW data)"; the register's own page could not be read | CONFIRMED | Hub search, country lt, category companies: id `https-data-gov-lt-datasets-1484-` with that title; GET `https://www.registrucentras.lt/p/1094` -> 301 to `http://www.registrucentras.lt/atviri-duomenys-ir-statistika/jar-pirminiai-duomenys-raw-data`; the https address -> 200, 698 bytes, an application shell ("VĮ Registrų centras", text loaded by script) | - |
| A3 | Endpoint `https://get.data.gov.lt/datasets/gov/rc/jar/iregistruoti/JuridinisAsmuo` (JSON; `?limit(1)`, `?count()`) | CONFIRMED | GET `...JuridinisAsmuo?limit(1)` -> 200, application/json, 635 bytes; `?count()` -> 200, 30 bytes | - |
| A4 | Bulk forms `.../JuridinisAsmuo/:format/csv` and `.../iregistruoti/:all/:format/jsonl` (also json, rdf) | UNVERIFIED | Not requested; data.europa.eu lists four distributions of 1484, all with the access URL `https://get.data.gov.lt/datasets/gov/rc/jar/iregistruoti` | - |
| A5 | Fields: `ja_kodas`, `ja_pavadinimas`, `pilnas_adresas` and `adresas` (empty in the record seen), `reg_data`, `isreg_data`, `forma` and `statusas` (references), `stat_data` | CONFIRMED | The record's keys are exactly these (plus `_id`, `_type`, `_revision`, `_base`); `adresas` and `pilnas_adresas` null; `forma` and `statusas` objects with an `_id` only | - |
| A6 | Of the eight attributes: name, status, registration date, legal form, registration number; registered offices in a separate dataset (1562); no activity code, no Member State field; no website, e-mail, telephone or employees | CONFIRMED | A5; dataset 1562 "Juridinių asmenų registre įregistruotų juridinių asmenų buveinių (adresų) duomenys (RAW data)" in the same category | - |
| A7 | Access API and bulk; no key; free | CONFIRMED | All requests answered without a key | - |
| A8 | Licence: every distribution `https://creativecommons.org/licenses/by/4.0/deed.lt` | CONFIRMED | data.europa.eu record 1484: that licence on its distributions | - |
| A9 | High-value dataset: 28 Lithuanian records in "Companies and company ownership", most of them the register's (1484, 1485, 1562, 1564, 1570, 1710, 1731-1734, 1806, 1666, 1711 and others), each with Regulation (EU) 2023/138 | CONFIRMED | Hub search, country lt: count 28; 20 by Registrų centras (1484, 1485, 1562, 1564-1572, 1666, 1710, 1711, 1731-1734, 1806), 8 by the State Data Agency and the State Intellectual Property Office (patents, trademarks, designs, state property); all with `reg_impl/2023/138`. 1711 is "Valstybės ir (ar) savivaldybių juridinių asmenų dalyvių duomenys" (participants of state and municipal entities) | - |
| A10 | Volume: `{"count()":550482}` legal entities | CONFIRMED | Today the same: `{"_data":[{"count()":550482}]}` | - |
| A11 | Declared monthly; the record modified 2026-01-05 | CONFIRMED | Record 1484: accrual "monthly", modified 2026-01-05 | - |
| A12 | Sample: a company registered 1991-03-11, deregistered 2002-03-22 | CONFIRMED | `reg_data` 1991-03-11, `isreg_data` 2002-03-22 | - |
| A13 | The names of individual enterprises and partnerships are depersonalised | CONFIRMED | Record 1484's description: "Individualių įmonių, komanditinių ūkinių bendrijų, tikrųjų ūkinių bendrijų pavadinimai nuasmeninti." | - |
| A14 | The vacancy dataset carries the employer's legal form, status, registration date and office address on every record | CONFIRMED | Keys `teisines_formos_pav`, `teisinio_statuso_pav`, `imones_iregistravimas`, `darbdavio_bustine` in today's newest record | - |
| A15 | Teamdash: no public feed documented; the production system's Helmes page showed 4 jobs, "all Latvia/Lithuania today" | CONFIRMED | The help article (Estonia file A25); `docs/sources.md`, row `teamdash:helmes` | - |
| A16 | Teamdash works in Lithuania under the name Elesen (search summary of a post by the vendor) | UNVERIFIED | Not opened | - |
| A17 | No Lithuanian vendor's documentation or customer page was opened | NOT DISPROVED | Today's search for ATS vendors in Lithuania returned marketing lists only (one says employers mostly use international platforms) | - |
| A18 | CVbankas lists "Individualūs integracijos sprendimai" among its extra services for employers (search summary) | UNVERIFIED | Not opened | - |
| A19 | The vacancy dataset has no employer website but carries the registry code, name, office address and an e-mail field (`darbdavio_el_pastas`) | CONFIRMED | Keys `jar_kodas`, `darbdavys`, `darbdavio_bustine`, `darbdavio_el_pastas`; no website key | - |
| A20 | "Vilniaus miesto savivaldybės darbo skelbimai" has an advert-address field | CONFIRMED | This file's "Found beyond the research" | - |
| A21 | The Register of Legal Entities' open data carry no websites | CONFIRMED | A5 | - |
| A22 | Infobalt: a plain list of member names (some 180 lines), no links to members' websites, no terms on the page | CONFIRMED | GET `https://infobalt.lt/nariai/` -> 200, 299 843 bytes: about 178 names from "3enith" to "W1TTY"; outside links only to Facebook and LinkedIn; no terms wording | - |
| A23 | Startup Lithuania's menu links a "Unicorns database" (`/startup/`) and a "Dealroom database" (`/dealroom-database/`) | CONFIRMED | GET `https://www.startuplithuania.com/` -> 200, 93 256 bytes: both links with those labels (not opened) | - |
| A24 | The Employment Service's dataset is the archive: 3 254 766 of 3 254 974 records archived, from the 1990s to November 2026; CC BY 4.0; no key | CONFIRMED | This file's claims 8 and 11; today `count()` 3 259 179 and the newest record loaded 2026-12-10 | - |
| A25 | Every record names the employer with its registration number: `jar_kodas` filled in all records | CONFIRMED | `?jar_kodas!=null&count()` -> 3 259 179, `?count()` -> 3 259 179 and `?jar_kodas=null&count()` -> 0. (A first `count()` taken while the dataset was loading gave 3 258 466) | - |
| A26 | Occupation: `profesijos_grupes_kodas`, `profesijos_grupes_pav`, `profesijos_kodas` (six digits), `profesijos_pareigybes_pav`; the code filled in 3 233 027 records | CONFIRMED | Keys present; today's newest record `profesijos_kodas` "911202"; `?profesijos_kodas!=null&count()` -> 3 236 902 today | - |
| A27 | Skills and requirements: `reik_kompetencijos_lt`, `reik_gebejimai`, `reik_darbo_patirtis`, `reik_issilavinimo_pav`, `reik_mok_progr_pav`; free text `darbo_aprasymas_lt` | CONFIRMED | All keys present | - |
| A28 | Place and dates: `darbo_vietos_adresas`, `darbo_vietos_sav_pav`; `ikelimo_data`, `galioja_nuo`, `galioja_iki`; pay in `prelim_`, `vid_`, `maks_darbo_uzmokestis` with `valiuta` | CONFIRMED | All keys present (newest record: Vilnius, loaded 2026-12-10, valid 2026-12-09 to 2026-12-18) | - |
| A29 | The records also hold a contact person, a contact method, telephone numbers and an e-mail address | CONFIRMED | Keys `darbdavio_kontaktinis_asmuo`, `susisiekimo_budas`, `darbdavio_tel_nr`, `darbdavio_mob_nr`, `darbdavio_el_pastas` (values not read) | - |
| A30 | Two smaller frozen sets: "Aktualūs darbo skelbimai viešajame sektoriuje" (211 records, newest 2024-02-05, with the institution's registry code) and "Vilniaus miesto savivaldybės darbo skelbimai" (9 581 records, none current), both CC BY 4.0 | CONFIRMED | This file's verdict table and "Found beyond the research" | - |
| A31 | Registrų centras: "Už Registro duomenų, informacijos ir dokumentų kopijų teikimą imamas Lietuvos Respublikos Vyriausybės nustatyto dydžio atlyginimas"; "Nemokai dokumentų gauti negalima"; no amounts; ordering through self-service, e-mail, post or in person; page last updated 07/04/2023 | CONFIRMED | GET `https://e-justice.europa.eu/topics/registers-business-insolvency-land/business-registers-eu-countries/lt_lt` -> 200, 71 791 bytes: both sentences, ordering "internetu per Savitarnos sistemą, el. paštu, paštu arba atvykus"; "07/04/2023" | - |
| A32 | Lursoft's Lithuanian content: "Lietuva - pamatdati, finanšu dati, apdrošināto personu dati, sociālās apdrošināšanas parāda informācija, transportlīdzekļi" | CONFIRMED | Lursoft's subscription page, 24-hour subscription (the page spells "transporlīdzekļi") | - |
| A33 | Lursoft prices "9 .90 EUR" for 24 hours, packages "no 21 .00 EUR" a month; by subscription; automated access forbidden without written agreement | CONFIRMED | See the Latvia file's A30 and A32 | - |
| A34 | Rekvizitai.lt and Okredo not read: `https://rekvizitai.vz.lt/` 403 "Just a moment..."; `https://okredo.com/` 403 "Sorry, you have been blocked" | CONFIRMED | Today: rekvizitai.vz.lt -> 403, 4 982 bytes, "Just a moment..."; okredo.com -> 403, 5 658 bytes, "Attention Required! / Cloudflare", "you have been blocked"; both hosts dropped | - |
| A35 | Užimtumo tarnyba sells no feed: its vacancy data are open | CONFIRMED | A24 | - |
| A36 | CVbankas sells no official data, feed or API product for reading adverts | NOT DISPROVED | No new search; the main check read its terms (bots and scraping forbidden) | - |
| A37 | Third-party scrapers of cvbankas.lt are sold on apify.com | CONFIRMED | Today's search results: `apify.com/bovi/cvbankas-scraper`, `apify.com/studio-amba/cvbankas-scraper`, `apify.com/unfenced-group/cvbankas-lt-scraper` (not opened) | - |

Counts of this section: 32 confirmed, 0 corrected, 0 wrong, 3 unverified, 2 not disproved.

### For a personal job search and applications (sources of the added sections)

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| Register of Legal Entities open data (`get.data.gov.lt`, 1484 and the related datasets) | yes | CC BY 4.0, no key; names, codes, dates, legal form, status; no activity code or contacts |
| Employment Service vacancy dataset as an archive (`get.data.gov.lt/datasets/gov/uzt/ldv/Vieta`) | yes | CC BY 4.0, no key; every record with the employer's registry code and an occupation code, three decades. Contact fields are personal data |
| Teamdash employers' career pages | unclear | No public feed documented; vendor terms not read |
| Infobalt member list | unclear | No terms on the page; names only |
| Registrų centras paid extracts and documents | no | Paid: "imamas Lietuvos Respublikos Vyriausybės nustatyto dydžio atlyginimas"; amounts not read |
| Lursoft IT (Lithuanian company data) | no | A ban on robots (terms read on lursoft.lv; see the Latvia file); also paid |
| Rekvizitai.lt, Okredo | unclear | Hosts refused this client (403); terms and prices not read |

### Found beyond the research (added sections)

- The vacancy dataset grows while being read: a `count()` taken minutes apart gave 3 258 466 and then 3 259 179; the
  newest record today was loaded on 2026-12-10 and is valid from 2026-12-09 to 2026-12-18 - one record, a live
  advert loaded a day after it opened.
- Of the 28 Lithuanian high-value company records on data.europa.eu, 20 are the register's; the other eight are
  patents, trademarks, designs and state property.
