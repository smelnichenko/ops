# Finland (FI) - free online job data sources: research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (one capped GET per URL), the Claude Code
WebFetch tool with its own default client, and web search. No account, key or login was used.

## Takeaway

The best free source is the retrieval interface of Job Market Finland (Työmarkkinatori), the public employment
service's vacancy database: a documented REST API returning adverts as newline-delimited JSON. It is free and
open to "any organisation that wants to display job postings", but not self-service: the organisation files an
implementation notification, accepts the terms, and the KEHA Centre issues a subscription key and opens the
caller's IP addresses. The terms allow showing and combining the adverts with a source credit, and forbid passing
them to third parties and keeping removed adverts. Every advert there also goes to EURES. Keyless and openly
licensed are only small or statistical sources: the City of Vantaa's vacancy API (CC BY 4.0, 65 adverts today)
and Statistics Finland's vacancy tables (PxWeb API, CC BY 4.0). The largest commercial board, Duunitori, closes
its site to unnamed robots and forbids scraping in its terms.

## Sources

### Työmarkkinatori (Job Market Finland) - job posting retrieval interface
- Publisher: KEHA-keskus (KEHA Centre, the Development and Administration Centre for the ELY Centres and TE
  Offices), which runs the national employment service platform.
- Documentation: https://tyomarkkinatori.fi/en/instructions-and-support/interfaces/interfaces-for-job-postings/retrieval-interface-description-and-instructions
  (updated 25.5.2026; guide for version 2.0); technical page
  https://tyomarkkinatori.fi/jobpostingprovider/documentation/KIPA-search-jobpostings-en.html ; terms
  https://tyomarkkinatori.fi/en/instructions-and-support/interfaces/interfaces-for-job-postings/terms-of-use-for-job-market-finlands-job-posting-apis
  (updated 12.3.2026).
- Data or endpoint: production `https://api.ahtp.fi/kipa/p67/v2/jobpostings`, test
  `https://api-qa.ahtp.fi/kipa/p67/v2/jobpostings` (HTTP POST with filters; header `KIPA-Subscription-Key`).
  Not called (no key).
- Holds: whole job postings "in accordance with the structure of the jobposting", with code sets for country,
  municipality, region, industry (TOIMIALA), occupation (ESCO), skills (ESCO), employment relationship, type of
  contract, duration of temporary employment, working time, wage principle and wage range, language, driving
  licence, permits, advertiser type and posting status. An OpenAPI (yaml) description is linked from the
  documentation page.
- Access: API, results as an NDJSON stream.
- Registration or key: yes. "Using the job posting retrieval interface requires accepting the terms of use and
  contacting the KEHA Centre to obtain the credentials required to use the interface (implementation
  notification)." The technical page adds: "The credentials for using the integration platform and the IP
  addresses openings are provided by the KEHA Center as part of the interface implementation process." The
  notification is a web form (webropolsurveys.com, linked from the page). Free, but by application and tied to
  fixed IP addresses; the Service Provider may refuse activation, giving reasons. Not applied for.
- Cost: no fee is stated; "The API User is responsible for all costs it accumulates from the use of the API."
- Licence or terms (exact wording, with URL - the terms page above): "The user of the retrieval interface can
  be any organisation that wants to display job postings shown in Job Market Finland in their E-services."
  "Job postings displayed in other services through the retrieval interface must always indicate the original
  source (Source: Job Market Finland's customer information system)." "The API User has the right to present
  job postings received through the retrieval interface in its own services and use them as part of the data
  content of its services. As a result, the API User can merge information obtained through the interface with
  information it has obtained from other sources or produced by itself." "Job postings displayed through the
  retrieval interface cannot be forwarded to third parties without separate permission." "Job postings must be
  removed immediately when necessary and removed job postings cannot be stored so that they can still be
  retrieved." "Any data used through the API cannot be used to advertise or market any software or service
  based on the dataset without the KEHA Centre's permission."
- Volume: not stated on the pages read.
- Update cycle: live.
- Seen on 2026-11-28: GET of the technical page -> 200, text/html, 7 125 bytes; GET of the terms -> 200,
  132 098 bytes; GET of the retrieval-interface page -> 200, 122 327 bytes. Three requests to this host; none to
  api.ahtp.fi.
- Caveats: version 1.0 of the interface still exists (its description on request by e-mail); a search summary
  of the Finnish page says the old job-posting interfaces are withdrawn in May 2027 and new openings follow the
  new terms. The terms make this a display licence, not open data: no onward transfer, no archive of removed
  adverts. The public web search is at https://tyomarkkinatori.fi/henkiloasiakkaat/avoimet-tyopaikat (not
  requested).

### Valtiolle.fi (central government jobs)
- Publisher: Palkeet (the Finnish Government Shared Services Centre for Finance and HR) for the Ministry of
  Finance (per search summaries of valtiolle.fi pages).
- Documentation: none found for a feed or API.
- Data or endpoint: https://valtiolle.fi/fi/
- Holds: "Valtiolle.fi kokoaa yhteen kaikki avoimet valtion työpaikat" (brings together all open state jobs).
- Access: web only as far as found. The home page links no RSS, feed, JSON or API address; the site offers
  e-mail search alerts (hakuvahti).
- Registration or key: none to browse.
- Cost: free.
- Licence or terms (exact wording, with URL): https://valtiolle.fi/robots.txt: "User-agent: * Allow: /" with
  two sitemaps on tuotanto.valtiolle.fi. Terms page not read.
- Volume: not stated on the home page.
- Update cycle: continuous.
- Seen on 2026-11-28: www.valtiolle.fi/robots.txt -> 302 to valtiolle.fi; valtiolle.fi/robots.txt -> 200, 129
  bytes; valtiolle.fi/fi/ -> 301; valtiolle.fi/ -> 200, text/html, 231 685 bytes.
- Caveats: a search summary says the State Treasury's own vacancies can be followed "through an rss feed";
  whether that is a feed of valtiolle.fi was not established.

### Kuntarekry (municipal and wellbeing-county jobs)
- Publisher: FCG (Kuntarekry service) - publisher name not confirmed on a page read.
- Documentation: none found for a feed or API.
- Data or endpoint: https://kuntarekry.fi/
- Holds: vacancies of municipalities and wellbeing services counties (not examined).
- Access: web only as far as found; the home page links no RSS, feed, JSON or API address.
- Registration or key: none to browse.
- Cost: free.
- Licence or terms (exact wording, with URL): https://kuntarekry.fi/robots.txt: "User-agent: * Allow: /" with
  sitemaps https://kuntarekry.fi/fi/sivukartta/ and /se/sitemap/. Terms page not read.
- Volume: not stated on the home page.
- Update cycle: continuous.
- Seen on 2026-11-28: www.kuntarekry.fi/robots.txt -> 301; kuntarekry.fi/robots.txt -> 200, 113 bytes;
  kuntarekry.fi/fi/ -> 301; kuntarekry.fi/ -> 200, text/html, 216 620 bytes.
- Caveats: Kuntarekry and Valtiolle.fi serve the same robots.txt pattern and sitemap paths, which suggests one
  platform; not confirmed.

### City of Vantaa - open vacancies REST API
- Publisher: City of Vantaa (Vantaan konsernijohdon ja elinvoiman toimiala).
- Documentation: https://gis.vantaa.fi/rajapinnat/tyopaikat (Finnish); catalogue record
  https://avoindata.suomi.fi/data/dataset/32237f05-0d0e-4eb4-9638-001cd32cfaa5 ; on data.europa.eu
  https://data.europa.eu/data/datasets/32237f05-0d0e-4eb4-9638-001cd32cfaa5
- Data or endpoint: `https://gis.vantaa.fi/rest/tyopaikat/v1` (list of fields with counts),
  `.../v1/kaikki` (all), `.../v1/<field>`, `.../v1/<field>/<id>`; spatial filters by radius or bounding box.
- Holds: id, organisation, occupational field, task title, job key, workplace address, application end date,
  WGS84 coordinates, link to the advert in the city's recruitment system. No description or salary.
- Access: REST API, JSON.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): "Creative Commons Attribution 4.0 International" (the catalogue
  record's licence, as carried on data.europa.eu).
- Volume: 65 vacancies on 2026-11-28 (`"ammattiala": "kaikki", "lukumäärä": "65"`).
- Update cycle: live (not stated).
- Seen on 2026-11-28: GET https://gis.vantaa.fi/rajapinnat/tyopaikat -> 200, text/html, 6 702 bytes (the
  documentation); GET https://gis.vantaa.fi/rest/tyopaikat/v1 -> 200, application/json, 907 bytes.
- Caveats: one city only. No comparable dataset for other cities turned up in two data.europa.eu searches
  (country Finland: "avoimet työpaikat", and "työpaikkailmoitukset rekrytointi vacancies jobs API").

### Duunitori
- Publisher: Duunitori Group.
- Documentation: none found for a public API. Terms: https://duunitori.fi/compliance/kayttoehdot ("Päivitetty
  13. marraskuuta 2026").
- Data or endpoint: https://duunitori.fi/tyopaikat ; sitemap https://duunitori.fi/sitemap.xml (not requested).
- Holds: job adverts, own and aggregated (not examined).
- Access: web only. robots.txt closes the site to unnamed agents.
- Registration or key: not applicable.
- Cost: free to browse.
- Licence or terms (exact wording, with URL): https://duunitori.fi/robots.txt begins "User-agent: *
  Disallow: /"; only named agents (AhrefsBot, Baiduspider, Bingbot, DuckDuckBot, Googlebot, Slurp,
  Twitterbot, YandexBot, ChatGPT-User, GPTBot, OAI-SearchBot, Claude-User, Claude-SearchBot, PerplexityBot and
  a few more) are let in, each with "Disallow: /api/". Terms, section "Käytön rajoitukset - Sisällön käyttö"
  (fragments as returned by the fetch tool, which shortens quotations): "Käyttäjä ei saa tallentaa,
  arkistoida, skrapata tai muutoin järjestelmällisesti kopioida Palvelun sisältöä"; "Käyttäjä ei saa käyttää
  Palvelua tai sen sisältöä luodakseen tai tarjotakseen kilpailevaa tai [...] järjestelmällisesti linkittämällä
  sisältöön tai upottamalla sisältöä osaksi toista palvelua tai tuotetta"; "Käyttäjä saa luoda tavallisia
  linkkejä Palvelun julkisesti saatavilla oleville sivuille".
- Volume: not stated on the pages read.
- Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt (curl) -> 200, text/plain, 11 424 bytes; the terms page was read through
  WebFetch only, because robots.txt disallows everything to an unnamed agent such as curl.
- Caveats: the lead "Duunitori has an API" was not confirmed: no documentation was found, `/api/` is disallowed
  to every agent, and the terms forbid systematic copying. No API request was made.

### Jobly.fi and Oikotie Työpaikat
- Publisher: Jobly - Alma Career (publisher not confirmed on a page read); Oikotie - Sanoma (not confirmed).
- Documentation: none found.
- Data or endpoint: https://www.jobly.fi ; https://tyopaikat.oikotie.fi
- Holds: job adverts (not examined).
- Access: web only as far as checked.
- Registration or key: none to browse.
- Cost: free to browse.
- Licence or terms (exact wording, with URL): https://www.jobly.fi/robots.txt: "User-agent: * Crawl-delay:
  10" followed by the usual Drupal allow and disallow lists. Terms pages not read.
- Volume: not stated.
- Update cycle: continuous.
- Seen on 2026-11-28: GET https://www.jobly.fi/robots.txt -> 200, text/plain, 2 281 bytes. GET
  https://tyopaikat.oikotie.fi/robots.txt -> 301 to https://asunnot.oikotie.fi/ (Oikotie's housing section).
- Caveats: the redirect suggests Oikotie's job section is no longer served at that host; one web search found
  no announcement, so its status is not established.

### Statistics Finland - job vacancy survey and employment service statistics
- Publisher: Tilastokeskus (Statistics Finland); the employment service statistics are produced by the
  Ministry of Economic Affairs and Employment and published in the same database.
- Documentation: terms https://stat.fi/en/about-us/get-to-know-statistics-finland/legislation/terms-of-use ;
  open data https://stat.fi/org/avoindata/index_en.html (not fetched).
- Data or endpoint: PxWeb API `https://pxdata.stat.fi/PXWeb/api/v1/en/StatFin/atp/` (job vacancy survey) and
  `.../StatFin/tyonv/` (employment service statistics).
- Holds: atp - job vacancies by quarter 2013Q1-2026Q3 (tables 11l1, 11my, 11mz, 11n1, 15ia) and by year, by
  establishment size, sector, location and industry. tyonv - monthly 2009M01-2026M10: vacancies at the
  employment service by occupation, province, sector and industry (tables 12ti, 12tt, 12tu, 12tv, 12tw, 12tx,
  12ty, 12tz).
- Access: API (GET for lists and metadata, POST for data); web tables.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): Statistics Finland's open data and public web content are
  "covered by the Creative Commons Attribution 4.0 International licence." Excluded: "Data produced by other
  organisations published on Statistics Finland's website." (terms page above)
- Volume: 10 tables in atp; at least 10 vacancy tables in tyonv.
- Update cycle: atp quarterly (updated 2026-11-19); tyonv monthly (updated 2026-11-20).
- Seen on 2026-11-28: GET .../StatFin/atp/ -> 200, application/json, 1 341 bytes; GET .../StatFin/tyonv/ ->
  200, 13 297 bytes. No data rows requested.
- Caveats: the tyonv tables are another organisation's data, so the exclusion quoted above may apply to them;
  their own terms were not read.

### EURES
- The Job Market Finland terms state: "All job postings published on Job Market Finland are automatically
  added to the European job search portal EURES. This is based on the EURES Regulation binding on EU
  countries".

## Not free or not allowed

- Duunitori: all automated reading by unnamed agents refused in robots.txt; scraping, archiving and systematic
  copying forbidden in its terms; `/api/` disallowed to all.
- Job Market Finland's adverts: free but only under KEHA's terms after approval - no forwarding to third
  parties, no retention of removed adverts, no use to market a service built on the data without permission.
- Third-party scrapers of duunitori.fi are sold on apify.com (seen in search results only).

## Gaps

- The number of live vacancies on Job Market Finland, Duunitori, Valtiolle.fi and Kuntarekry: not read.
- How long KEHA takes to issue credentials, and whether a non-Finnish organisation is accepted: not stated.
- The date the old (version 1.0) interfaces are withdrawn - May 2027 - comes from a search summary of the
  Finnish page, not from a page read.
- Terms of use of Valtiolle.fi, Kuntarekry and Jobly: not read. Whether any of them has an RSS feed: none
  linked from the two home pages read; deeper pages not checked.
- Oikotie Työpaikat: status not established (its host redirects to the housing section).
- Duunitori's full terms text: read only through the fetch tool's summary, with shortened quotations.
- The terms of the employment service statistics (tyonv) as another producer's data: not read.
- LinkedIn, Indeed, Monster and academic or sector boards in Finland: not checked.

## Through the employers

Added 2026-11-28 in a later pass; not covered by the first check of this file.

Client for this pass: curl 8.14.1 with its default User-Agent, one capped GET or HEAD per URL, one at a time,
and web search for leads. No account, key or login. Terms, price lists and documentation were read whole: PRH's
pages, the interface description and the data archive's record in Finnish; TalentAdore's article and Vainu's
price page in their English versions.

### Business register
- Publisher: Patentti- ja rekisterihallitus, PRH (Finnish Patent and Registration Office); the data come from
  the Business Information System YTJ, which PRH keeps with the Tax Administration.
- Documentation: https://avoindata.prh.fi/fi ; https://avoindata.prh.fi/fi/info/swagger-ui ("Tietoa
  palvelusta"); the interface description `https://avoindata.prh.fi/opendata-ytj-api/v3/schema?lang=fi`
  (OpenAPI 3.0.1, "Opendata YTJ-Api", version 2.0).
- Data or endpoint: `https://avoindata.prh.fi/opendata-ytj-api/v3/companies` (search by name, place, business
  ID, company form, main line of business, registration dates, postcode; 100 results a page);
  **`.../v3/all_companies`** - "Hae kaikki kaupparekisterissä olevat ja vireillä olevat yritykset JSON
  tiedostona (päivitetään kerran päivässä)"; `.../v3/description` and `.../v3/post_codes` (code lists).
- Holds, per company: `businessId` (Y-tunnus, with its registration date), `euId`, `names` (current and former,
  with dates), `mainBusinessLine` (activity code and descriptions), **`website`** ("Yrityksen verkkosivut": url,
  registration date, source), `companyForms`, `companySituations` (restructuring, liquidation, bankruptcy),
  `registeredEntries` (the registers the company is in, e.g. VAT), `addresses`, `tradeRegisterStatus`, `status`,
  `registrationDate`, `endDate`, `lastModified`. Against the eight minimum attributes: all are there - name,
  status, registration date, registered address, legal form, registration number, the Member State (in `euId`,
  "FIFPRO.<number>") and the activity code (main line only). Beyond them: **the website, where registered.**
  Not in it: "Et saa tietoja yksityisistä elinkeinonharjoittajista (toiminimiyrittäjistä) etkä yritysten
  sähköpostiosoitteita ja puhelinnumeroja" (no sole traders, no e-mail addresses, no telephone numbers); no
  number of employees.
- Access: API and bulk file.
- Registration or key: none (both requests below were answered without one).
- Cost: free: "PRH:n avoin data -palvelusta saatavat tiedot ovat digitaalisessa muodossa ja maksuttomia."
- Licence or terms (exact wording, with URL): "Mainitse alkuperäinen lähde. Tietojen pohjalta tarjottavissa
  palveluissa ei saa käyttää PRH:n tai YTJ:n logoa tai muuten sekaannuttaa palvelua ulkoasullaan PRH:n
  palveluihin. Tiedot ovat vapaasti käytettävissä Creative Commonsin Nimeä 4.0 Kansainvälinen -lisenssin
  ehtojen mukaisesti." (https://avoindata.prh.fi/fi/info/swagger-ui); the schema names the licence "Creative
  Commons Nimeä 4.0" with https://creativecommons.org/licenses/by/4.0/.
- Usable for own job search: yes - free, no key, CC BY 4.0, bulk file and API.
- High-value dataset: not found as one. The query of data.europa.eu for the category "Companies and company
  ownership" in the six countries of this zone returned no Finnish record. The service has what the rule asks
  (API and bulk download, CC BY 4.0); whether PRH declares it under Regulation (EU) 2023/138 was not established.
- Volume: the bulk file is 98 520 946 bytes zipped (`all_companies_20261127.zip`); the number of companies was
  not read. Only companies "kaupparekisteriin merkityistä ja vireillä olevista" (in the Trade Register or
  pending).
- Update cycle: "Tiedot päivitetään kerran vuorokaudessa" (once a day); the file was last modified 2026-11-27
  05:25 GMT.
- Seen on 2026-11-28: GET of the schema -> 200, text/plain, 24 436 bytes; GET
  `.../v3/companies?businessId=0112038-9` -> 200, application/json, 5 156 bytes, one company (Nokia Oyj) with
  `"website": {"url": "www.nokia.com", "registrationDate": "2019-07-01", "source": "0"}`, main line 70100, form
  "Public limited company", two addresses; HEAD `.../v3/all_companies` -> 200, application/zip,
  `content-length: 98520946` (not downloaded); GET of the two Finnish pages -> 200, 11 361 and 16 451 bytes.
- Caveats: the schema lists an HTTP 429 answer for every operation; the limit itself is not stated in what was
  read. PRH also runs two more open interfaces on the same site: registered notices (from 7.11.2014) and digital
  financial statements (iXBRL only, "noin 5 prosenttia" of all statements).

### Applicant-tracking vendors seen in the country

| Vendor | Local or international | Public feed for an employer's board (format, key?) | Documentation URL | Basis for "used here" |
|---|---|---|---|---|
| TalentAdore | Not stated on the page read | RSS and JSON; no key mentioned. The employer builds the feed address in the product ("RSS feed" button on the Positions page; filters by external or internal positions, language, tags; contents from heading only to the complete advert): "To get the same information from a JSON-feed, simply replace the "/rss" with "/json" in the URL link of the RSS feed." So the address is the employer's own and not predictable. Terms not read | https://help.talentadore.com/en/articles/272352-how-does-rss-and-json-feed-builder-work (dated October 28, 2026) | The vendor's own help centre is offered in English, Finnish and Swedish, and the article's example is a company with "English and Finnish versions of career pages". No customer list was opened |

Not rows, because no page of the vendor was opened for Finland: Grade Solutions Oy, the operator behind
Kuntarekry and Valtiolle.fi (this file's check; their adverts carry schema.org JobPosting data); Teamtailor
(its RSS feed is in this study's Sweden and EU-wide files; its support centre is offered in Finnish). One web
search for documentation of Laura and Sympa found nothing.

### Links to employers' own pages
- **The YTJ open data carry each company's registered website** (above): a free bulk list of employers'
  websites, though not of their careers pages.
- The City of Vantaa's API (in this file) gives a link to each advert in the city's own recruitment system.
- Job Market Finland's retrieval interface: whether a posting carries the employer's own application address
  was not examined (a key is needed, and the technical page was not re-opened).
- No open vacancy dataset with an external-link field was found for Finland.

### Employer directories
- Teknologiateollisuus (Technology Industries of Finland), member list
  https://teknologiateollisuus.fi/wp-content/uploads/2024/09/Teknologiateollisuuden-jasenyritykset-16.9.2024.pdf :
  a PDF of 84 pages with two columns, "Yritys" and "Kotipaikka" (company and domicile; branch offices listed
  too). No websites, no business IDs. Dated 16.9.2024. GET -> 200, application/pdf, 1 684 264 bytes. No terms
  in the file.
- TIVIA (the ICT professionals' association), https://tivia.fi/yritysjasenet : partner and community members
  with a short text and a link to each member's website - 222 outside hosts in the HTML received (GET -> 200,
  text/html, 102 647 bytes). No terms on the page; robots.txt not requested.
- The Hub (thehub.io), the Nordic startup job board named in this study's Denmark file, also covers Finland;
  not examined for Finland.

### Archives of past adverts
- Finnish Social Science Data Archive (Tietoarkisto, FSD), "Julkiseen työnvälitykseen ilmoitettujen avointen
  työpaikkojen rekisteriaineisto 2023" (FSD3894; metadata
  https://services.fsd.tuni.fi/catalogue/FSD3894/DDI/FSD3894_fin.xml, GET -> 200, application/xml, 53 943
  bytes). Author: the Ministry of Economic Affairs and Employment. Unit: the job advert ("Työpaikkailmoitus");
  487 587 records, 41 variables, the whole year's register. Fields: employment office, municipality of the
  workplace, **occupation** ("Työpaikan ammatti"), the employer's industry, education required, working time,
  duration, staff size, the employer's sector, type of post, application deadline, start date, opening and
  closing dates, whether filled, number of posts, and computed durations. **No employer name and no business
  ID** - employers appear only by industry, sector and size, so companies cannot be picked out. Access:
  "Aineisto on käytettävissä (B) tutkimukseen, opetukseen ja opiskeluun" (for research, teaching and study) -
  not for a job search. Sister datasets exist for other years (2006, 2008, 2009, 2014, 2016, 2019 and 2022
  appeared in search results; not opened).
- Job Market Finland keeps no public archive, and its interface terms forbid one: "removed job postings cannot
  be stored so that they can still be retrieved" (this file's Sources).
- No free archive of past Finnish adverts that names the employer was found.

## Paid products

Added 2026-11-28 in a later pass; not covered by the first check of this file.

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| "YTJ-tietoaineiston massaluovutus" (bulk delivery of the YTJ data), PRH | The YTJ data in bulk for contract customers; content not described on the page ("Palveluiden kuvaukset, sopimusehdot ja hinnastot voi pyytää sähköpostitse tietopalvelut@prh.fi") | Without VAT: "1 500,00 /liittymismaksu" (joining fee) and "5 200,00/ vuosimaksu" (yearly, invoiced in four parts); with VAT 25,5 %: "1 882,50/ liittymismaksu" and "6 256,00/vuosimaksu" as printed (the page's own net and VAT columns, 5 200,00 + 1 326,00, add up to 6 526,00). Page "Viimeksi päivitetty 04.09.2026" | Contract customers of PRH | https://www.prh.fi/fi/hinnastot/kaupparekisterin-hinnastot/p_18.html |
| "YTJ-rajapintahaut" (YTJ interface searches), PRH | Searches of YTJ data through a technical interface | "1 500,00/ liittymismaksu" without VAT, "1 882,50/ liittymismaksu" with VAT; no per-search price is printed. Same page and date | Contract customers | Same page |
| "Kaupparekisterin rajapintapalvelu" (Trade Register interface service), PRH | Trade Register data per query through an interface | "1 500,00 /liittymismaksu" and "0,00 - 10,00/ kysely" without VAT; "1 882,50" and "0,00 - 12,55/kysely" with VAT. Same page and date | Contract customers | Same page |
| "Kaupparekisterin muutostietopalvelu" (change-data service), PRH | A continuous feed of changes in the Trade Register | "1 500,00 /liittymismaksu" and "15 000,00/3 kk" without VAT; "1 882,50" and "18 825,00/3 kk" with VAT. Same page and date | Contract customers | Same page |
| Vainu (the page gives addresses in Helsinki and Stockholm) | A Nordic company database: "Every licence includes one country database, one to two seats and triggers"; the Basic data package, in every licence, has "basic company data, characteristics, website and technologies, and contacts"; delivery in its own interface, or "over API, MCP and CLI" | "Reach from 250 € per month", "Data Sync from 417 € per month", "Discover from 583 € per month", each "Billed annually"; "Enterprise Custom"; data packages "Premium +83 € per month", "Full +167 € per month"; "Monthly prices on an annual licence, excluding VAT." Page read 2026-11-28 | Through a sales call: "Book a demo ... We confirm your price on the call" | https://www.vainu.com/pricing |

The same PRH page prices paper and certified documents (a Trade Register extract ordered as a document "15,00",
a translated extract "40,00") and says what is free: "Sähköisen kaupparekisteriotteen voi ladata maksutta
Virre-tietopalvelusta" and "Voit hakea maksutta PRH:n avoin data -palvelun rajapinnasta perustietoja".

Checked and nothing sold: (2) KEHA sells no feed - the retrieval interface is free under its terms (this file's
Sources). (3) Duunitori: one web search found no official data, feed or API product for reading adverts; its
site was not requested (robots.txt shuts out unnamed agents). Third-party scrapers of duunitori.fi are sold on
apify.com (search results; not offers of the source). Leads not opened: Statistics Finland's price list for
extracts from its Business Register (`https://stat.fi/fi/palvelut/tilaa-tilastotietoja/tietopoiminnat-yritysrekisterista/hinnasto`)
and ytj.fi's list of other providers of YTJ data (`https://ytj.fi/index/avoindata/muut-palveluntarjoajat.html`,
which a search summary says names Alma Media, Dun & Bradstreet, Fonecta, Intrum, Suomen Asiakastieto and Vainu
Finland). Cross-border data vendors are in the EU-wide file.

Gaps of this pass: the number of companies in the bulk file and its record layout (not downloaded); the 429
limit of the open API; whether the paid YTJ bulk delivery carries e-mail addresses and telephone numbers (the
description is sent on request only); TalentAdore's terms and head office; documentation of other Finnish
recruitment systems; the other years of the FSD dataset.
