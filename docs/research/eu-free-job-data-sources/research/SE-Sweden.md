# Sweden (SE) - free online job data sources: research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (one capped GET per URL), the Claude Code
WebFetch tool with its own default client, and web search. No account, key or login was used.

## Takeaway

Sweden is the open case. Arbetsförmedlingen publishes every advert of its job bank Platsbanken as open data
under Creative Commons CC0: the JobSearch API (43 770 adverts, 72 745 positions today), the JobStream API of
changes, yearly bulk files of every advert since 2006 (more than 7 million), and a historical-ads API. All
answered without a key or registration. A further CC0 service, JobAd Links, lists adverts found on other Swedish
job sites (45 444 today) with a short text and a link back. Statistics Sweden's vacancy tables are CC0 too, and
several municipalities publish their vacancies as RSS on the national data portal. What is missing is small:
full texts of adverts that exist only on commercial boards, and rate limits, which are not stated on the pages
read.

## Sources

### Arbetsförmedlingen - Platsbanken adverts: JobSearch API
- Publisher: Arbetsförmedlingen (Swedish Public Employment Service); its open-data work was branded JobTech.
- Documentation: dataset page https://data.arbetsformedlingen.se/dataset/job-ads/ ; overview
  https://arbetsformedlingen.se/om-webbplatsen/oppna-data ; code and examples https://gitlab.com/arbetsformedlingen
- Data or endpoint: `https://jobsearch.api.jobtechdev.se/search` (Swagger at the host root).
- Holds: per advert - id, headline, description (text), employer (name and more), workplace_address
  (municipality, region, country), occupation, occupation_group, occupation_field (taxonomy concept ids and
  labels), employment_type, duration, working_hours_type, scope_of_work, salary_type, salary_description,
  number_of_vacancies, publication_date, last_publication_date, application_deadline, application_details,
  must_have and nice_to_have (skills, languages), driving_license, experience_required, webpage_url,
  source_type, removed and removed_date, logo_url.
- Access: API (JSON); free-text and structured search.
- Registration or key: none. The call below was answered with no key; the dataset page lists access as "Publik".
- Cost: free.
- Licence or terms (exact wording, with URL): "Licens: Creative Commons CC0"
  (https://data.arbetsformedlingen.se/dataset/job-ads/); the record on data.europa.eu carries
  http://creativecommons.org/publicdomain/zero/1.0/ for this distribution.
- Volume: `"total": {"value": 43770}`, `"positions": 72745` on 2026-11-28.
- Update cycle: live.
- Seen on 2026-11-28: GET https://jobsearch.api.jobtechdev.se/search?limit=1 -> 200, application/json, 9 583
  bytes, one advert (published 2026-11-27, description 2 558 characters, link to
  arbetsformedlingen.se/platsbanken/annonser/<id>).
- Caveats: rate limits are not stated on the pages read. The APIs still live on jobtechdev.se hosts while the
  catalogue has moved to data.arbetsformedlingen.se; host names may change.

### Arbetsförmedlingen - JobStream API
- Publisher: Arbetsförmedlingen.
- Documentation: https://data.arbetsformedlingen.se/dataset/job-ads/ (section "Datatjänst JobStream").
- Data or endpoint: `https://jobstream.api.jobtechdev.se/v2/stream?updated-after=<timestamp>` (changes) and a
  snapshot of all current adverts on the same host (not requested: large).
- Holds: all adverts currently published on Platsbanken and their changes in near real time - publications,
  removals, text updates - filterable by occupation or place (per the dataset page).
- Access: API (JSON).
- Registration or key: none (answered without one).
- Cost: free.
- Licence or terms (exact wording, with URL): "Licens: Creative Commons CC0" (same page).
- Volume: the whole live stock (see JobSearch).
- Update cycle: real time.
- Seen on 2026-11-28: GET .../v2/stream?updated-after=<three minutes earlier> -> 200, application/json, 2
  bytes (`[]`: no change in that window).
- Caveats: the snapshot endpoint and the fields of a stream record were not examined.

### Arbetsförmedlingen - historical adverts (bulk files and API)
- Publisher: Arbetsförmedlingen.
- Documentation: https://data.jobtechdev.se/annonser/historiska/README.txt ->
  https://gitlab.com/arbetsformedlingen/job-ads/getting-started-code-examples/historical-ads-info
- Data or endpoint: file area https://data.jobtechdev.se/annonser/historiska/index.html (also listed as
  https://data.arbetsformedlingen.se/annonser/historiska/index.html); API https://historical.api.jobtechdev.se
- Holds: "Datamängden Historiska platsannonser innehåller fler än 7 miljoner annonser som publicerats på
  Arbetsförmedlingens Platsbanken sedan 2006. Datamängden uppdateras kontinuerligt." One zipped JSON-lines
  file per year 2006-2025 and per quarter for 2026 (2026-Q1, Q2, Q3), plus a folder `berikade` of enriched
  files and a folder `jobad_links`. The API holds adverts from 2016 on, each findable once it has left
  Platsbanken, with enriched skills and remote-work information (per the dataset page).
- Access: bulk download; API.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): "Licens: Creative Commons CC0"
  (https://data.arbetsformedlingen.se/dataset/job-ads/).
- Volume: files from 105 620 693 bytes (2006) to 1 488 544 519 bytes (2022); 2025 is 817 792 226 bytes; the
  2026 quarters are 176-219 MB each.
- Update cycle: "uppdateras kontinuerligt"; in practice a file per closed quarter.
- Seen on 2026-11-28: GET of the index -> 200, text/html, 17 639 bytes; GET README.txt -> 200, 242 bytes. No
  data file was downloaded.
- Caveats: the files are large (0.1 to 1.5 GB each); the historical API was not called.

### Arbetsförmedlingen - JobAd Links (adverts on other job sites)
- Publisher: Arbetsförmedlingen.
- Documentation: https://data.arbetsformedlingen.se/dataset/job-ads/ (section "Datatjänst JobAd Links").
- Data or endpoint: `https://links.api.jobtechdev.se/joblinks` ; files
  https://data.arbetsformedlingen.se/annonser/jobtechlinks/index.html (not requested).
- Holds: id, headline, brief (a short text, 206 characters in the record seen), employer name,
  workplace_addresses (municipality, region, country with concept ids), occupation_group, occupation_field,
  publication_date, and source_links (label and URL of the advert on the site it comes from; the record seen
  pointed to offentligajobb.se). No full description.
- Access: API (JSON) and files.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): "Licens: Creative Commons CC0" (same page).
- Volume: `"total": {"value": 45444}` on 2026-11-28.
- Update cycle: not stated.
- Seen on 2026-11-28: GET https://links.api.jobtechdev.se/joblinks?limit=1 -> 200, application/json, 1 129
  bytes, one record.
- Caveats: which sites are covered, and on what agreement with them, is not on the pages read. The full text
  stays on the source site, whose own terms apply to reading it.

### Municipal vacancy feeds on the national data portal
- Publisher: individual municipalities, e.g. Linköping, Vingåker, Tidaholm.
- Documentation: the records on https://www.dataportal.se (harvested to data.europa.eu, catalogue "oppnadata"),
  e.g. https://data.europa.eu/data/datasets/https-linkoping-entryscape-net-store-1-resource-12
- Data or endpoint: for Linköping an RSS/XML feed of its recruitment system:
  `https://site106.reachmee.com/Public/rssfeed/external.ashx?id=10&InstallationID=I017&CustomerName=linkoping&lang=SE`
- Holds: the municipality's own vacancies ("alla lediga tjänster inom Linköpings kommun"), updated as posts are
  advertised.
- Access: RSS/XML feed.
- Registration or key: none stated.
- Cost: free.
- Licence or terms (exact wording, with URL): Linköping and Tidaholm: "Creative Commons Attribution 4.0
  International"; Vingåker: no licence in the record.
- Volume: one employer each.
- Update cycle: continuous.
- Seen on 2026-11-28: the catalogue records only (one data.europa.eu search); the feeds themselves were not
  requested (reachmee.com is a recruitment-system vendor host).
- Caveats: only three municipalities turned up in the one search made; the same adverts are normally in
  Platsbanken too.

### Commercial boards
- JobbSafari (jobbsafari.se; per a press release seen in search results, now under Duunitori Group, with
  Jobbland merged into it): https://jobbsafari.se/robots.txt -> 200, 288 bytes: "User-agent: * Allow: /
  Disallow: /api Disallow: /monitoring Disallow: /lediga-jobb*yrke=* Disallow: /lediga-jobb*ort=* Disallow:
  /lediga-jobb*kategori=* Disallow: /lediga-jobb*foretag=*", sitemap https://jobbsafari.se/sitemap.xml. No
  official read API or feed found; terms not read.
- Ledigajobb.se: https://ledigajobb.se/robots.txt -> 200, 116 bytes: "User-Agent: * Disallow: /sok?*
  Disallow: /jobb-red/* Disallow: /cdn-cgi/", sitemap https://ledigajobb.se/sitemap.xml. No official read API
  or feed found; terms not read.
- Blocket Jobb: `jobb.blocket.se` does not resolve (curl: "Could not resolve host"). A Finnish-language source
  seen in search results says Schibsted announced that Jobbsafari and Blocket Jobb would close on 16 December
  2024 and that Jobbsafari continues under Duunitori Group. Treated as closed; not confirmed on a Blocket page.
- Indeed, LinkedIn, StepStone: not checked (EU-wide layer).

### Statistics Sweden - job openings and vacancies
- Publisher: Statistikmyndigheten SCB.
- Documentation: terms https://www.scb.se/about-website (not fetched; named in a search summary as stating
  CC BY 4.0 for the site, while the table records carry CC0 - see Caveats).
- Data or endpoint: PxWeb API `https://api.scb.se/OV0104/v1/doris/en/ssd/AM/AM0701/` with the folders AM0701A
  "Job openings and vacancies", AM0701B "Recruitment and vacancy rate", AM0701C "Recruitment time", AM0701D
  "Old tables, not updated". Tables on the data portal include TAB6400 (whole economy by sector, quarters
  2024K2-2026K2), TAB6403 (business sector by industry SNI 2007), TAB6402 (by number of employees), TAB6424 (by
  region and sector).
- Holds: quarterly numbers of job openings and vacancies from an employer survey.
- Access: API (GET for lists and metadata, POST for data), JSON.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): the table records on data.europa.eu (e.g.
  https://data.europa.eu/data/datasets/https-statistikdatabasen-scb-se-dataset-tab6400) carry
  http://creativecommons.org/publicdomain/zero/1.0/.
- Volume: about ten current tables.
- Update cycle: quarterly (TAB6400 modified 2026-08-28).
- Seen on 2026-11-28: GET of the AM0701 folder -> 200, application/json, 246 bytes.
- Caveats: the series was rebuilt in 2024 (old tables end 2024K1, new ones start 2024K2). A search summary says
  scb.se's own terms page names CC BY 4.0; the catalogue says CC0; the terms page was not read to settle it.

### EURES
- Arbetsförmedlingen's employer pages say an advert published in Platsbanken shows up automatically on the
  EURES portal (search summary of https://arbetsformedlingen.se/for-arbetsgivare/rekrytera/rekrytera-i-europa ;
  the page itself was not fetched).

## Not free or not allowed

- Nothing of the public employment service's vacancy data is paid or closed. Partner APIs exist only for
  writing: the "Direct Transferred Job Posting API" lets recruitment systems publish adverts to Platsbanken and
  needs registration with Arbetsförmedlingen.
- JobbSafari disallows `/api` and filtered listing URLs to robots; Ledigajobb.se disallows its search URLs.
  Their terms of use were not read.

## Gaps

- Rate limits and fair-use rules of the JobTech APIs: not stated on the pages read; the service pages under
  data.arbetsformedlingen.se/dataservice/ were not fetched.
- https://arbetsformedlingen.se/robots.txt answered 301 to a download URL and was not followed.
- A portal of central-government vacancies with a feed (Arbetsgivarverket) and the private offentligajobb.se:
  not checked.
- Terms of use of JobbSafari and Ledigajobb.se: not read. Blocket Jobb's closure: from a third party only.
- Which sites JobAd Links covers: not established.
- SCB's licence wording on its own terms page: not read.
- Arbetsförmedlingen's own statistics (monthly vacancy counts): not looked for.

## Through the employers

Added 2026-11-28 in a later pass; not covered by the first check of this file.

Client for this pass: curl 8.14.1 with its default User-Agent, one capped GET or HEAD per URL, one at a time,
and web search for leads. No account, key or login. Terms, price lists and documentation were read whole: SCB's
pages and Bolagsverket's catalogue records in Swedish; the vendors' documentation and Roaring's price page in
their English versions.

### Business register
- Publisher: Bolagsverket (Swedish Companies Registration Office) together with Statistikmyndigheten SCB
  (Statistics Sweden), which keeps the general business register (allmänna företagsregistret).
- Documentation: Bolagsverket's page
  https://bolagsverket.se/apierochoppnadata/hamtaforetagsinformation/vardefulladatamangder.5294.html could not
  be read (see Seen). Read instead: Bolagsverket's own catalogue records
  https://metadata.bolagsverket.se/store/2/metadata/76 (dataset), `.../metadata/77` and `.../metadata/79`
  (distributions); SCB's pages
  https://www.scb.se/vara-tjanster/bestall-data-och-statistik/foretagsregistret/vardefulla-datamangder--grundlaggande-foretagsinformation/ ,
  https://www.scb.se/vara-tjanster/bestall-data-och-statistik/foretagsregistret/avgiftsfria-uppgifter-i-foretagsregistret/
  and the record description https://www.scb.se/contentassets/8a8eb5c3d45f461ea93482f8e8d4de4f/postbeskrivning-je.pdf .
- Data or endpoint: three free routes.
  1. Bulk files, no key: `https://vardefulla-datamangder.bolagsverket.se/bolagsverket/bolagsverket_bulkfil.zip`
     and `https://vardefulla-datamangder.bolagsverket.se/scb/scb_bulkfil.zip`.
  2. The joint API for the high-value datasets, described on Bolagsverket's page (not read). Community
     descriptions seen in a search summary say it takes OAuth2 client credentials issued through Bolagsverket's
     API portal; not confirmed on a publisher's page.
  3. SCB's own "API:et för SCB:s allmänna företagsregister" (specification at `https://apiafr.scb.se/scalar/`,
     not opened), with an API key.
- Holds:
  - Bolagsverket's bulk file (one semicolon-separated text file; header read from the first 64 kB):
    `organisationsidentitet; namnskyddslopnummer; registreringsland; organisationsnamn; organisationsform;
    avregistreringsdatum; avregistreringsorsak; pagandeAvvecklingsEllerOmstruktureringsforfarande;
    registreringsdatum; verksamhetsbeskrivning; postadress`. Deregistered organisations are included, with date
    and reason.
  - SCB's bulk file (one tab-separated text file, not UTF-8): `PeOrgNr, Namn, Foretagsnamn, COAdress,
    Gatuadress, PostNr, PostOrt, JurForm, FtgStat, JEStat, Ng1` to `Ng5` (activity codes), `RegDatKtid,
    Reklamsparrtyp`, and a marker column for each.
  - Against the eight minimum attributes, the two files together: name, status (deregistration, ongoing
    winding-up; SCB's status codes), registration date, postal address, legal form, registration number, the
    country (`registreringsland`), and the activity both as text (`verksamhetsbeskrivning`) and as codes
    (`Ng1`-`Ng5`). **No website, e-mail or telephone in either file.**
  - SCB's own API, per its record description ("Företag (JE) Full"): all of the above and **`Tel`
    ("Telefonnummer"), `Epost` ("Epostadress")**, `AnstKl` (size class by number of employees), `OmsKl`
    (turnover class), `AEAnt` (number of workplaces), `Sektor`, `StartDat`, `SlutDat`, `RegDat`, the statuses
    for VAT, F-tax, employer and Bolagsverket, `Naringsgrenar` (activity codes with rank and share), and three
    advertising blocks (`Reklamsparrtyp`, `TelefonSparrTyp`, `EpostsparrTyp`). No website field. Workplaces
    (arbetsställen) have a record description of their own (not opened).
- Access: bulk files; two APIs. SCB's API: "Maximalt 5 000 rader kan hämtas hem vid varje anrop, möjlighet till
  paginering finns", at most "5 anrop per sekund" per key; current data only, no history, no change feed.
- Registration or key: none for the two bulk files (answered without one). SCB's API: "För att få tillgång
  till det nya API:et behöver du registrera dig i Registreringsportalen, godkänna användarvillkoren och ansöka
  om en API-nyckel"; "Auktorisation sker via API-nyckel som erhålls från SCB. Den erhållna API-nyckeln är
  kopplad till dig som specifik användare ... och får inte delas med någon annan." Not applied for.
- Cost: free. Bolagsverket's record: "Datamängden är avgiftsfri och distribueras både via API och
  nedladdningsbara filer." SCB: the change to the ordinance "trädde i kraft den 26 juni 2025 och innebär att
  SCB inte längre ska ta ut avgifter för uppgifter ur företagsregistret".
- Licence or terms (exact wording, with URL): not found. Bolagsverket's dataset and distribution records carry
  access rights "PUBLIC" and no licence; the page that would state it was not readable. SCB's API "tillhandahålls
  i befintligt skick"; its terms of use are accepted at registration and were not read.
- Usable for own job search: yes for the bulk files (free, no key, published as a high-value dataset); yes for
  SCB's API once a key is issued. The licence wording itself was not read.
- High-value dataset: yes. Bolagsverket's record "Värdefulla datamängder om organisationer" (issued 2025-02-03)
  names Regulation (EU) 2023/138 and the categories "Basic company information: key attributes" and "Company
  documents and accounts"; it is on data.europa.eu (catalogue "oppnadata") with four distributions: the two
  bulk files, the API, and digitally filed annual reports
  (`https://vardefulla-datamangder.bolagsverket.se/arsredovisningar/`). SCB lists the content: organisation
  name, form, advertising block, deregistration and its reason, ongoing winding-up or restructuring, active
  organisation (F-tax, VAT, employer registration), legal form, postal address, registration date, SNI codes,
  business description, identity number, digitally filed annual reports.
- Volume: `bolagsverket_bulkfil.zip` 252 134 794 bytes; `scb_bulkfil.zip` 71 211 009 bytes (one file of
  260 832 604 bytes inside). Row counts not read.
- Update cycle: both files last modified Monday 2026-11-23 (the cycle is not stated in what was read). SCB's
  API "uppdateras varje natt, förutom natten mellan lördag och söndag", most variables weekly.
- Seen on 2026-11-28: HEAD of both bulk files -> 200, application/zip, sizes as above, no key; GET of bytes
  0-65535 of each -> 206, enough to read the header line. GET of the three catalogue records -> 200,
  application/rdf+xml. GET of SCB's three pages -> 200 (33 577, 29 752 and 36 489 bytes) and of the record
  description -> 200, application/pdf, 102 501 bytes. **Refused:** GET of Bolagsverket's page -> 200 with a
  CAPTCHA page ("This question is for testing whether you are a human visitor ... What code is in the image?");
  the host bolagsverket.se was dropped.
- Caveats: the registers include sole traders, and the files carry c/o names and addresses of persons:
  personal data. SCB's page speaks of a "new" API with keys replacing certificates and says existing users are
  not moved over; a search summary dates its launch to September 2026. The API portal and key procedure for
  the joint high-value API were not confirmed.

### Applicant-tracking vendors seen in the country

| Vendor | Local or international | Public feed for an employer's board (format, key?) | Documentation URL | Basis for "used here" |
|---|---|---|---|---|
| Teamtailor | Local: "Teamtailor AB, Östgötagatan 16, 116 25 Stockholm, Sweden. Registered with the Swedish Companies Registration Office 556936-6668" (its site's footer) | RSS, no key: "Go to the main jobs page of your careers site and add ".rss""; "all of the data is publicly available"; the first 100 jobs, more with `offset` and `per_page`. Fields: title, description, publication date, URL, remote status, locations, department, role, division | https://support.teamtailor.com/en/articles/11171756-rss-feed-how-to-guide ("Updated over 3 weeks ago") | A Swedish company whose site is offered in Swedish, Danish, Finnish and Norwegian (site footer). No customer list was opened (a guessed address answered 404) |
| Jobylon | Local, by its own documentation (the sample record speaks of "Sweden's hottest entrepreneurs" and a Stockholm office) | XML, or JSON with `?format=json`, at `/feeds/<hash>/`; no key, but the address is not predictable: "Our customer support can set up feeds on request. Once configured, you will receive a URL for the specific feed." Fields include company name and website, contact, title, description, skills, function, employment type, dates, locations | https://developer.jobylon.com/feed-api | The documentation's sample record: "we work with nearly 1000 employers from more than 80 countries worldwide, including ... 7-Eleven, Schibsted, Scandic Hotels, Vaimo, Bonnier" (undated text inside an example) |
| Visma Recruit | International (Visma); help centre in English, Norwegian and Swedish | XML, on order: "You get in touch with your Customer Success Manager"; the link carries a group identifier (`https://recruit.visma.com/External/Feeds/AssignmentList.ashx?guidGroup=<guid>`), detail per advert through `AssignmentItem` with `guidAssignment`. No key beyond the identifier; not predictable | https://help.recruit.visma.com/en/articles/208330-xml-feed (July 2, 2026) | The vendor's help centre is offered in Swedish. No customer list was opened |

Not a row: ReachMee - Linköping's municipal feed in this file is served from `site106.reachmee.com`, but no
page of the vendor was found by one search or opened. Varbi: likewise not found.

### Links to employers' own pages
- Platsbanken's open data carry them: a JobSearch record has `application_details.url`, `employer.url` and
  `webpage_url` (this file's check, claim 4); the historical API has the same fields.
- JobAd Links (in this file) gives `source_links`: the address of the advert on the site it was found on.
- TechSverige's member list (below) carries each member's organisation number and domain.

### Employer directories
- TechSverige (the tech sector's industry and employers' organisation),
  https://techsverige.se/om-oss-2/vara-medlemmar/ : "Nedan listas våra medlemmar." The page is filled by
  script; its template shows three fields per member - `member.name`, `member.orgnr` and `member.domain` - and a
  cap on hits per search. GET -> 200, text/html, 111 498 bytes; the address the list is loaded from was not
  looked for or requested. A search summary of its "about" page says about 1 400 member companies. Terms and
  robots.txt not read.
- The Hub (thehub.io) and Vainu's database also cover Sweden; see this study's Denmark and Finland files.

### Archives of past adverts
- Arbetsförmedlingen's historical adverts are described in this file (bulk files per year from 2006, the
  historical API, CC0). Added here, from one record of the API and the publisher's README:
  - **The employer is named, with its registration number**: `employer` holds `name`, `organization_number`,
    `workplace`, `url`, `email`, `phone_number` (name, number and workplace were filled in the record seen).
  - Occupation: `occupation`, `occupation_group`, `occupation_field`, each with a taxonomy concept id, a label
    and a legacy id (in the record seen: "Truckförare" in "Transport, distribution, lager"). Skills:
    `must_have` and `nice_to_have`, each with `skills`, `languages`, `work_experiences`, `education`,
    `education_level` (empty in the record seen).
  - Place and dates: `workplace_address` (municipality, region, country with codes, street, postcode,
    coordinates); `publication_date`, `last_publication_date`, `removed`, `removed_date`.
  - Size and freshness: 7 842 069 adverts (15 927 165 positions); the newest record was removed from
    Platsbanken on 2026-11-27, so the archive runs to yesterday.
  - README (https://gitlab.com/arbetsformedlingen/job-ads/getting-started-code-examples/historical-ads-info):
    "Ads are licensed with CC0"; "There are duplicates in the files. Ads have been republished and in those
    cases the id will be found in multiple ads. The id the ad had when it was published is found in
    `original_id`"; "Missing fields (e.g. no 'description') in some ads from the early years"; "Do you want a
    lot of ads? Use the files". Its statement of coverage ("Currently the years 2016-2023 (april 30) are
    included") is older than the data.
  - Seen on 2026-11-28: GET `https://historical.api.jobtechdev.se/search?limit=1` -> 200, application/json,
    4 956 bytes, no key; GET of the README -> 200, 2 385 bytes. No file was downloaded.
  - Not established: whether the yearly files for 2006-2015 carry the organisation number too (the API starts
    in 2016).
- The folder `jobad_links` beside the yearly files holds past JobAd Links records; a live record carries the
  employer's name only, no number (this file's Sources).

## Paid products

Added 2026-11-28 in a later pass; not covered by the first check of this file.

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| Extracts from the general business register, "Enskilda uttag samt kompletteringar" (SCB) | A made-to-order extract of companies or workplaces by municipality, size, turnover, activity code, ownership; or the buyer's own list completed by organisation number. The free API gives the same register without the processing | "Del av registret, <5 000 poster 1 000 kronor"; "Del av registret, <25 000 poster 5000 kronor"; "Del av registret, 25 000 – 500 000 poster 10 000 kronor"; "Hela registret (motsvarighet till Bulk), >500 000 poster 75 000 kronor"; "Ytterligare kostnader kan tillkomma för extra bearbetningar." Page read 2026-11-28; it prints no date | By order to scbforetag@scb.se; no restriction stated | https://www.scb.se/vara-tjanster/bestall-data-och-statistik/foretagsregistret/foretagsregistrets-tjanster/ |
| "Aviseringar om förändringar" (SCB) | A full extract of a chosen population, then change files weekly, monthly or quarterly (new registrations, address changes, employee numbers) - what the free API lacks | "Pris för 12 mån, grunduttag samt aviseringar": "Startkostnad 3 000 kronor"; "Hela registret 100 000 kronor"; "<5 000 poster 3 000 kronor"; "<25 000 poster 10 000 kronor"; "<100 000 poster 25 000 kronor". Same page | As above | Same page |
| "Prenumerera på nytillkomna företag" (SCB) | New companies or workplaces in a chosen activity or area, monthly or quarterly, by agreement | "Startavgift 1 000 kronor"; "<500 poster 500 kronor"; "<2 000 poster 1000 kronor"; ">2 000 poster 1500 kronor". Same page | As above | Same page |
| Roaring (Roaring Group AB) | "Integrate with 65+ APIs and webhooks for access to information on companies and individuals"; whether websites or contact data are among them is not on the page | "Sandbox 0 SEK/MONTH"; "From 1495 SEK/MONTH" with "Transaction based pricing – pay only for the data you consume" and a "Flexible one month rolling agreement"; "Tailored Custom SEK/MONTH". Page read 2026-11-28 | Companies: the contact form asks for a company ("No company? Please contact us via chat instead"); "Access to API keys directly after signing up" | https://roaring.io/en/pricing |
| Bolagsverket's own paid information services | Not read | Not read: bolagsverket.se answered with a CAPTCHA page | Not read | https://bolagsverket.se (not readable today) |

Also on SCB's page: tables to order ("1 500 kronor" for one variable, "1 000 kronor/variabel" beyond) and the
regional service NÄRA ("15 000 kronor" or "5 000 kronor" for 12 months, by size of municipality). Vainu, priced
in this study's Finland file, sells a Swedish database too (office in Stockholm).

Checked and nothing sold: (2) Arbetsförmedlingen sells nothing - all its advert data are CC0 (this file). (3)
No official data product of a Swedish commercial job board was looked for beyond this file's Sources; the
largest stock of adverts is Platsbanken's own, which is free. Cross-border data vendors are in the EU-wide file.

Gaps of this pass: Bolagsverket's page - licence wording, the API's key procedure, update cycle, its paid
services; SCB's API terms of use and how quickly a key is issued; the record description for workplaces; row
counts of the bulk files; ReachMee's and Varbi's documentation; the address behind TechSverige's member list
and its terms; whether Roaring's data include websites.
