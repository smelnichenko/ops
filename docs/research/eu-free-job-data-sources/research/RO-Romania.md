# Romania (RO) - free online job data sources: research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`, no added headers except
one Range header, one capped GET per URL, redirects not followed automatically; followed by hand where they
stayed on the same site) and web search for finding pages. No account, key or login was used. Requests made,
per host: data.gov.ro 8 (robots.txt, four search pages, one dataset page, the licence page and the start of one
data file), posturi.gov.ro 3, www.anofm.ro 2 and mediere.anofm.ro 1 (all three timed out), www.bestjobs.eu 2,
www.ejobs.ro 2 (the second 403), termene.ro 2 and listafirme.ro 2 (each: robots.txt, then 403),
www.listafirme.ro 1 (a redirect), and 1 each to www.olx.ro (robots.txt only), www.onrc.ro (rejected by a
firewall page) and arhivaposturi.gov.ro (403).

## Takeaway

No Romanian source of private-sector vacancies could be confirmed as readable by a program today. The
employment agency's sites did not answer this client at all (three timeouts), and the lead that its vacancy
files are on the open data portal did not hold: the portal's search finds no vacancy dataset. What is open is
the government's portal of public-sector posts, posturi.gov.ro: plain pages with 2,991 active posts of 4,240
institutions, under terms that were not read. Of the boards, BestJobs forbids scraping in its terms and allows
automated collection only through its own paid integrations; eJobs refused this client and OLX was read only
as far as robots.txt. The employer route has a real free source: the trade register publishes all registered
firms on the open data portal as bulk CSV files - name, tax and registration numbers, date, legal form, full
address, with status and authorised activity codes in companion files - but no websites or contacts, and the
newest edition seen is dated October 2025.

## Sources

### ANOFM - vacancies of the employment agency
- Publisher: Agenția Națională pentru Ocuparea Forței de Muncă (ANOFM; National Agency for Employment).
- Documentation: none could be read.
- Data or endpoint: https://www.anofm.ro (section "Locuri de Muncă Vacante" by a press release of March 2026 -
  search summary) and the agency's portal host mediere.anofm.ro. Neither answered.
- Holds: vacancies notified by employers (not seen).
- Access: not established. Registration or key: not established. Cost: free by the agency's releases.
- Licence or terms (exact wording, with URL): not read.
- Usable for own job search: unclear - the sites did not answer this client; no terms or robots.txt were read.
- Volume: "30.465 locuri de muncă vacante la nivel naţional" in a release of 25 March 2026 (search summary; third
  party reading of the agency's PDF). On EURES 4,524 vacancies had a workplace in Romania on 2026-11-28.
- Update cycle: not established.
- Seen on 2026-11-28: GET https://www.anofm.ro/robots.txt -> no answer, "Connection timed out after 30000
  milliseconds" (twice, some three minutes apart); GET https://mediere.anofm.ro/robots.txt -> the same. No further
  request.
- Caveats: a timeout is not a refusal in words; the hosts may be closed to addresses abroad or simply down. A
  scraper of the agency's vacancies is sold on apify.com (search result; not an offer of the agency).

### posturi.gov.ro - vacant posts in public administration
- Publisher: Guvernul României, Direcția pentru Tehnologia Informației (the Government's IT directorate), Palatul
  Victoria, București.
- Documentation: https://posturi.gov.ro/despre/ ("Despre" - about). Nothing for reading by program.
- Data or endpoint: https://posturi.gov.ro/toate-posturile/ (all posts; filters such as `?pg_city=cluj&pg_page=1`),
  adverts at `https://posturi.gov.ro/joburi/<slug>/`. A separate archive, https://arhivaposturi.gov.ro/cauta-in-arhiva/ ,
  is linked from the home page.
- Holds: per advert on the list - county and place, the institution, the title of the post, the kind ("Funcție
  contractuală"), "Permanent" or "Temporar", "Data publicării". The about page: "portalul centralizează
  posturile vacante de personal contractual din toate entitățile publice din România" (the portal gathers the
  vacant contractual posts of all public bodies), under Government Decision 1.336 of 28 October 2022; adverts
  "prezintă în detaliu postul [...], modalitatea de aplicare și informații despre dosarul de concurs" (give the
  post in detail, how to apply and what the file must hold).
- Access: web pages (a WordPress site, server-rendered); no feed link in the page head.
- Registration or key: none to read. Cost: free.
- Licence or terms (exact wording, with URL): the about page: "Continuarea navigării implică acceptarea
  termenilor şi condiţiilor." (continuing to browse means accepting the terms and conditions), with the terms on
  another host, http://oc.gov.ro/termeni-si-conditii-2/ (not read). robots.txt
  (https://posturi.gov.ro/robots.txt), whole file: "User-agent: * Disallow: /wp-admin/ Allow:
  /wp-admin/admin-ajax.php Sitemap: https://posturi.gov.ro/wp-sitemap.xml".
- Usable for own job search: unclear - the pages are open and robots.txt closes only the administration folder,
  but the terms it points to were not read.
- Volume: "2,991 posturi active", "4,240 instituții", "42 județe"; the list is headed "3311 anunțuri". By county:
  București 466, Cluj 159, Constanța 147.
- Update cycle: continuous (newest adverts dated 27.11.2026).
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 115 bytes; GET / -> 200, text/html, 275,414 bytes; GET
  /despre/ -> 200, 146,314 bytes. GET https://arhivaposturi.gov.ro/robots.txt -> **403**; that host was dropped.
- Caveats: contractual posts; competitions for civil servants proper run through another agency, not examined.

### Vacancy datasets on the national open data portal (data.gov.ro)
- None found. The portal's search for "locuri de munca vacante" (and again with diacritics) answers "1 set de
  date găsit" - a dataset about teachers' contracts. A search for "anofm" gives "196 seturi de date"; the twenty
  on the first page are monthly results of the agency's training plan (2019) and registered unemployment (2018
  to 2023) - statistics, no adverts. The lead that the agency's vacancy files are on the portal is not
  confirmed.
- robots.txt (https://data.gov.ro/robots.txt), whole file: "User-agent: * Disallow: /dataset/rate/ Disallow:
  /revision/ Disallow: /dataset/*/history Disallow: /api/ Crawl-Delay: 10". The catalogue API was therefore not
  used; the HTML search and dataset pages were, more than ten seconds apart.
- Seen on 2026-11-28: three search pages -> 200, text/html (24,851; 55,408; 24,938 bytes).
- Caveats: the other 176 "anofm" datasets were not paged through. On data.europa.eu no Romanian dataset is in
  the high-value category "Companies and company ownership"; the EU-wide file counts none under "job
  vacancies".

### BestJobs
- Publisher: BestJobs Recrutare S.A., Târgu Mureș, Str. Poștei nr. 1 (CUI RO27661233).
- Documentation: "Condiții generale" (general terms), https://www.bestjobs.eu/legal/terms
- Data or endpoint: https://www.bestjobs.eu/locuri-de-munca (list; not opened). The terms speak of "integrărilor
  tehnice oficiale (API / Webhooks) puse la dispoziție de BestJobs" (official technical integrations made
  available by BestJobs); no documentation of them was found.
- Holds: adverts of private employers (not examined).
- Access: web; an API and webhooks for users holding credits, by the terms.
- Registration or key: none to browse. Cost: free for job seekers; the integrations run on credits.
- Licence or terms (exact wording, with URL): section 3: "Strict interzise: Frauda, hărțuirea, discriminarea,
  informațiile false, colectarea neautorizată de date (scraping), testarea vulnerabilităților sistemului,
  hacking-ul și transmiterea de malware. Prin excepție, colectarea sau transferul automat de date este permis
  exclusiv utilizatorilor (persoane fizice sau juridice) prin intermediul integrărilor tehnice oficiale (API /
  Webhooks) puse la dispoziție de BestJobs, cu respectarea limitei creditelor deținute și a [Acordului General
  DPA]." Section 4: "Toate elementele platformei (mărci, design, baze de date, cod sursă) aparțin BestJobs.
  Reproducerea sau distribuirea lor fără acord este interzisă." robots.txt
  (https://www.bestjobs.eu/robots.txt): "User-agent: * Disallow:" (nothing closed), "Disallow: /" for named SEO
  crawlers (MJ12bot, AhrefsBot, SemrushBot, Yandex and others); two sitemaps.
- Usable for own job search: no - "Strict interzise: [...] colectarea neautorizată de date (scraping)"; automated
  collection is allowed "exclusiv [...] prin intermediul integrărilor tehnice oficiale (API / Webhooks)".
- Volume: not read. Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 884 bytes; GET /legal/terms -> 200, text/html, 61,234
  bytes (read whole, in Romanian).
- Caveats: the terms and robots.txt disagree (robots.txt admits every agent); the terms are the stricter text.
  Whether a job seeker can get the API at all is not said.

### eJobs
- Publisher: not read.
- Documentation: none read. Data or endpoint: https://www.ejobs.ro (not read). robots.txt lists three sitemaps:
  `https://www.ejobs.ro/sitemap-listings-index.xml`, `https://www.ejobs.ro/sitemap-expired-listings.xml` and
  `https://www.ejobs.ro/rss-listings.xml` (current adverts, expired adverts and a feed of adverts by their
  names; none requested).
- Access: web as far as found. Registration or key: not examined. Cost: free for job seekers.
- Licence or terms (exact wording, with URL): terms not read (a web search did not return their text).
  robots.txt (https://www.ejobs.ro/robots.txt): for every agent "Disallow: */pagina" with "Allow: */pagina2$"
  to "Allow: */pagina10$" (list pages beyond the tenth are closed), "Disallow: */sort-publish", "Disallow:
  */sort-geo", "Disallow: *workModels=OFFICE*", "Disallow: *workModels=HYBRID*", "Disallow: /oauth/".
- Usable for own job search: unclear - the site refused this client and no terms were read.
- Volume: not read. Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 901 bytes; GET / -> **403**, a Cloudflare page
  "Attention Required!". The host was dropped.
- Caveats: several scrapers of the site are sold on apify.com (search result; not offers of the board).

### OLX (jobs among its classifieds) and the boards that are the same everywhere
- OLX: robots.txt (https://www.olx.ro/robots.txt), for every agent: "Disallow: /api/", "Disallow: */rss/",
  "Disallow: */ajax/", "Disallow: /*?q=", "Disallow: /*&q=", "Disallow: */i2/*", account and payment addresses,
  then "Allow: /". Terms not read (a web search did not return them). The group runs a developers' site with
  its own API terms (developer.olxgroup.com, search result) for partners who post adverts. Usable for own job
  search: unclear.
- Indeed and LinkedIn: see the EU-wide file.

### EURES
- 4,524 vacancies with a workplace in Romania were on the EURES portal on 2026-11-28 (EU-wide file), a fraction
  of the 30,465 the agency announced in March 2026 (search summary).

### Official vacancy statistics
- Skipped by the brief.

## Through the employers

### Business register
- Publisher: Oficiul Național al Registrului Comerțului (ONRC; National Trade Register Office), on the national
  open data portal.
- Documentation: the dataset page "Firme înregistrate la Registrul Comerțului până la data de 06.10.2025" (firms
  registered at the trade register up to 6 October 2025), https://data.gov.ro/dataset/firme-06-10-2025 ; the
  portal's licence page, https://data.gov.ro/pages/licence .
- Data or endpoint: three files per edition -
  `https://data.gov.ro/dataset/223b1037-008c-4996-bf5f-455879e889ab/resource/5d13a0f8-b3ef-4426-a927-7c05a9f20eae/download/od_firme.csv`,
  `.../resource/25349aa5-ee68-4efe-af42-e6efc309aa8e/download/od_stare_firma.csv` and
  `.../resource/9b3bde8e-74c4-4620-bab0-7ea582db55ef/download/od_caen_autorizat.csv`.
- Holds: "Setul de date conține informații despre profesioniști, sediul social, starea firmei și activitățile
  autorizate." (professionals, registered office, the firm's status and authorised activities); the codes are
  explained by a second dataset of nomenclatures published the same day. `od_firme.csv` (separator "^", a byte
  order mark) has the columns `DENUMIRE`, `CUI`, `COD_INMATRICULARE`, `DATA_INMATRICULARE`, `EUID`,
  `FORMA_JURIDICA`, `ADR_TARA`, `ADR_JUDET`, `ADR_LOCALITATE`, `ADR_DEN_STRADA`, `ADR_NR_STRADA`, `ADR_BLOC`,
  `ADR_SCARA`, `ADR_ETAJ`, `ADR_APARTAMENT`, `ADR_COD_POSTAL`, `ADR_SECTOR`, `ADR_COMPLETARE`. A row: "AGRO
  COMPANY 5 SRL^1568158^J40/3606/1991^30/05/1991^ROONRC.J40/3606/1991^SRL^România^Bucureşti^Bucureşti Sectorul
  1^Str. FORTUNEI^8^...". Family associations are included (legal form "AF" in the first rows), so the file is
  not limited to companies.
  Against the eight minimum attributes: name, registration date, registered office address, legal form and
  registration number (with the tax number and the EUID) are in the main file; status and activity codes are in
  the two companion files (not sampled); the country of the address is a column. Beyond them: nothing - no
  website, e-mail, telephone or number of employees.
- Access: **bulk files** (CSV). No API of the register was found, and the portal's own API is closed by its
  robots.txt.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): the dataset page as read shows no licence line. The portal's
  licence page: "Portalul data.gov.ro a integrat Licența pentru o Guvernare Deschisă - OGL ROU 1.0, emisă în 2014
  de Secretariatul General al Guvernului." and "Începând cu luna iulie 2020 [...] Secretariatul General al
  Guvernului recomandă utilizarea licenței Creative Commons Atribuire 4.0 Internațional (CC BY 4.0)"; "Seturile
  de date publicate anterior sub licența OGL-ROU 1.0 rămân în continuare sub această licență." OGL-ROU-1.0 lets
  users "să copieze, publice, distribuie informația; să adapteze informația; să refolosească informația în scop
  comercial sau necomercial", with the source named.
- Usable for own job search: yes - open data in bulk with no key, on a portal whose licences (OGL-ROU-1.0, CC BY
  4.0) allow reuse; which of the two this dataset carries was not seen.
- High-value dataset: not established as flagged - the portal has a page "HVDs" (`/pages/hvds`, not opened), and
  data.europa.eu lists no Romanian dataset in the category "Companies and company ownership". The free data
  holds the attributes the EU rule lists, as bulk files without an API.
- Volume: `od_firme.csv` is 660,263,229 bytes (from the Content-Range header). 64 editions are on the portal
  under the search words used, from "03 februarie 2014" on.
- Update cycle: editions seen for 2025: 05 mai, 02.06, 02.07, 07.08 and 06.10.2025 (earlier years: quarterly).
  "Ultima actualizare: Octombrie 7, 2025". No edition of 2026 was among the twenty results read.
- Seen on 2026-11-28: the search page -> 200, 55,965 bytes ("64 seturi de date găsite"); the dataset page ->
  200, 32,760 bytes; a GET of `od_firme.csv` with "Range: bytes=0-2999" -> 200 (the server ignored the range:
  "Content-Range: bytes 0-660263228/660263229"), cut by this client at 2,000,000 bytes, of which the first
  1,500 were read and all deleted; the licence page -> 200, 26,510 bytes.
- Caveats: the register's own site refused this client - GET https://www.onrc.ro/robots.txt -> 200 with a
  firewall page "Request Rejected [...] Your support ID is: ..."; nothing else was asked of it, so its look-up
  portal, its open-data page and its tariffs were not read. Whether a newer edition than October 2025 exists
  among the 44 results not read is open.

### Applicant-tracking vendors seen in the country

| Vendor | Local or international | Public feed for an employer's board (format, key?) | Documentation URL | Basis for "used here" |
|---|---|---|---|---|
| (none listed) | - | - | - | No vendor's own documentation or customer page for Romania was opened today |

### Links to employers' own pages
- None found in a free source a program may read. The register's files carry no website.
- posturi.gov.ro names the hiring institution of each post (4,240 institutions) and holds the advert itself.
- EURES: the vacancy record carries the employer's name and website (EU-wide file); 4,524 Romanian vacancies.

### Employer directories
- None was opened. The two commercial directories tried (termene.ro, listafirme.ro) answered their product
  pages with a challenge page (403); see "Paid products".

### Archives of past adverts
- arhivaposturi.gov.ro: an archive of public-sector posts linked from posturi.gov.ro ("cauta-in-arhiva" - search
  the archive). It answered this client 403, so its years, size and fields are not known.
- eJobs lists a sitemap of expired adverts in its robots.txt (`sitemap-expired-listings.xml`); not requested,
  and the site refused this client.
- No archive of the employment agency's vacancies was found on the open data portal. Kaggle, Zenodo and
  Romanian research repositories were not searched.

## Paid products

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| Official integrations "API / Webhooks" (BestJobs Recrutare S.A.) | Automated collection or transfer of data from the board, the only automated route its terms allow, "cu respectarea limitei creditelor deținute" (within the credits held) | Not published on the terms page (2026-11-28); no price page was found | "utilizatorilor (persoane fizice sau juridice)" - users, natural or legal persons | https://www.bestjobs.eu/legal/terms (the clause; no product page found) |
| RECOM online, subscription part (ONRC) | Round-the-clock access to information on registered firms, after a contract with the register (the register's text as reproduced on the EU e-Justice portal; search summary) | Not read: the register's site rejected this client | By contract | https://www.onrc.ro (tariff page not located) |
| Company-data API and lists (termene.ro) | An API with plans named "Starter" and "Growth" (titles of its documentation pages in a search result) | Not read: the product page answered 403 with a challenge page | Not read | https://termene.ro/produs-api |
| Company databases and API (listafirme.ro) | Lists and an API over Romanian firms, sold by credits (search summary of its pages) | Not read: the product page answered 403 with a challenge page. A competitor's comparison (third party) puts it "from 193 RON/month" | Not read | https://listafirme.ro/baze-date.asp |

Checked and nothing sold: the employment agency - not reachable, so nothing can be said; the open data portal's
company files are free. No price in this table was read on the seller's own page.

## Not free or not allowed

- BestJobs: scraping strictly forbidden by the terms; automated collection only through its own integrations.
- data.gov.ro: the catalogue API closed to every agent by robots.txt, with a crawl delay of 10 seconds.
- eJobs: list pages beyond the tenth and sorted or filtered lists closed to every agent by robots.txt; the site
  answered 403 to this client.
- OLX: `/api/`, RSS addresses and keyword searches closed to every agent by robots.txt.
- www.onrc.ro (firewall page), arhivaposturi.gov.ro, termene.ro and listafirme.ro (403): technical refusals.
  www.anofm.ro and mediere.anofm.ro: no answer.

## Gaps

- **ANOFM**: nothing could be read - vacancy pages, fields, feeds, terms and any dataset remain unknown; a check
  from a Romanian address would settle whether the hosts answer.
- **posturi.gov.ro**: its terms (on oc.gov.ro) not read; no feed looked for beyond the page head; the archive
  site refused.
- **Open data portal**: only the first page of each search was read; the catalogue API is closed.
- **eJobs**: terms, feeds and sitemaps not read (refused). **OLX**: terms not read. **BestJobs**: its API's
  documentation and price not found. Other boards (Hipo, Jobzz, Undelucram) not checked.
- **ONRC**: the register's own site not read (rejected): the free look-up, the paid subscription's price and
  any newer open-data edition; the status and activity files were not sampled; the licence of the dataset not
  seen on its page.
- **Vendors**: none examined. **Directories**: none opened. **Paid**: no seller's price read on its own page.
