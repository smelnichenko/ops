# Croatia (HR) - free online job data sources: research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`, no added headers, one
capped GET per URL, redirects not followed automatically; followed by hand where they stayed on the same site)
and web search for finding pages. One request - the employment service's feed - was sent with the cookie the
server itself had just set as its cookie check. No account, key or login was used; no API key was requested.
Requests made, per host: burzarada.hzz.hr 5 (a 404, three redirects and the feed), data.gov.hr 6 (robots.txt
and five catalogue API calls), sudreg-data.gov.hr 5 (a 404, three redirects, the API description),
www.hzz.hr 4, mojposao.hr 3, www.posao.hr 3, developers.talentlyft.com 3, www.fina.hr 3 (two timed out),
api.talentlyft.com 2 (documentation only), www.companywall.hr 2, and 1 each to www.moj-posao.net (a redirect),
www.njuskalo.hr and www.talentlyft.com (robots.txt only).

## Takeaway

Croatia's employment service (HZZ) publishes its vacancies as RSS feeds and lists them itself as two datasets
on the national open data portal: 18 feeds by occupation group and 22 by county. The feed read today (IT and
technical professionals) held 448 adverts with date, the start of the description and a link to the advert
page, but no employer or place field, and no licence is stated; a client has to accept the site's cookie check
to get it. The board Posao.hr also offers free RSS feeds whose items name the employer, place and deadline.
MojPosao's terms do not mention robots for job seekers. For the employer route Croatia is strong: the court
register has a documented API under the national Open Licence, free after self-service registration, with
whole tables by page - names, addresses, legal form, main activity code, status, dates and **e-mail
addresses**, refreshed daily - but no websites. A commercial directory sells lists with websites at a
published price per company, and the Croatian vendor TalentLyft documents a jobs endpoint that needs no token.

## Sources

### HZZ - Burza rada (job exchange) and its RSS feeds
- Publisher: Hrvatski zavod za zapošljavanje (HZZ; Croatian Employment Service).
- Documentation: the two dataset records on the open data portal, "Slobodna radna mjesta po zanimanju"
  (vacancies by occupation; record `slobodna-radna-mjesta-po-zanimanju`) and "Slobodna radna mjesta po
  županijama u Hrvatskoj i u Europskoj uniji" (vacancies by county in Croatia and in the EU; record
  `slobodna-radna-mjesta-po-zupanijama-u-rh-i-eu`), read through the portal's API
  (`https://data.gov.hr/ckan/api/3/action/package_show?id=<record>`). No other documentation was found.
- Data or endpoint: `http://burzarada.hzz.hr/rss/rsskat<NNNN>.xml` - 18 feeds by occupation group (1001 to 1005,
  1011 to 1018, 1020 to 1024; for example 1002 "Stručnjaci iz područja informatike i tehničkih znanosti" - IT
  and technical professionals; 1001 "Direktori, menadžeri i čelnici") - and `.../rss/rsszup<N>.xml`, 22 feeds
  by county and for the European Union (by the dataset's title; the eight addresses seen run from `rsszup1` to
  `rsszup8`). The search site: https://burzarada.hzz.hr/ ; an advert:
  `http://burzarada.hzz.hr/RadnoMjesto_Ispis.aspx?WebSifra=<number>`.
- Holds: an RSS 2.0 file (encoding iso-8859-2), channel "Hrvatski zavod za zapošljavanje", description "Pregled
  slobodnih radnih mjesta", `ttl` 60. Each item has `title`, `subject`, `pubDate` (as "26.11.2026"),
  `description` (begins "Opis posla:" and breaks off after a few hundred characters), `link` and `guid` (the
  advert page). In the first item `title` and `subject` were empty; whether that holds for the rest was not
  checked. No field for the employer, the place, the salary or an occupation code.
- Access: feed (XML), one file per occupation group or county; web pages for the adverts.
- Registration or key: none. The site answers a client that sends no cookie with a redirect to the same address
  with `?AspxAutoDetectCookieSupport=1` and sets a cookie of that name; with the cookie it serves the file.
- Cost: free.
- Licence or terms (exact wording, with URL): the catalogue records state no licence (`license_id` empty,
  "isopen: False"). The feed: "Copyright 2010, Hrvatski zavod za zapošljavanje, burzarada.hzz.hr". The
  service's general terms (https://www.hzz.hr/uvjeti-koristenja/): "Bilo koji podaci ili dijelovi bilo kojih
  podataka dostupni na ovoj stranici ne smiju se koristiti u komercijalne svrhe niti distribuirati trećim osobama
  bez prethodnog pisanog dopuštenja Zavoda." (no commercial use and no passing on to third parties without
  written permission) and "Djelomična ili potpuna reprodukcija sadržaja, bez prethodnog pisanog dopuštenja
  Zavoda, strogo je zabranjena, isključujući reprodukciju izvršenu u skladu s potrebama tiska." (partial or
  complete reproduction of the content without written permission is strictly forbidden, press use excepted).
  They speak of "stranice www.hzz.hr" and have no clause on robots or automated reading. burzarada.hzz.hr has no
  robots.txt (404); www.hzz.hr's closes only the administration folder.
- Usable for own job search: yes for reading the feeds - the service lists them itself as its open datasets and
  a feed is made for programs; but no licence is stated and the general terms forbid reproduction and
  commercial use without written permission.
- Volume: 448 items in the one feed read (402,932 bytes). The service's statistics page shows 14,128 "Trenutno
  objavljena slobodna radna mjesta" (vacancies published at the moment) and 199,048 published in January to
  October 2026.
- Update cycle: the feed's Last-Modified was Sat, 28 Nov 2026 03:31:05 GMT; newest item dated 26.11.2026.
- Seen on 2026-11-28: GET https://burzarada.hzz.hr/robots.txt -> 404; GET / -> 302 to
  `/?AspxAutoDetectCookieSupport=1` -> 302 to `/default.aspx?AspxAutoDetectCookieSupport=1` (not followed
  further); GET /rss/rsskat1002.xml -> 302 to the same address with the cookie-check parameter; that address
  with the cookie -> **200, text/xml, 402,932 bytes, 448 items**. On www.hzz.hr: robots.txt, the home page, the
  terms (200, 52,300 bytes) and the statistics page (200, 69,090 bytes).
- Caveats: five requests went to burzarada.hzz.hr, more than the three kept for job boards; three of them were
  redirects. The catalogue lists the feeds under `http://`; they were read over `https://`. The catalogue
  records were last touched in 2023 (files) and April 2026 (metadata). Adverts without a title in the feed
  would have to be read from the advert page.

### Public-sector vacancies
- No feed, API or dataset was found. A legal publisher's article (search summary; third party) describes the
  "Centralizirani sustav za zapošljavanje u državnoj službi" (CSZ; centralised system for civil-service
  recruitment), whose public part shows open competitions without a login, each post with its own number; the
  hiring body also publishes in the official gazette Narodne novine and on its own site. Its address was not
  established and nothing was requested.
- The open data portal has no dataset of public competitions (catalogue search, below).
- Usable for own job search: unclear - not read.

### Vacancy datasets on the national open data portal (data.gov.hr)
- Publisher: the portal "Portal otvorenih podataka" (CKAN at `https://data.gov.hr/ckan/`).
- Data or endpoint: `https://data.gov.hr/ckan/api/3/action/package_search?q=...` and `package_show?id=...`.
- Holds: for "slobodna radna mjesta" four records, two of them the employment service's (above), the other two
  about parking places and nursery places. For "natječaj zapošljavanje radna mjesta" the same two records only.
- Access: API, no key. Licence: per dataset; the two vacancy records state none.
- Usable for own job search: yes for finding the feeds (the catalogue API answers without a key; no terms of
  the portal were read).
- Seen on 2026-11-28: GET https://data.gov.hr/robots.txt -> 200 but text/html (the portal's page shell, no
  rules); five API calls -> 200, application/json (44,873; 15,842; 19,016; 5,599; 34,275 bytes).
- Caveats: on data.europa.eu no Croatian dataset is in the high-value category "Companies and company
  ownership"; the EU-wide file counts two Croatian datasets under "job vacancies".

### Posao.hr
- Publisher: posao.hr, of the "Oglasnik group" (named on the home page); the company's legal name was not read.
- Documentation: none; the home page declares three feeds in its head.
- Data or endpoint: `https://www.posao.hr/rss/` (newest adverts), `https://www.posao.hr/rss/djelatnosti/` (by
  sector) and `https://www.posao.hr/rss/zupanije/` (by county); adverts at
  `https://www.posao.hr/oglasi/<slug>/<number>/`.
- Holds: the feed read has 30 items; each has `title` (the job), `description` with "Poslodavac: <employer>",
  "Mjesto rada: <place>" and "Rok za prijavu: <deadline>", `link` and `guid` (the advert page) and `pubDate`.
  No salary, no text of the advert, no occupation code.
- Access: RSS feed and web pages.
- Registration or key: none. Cost: free for job seekers.
- Licence or terms (exact wording, with URL): no terms page was found (the footer of the home page links only
  "About us"); the feed carries "Copyright: (C) www.posao.hr". robots.txt
  (https://www.posao.hr/robots.txt), whole file: "User-agent: * Disallow: /affiliate/ Disallow: /prijava/
  Disallow: /zivotopis/ Disallow: /poslovi/*/ Allow: /poslovi/stranica/* Sitemap:
  https://www.posao.hr/sitemaps-main.xml.gz".
- Usable for own job search: unclear - the board offers the feeds itself and robots.txt leaves feeds and advert
  pages open, but no terms were found to read.
- Volume: "Search through 4517 active ads" (home page); the feed holds the newest 30.
- Update cycle: continuous (items of 26 and 27 November 2026; `ttl` 60).
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 179 bytes; GET / -> 200, text/html, 350,582 bytes; GET
  /rss/ -> 200, application/xml, 13,780 bytes, 30 items.
- Caveats: robots.txt closes the addresses below `/poslovi/` other than the paged list - the filtered lists.

### MojPosao
- Publisher: Alma Career Croatia d.o.o., Strojarska cesta 20, Zagreb.
- Documentation: terms of use, https://mojposao.hr/info/uvjeti-koristenja ("Zagreb, 24. travnja 2025.").
- Data or endpoint: https://mojposao.hr ; no feed or API for reading was found on the pages read. The old
  address www.moj-posao.net redirects to poslodavci.mojposao.hr (the employers' site).
- Holds: adverts of private employers (not examined).
- Access: web only. Registration or key: none to browse. Cost: free for job seekers.
- Licence or terms (exact wording, with URL): "Posloprimac se može bez ikakve nadoknade, upoznati s objavama,
  njihovim trajanjem, opisom svakog pojedinačnog nepopunjenog radnog mjesta, nazivima pojedinačnih autora objava
  (Poslodavcima), kao i njihovim kontakt podacima i drugim sadržajem." (a job seeker may read the adverts, the
  employers' names and contact data free of charge); "Osobni podaci, ali i svi drugi podaci se mogu koristiti
  samo na način kako je to propisano u ovim Uvjetima korištenja. Korištenje podataka u bilo koje druge svrhe
  (kopiranje, prijepis, distribuiranje itd.) bez privole Društva, Posloprimca i Poslodavca fizičke osobe, a
  osobito za masovnu distribuciju priopćenja, promotivnih poruka i sličnih informacija, je strogo zabranjeno."
  (data may be used only as these terms prescribe; use for any other purpose - copying, transcription,
  distribution - without consent is strictly forbidden). The one clause on automation binds employers:
  "Poslodavac se obavezuje da neće spremati podatke iz baze profila MojPosao na svoja računala korištenjem
  automatskih aplikacija." (the employer will not save data from the profile database with automatic
  applications). robots.txt (https://mojposao.hr/robots.txt): "User-agent: * Allow: /" with only addresses
  carrying tracking parameters closed (`/*?source=...`, `/*?utm_source`); "User-agent: Amazonbot Disallow: /".
- Usable for own job search: unclear - reading adverts for one's own search is what the terms provide for and
  nothing forbids robots to job seekers, but copying of data for "any other purpose" is strictly forbidden and
  automated reading is not mentioned.
- Volume: not read. Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 559 bytes; GET / -> 200, text/html, 209,494 bytes; GET
  of the terms -> 200, 64,786 bytes.
- Caveats: the group's boards in other countries have their own terms (see those countries' files).

### Njuškalo (jobs section) and the boards that are the same everywhere
- Njuškalo: robots.txt (https://www.njuskalo.hr/robots.txt, 6,997 bytes): for every agent it closes image
  sizes, "/search", "/brza-pretraga" (quick search), "/*ctl=browse_ads", "/papi/", contact and report
  addresses; separate groups for named agents add "Disallow: /*-oglas-" (advert pages) for GPTBot, ClaudeBot,
  anthropic-ai, Claude-Web, CCBot and others, and "Disallow: /" for Diffbot, Omgilibot and three more. Terms not
  read. Usable for own job search: unclear.
- Indeed and LinkedIn: see the EU-wide file.

### EURES
- 6,345 vacancies with a workplace in Croatia were on the EURES portal on 2026-11-28 (EU-wide file), under half
  of the 14,128 the employment service counts as published. The service has a EURES site, https://eures.hzz.hr/
  (not opened), and the title of its second dataset covers vacancies in the European Union.

### Official vacancy statistics
- Skipped by the brief (the service's "Statistika on-line", https://statistika.hzz.hr/, was not opened).

## Through the employers

### Business register
- Publisher: Ministarstvo pravosuđa, uprave i digitalne transformacije (Ministry of Justice, Public
  Administration and Digital Transformation), for the Sudski registar (court register).
- Documentation: the API description `https://sudreg-data.gov.hr/api/javni/dokumentacija/open_api` (OpenAPI
  3.0.1, "Sudski registar api - javni", version v3.0.4) and the catalogue record "Sudski registar"
  (record `sudski-registar`, `https://data.gov.hr/ckan/api/3/action/package_show?id=sudski-registar`).
- Data or endpoint: `https://sudreg-data.gov.hr/api/javni` - table by table: `/subjekti`, `/tvrtke` (names),
  `/skracene_tvrtke`, `/sjedista` (seats and addresses), `/email_adrese`, `/pravni_oblici`,
  `/pretezite_djelatnosti` (main activity), `/predmeti_poslovanja`, `/evidencijske_djelatnosti`,
  `/temeljni_kapitali`, the branch tables, `/gfi` (annual reports filed), `/promjene` (latest changes),
  `/counts`, `/snapshots`, the code lists (`/nacionalna_klasifikacija_djelatnosti`, `/vrste_pravnih_oblika`,
  `/sudovi`, ...) and `/detalji_subjekta` (everything about one subject by `tip_identifikatora` and
  `identifikator`). Token: `https://sudreg-data.gov.hr/api/oauth/token`. A test system:
  https://sudreg-data-test.gov.hr (named in the record). No data endpoint was called.
- Holds: by the description - `subjekti`: `mbs` (register number), `status`, `oib` (tax number), `mb`,
  `glavna_djelatnost`, `datum_osnivanja`, `datum_brisanja`, `postupak` and court fields; `tvrtke`: `mbs`, `ime`;
  `sjedista`: county, municipality, settlement, street, house number, `postanski_broj`; `email_adrese`: `mbs`,
  `adresa`; `pravni_oblici`: the legal-form code; `pretezite_djelatnosti`: the national activity classification
  code. Against the eight minimum attributes: name, status, registration date, registered office address,
  legal form, registration number and activity code are all there; the Member State is not a field of its own.
  Beyond them: **e-mail addresses**, tax number, share capital, branches, business objects, filings of annual
  reports, name translations. No website, telephone or number of employees.
- Access: **API** (JSON) with whole tables by page (`offset`, `limit`, `snapshot_id`; `/subjekti` also takes
  `tvrtka_naziv` and `only_active`) and one subject per call; no downloadable file was found.
- Registration or key: OAuth2 client credentials. The record: "Za pristup podacima potrebno je napraviti
  registraciju. Nakon uspješno predanog registracijskog obrasca korisnik će dobiti e-mail za potvrdu svog
  korisničkog računa. Verifikacijom računa korisnik će biti preusmjeren na stranice aplikacije te će mu se
  dodijeliti Client ID, Client Secret i link za dohvat tokena" (registration is needed; after the form the user
  gets an e-mail to confirm the account and is then given a client ID, a client secret and the token link).
  Self-service by that text; not done.
- Cost: free (no price is named).
- Licence or terms (exact wording, with URL): the record: "license_title: Otvorena dozvola (OD)", "license_url:
  https://data.gov.hr/id/licence/otvorena-dozvola-rh" (the Open Licence of the Republic of Croatia; its text was
  not opened).
- Usable for own job search: yes by its licence - after a free registration with e-mail confirmation (not
  tested).
- High-value dataset: not flagged - the record's `hvd_category` is empty, and data.europa.eu lists no Croatian
  dataset in the category "Companies and company ownership". In substance the API offers the attributes the EU
  rule lists, as an API with page-wise bulk reading.
- Volume: not read (the `/counts` method gives it, behind the token).
- Update cycle: "data_refresh_frequency: daily".
- Seen on 2026-11-28: GET https://sudreg-data.gov.hr/robots.txt -> 404; GET / -> 302 to
  `/ords/srn_rep/r/vanjski-srn-rep/home` -> 302 to `/ords/r/srn_rep/vanjski-srn-rep/home` -> 302 to itself (the
  registration application wants a session; not pursued); GET the API description -> 200,
  application/openapi+json, 458,552 bytes. On data.gov.hr: `package_search?q=sudski registar` and
  `package_show?id=sudski-registar` -> 200.
- Caveats: the address of the API description was recalled, not taken from a page read today; the record says
  the link to it is on the application's home page. A third-party client library says single-subject look-ups
  are capped at 6 a minute and that data calls answer 401 until the e-mail is confirmed (search summary). Sole
  traders (obrt) are not in the court register; their register was not examined.

### Applicant-tracking vendors seen in the country

| Vendor | Local or international | Public feed for an employer's board (format, key?) | Documentation URL | Basis for "used here" |
|---|---|---|---|---|
| TalentLyft | Local by origin (Zagreb - from memory, not read today) | Yes by its documentation: "Public Customer API - rendering jobs without API token. Good for rendering jobs." The API description lists `GET /v2/public/{subdomain}/jobs` (parameters `page`, `perPage`, `details`, `departments`, `locations`, `languageCode`), `/v2/public/{subdomain}/departments` and `/locations`; JSON. The description also declares a Bearer scheme for the document as a whole, so "no token" rests on the developers' page. Not called. The vendor's terms were not read | https://developers.talentlyft.com/ ; https://developers.talentlyft.com/public-api-reference ; https://api.talentlyft.com/swagger/index.html?urls.primaryName=Public%20(V1) | Not established today - no customer page was opened |

### Links to employers' own pages
- Posao.hr's home page links employers' own careers pages in its employer sections (for example
  `https://www.pliva.hr/your-career`, `https://www.grawe.hr/posao-u-grawe-u`, `https://mcdonalds.hr/posao/`,
  `https://www.metro-cc.hr/metro-hrvatska/zaposljavanje`); its RSS items link to the board's own advert pages.
- The court register API has e-mail addresses but no website field.
- The employment service's feed links only to its own advert pages.
- EURES: the vacancy record carries the employer's name and website (EU-wide file); 6,345 Croatian vacancies.
- Paid: CompanyWall's lists (below) count "120.000+ Web stranica".

### Employer directories
- Posao.hr: "Croatian companies" (`https://www.posao.hr/profili/`) and "Employer profiles"
  (`https://www.posao.hr/tvrtke/upoznaj-poslodavce/`), neither opened; no terms found.
- CompanyWall (companywall.hr): free company pages (`/tvrtka/...`) and paid lists. robots.txt: "Allow: /" with
  `/Home/Company*`, `/Home/Search*`, `/Home/ExportExcel*`, `/Home/ExportCsv*` and the login pages closed to
  every agent. Terms not read.
- The Chamber of Economy's register and the software exporters' association were not checked.

### Archives of past adverts
None found. The employment service's feeds and the boards' feeds hold live adverts only; the open data portal
has nothing else under the search words used. The service's monthly bulletins are statistics. Kaggle, Zenodo
and Croatian research repositories were not searched.

## Paid products

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| "Marketing baza podataka" (CompanyWall, companywall.hr) | A list built by filters (activity, town, legal form, revenue, capital, date of founding; only subjects with a telephone, an e-mail address or a website) from "više od 630.000 aktivnih tvrtki registriranih u Hrvatskoj": "190.000+ E-mail adresa", "420.000+ Brojeva telefona", "120.000+ Web stranica"; ready for download after purchase | Package "Simple": "0,027 EUR +PDV / tvrtka" ("Ukupno: 17.010,00 EUR +pdv" for all 630,000); "Custom": "0,021 EUR +PDV / tvrtka" ("13.230,00 EUR +pdv"); "Basic": "0,038 EUR +PDV / tvrtka". As on the page on 2026-11-28, before VAT | Anyone ordering on the site ("Kupi paket"); Custom by request | https://www.companywall.hr/marketing-baza-podataka |
| info.BIZ (Fina, the Financial Agency) | Business and financial information on all business entities, in packages (search summary of Fina's page) | Not read: the product page timed out twice on 2026-11-28 | Not read | https://www.fina.hr/eng/business-information-and-analysis/info.biz |

Checked and nothing sold: the court register's data is free (no paid offer of the register was found); the
employment service offers no paid or partner feed that was found. Which fields each CompanyWall package holds
is in a table on its page that was not read in full. Other sellers seen in a search summary only: Fininfo.hr
(packages, prices on request).

## Not free or not allowed

- HZZ's general terms: reproduction of the site's content and commercial use need written permission.
- Posao.hr: the filtered list addresses below `/poslovi/` closed to every agent by robots.txt.
- Njuškalo: search addresses closed to every agent by robots.txt; advert pages closed to named AI crawlers.
- Court register API: free, behind a self-service registration.
- Fina's pages: timed out for this client (two of three requests).

## Gaps

- **Burza rada**: its own pages and any terms of its own were not read (cookie check, request limit); whether
  feed items normally carry a title, and how long the descriptions are, was seen on one item only; the county
  feeds were not read; no licence is stated anywhere.
- **Public sector**: the civil-service recruitment system was not located or read.
- **Posao.hr**: no terms found; the sector and county feeds not requested; the company directory not opened.
- **MojPosao**: no feed or data product looked for beyond the three pages read; Alma Career's partner offers
  unknown. **Njuškalo**: terms not read.
- **Court register**: no account made, so limits, row counts and the licence text are unread; the registration
  application could not be opened by a plain client; the register of sole traders not examined.
- **TalentLyft**: the response fields of the jobs endpoint, its terms, and which Croatian employers use it.
- **Paid**: Fina's prices; CompanyWall's package contents; other sellers.
- **Archives**: none found.
