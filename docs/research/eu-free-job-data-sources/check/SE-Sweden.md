# Sweden (SE) - check of the research

The research file's sections on the employer route and paid products were added later; they are checked in "Check of the added sections, 2026-12-12" at the end of this file.

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent, one capped GET or HEAD per URL, one at
a time. No account, key or login. At most three requests per host. No bulk file was downloaded (one HEAD).
Statistics Sweden was not requested: out of purpose. The second table has one verdict per source, as the brief
was simplified during the check.

## Corrections and unverified claims (apply these first)

- CORRECTED: Linköping's feed address in the catalogue record today is
  `https://site106.reachmee.com/Public/rssfeed/external.ashx?id=24&InstallationID=I017&CustomerName=linkoping&lang=SE`
  (`id=24`, not `id=10`).
- ADDITION (claim 25, confirmed): the EURES statement's page has moved: `.../for-arbetsgivare/rekrytera/rekrytera-i-europa` answers
  301 to `.../for-arbetsgivare/kom-igang-med-din-rekrytering/rekrytera-i-europa`. The statement is there.
- ADDITION (claim 10, confirmed; two official figures): the file index says "fler än 7 miljoner annonser"; the dataset page says
  "Datamängden innehåller cirka 6,9 miljoner annonser". The historical API counts 7 842 069 today.
- ADDITION (claim 4, confirmed): a JobSearch record holds more than the research lists, among it `application_contacts`
  and, inside `employer`, `email` and `phone_number` - fields that can carry a contact person's details.
- UNVERIFIED: the overview page https://arbetsformedlingen.se/om-webbplatsen/oppna-data and the GitLab pages -
  not requested (three requests to arbetsformedlingen.se were spent on robots.txt and the EURES page).
- UNVERIFIED: Blocket Jobb's closure on 16 December 2024 - a third-party report; only the dead host name was seen.
- UNVERIFIED: the Statistics Sweden block (PxWeb folders, CC0 against CC BY 4.0) - not requested: statistics.
- UNVERIFIED: the JobStream snapshot endpoint, the JobAd Links file area and the municipal feeds themselves -
  not requested (size, or a vendor host).

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | JobSearch API at `https://jobsearch.api.jobtechdev.se/search` answers without a key or registration | CONFIRMED | GET `...search?limit=1` -> 200, application/json, 9 583 bytes, no credentials sent. The publisher's service page (GET `https://data.arbetsformedlingen.se/dataservice/jobsearch/` -> 200, 6 826 bytes) says "API nyckel eller registrering: Nej" | - |
| 2 | Volume `"total": {"value": 43770}`, `"positions": 72745` | CONFIRMED | Same answer: `total {'value': 43770}`, `positions 72745` | - |
| 3 | One advert published 2026-11-27, description 2 558 characters, link to arbetsformedlingen.se/platsbanken/annonser/<id> | CONFIRMED | `publication_date 2026-11-27T17:04:00`, description text 2 558 characters, `webpage_url https://arbetsformedlingen.se/platsbanken/annonser/31789139` | - |
| 4 | Fields of an advert (id, headline, description, employer, workplace_address, occupation..., application_details, must_have, nice_to_have, webpage_url, source_type, removed, logo_url ...) | CONFIRMED | All named keys present. Also: `access`, `access_to_own_car`, `application_contacts`, `driving_license_required`, `external_id`, `label`, `original_id`, `relevance`, `timestamp`, `workplace_addresses`, `workplace_model`. `application_details` has `email`, `information`, `other`, `reference`, `url`, `via_af`; `employer` has `email`, `name`, `organization_number`, `phone_number`, `url`, `workplace` | Add the fields named here |
| 5 | Swagger at the host root | CONFIRMED | GET `https://jobsearch.api.jobtechdev.se/` -> 200, text/html, 3 811 bytes, title "JobSearch", loads `swagger.json` | - |
| 6 | Licence "Licens: Creative Commons CC0"; access "Publik" (dataset page) | CONFIRMED | GET `https://data.arbetsformedlingen.se/dataset/job-ads/` -> 200, text/html, 23 316 bytes. For JobSearch, the historical API, JobStream, the historical files, JobAd Links and its files: "Licens: Creative Commons CC0 ... Åtkomsträttigheter: Publik"; the page links `http://creativecommons.org/publicdomain/zero/1.0/` | - |
| 7 | JobStream API `https://jobstream.api.jobtechdev.se/v2/stream?updated-after=<timestamp>` answers without a key | CONFIRMED | GET with a timestamp three minutes back -> 200, application/json, 2 bytes (`[]`), no credentials sent | - |
| 8 | JobStream holds all adverts published on Platsbanken and their changes in near real time, filterable by occupation or place | CONFIRMED | Dataset page: "JobStream ger tillgång till alla platsannonser som är publicerade i Platsbanken, inklusive realtidsinformation om förändringar ... t.ex. publiceringar, avpubliceringar eller uppdateringar av annonstexter. Det ger möjlighet att ha en egen kopia av alla platsannonser som publiceras via Arbetsförmedlingen. Det går även att filtrera på yrkes- eller geografiska begrepp." | - |
| 9 | Historical adverts: file area at https://data.jobtechdev.se/annonser/historiska/index.html, one zipped JSON-lines file per year 2006-2025 and per quarter of 2026 (Q1-Q3), folders `berikade` and `jobad_links` | CONFIRMED | GET -> 200, text/html, 17 639 bytes; files `2006.jsonl.zip` ... `2025.jsonl.zip`, `2026-Q1`, `2026-Q2`, `2026-Q3`, folders `berikade`, `jobad_links`; also `2018_municipality_patched.zip` and `2019_municipality_patched.zip` | - |
| 10 | "Datamängden Historiska platsannonser innehåller fler än 7 miljoner annonser som publicerats på Arbetsförmedlingens Platsbanken sedan 2006. Datamängden uppdateras kontinuerligt." | CONFIRMED | Word for word on the file index. The dataset page says "cirka 6,9 miljoner annonser" | Two figures are published |
| 11 | File sizes: 105 620 693 bytes (2006) to 1 488 544 519 (2022); 2025 is 817 792 226; 2026 quarters 176-219 MB | CONFIRMED | Index: 2022 `1488544519`, 2025 `817792226`, Q1 `219077958`, Q2 `200415758`, Q3 `176154439`. HEAD `.../2006.jsonl.zip` -> 200, application/zip, `content-length: 105620693`, `last-modified: Tue, 10 Nov 2026` - offered without a key | - |
| 12 | README.txt points to the GitLab description | CONFIRMED | GET `.../historiska/README.txt` -> 200, text/plain, 242 bytes: "For info about the files, see https://gitlab.com/arbetsformedlingen/job-ads/getting-started-code-examples/historical-ads-info ... YYYY.zip are unprocessed files, in the folder berikade/ you can find files that have been enriched and enhanced." | - |
| 13 | Historical API at https://historical.api.jobtechdev.se: adverts from 2016 on, findable once off Platsbanken, enriched | CONFIRMED | Dataset page: "Apiet innehåller platsannonser från 2016 och framåt för att annonsen ska hittas i Apiet behöver den vara avpublicerad från Platsbanken. Alla platsannonser är berikade med kompetenser, samt innehåller data om distansarbete." GET `https://historical.api.jobtechdev.se/search?limit=0` -> 200, application/json, 162 bytes, no key: `"total": {"value": 7842069}, "positions": 15927165` | - |
| 14 | JobAd Links API `https://links.api.jobtechdev.se/joblinks`: id, headline, brief, employer, workplace_addresses, occupation_group, occupation_field, publication_date, source_links; no full description; CC0; no key | CONFIRMED | GET `...joblinks?limit=1` -> 200, application/json, 1 129 bytes, no key; exactly those nine keys; `brief` 206 characters; `source_links` label "offentligajobb.se" | - |
| 15 | JobAd Links volume `"total": {"value": 45444}` | CONFIRMED | Same answer | - |
| 16 | Which sites JobAd Links covers is not on the pages read | NOT DISPROVED | Not on the dataset page | - |
| 17 | Municipal vacancy feeds on the data portal: Linköping and Tidaholm with "Creative Commons Attribution 4.0 International", Vingåker with no licence | CONFIRMED | data.europa.eu hub search, country se: `https-linkoping-entryscape-net-store-1-resource-12` "Lediga jobb" (XML, CC BY 4.0, "alla lediga tjänster inom Linköpings kommun"), `https-catalog-tidaholm-se-store-2-resource-28` (XML, CC BY 4.0), `https-free-entryscape-com-store-510-resource-11` Vingåker "Lediga jobb (RSS)" (`https://www.vingaker.se/ledigajobb/rss`, no licence). No other municipality's vacancy feed among the first 30 of 2 070 results | - |
| 18 | Linköping's feed is `...external.ashx?id=10&InstallationID=I017&CustomerName=linkoping&lang=SE` | CORRECTED | The record's access address has `id=24` | `id=24` |
| 19 | JobbSafari robots.txt (200, 288 bytes): "User-agent: * Allow: / Disallow: /api Disallow: /monitoring Disallow: /lediga-jobb*yrke=* ..."; sitemap | CONFIRMED | GET `https://jobbsafari.se/robots.txt` -> 200, text/plain, 288 bytes; also "Disallow: /lediga-jobb*?*&*&*&*" and "Host: https://jobbsafari.se" | - |
| 20 | JobbSafari is now under Duunitori Group | CONFIRMED | Duunitori's terms (read today, see the Finland check): "Se, mikä Duunitori Groupin yhtiö on sopimusosapuoli ... Duunitori Oy Suomessa, JobbSafari AB Ruotsissa ja Jobbland AS Norjassa." | - |
| 21 | Ledigajobb.se robots.txt (200, 116 bytes): "User-Agent: * Disallow: /sok?* Disallow: /jobb-red/* Disallow: /cdn-cgi/"; sitemap | CONFIRMED | GET `https://ledigajobb.se/robots.txt` -> 200, text/plain, 116 bytes, those lines | - |
| 22 | `jobb.blocket.se` does not resolve | CONFIRMED | curl: "Could not resolve host: jobb.blocket.se" | - |
| 23 | Schibsted announced Jobbsafari and Blocket Jobb would close on 16 December 2024 | UNVERIFIED | Third-party report, not re-read | - |
| 24 | Statistics Sweden: PxWeb folders AM0701A-D, tables TAB6400 ..., CC0 on the catalogue | UNVERIFIED | Not requested: statistics. The hub search answer does list TAB6400 "Kvartal 2024K2 - 2026K2", TAB6402, TAB6403, TAB6424 with `creativecommons.org/publicdomain/zero/1.0/` | - |
| 25 | EURES: an advert published in Platsbanken shows up automatically on the EURES portal | CONFIRMED | GET `https://arbetsformedlingen.se/for-arbetsgivare/rekrytera/rekrytera-i-europa` -> 301 to `https://arbetsformedlingen.se/for-arbetsgivare/kom-igang-med-din-rekrytering/rekrytera-i-europa` -> 200, 98 445 bytes: "När du publicerar en annons i Platsbanken visas den automatiskt i Eures-portalen." | The page has moved |
| 26 | Nothing of the employment service's vacancy data is paid or closed; the only partner API is for writing and needs registration | CONFIRMED | Dataset page: "Direct Transferred Job Posting är ett api för att publicera platsannonser från externa system ... Api:et är ett partner-api och kräver registrering för åtkomst." All reading services: "Publik" | - |
| 27 | Rate limits are not stated on the pages read | NOT DISPROVED | None on the dataset page or on the JobSearch service page; no rate-limit header in the JobSearch answer | - |
| 28 | https://arbetsformedlingen.se/robots.txt answers 301 to a download URL | CONFIRMED | GET -> 301, Location `https://arbetsformedlingen.se/download/18.47a458fb16df81b91335c6e/1777983016986/robots.txt` (not followed) | - |
| 29 | The APIs live on jobtechdev.se hosts while the catalogue is on data.arbetsformedlingen.se | CONFIRMED | As seen in claims 1, 6, 7, 13, 14 | - |
| 30 | Overview page https://arbetsformedlingen.se/om-webbplatsen/oppna-data; code on gitlab.com/arbetsformedlingen | UNVERIFIED | Not requested | - |

## For a personal job search and applications

| Source | Usable for own job search | Why (deciding clause if "no") |
|---|---|---|
| JobSearch API (Platsbanken adverts) | yes | CC0, public, "API nyckel eller registrering: Nej"; full text, `webpage_url` and `application_details` (e-mail, url, via Arbetsförmedlingen) in each record |
| JobStream API | yes | CC0, public, no key; the publisher says it "ger möjlighet att ha en egen kopia av alla platsannonser" |
| Historical adverts (files and API) | yes | CC0, public, no key; old adverts, so of use for looking back, not for applying |
| JobAd Links API | yes | CC0, public, no key; gives a short text and the link; the full advert stays on the source site, whose own terms were not read |
| Municipal feeds (Linköping, Tidaholm) | yes | Catalogue licence CC BY 4.0; the feeds themselves were not requested |
| Municipal feed (Vingåker) | unclear | No licence in the catalogue record; feed not requested |
| JobbSafari | unclear | Its own terms page was not read. robots.txt allows the site except `/api` and filtered lists. Duunitori Group's terms, which name JobbSafari AB as the party in Sweden, forbid scraping ("Käyttäjä ei saa tallentaa, arkistoida, skrapata tai muutoin järjestelmällisesti kopioida Palvelun sisältöä"); whether jobbsafari.se publishes the same terms was not checked |
| Ledigajobb.se | unclear | Terms not read; robots.txt disallows only `/sok?*`, `/jobb-red/*`, `/cdn-cgi/` |
| Blocket Jobb | no | Not there: `jobb.blocket.se` does not resolve |
| Statistics Sweden's vacancy tables | no | Counts only, no adverts |

## Found beyond the research

- The publisher's service page states it outright: "API nyckel eller registrering: Nej" (JobSearch,
  https://data.arbetsformedlingen.se/dataservice/jobsearch/). Sister pages exist for `/dataservice/jobstream/`,
  `/dataservice/historiska_annonser/`, `/dataservice/jobad-links/` (not requested).
- The historical API answers without a key and holds 7 842 069 adverts (15 927 165 positions) today.
- JobSearch records carry `application_contacts` and employer e-mail and phone fields: personal data of contact
  persons may be in the open data. Nothing of it was copied.
- The dataset page names the purpose JobStream is meant for: keeping one's own copy of all adverts.
- Still unchecked, as in the research: a central-government vacancy portal with a feed, offentligajobb.se, the
  terms of JobbSafari and Ledigajobb.se, Arbetsförmedlingen's own monthly statistics.

## Check of the added sections, 2026-12-12

The research file's sections "Through the employers" and "Paid products" (added 2026-11-28 in a later pass)
checked claim by claim. Client: curl 8.14.1 with its default User-Agent, one capped GET or HEAD per URL, one at a
time, no account, key or login; web search for leads and for trying to disprove the negative claims. At most three
requests to any vendor host; none to an employer's board or a vendor's data endpoint. The two bulk files were not
downloaded: one HEAD and one byte range (0-65535) each, from which the header line, the encoding and the number of
deregistered rows in the sample were read. Every request is in `evidence/request-logs/nordics-baltics-addon-check.tsv`.

### Corrections and unverified claims of the added sections (apply these first)

- CORRECTED: the licence was "not found" - Bolagsverket's own distribution records carry CC0 today:
  `https://metadata.bolagsverket.se/store/2/metadata/77` (JSON API) and `.../79` (Bolagsverket's bulk file) both have
  `license rdf:resource="http://creativecommons.org/publicdomain/zero/1.0/"`, and data.europa.eu gives all four
  distributions (bulk files of Bolagsverket and SCB, the API, annual reports) the same CC0 licence. The two records
  are 85 bytes longer than on 2026-11-28 (2 230 and 2 474 bytes against 2 145 and 2 389), the size of that line, so
  the licence may have been added since. The dataset record (76) itself has no licence.
- CORRECTED: SCB's bulk file has one more column than listed, first in the header: `ForAndrTyp` (and the order is
  alphabetical: `ForAndrTyp, COAdress, Foretagsnamn, FtgStat, Gatuadress, JEStat, JurForm, Namn, Ng1-Ng5, PeOrgNr,
  PostNr, PostOrt, RegDatKtid, Reklamsparrtyp`, then a marker column `m...` for each).
- UNVERIFIED: the joint high-value API's OAuth2 client credentials through Bolagsverket's API portal (search summary) -
  `bolagsverket.se` answered with a CAPTCHA page again.
- UNVERIFIED: SCB's new API launched in September 2026 (search summary) - not on SCB's page.
- UNVERIFIED: TechSverige's "about 1 400 member companies" (search summary; the "about" page not requested).

### Claims of the added sections

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| A1 | Publisher Bolagsverket together with SCB, which keeps the general business register | CONFIRMED | Record 76: "Bolagsverket tillhandahåller tillsammans med Statistikmyndigheten SCB värdefulla datamängder ..."; SCB: "SCB ansvarar tillsammans med Bolagsverket för de värdefulla datamängderna" | - |
| A2 | Bolagsverket's page `.../vardefulladatamangder.5294.html` could not be read: a CAPTCHA page | CONFIRMED | GET -> 200, text/html, 44 927 bytes, a CAPTCHA page ("human visitor", "What code is in the image"); host dropped | - |
| A3 | Bulk files without key: `.../bolagsverket/bolagsverket_bulkfil.zip` and `.../scb/scb_bulkfil.zip` | CONFIRMED | HEAD of both -> 200, application/zip, no key | - |
| A4 | The joint API takes OAuth2 client credentials issued through Bolagsverket's API portal (search summary) | UNVERIFIED | Bolagsverket's pages unreadable (A2). The JSON distribution's access URL is `https://bolagsverket.se/apierochoppnadata/hamtaforetagsinformation/vardefulladatamangder/apiforvardefulladatamangder.5513.html` (record 77; not requested) | - |
| A5 | SCB's own API, specification at `https://apiafr.scb.se/scalar/`, with an API key | CONFIRMED | SCB's page links "OpenAPI-specifikation" to that address (not opened); "Auktorisation sker via API-nyckel som erhålls från SCB" | - |
| A6 | Bolagsverket's bulk file: one semicolon-separated text file, header `organisationsidentitet; namnskyddslopnummer; registreringsland; organisationsnamn; organisationsform; avregistreringsdatum; avregistreringsorsak; pagandeAvvecklingsEllerOmstruktureringsforfarande; registreringsdatum; verksamhetsbeskrivning; postadress`; deregistered organisations included | CONFIRMED | Byte range -> 206: `bolagsverket_bulkfil.txt`, that header exactly; all 697 rows of the sample carry an `avregistreringsdatum` | - |
| A7 | SCB's bulk file: one tab-separated text file, not UTF-8, columns `PeOrgNr, Namn, Foretagsnamn, COAdress, Gatuadress, PostNr, PostOrt, JurForm, FtgStat, JEStat, Ng1`-`Ng5`, `RegDatKtid, Reklamsparrtyp` and a marker column for each | CORRECTED | Byte range -> 206: `scb_bulkfil_JE_20261207T055002_103.txt`, tab-separated; bytes 0xC5, 0xE4, 0xF6 ... do not decode as UTF-8. Header: `ForAndrTyp, COAdress, Foretagsnamn, FtgStat, Gatuadress, JEStat, JurForm, Namn, Ng1-Ng5, PeOrgNr, PostNr, PostOrt, RegDatKtid, Reklamsparrtyp`, then `mCOAdress` ... | One more column, `ForAndrTyp` |
| A8 | Against the eight minimum attributes, both files together carry all; no website, e-mail or telephone in either file | CONFIRMED | A6, A7 | - |
| A9 | SCB's API ("Företag (JE) Full") adds `Tel` ("Telefonnummer"), `Epost` ("Epostadress"), `AnstKl`, `OmsKl`, `AEAnt`, `Sektor`, `StartDat`, `SlutDat`, `RegDat`, `Naringsgrenar`, `Reklamsparrtyp`, `TelefonSparrTyp`, `EpostsparrTyp`; no website | CONFIRMED | GET `https://www.scb.se/contentassets/8a8eb5c3d45f461ea93482f8e8d4de4f/postbeskrivning-je.pdf` -> 200, application/pdf, 102 501 bytes, 2 pages: "Företag (JE) Full"; "Tel  Telefonnummer", "Epost  Epostadress" and the other names; no web field | - |
| A10 | SCB's API: "Maximalt 5 000 rader kan hämtas hem vid varje anrop, möjlighet till paginering finns"; at most "5 anrop per sekund" per key; current data only, no change feed | CONFIRMED | GET `.../avgiftsfria-uppgifter-i-foretagsregistret/` -> 200, 33 577 bytes: both quotes; "Finns historik med i API:et? Nej"; "Nej i API:et finns ingen sådan funktionalitet" | - |
| A11 | Key: "För att få tillgång till det nya API:et behöver du registrera dig i Registreringsportalen, godkänna användarvillkoren och ansöka om en API-nyckel"; the key "får inte delas med någon annan" | CONFIRMED | Both on the page | - |
| A12 | Cost free: "Datamängden är avgiftsfri och distribueras både via API och nedladdningsbara filer."; SCB: since 26 June 2025 no fees for register data | CONFIRMED | Record 76 (GET -> 200, application/rdf+xml, 4 148 bytes) and SCB's page: "Ändringen trädde i kraft den 26 juni 2025 och innebär att SCB inte längre ska ta ut avgifter för uppgifter ur företagsregistret" | - |
| A13 | Licence not found: the records carry access rights "PUBLIC" and no licence | CORRECTED | Record 76: accessRights PUBLIC, no licence. Records 77 and 79 (GET -> 200, 2 230 and 2 474 bytes): `license` CC0 1.0. data.europa.eu: CC0 on all four distributions | CC0 1.0 on the distributions (bulk files and API) |
| A14 | SCB's API "tillhandahålls i befintligt skick"; its terms of use are accepted at registration and were not read | CONFIRMED | "SCB:s API tillhandahålls i befintligt skick."; terms still not read | - |
| A15 | High-value dataset: record "Värdefulla datamängder om organisationer" issued 2025-02-03, Regulation (EU) 2023/138, categories basic company information and company documents and accounts; on data.europa.eu (catalogue "oppnadata") with four distributions | CONFIRMED | Record 76: issued 2025-02-03, applicableLegislation `reg_impl/2023/138`, hvdCategory `c_56a1bf47` and `c_8f0fac04`; data.europa.eu, catalog `oppnadata`, four distributions incl. `.../arsredovisningar/` | - |
| A16 | SCB lists the content of the joint datasets (name, form, advertising block, deregistration and reason, winding-up, active organisation, legal form, postal address, registration date, SNI codes, business description, identity number, annual reports) | CONFIRMED | GET `.../vardefulla-datamangder--grundlaggande-foretagsinformation/` -> 200, 29 752 bytes: that list, each with its source agency | - |
| A17 | Volume: `bolagsverket_bulkfil.zip` 252 134 794 bytes; `scb_bulkfil.zip` 71 211 009 bytes, one file of 260 832 604 bytes inside | CONFIRMED | Today's files: 252 588 170 and 71 333 394 bytes; the SCB zip's inner file 261 243 051 bytes | - |
| A18 | Both files last modified Monday 2026-11-23; SCB's API "uppdateras varje natt, förutom natten mellan lördag och söndag" | CONFIRMED | Today both last modified Monday 2026-12-07 (02:22 and 14:03 GMT), a weekly Monday cycle; the API sentence on SCB's page | - |
| A19 | Personal data: sole traders, c/o names and addresses | CONFIRMED | `PeOrgNr`, `COAdress` columns (A7) | - |
| A20 | SCB's "new" API uses keys instead of certificates; existing users are not moved over | CONFIRMED | "de certifikat som används för det nuvarande API:et inte kan användas i den nya lösningen"; "SCB kommer inte att migrera befintliga användare" | - |
| A21 | SCB's new API launched in September 2026 (search summary) | UNVERIFIED | No date on SCB's page | - |
| A22 | Teamtailor is Swedish: "Teamtailor AB, Östgötagatan 16, 116 25 Stockholm, Sweden. Registered with the Swedish Companies Registration Office 556936-6668" | CONFIRMED | GET `https://www.teamtailor.com/` -> 301 to `/en/` -> 200, 122 923 bytes: footer as quoted ("VAT: SE556936666801") | - |
| A23 | Teamtailor RSS, no key; fields title, description, publication date, URL, remote status, locations, department, role, division | CONFIRMED | The RSS article (see the Estonia file's A27); the list also names "A global ID number" | - |
| A24 | Teamtailor's site is offered in Swedish, Danish, Finnish and Norwegian | CONFIRMED | hreflang sv, da, fi, no among 21 | - |
| A25 | Jobylon: XML, or JSON with `?format=json`, at `/feeds/<hash>/`; "Our customer support can set up feeds on request. Once configured, you will receive a URL for the specific feed."; fields include company name and website, contact, title, description, skills, function, employment type, dates, locations | CONFIRMED | GET `https://developer.jobylon.com/feed-api` -> 200, 911 853 bytes: both quotes; `/feeds/<hash>/`, `/feeds/<hash>/<job_id>`; sample keys `company`, `website`, `skills`, `function`, `employment_type` | - |
| A26 | Jobylon's sample record: "Sweden's hottest entrepreneurs", a Stockholm office, "we work with nearly 1000 employers from more than 80 countries worldwide, including ... 7-Eleven, Schibsted, Scandic Hotels, Vaimo, Bonnier" | CONFIRMED | In the sample's `descr`; address "Hälsingegatan 49, Stockholm, Sweden" | - |
| A27 | Visma Recruit: XML on order ("You get in touch with your Customer Success Manager"), `https://recruit.visma.com/External/Feeds/AssignmentList.ashx?guidGroup=<guid>`, detail via `AssignmentItem` and `guidAssignment`; article of July 2, 2026; help centre in English, Norwegian and Swedish | CONFIRMED | GET `https://help.recruit.visma.com/en/articles/208330-xml-feed` -> 200, 128 365 bytes: all as described; locales en, nb, sv | - |
| A28 | ReachMee and Varbi: no vendor page found by one search | NOT DISPROVED | Today's search for their feed documentation returned other vendors only | - |
| A29 | Platsbanken's open data carry `application_details.url`, `employer.url` and `webpage_url`; the historical API has the same fields | CONFIRMED | This file's claim 4; today's historical record: `application_details`, `employer.url` (filled), `webpage_url` | - |
| A30 | JobAd Links gives `source_links` | CONFIRMED | This file's claim 14 | - |
| A31 | TechSverige's member page: "Nedan listas våra medlemmar."; filled by script; the template shows `member.name`, `member.orgnr`, `member.domain` and a cap on hits | CONFIRMED | GET `https://techsverige.se/om-oss-2/vara-medlemmar/` -> 200, 111 594 bytes: the sentence; template `{{ member.name }}`, `{{ member.orgnr }}` (a number whose third and fourth digits are 12 or less, i.e. a personal identity number, is shown as its first six digits and "-XXXX"), a link `member.url` shown as `{{ member.domain }}`; "Max {{ maxHits }} träffar visas i listan" | - |
| A32 | TechSverige has about 1 400 member companies (search summary) | UNVERIFIED | Not on the page read; the "about" page not requested | - |
| A33 | Historical adverts: the employer is named with its registration number (`employer`: `name`, `organization_number`, `workplace`, `url`, `email`, `phone_number`) | CONFIRMED | GET `https://historical.api.jobtechdev.se/search?limit=1` -> 200, application/json, 4 719 bytes, no key: those six keys; name, number, workplace and url filled, e-mail and phone empty | - |
| A34 | Occupation, occupation group and field with concept id, label and legacy id; skills in `must_have` and `nice_to_have` (skills, languages, work_experiences, education, education_level) | CONFIRMED | Same record: `occupation` (`concept_id`, `label`, `legacy_ams_taxonomy_id`) "UX-designer", group "Övriga IT-specialister", field "Data/IT"; both skill blocks with those five keys | - |
| A35 | Place and dates: `workplace_address` (municipality, region, country with codes, street, postcode, coordinates); `publication_date`, `last_publication_date`, `removed`, `removed_date` | CONFIRMED | All in the record | - |
| A36 | 7 842 069 adverts (15 927 165 positions); the newest record was removed the day before | CONFIRMED | Today: `total` 7 862 150, `positions` 15 987 338; the newest record removed 2026-12-11T15:06:58, the day before this check | - |
| A37 | README: "Ads are licensed with CC0"; duplicates and `original_id`; "Missing fields (e.g. no 'description') in some ads from the early years"; "Do you want a lot of ads? Use the files"; "Currently the years 2016-2023 (april 30) are included" | CONFIRMED | GET of the README -> 200, text/plain, 2 385 bytes: all quoted | - |
| A38 | The folder `jobad_links` beside the yearly files holds past JobAd Links records | CONFIRMED | This file's claim 9 | - |
| A39 | SCB's "Enskilda uttag samt kompletteringar": "Del av registret, <5 000 poster 1 000 kronor"; "<25 000 poster 5000 kronor"; "25 000 – 500 000 poster 10 000 kronor"; "Hela registret (motsvarighet till Bulk), >500 000 poster 75 000 kronor"; "Ytterligare kostnader kan tillkomma för extra bearbetningar." | CONFIRMED | GET `.../foretagsregistrets-tjanster/` -> 200, 36 489 bytes: all as quoted; orders to scbforetag@scb.se | - |
| A40 | "Aviseringar om förändringar": "Startkostnad 3 000 kronor"; "Hela registret 100 000 kronor"; "<5 000 poster 3 000 kronor"; "<25 000 poster 10 000 kronor"; "<100 000 poster 25 000 kronor" (12 months) | CONFIRMED | Same page, under "Pris för 12 mån, grunduttag samt aviseringar." | - |
| A41 | "Prenumerera på nytillkomna företag": "Startavgift 1 000 kronor"; "<500 poster 500 kronor"; "<2 000 poster 1000 kronor"; ">2 000 poster 1500 kronor" | CONFIRMED | Same page | - |
| A42 | Roaring: "Integrate with 65+ APIs and webhooks for access to information on companies and individuals"; "Sandbox 0 SEK/MONTH"; "From 1495 SEK/MONTH", "Transaction based pricing – pay only for the data you consume", "Flexible one month rolling agreement"; "Tailored Custom"; "No company? Please contact us via chat instead"; "Access to API keys directly after signing up" | CONFIRMED | GET `https://roaring.io/en/pricing` -> 200, 114 390 bytes: all quoted | - |
| A43 | Bolagsverket's own paid services: not readable (CAPTCHA) | CONFIRMED | A2 | - |
| A44 | SCB also sells tables ("1 500 kronor", "1 000 kronor/variabel") and NÄRA ("15 000 kronor" or "5 000 kronor" for 12 months) | CONFIRMED | Same page | - |
| A45 | Arbetsförmedlingen sells nothing: its advert data are CC0 | CONFIRMED | This file's claims on JobSearch, JobStream and the historical adverts (CC0, no key) | - |

Counts of this section: 39 confirmed, 2 corrected, 0 wrong, 3 unverified, 1 not disproved.

### For a personal job search and applications (sources of the added sections)

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| Bolagsverket and SCB high-value bulk files | yes | CC0 on the distributions, free, no key; weekly; no website, e-mail or telephone |
| SCB's company register API | yes | Free key on registration ("registrera dig i Registreringsportalen, godkänna användarvillkoren och ansöka om en API-nyckel"); carries telephone and e-mail; terms of use not read |
| Joint high-value API (Bolagsverket) | unclear | Its page answered with a CAPTCHA; key procedure not read |
| Teamtailor employers' RSS feeds | yes | "Note that all of the data is publicly available" |
| Jobylon employers' feeds | unclear | Set up per employer on request ("you will receive a URL for the specific feed"); not predictable; vendor terms not read |
| Visma Recruit employers' XML feeds | unclear | Ordered through the Customer Success Manager; address carries the employer's group id; vendor terms not read |
| TechSverige member list | unclear | Terms not read; list loaded by script from an address not looked for |
| Historical adverts (Arbetsförmedlingen) | yes | CC0, no key; employer name and organisation number, occupation and skills fields |
| SCB's paid extracts and change notices | no | Paid: from "1 000 kronor" a selection, "100 000 kronor" a year for the whole register's changes |
| Roaring | no | Paid: "From 1495 SEK/MONTH"; companies |

### Found beyond the research (added sections)

- Bolagsverket's distribution records and data.europa.eu now give the high-value files and API the licence CC0 1.0.
- SCB's bulk file of 2026-12-07 is named `scb_bulkfil_JE_20261207T055002_103.txt`: a dated JE (company) extract with a
  change-type column `ForAndrTyp`.
- TechSverige's template masks an organisation number that is a personal identity number (month digits up to 12):
  only its first six digits are shown.
