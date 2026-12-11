# Slovakia (SK) - free online job data sources: research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`, no added headers, one
capped GET per URL, redirects not followed automatically; followed by hand where they stayed with the same
publisher) and web search for finding pages. No account, key or login was used. Requests made, per host:
data.mpsvr.gov.sk 6 (one answered 400, one a redirect, one HEAD, one 7 kB range), www.sluzbyzamestnanosti.gov.sk
3, www.profesia.sk 3 (two redirects), data.europa.eu 1 (plus those shared with the Poland and Czechia files),
and 1 each to public.profesia.sk (404), kariera.zoznam.sk, www.registeruz.sk, api.statistics.sk (429),
open.slovensko.sk (timed out), itas.sk and www.orsr.sk; for the paid products, 1 each to finstat.sk,
slovak.statistics.sk (403) and intercom.help (404).

## Takeaway

Slovakia now publishes the labour offices' vacancies as open data: the labour ministry's own portal carries one
JSON file, "Voľné pracovné miesta", with every vacancy reported through the employment-services portal, rebuilt
daily, under CC BY 4.0 and without a key. The dataset is new - first published on 24 November 2026 - and each
record names the employer with its company number (IČO), legal form, main activity (SK NACE) and number of
employees, beside the occupation code, pay, place, required skills and contact persons. It has no link to the
employer's own page and no publication date. For the employer route, the Register of Financial Statements has an
open API under CC0 that lists every accounting entity with IČO, name, address, SK NACE and size class; the
Statistical Office's Register of Legal Persons API is flagged as a high-value dataset but answered this client
with HTTP 429 on the first request. The commercial boards (Profesia.sk of Alma Career, Kariéra of Zoznam) offer
no feed for reading, and their terms could not be read. No archive of past adverts was found.

## Sources

### Ministry of Labour - "Voľné pracovné miesta" (open data of the employment services)
- Publisher: Ministerstvo práce, sociálnych vecí a rodiny SR (Ministry of Labour, Social Affairs and Family);
  author of the data: Ústredie práce, sociálnych vecí a rodiny (ÚPSVaR; Central Office of Labour, Social Affairs
  and Family).
- Documentation: https://data.mpsvr.gov.sk/dataset/volne-pracovne-miesta (portal "Open Data MPSVR"); the same
  record in the national catalogue, read through data.europa.eu
  (`https-data-mpsvr-gov-sk-dcat-dataset-volne-pracovne-miesta-ttl`, issued 2026-11-24).
- Data or endpoint:
  https://data.mpsvr.gov.sk/dataset/98180e54-c3eb-4002-91c7-4508df264f85/resource/cc3374c8-3a73-49c9-bd16-284f83bc9b29/download/volne-pracovne-miesta.json
  ("Všetky voľné pracovné miesta vo formáte JSON z VPM API").
- Holds: "Dataset poskytuje zoznam voľných pracovných miest nahlásených cez ÚPSVaR
  (sluzbyzamestnanosti.gov.sk). Údaje sú poskytované v štruktúre podľa Prílohy č. 1 k zákonu č. 5/2004 Z. z." A
  JSON array; per record (seen in a sample): `id_vpm`, `nazov_pracovneho_miesta` (job title), `profesia`
  (code and name of the occupation, e.g. `5131001` "Čašník, servírka"), `datum_nastup` (start date),
  `pocet_volnych_miest`, `miesto_vykonu_prace` (address with municipality and district codes),
  `pracovny_vztah`, `zmennost`, `zakladna_mzda` with `mena` and `forma_mzdy`, `pozadovana_prax`,
  `stupen_vzdelania`, `znalosti_pc`, `znalosti_jazyka`, `certifikaty`, `vodicske_opravnenia`,
  `vseob_sposobilost`, `osobnostne_predpoklady`, `vhodnost_miesta`, `kontaktne_osoby` (name, e-mail,
  telephone), and **`zamestnavatel`**: `obchodne_meno`, `pravna_forma`, `typ_identifikator` ("IČO") with
  `identifikator`, `sidlo_po` (registered office), `hlavna_cinnost` (SK NACE code and name) and
  `pocet_zamestnancov`.
- Access: bulk file; byte ranges are honoured.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): the dataset page: "Licencia: CC BY Creative Commons Attribution
  („uvedenie autora“) 4.0"; "Poskytovateľ zverejňuje informácie v súlade so zákonom č. 211/2000 Z. z. o slobodnom
  prístupe k informáciám."
- Usable for own job search: yes - open data, CC BY 4.0, no key.
- Volume: 24,187,170 bytes (last modified 2026-11-28 01:00 GMT); records not counted. The portal the data comes
  from showed "23 790 pracovných ponúk, 8 482 zamestnávateľov, 147 647 pracovných miest" (that count includes
  offers taken over from other portals). On EURES 11,797 vacancies had a workplace in Slovakia on 2026-11-28
  (EU-wide file).
- Update cycle: "Periodicita aktualizácie: Denne" on the portal (the catalogue copy says "irregular").
- Seen on 2026-11-28: GET of the dataset page -> 302 -> 200, text/html, 24,245 bytes ("Dátum publikácie 28.
  novembra 2026", "Dátum modifikácie 28. novembra 2026"); HEAD of the file -> 200, application/json,
  Content-Length 24,187,170; GET of bytes 0-6999 -> 206 (three records: a waiter's post, a crop grower's, a lorry
  driver's, each with employer name, IČO, SK NACE and head-count). GET of the portal's
  `api/3/action/package_show` -> 400 ("Please use POST method for your request"; not pursued). The portal lists
  115 datasets; this is the only one on vacancies.
- Caveats: four days old in the catalogue - structure and address may still change. The records seen carry no
  date of publication or of expiry, no free-text description and no link to the employer's site or to the
  advert; whether such fields exist elsewhere in the file is not confirmed (7 kB read). Records include contact
  persons' names, e-mail addresses and telephone numbers. By its description the file holds vacancies reported
  through ÚPSVaR, so offers the portal shows from profesia.sk are presumably absent.

### Služby zamestnanosti - the employment-services portal
- Publisher: "Prevádzkovateľom služby je Ministerstvo práce, sociálnych vecí a rodiny Slovenskej republiky."
- Documentation: none for reading by program; https://www.sluzbyzamestnanosti.gov.sk/uzitocne-informacie holds
  guidance for job seekers and employers only.
- Data or endpoint: https://www.sluzbyzamestnanosti.gov.sk/ (web application).
- Holds: vacancies reported by employers (publication there fulfils the employer's duty under § 62(6) of Act
  5/2004) and offers from other portals: the page has a filter "Zdroj pracovnej ponuky", cards labelled
  "Zobraziť na portáli profesia.sk" and a field `urlExternyPortal` in its script. Filters: place, pay, kind of
  contract, employer's name, field of work, education, languages, computer skills, start date.
- Access: web only. Registration or key: none to search. Cost: free.
- Licence or terms (exact wording, with URL): none found (the footer links privacy, cookies and accessibility
  pages only). robots.txt (https://www.sluzbyzamestnanosti.gov.sk/robots.txt), whole file: "User-agent: *
  Disallow: /pracovne-ponuky/*/reagovat".
- Usable for own job search: unclear - no terms of use were found; robots.txt closes only the reply action. The
  open-data file above is the documented way to the same vacancies.
- Volume: "23 790 pracovných ponúk, 8 482 zamestnávateľov, 147 647 pracovných miest."
- Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 52 bytes; GET / -> 200, text/html, 147,771 bytes; GET
  /uzitocne-informacie -> 200, 46,888 bytes.
- Caveats: the older portal ISTP was not looked at; search results of today name only this portal.

### Civil-service selection procedures (Register výberových konaní)
- Publisher: Úrad vlády SR with NASES, on the central government portal (search summary of slovensko.sk).
- Data or endpoint: https://open.slovensko.sk/VK (web module; results are kept in an "Archív" section - search
  summary).
- Usable for own job search: unclear - the page could not be reached.
- Seen on 2026-11-28: GET https://open.slovensko.sk/VK -> no answer (curl error 28, timed out after 30 s). Not
  retried.

### Vacancy datasets in the national catalogue (data.slovensko.sk, read through data.europa.eu)
- The ministry's file above; beyond it only statistics of the Statistical Office ("Voľné pracovné miesta",
  quarterly counts by SK NACE) and unrelated records. ÚPSVaR also publishes monthly statistical files under
  "open data" on its own site (search result; counts, not adverts).
- Seen on 2026-11-28: GET of the data.europa.eu search `q=voľné pracovné miesta`, country sk -> 200,
  application/json, 546,110 bytes, 11,005 hits (the ministry's record first).

### Profesia.sk
- Publisher: Profesia, spol. s r.o. (Alma Career; a search summary gives "Alma Career s.r.o., Pribinova 19,
  Bratislava").
- Documentation: the terms address https://www.profesia.sk/vseobecne-obchodne-podmienky redirects to
  https://www.almacareer.com/legal/sk , Alma Career's legal-documents site, which is a script page with no text
  for a plain client (see this study's Czechia file). For employers there is an import of adverts by API or XML
  (help-centre pages, search result) - the direction into the board.
- Data or endpoint: https://www.profesia.sk ; no feed or API for reading adverts was found.
- Holds: adverts of paying employers; many of them are also shown on the state portal with a link back.
- Access: web only. Registration or key: none to browse. Cost: free for job seekers.
- Licence or terms (exact wording, with URL): terms not read. robots.txt (https://www.profesia.sk/robots.txt),
  all agents, among 45 lines: "Disallow: /sk/", "Disallow: /cz/", "Disallow: /de/", "Disallow: /en/*?",
  "Disallow: /hu/*?", "Disallow: /partner/", "Disallow: /*list_similar_offers.php", "Disallow:
  /*search_offers*form=", "Disallow: /*export.php", "Disallow: /*ajax", "Disallow: /*redirect.php"; two sitemaps
  are named. The ordinary list and advert addresses are not closed.
- Usable for own job search: unclear - the terms could not be read; robots.txt closes some search and list
  addresses, not the adverts.
- Volume: not read. Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 2,204 bytes; GET /vseobecne-obchodne-podmienky/ -> 301
  -> 301 to www.almacareer.com/legal/sk (not followed further: the same script site as for Czechia). GET
  `https://public.profesia.sk/documents/product-sheets/job-posting/Import-ponuk-Profesia_2023.pdf` -> 404.
- Caveats: scrapers of Profesia.sk are sold on apify.com (search results).

### Kariéra (kariera.zoznam.sk)
- Publisher: the Zoznam portal's job board (legal entity not read).
- Documentation: none read.
- Data or endpoint: https://kariera.zoznam.sk ; no documented feed (robots.txt closes `/rss/` and `/export/`).
- Access: web only. Registration or key: none to browse. Cost: free for job seekers.
- Licence or terms (exact wording, with URL): terms not read. robots.txt (https://kariera.zoznam.sk/robots.txt),
  all agents: "Disallow: /rss/", "Disallow: /export/", "Disallow: /*?q=*", "Disallow: /sk/" and the other
  language paths (/de/, /en/, /cs/, /pl/, /hu/, /ua/, /ro/, /ru/), and for the English edition "Disallow:
  /job-offers/", "Disallow: /job-offer/", "Disallow: /company-offers/"; a second group "User-agent:
  Mediapartners-Google Disallow:"; two sitemaps.
- Usable for own job search: unclear - terms not read; robots.txt closes the feed, export and query addresses
  and the English edition's lists and adverts, while the Slovak pages stay open.
- Volume: not read. Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 1,233 bytes.
- Caveats: none.

### No Fluff Jobs (Slovak edition)
- The Polish board's Slovak edition (`/sk/`): robots.txt closes `/sk/posting/` and `/api/` to every agent - see
  this study's Poland file. Usable for own job search: no (same clause).

### EURES
- 11,797 vacancies with a workplace in Slovakia on 2026-11-28 (EU-wide file). The open-data records seen carry
  no EURES field.

### Official vacancy statistics
- Skipped by the brief.

## Through the employers

### Business register
- Publisher: three registers matter. (1) Register právnických osôb, podnikateľov a orgánov verejnej moci (RPO;
  Register of Legal Persons) of the Štatistický úrad SR (Statistical Office). (2) Register účtovných závierok
  (RÚZ; Register of Financial Statements) of the Ministry of Finance. (3) The commercial register (Obchodný
  register, orsr.sk) of the Ministry of Justice.
- Documentation: RPO - catalogue records "Register právnických osôb - vyhľadávanie PO" and "- detaily PO"
  (issued 2025-02-14, "continuously updated"), read through data.europa.eu. RÚZ -
  https://www.registeruz.sk/cruz-public/home/api ("RÚZ Open API, verzia 2.5").
- Data or endpoint: RPO - `https://api.statistics.sk/rpo/v1/search` and `https://api.statistics.sk/rpo/v1/entity/`.
  RÚZ - `https://www.registeruz.sk/cruz-public/api/uctovne-jednotky?zmenene-od=2000-01-01` (list of identifiers,
  up to 10,000 per call, continued with `pokracovat-za-id`; filters `ico`, `pravna-forma`) and
  `.../api/uctovna-jednotka?id=` (one entity); code lists `/api/sk-nace`, `/api/velkosti-organizacie`.
- Holds:
  - RÚZ, per accounting entity (from the documentation): `ico`, `dic`, `nazovUJ` (name), `mesto`, `ulica`, `psc`,
    `datumZalozenia`, `datumZrusenia`, `pravnaForma`, **`skNace`**, **`velkostOrganizacie`** (size class),
    `druhVlastnictva`, region, district and municipality codes, the identifiers of its financial statements and
    annual reports. No website, e-mail or telephone.
  - RPO: fields not confirmed (the API refused this client; see below).
  - Against the eight minimum attributes, RÚZ alone: name, registration number, registered office address, legal
    form, activity code, founding and dissolution dates (status by the latter); it covers entities that file
    accounts, not every registered person.
- Access: RÚZ - API with lists that can be walked in full ("Pri prvom sťahovaní údajov je možné získať všetky
  údaje zadaním dostatočne dávneho dátumu pre zmenene-od") and then by changes; one entity per detail call. RPO -
  API (search and detail). The commercial register - web pages.
- Registration or key: RÚZ - none mentioned. RPO - not established.
- Cost: free.
- Licence or terms (exact wording, with URL): RÚZ - "Všetky dáta v rámci RÚZ Open API sú zverejňované pod
  licenciou CC0." RPO - no licence in the catalogue record. Commercial register - robots.txt
  (https://www.orsr.sk/robots.txt) closes for all agents "/vypis.asp?" (the extract pages), "/zbl.asp?" and
  "/hladaj_osoba.asp?"; its terms were not read.
- Usable for own job search: yes for RÚZ (CC0, no key); unclear for RPO (the API answered HTTP 429 to the first
  request; terms not read); the commercial register's extract pages are closed to robots.
- High-value dataset: **RPO is published as one** - both catalogue records carry `is_hvd: true`, the category
  "Basic company information: key attributes" and Regulation (EU) 2023/138 as applicable legislation. They are
  the only two records in that category among Poland, Czechia, Slovakia, Hungary and Slovenia on data.europa.eu.
  The records give an API only; a bulk download was not found in them.
- Volume: not stated in what was read.
- Update cycle: RÚZ - "Údaje sú v RÚZ aktualizované resp. prijímané v priebehu celého dňa a prostredníctvom API
  sú dostupné okamžite"; RPO - "continuously updated".
- Seen on 2026-11-28: GET https://www.registeruz.sk/cruz-public/home/api -> 200, text/html, 86,344 bytes; the
  API itself was not called. GET `https://api.statistics.sk/rpo/v1/search?identifier=36354694` -> **429**,
  application/json, `{"code":429,"message":"Too Many Requests"}`, `Retry-After: 1`, server "ZENEDGE" - on this
  pass's first and only request to the host, which was then dropped. GET https://www.orsr.sk/robots.txt -> 200,
  text/plain, 414 bytes.
- Caveats: the 429 may come from a shared address or a protective layer; it says nothing about the API's terms.
  The ministry's vacancy file already carries each employer's IČO, legal form, SK NACE and head-count, so for
  employers with vacancies the registers add little.

### Applicant-tracking vendors seen in the country

| Vendor | Local or international | Public feed for an employer's board (format, key?) | Documentation URL | Basis for "used here" |
|---|---|---|---|---|
| (none listed) | - | - | - | No vendor's own documentation or customer page for Slovakia was opened today |

Names that turned up in search results only, not examined: Nalgoo (named in Profesia's help pages as a system
that imports adverts into Profesia), Teamio (Alma Career). Recruitis (Czech; token needed) is in this study's
Czechia file; its use in Slovakia was not established.

### Links to employers' own pages
- The ministry's vacancy file: no website or advert-URL field in the records seen; contact e-mail addresses
  whose domains point to employers' sites, and the employer's IČO.
- The employment-services portal: offers taken from other portals carry a link out (`urlExternyPortal`, e.g. to
  profesia.sk) - to a board, not to the employer.
- RÚZ: no website field. EURES: the vacancy record carries the employer's name, legal ID and website (EU-wide
  file).

### Employer directories
- ITAS (IT Asociácia Slovenska), https://itas.sk/clenovia/ : "100 členských spoločností", "25k zamestnancov v
  členských firmách"; the page links one page per member (`https://itas.sk/clen/<name>/`, 43 in the HTML
  received), filterable by field (infrastructure and security, consulting, system integrators and software,
  telecommunications, vendors and distributors). Members' websites would be on those pages (not opened). Terms
  and robots.txt not read. GET -> 200, text/html, 156,408 bytes.
- RÚZ lists by `skNace` after a full walk: names, numbers, addresses and size class, no websites.
- The ministry's vacancy file lists every employer with a reported vacancy.

### Archives of past adverts
None found. The ministry's dataset is a daily snapshot of live vacancies, first published four days ago, with no
history files on its portal. The selection-procedures register is said to keep an "Archív" of results (search
summary; not reached). No search of Kaggle, Zenodo or Slovak research repositories was made.

## Paid products

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| FinStat PREMIUM / ELITE / ULTIMATE (FinStat, finstat.sk) | A commercial database of Slovak companies with an API per tier ("PREMIUM API", "ELITE API", "ULTIMATE API"), exports and, in the higher tiers, CSV datasets: "Dataset firiem a organizácií (SK)", "Dataset živnostníkov (SK)", "Datasety kontaktov", "Datasety českých firiem a organizácií" (a search summary of the site describes the contact dataset as e-mail, telephone and website, refreshed every three months) | "FinStat PREMIUM 350 € / rok (350 € bez DPH, 430,5 € s DPH)"; "FinStat ELITE 1 200 € / rok (1 200 € bez DPH, 1 476 € s DPH)"; "FinStat ULTIMATE 2 750 € / rok (2 750 € bez DPH, 3 382,5 € s DPH)". Separate products "FinStat DATASETY" and "FinStat API": "Kontaktujte nás" (on request). As on the page on 2026-11-28 | Not stated on the page (an order through the site; contact by telephone or e-mail) | https://finstat.sk/Sluzby |
| Extracts from the Register of Organisations (Statistical Office of the SR; a search summary says extracts for the whole country "are provided by Infostat") | Selections of organisations from the statistical register | Not read: the office's services and price-list page answered HTTP 403 (a challenge page) on 2026-11-28 | Not read | `https://slovak.statistics.sk/wps/portal/ext/services/!ut/p/z0/lY7BDsFAEIafxaHHzUxJOPeiIUhKlO5FtmsxWrN0tw2eXuvkQuI2k-__5xuQsAXJqqGj8mRZle2eyeEuSpJkNUtTjNP-GCeDMMbFeo3xfAArwzAF-T2Ey1F3hc63m4xAasve3D1sbe7USRgO0PnWpsWbsA_wWtl9XfhHO9V5SYXSZH47ukf-c7iyfuatAUNBfLDVRWl-CGeqhlyA2jBT8UH0SXQNMjlci3gjZNZ7AcHs5n0!/` (the address a search gave for the page titled "Price List of Services of the Statistical Office of the Slovak Republic") |

Checked and nothing sold: (2) the employment service sells no feed - its vacancies are open data; (3)
Profesia.sk - no official data, feed or API product for reading adverts was found by search; what it documents
is an import of adverts into the board by API or XML for employers, and a help article titled "Export
pracovných ponúk" turned up in search but answered 404. Which CSV datasets belong to FinStat's ELITE and which
to ULTIMATE is shown by columns the text rendering did not keep. Third-party scrapers of Profesia.sk are sold on
apify.com (search results; not offers of the source, not opened). Cross-border data vendors are left to this
study's EU-wide file.

## Not free or not allowed

- No Fluff Jobs (Slovak edition): adverts' pages and API closed to every robot in robots.txt.
- Profesia.sk and Kariéra: some search, list, feed and export addresses closed to every robot in robots.txt.
- RPO API: HTTP 429 to this client (a technical refusal).
- Commercial register: extract pages closed to robots.
- Nothing of the official vacancy data is paid or keyed.

## Gaps

- **Vacancy file**: record count, full field list, and whether dates, descriptions or URLs exist were not
  established (7 kB of 24 MB read); how it relates to the portal's 23,790 offers; stability of a four-day-old
  dataset. The portal's CKAN API wants POST and was not explored.
- **Employment-services portal**: no terms found; its own search interface was not examined.
- **Selection-procedures register**: not reachable.
- **Alma Career's terms** for Profesia.sk: unreadable for a plain client. **Kariéra**: terms and publisher
  unread. Boards not checked: Pracuj.sk-type aggregators, Indeed's and LinkedIn's Slovak pages, Jooble.
- **RPO**: nothing read from the publisher (429): fields, key, licence and bulk files unknown. **RÚZ**: the API
  was not called; limits not stated in the documentation read.
- **Vendors**: none examined. **Directories**: ITAS member pages and terms not opened.
- **Archives**: none found; research repositories not searched.
