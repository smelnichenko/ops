# Luxembourg (LU) - check of the research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`), no added headers, no
`-L`, every transfer capped (`--max-filesize 2000000 -m 30`), one request at a time. Web search (run by the
search service, not from this address) only to find page addresses. No account, key or login.
Requests per host: data.public.lu 5, adem.public.lu 3, govjobs.public.lu 3, data.europa.eu 2, and 1 each to
gouvernement.lu, download.data.public.lu (a 4,000-byte range), catalog.inspire.geoportail.lu, www.lbr.lu,
e-justice.europa.eu, www.jobs.lu (301), en.jobs.lu (404), www.jobfinder.lu, www.monster.lu (301),
www.skeeled.com. No request to moovijob.com (it refused the researcher). Indeed and LinkedIn were read once
today for the France check. No employer's board, no vendor data endpoint and none of the JobBoard's own data
addresses was requested.

The research file has the section "Through the employers"; it is checked below (claims 18-27).

## Corrections and unverified claims (apply these first)

- CORRECTED (claim 1): **the JobBoard is not a separate application; it is a component of the page
  https://adem.public.lu/fr/jobboard.html itself.** The HTML holds `<div class="cmp-jobboard" data-config=...>`
  whose configuration names three same-site addresses - `/ctie/jobboard?id=...`, `/ctie/jobboard/offer?id=...`,
  `/ctie/jobboard/search?id=...` - 20 items a page, a detail page `/fr/jobboard/offre.html`, and the filters
  `offerType`, `duration`, `time`, `domain`, `canton`, `languages`. None of them was requested. They are not
  documented anywhere that was read.
- CORRECTED (claim 4): what the robots.txt rule means here - "User-agent: * / Disallow: /*?*" closes to every
  robot each address that carries a query string, and all three JobBoard data addresses carry one. So the
  verdict for reading the JobBoard by program is "no", not "unclear".
- CORRECTED (claim 6): the closed-vacancy dataset's six files are 61-147 MB, not 97-147 MB (2015-2016:
  61,421,772 bytes; 2017-2018: 97,317,719; 2019-2020: 99,575,921; 2021-2022: 146,764,770; 2023-2024:
  134,802,258; 2025-2026: 130,986,979).
- CORRECTED (claim 7): the research's verdict "no" for that dataset is withdrawn - an archive of past adverts
  counts as usable. It is CC0; it covers vacancies published from 2015 on; per its own description it carries no
  employer name or number, and it does carry an occupation (ROME code and label), a skill (ESCO label and URI),
  a sector (NACE code and label), the canton, the number of positions and the month and year of publication.
- UNVERIFIED (blocked): Moovijob - its robots.txt rules and the 403 challenge. No request made.
- UNVERIFIED: that jobs.lu belongs to the Stepstone group (from memory in the research; not on a page read);
  Monster Luxembourg's liquidation (third party); the closure of the beneficial-owner register (third party);
  the EURES count of 3,223 (EU-wide file).
- UNVERIFIED: GovJobs' list of open posts and the way to apply - not requested (three requests spent on the home
  page, the legal notice and robots.txt).
- UNVERIFIED: the employer directories named from memory (Luxinnovation, Chamber of Commerce, Editus, Paperjam)
  - not requested.
- UNVERIFIED: that Skeeled is Luxembourg-based - its own home page was read and does not say so; it documents no
  feed or API there.

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | The JobBoard is reached from https://adem.public.lu/fr/jobboard.html; the application's own address was not found in the page's HTML (78,189 bytes; no offer and no link to the application) | CORRECTED | GET https://adem.public.lu/fr/jobboard.html -> 200, text/html, 78,191 bytes, "Dernière modification le 26.11.2026": a `cmp-jobboard` element with `endpoint` `/ctie/jobboard?id=<base64 of the page's content path>`, `offerEndpoint` `/ctie/jobboard/offer?id=...`, `searchEndpoint` `/ctie/jobboard/search?id=...`, `itemsPerPage` 20, `detailUrl` `/fr/jobboard/offre.html`, six filters. No offer in the HTML | The JobBoard is embedded in that page and filled by script from three same-site addresses with a query string. |
| 2 | Press release of 29.10.2026: a first version of the new JobBoard is online; it shows "l'ensemble des offres d'emploi pour lesquelles les employeurs ont autorisé une candidature directe"; "2.500 offres d'emploi sont actuellement disponibles"; open to "Toutes les personnes à la recherche d'un emploi, qu'elles soient inscrites ou non à l'ADEM"; the old JobBoard is offline for good after an incident; a second version is due "début décembre 2026" | CONFIRMED | GET https://gouvernement.lu/fr/actualites/toutes_actualites/communiques/2026/10-octobre/29-jobboard.html -> 200, text/html, 90,893 bytes ("Crée le 29.10.2026"): every passage word for word; also "accessible depuis le site www.adem.lu" and "L'accès des employeurs aux profils des candidats sera possible dans une troisième version du JobBoard" | - |
| 3 | ADEM legal notice: "aucune reproduction des informations ou Services, totale ou partielle [...] n'est permise sans l'autorisation écrite préalable de l'Organisme. Sauf indication contraire, l'usager est autorisé à consulter, télécharger et imprimer les documents et informations disponibles aux conditions suivantes : Les documents ne peuvent être utilisés qu'à titre personnel, pour information et dans un cadre strictement privé ; [...] Les documents et informations ne peuvent être diffusés en dehors du site." | CONFIRMED | GET https://adem.public.lu/fr/support/aspects-legaux.html -> 200, text/html, 96,139 bytes: word for word; no word robot, automatis, extraction or scrap | - |
| 4 | ADEM robots.txt: several SEO bots shut out; all agents "Disallow: /*?*" with "Allow: /*?b=*", and search paths disallowed; the research reads the site as "unclear" for programs | CORRECTED | GET https://adem.public.lu/robots.txt -> 200, text/plain, 529 bytes: eight named bots with "Disallow: /"; "User-agent: *", "Disallow: /*?*", "Allow: /*?b=*", "Disallow: /*?b=*&*", "Disallow: /*?*&b=*", "Disallow: /*?*&r=*", "Disallow: /*?*&q=*", "Disallow: /*?r=*", "Disallow: /*?q=*", "Disallow: /*support/shopping*", "Disallow: /*support/recherche*" | The rule covers the JobBoard's own data addresses (claim 1): a robot may not fetch them. |
| 5 | The JobBoard is a web application only: no API, feed or dump | NOT DISPROVED | No documented one found: portal search (claim 8), EU portal search (claim 9). The page's own script addresses exist but are undocumented and closed by robots.txt | - |
| 6 | "Skills required in ADEM job vacancies": CC0 (`cc-zero`), quarterly, last update 2026-11-20, six files of 97-147 MB, one of 130,986,979 bytes; "Each row of the dataset corresponds to a vacancy-skill combination"; "Active job ads (i.e., vacancies that are currently open) are not displayed."; no title text, employer or link | CORRECTED | GET https://data.public.lu/api/1/datasets/skills-required-in-adem-job-vacancies/ -> 200, application/json, 10,579 bytes: `license` cc-zero, `frequency` quarterly, `last_modified` 2026-11-20, publisher ADEM, both sentences; variables Vacancy_id, Skill, Skill_uri, Positions, Month, Year, Canton, Occupation_code, Occupation_label, NACE_code, NACE_label; six CSV files of 61,421,772 to 146,764,770 bytes | Six files of 61-147 MB. The rest stands. |
| 7 | That dataset is not usable for a job search ("no"), because it leaves out open vacancies and names no employer | CORRECTED | Same record: vacancies since 2015 ("transferred to ADEM's database between 2015 and now"), licence CC0, occupation and skill fields, no employer field | Usable as an archive (CC0): which occupations, skills and sectors were advertised, by canton and month; no employer. |
| 8 | A search of the national portal for "ADEM" returns this dataset only; employers must declare vacancies to ADEM | CONFIRMED | GET `https://data.public.lu/api/1/datasets/?q=ADEM&page_size=30` -> 200, total 1. Record description: "Employers in Luxembourg are legally obliged to transfer their open job vacancies to ADEM." A second search, `q=offres d'emploi vacancies` -> total 0 | - |
| 9 | Luxembourg has no open feed or dataset of live vacancies | NOT DISPROVED | EU portal: GET `https://data.europa.eu/api/hub/search/search?q=job vacancies offres d'emploi&filter=dataset&facets={"country":["lu"]}&limit=15` -> 200, 97,460 bytes, 156 matches, 15 read: the skills dataset, STATEC tables, and one ADEM entry "Offres d'emploi" in another catalogue that is marked non-public (see "Found beyond the research") | - |
| 10 | GovJobs: "Nous avons 253 offres d'emploi"; "Depuis le 15 septembre 2026, le parcours de recrutement dans la Fonction publique a évolué" | CONFIRMED | GET https://govjobs.public.lu/fr.html -> 200, text/html, 45,038 bytes: both sentences; links to `/fr/postuler/postes-ouverts.html` and `/fr/secteur-communal/postes-ouverts.html` | - |
| 11 | GovJobs carries the same State legal text as ADEM and an identical robots.txt | CONFIRMED | GET https://govjobs.public.lu/fr/support/aspects-legaux.html -> 200, 49,236 bytes: the same two sentences ("aucune reproduction [...]", "à titre personnel, pour information et dans un cadre strictement privé"). GET https://govjobs.public.lu/robots.txt -> 200, 529 bytes, byte for byte the same as ADEM's | - |
| 12 | GovJobs is web-only: no feed or API on the home page | NOT DISPROVED | Home page: no link to a feed, an XML file or an API | - |
| 13 | jobs.lu has no robots.txt at the address its redirect names | CONFIRMED | GET https://www.jobs.lu/robots.txt -> 301 to https://en.jobs.lu/robots.txt -> 404, text/html, 103 bytes | - |
| 14 | Moovijob's robots.txt rules; its terms address answered 403 (Cloudflare challenge) | UNVERIFIED | No request made (blocked host) | - |
| 15 | Jobfinder.lu robots.txt, whole file: "User-agent: * Disallow: /backoffice/*" and "User-agent: * Allow: /" | CONFIRMED | GET https://www.jobfinder.lu/robots.txt -> 200, text/plain, 117 bytes, exactly that (with two comment lines) | - |
| 16 | monster.lu redirects to https://www.monster.com/fr/ | CONFIRMED | GET https://www.monster.lu/ -> 301, `location: https://www.monster.com/fr/` (not followed) | - |
| 17 | Indeed and LinkedIn forbid automated reading; STATEC and ADEM labour-market tables are on the portal | CONFIRMED | Indeed and LinkedIn terms read once today for the France check (200, 665,417 and 184,070 bytes; clauses as quoted). EU portal search (claim 9): STATEC "Population et emploi - Marché du travail" tables. Their licence was not checked: statistics | - |
| 18 | LBR's site https://www.lbr.lu redirects to `/mjrcs-web-front/` (619 bytes) | CONFIRMED | GET https://www.lbr.lu/ -> 200, text/html, 619 bytes: a meta refresh and script to `https://www.lbr.lu/mjrcs-web-front/` (not followed) | - |
| 19 | e-Justice: "Public searches are done by registration number or by name"; "Documents filed with the Trade and Companies Register are available free of charge"; extracts and certificates are paid; viewing filed documents needs a login "with or without creating a personal account" | CONFIRMED | GET https://e-justice.europa.eu/topics/registers-business-insolvency-land/business-registers-eu-countries/lu_en -> 200, text/html, 75,077 bytes: all four ("Extracts, certificates or certified copies issued by the Trade and Companies Register administrator are available for a fee") | - |
| 20 | Fact sheet: "Basic company information: LBR", "Company documents and accounts: "Centrale des bilans" / STATEC" | CONFIRMED | GET https://data.public.lu/en/pages/fact-sheets/hvd/ -> 200, text/html, 115,316 bytes: both; "All the HVD data are inventoried in the HVD Catalog" | - |
| 21 | The 15 datasets tagged `companies-and-company-ownership` are all STATEC's "HVD - Annex 5 Companies and Company Ownership - Annual deposits <year>" (2012-2026), `cc-by`, files of 143-272 MB dated 2026-10-25 | CONFIRMED | GET `https://data.public.lu/api/1/datasets/?tag=companies-and-company-ownership&page_size=30` -> 200, 98,254 bytes: total 15, all STATEC, `license` cc-by, one file each, 143,492,514 (2012) to 271,857,287 bytes (2017); the 2026 file dated 2026-10-25T04:26:31; the records themselves modified 2026-11-09 | - |
| 22 | A record of the 2026 file holds `RcsNumber`, `LegalUnitName` and the filed accounts; no status, address, legal form, activity code, website or head count | CONFIRMED | GET of `.../20261025-042629/hvd.annualdeposits2026.json`, bytes 0-3999 -> 206, application/json, `Content-Range: bytes 0-3999/198049355`: two records, each `RcsNumber`, `LegalUnitName`, then `Declaration` (language, model, type, StartDate, EndDate, YearRef, RCSDepositDate, ID_Doc, Currency) and balance-sheet fields; nothing else | - |
| 23 | No free bulk file of basic company data exists; the HVD catalogue was not opened and might list a service from LBR | NOT DISPROVED | The catalogue was searched: GET `https://catalog.inspire.geoportail.lu/geonetwork/hvd/eng/csw?...constraint=AnyText like '%compan%'` -> 200, application/xml, 48,684 bytes, 17 records: the 15 annual-deposits datasets, their "ATOM Download Service" and one unrelated record. Nothing from LBR | The catalogue lists no basic-information dataset or service of LBR. |
| 24 | Teamtailor, Greenhouse, Lever, SmartRecruiters, Workable, Recruitee, Personio, Workday: international vendors, documentation in the EU-wide file; none established for Luxembourg | CONFIRMED | One documentation page per vendor read today for the France check (claims 54-61 there). Use in Luxembourg: no source | - |
| 25 | Skeeled is a Luxembourg-based recruiting-software vendor (from memory; nothing read) | UNVERIFIED | GET https://www.skeeled.com/ -> 200, text/html, 48,958 bytes: "All-in-one talent acquisition software", "Branded careers pages", "2000+ pre-contracted and ready-to-use job boards & media channels"; no word Luxembourg, API, feed or XML | The vendor exists and documents no public feed on the page read; its Luxembourg base is not on that page. |
| 26 | No source gives links to employers' own pages | NOT DISPROVED | The skills dataset has no employer or link (claim 6); the JobBoard was not read at offer level | - |
| 27 | Employer directories: none verified; candidates known from memory only | UNVERIFIED | Not requested | - |

## For a personal job search and applications

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| ADEM JobBoard | no | robots.txt, every agent: "Disallow: /*?*" - the JobBoard's offers are served only from addresses with a query string (`/ctie/jobboard?id=...`). The legal notice itself allows consulting and downloading "à titre personnel [...] dans un cadre strictement privé" and is silent on programs |
| "Skills required in ADEM job vacancies" (past adverts) | yes | CC0; vacancies published since 2015, six files of 61-147 MB; no employer name or number; occupation (ROME), skill (ESCO), sector (NACE), canton, month |
| ADEM "Offres d'emploi" (entry in the national single information point) | unclear | Marked "non-public" on the EU portal; conditions of access not read; daily, from 2015 |
| GovJobs | unclear | Personal, private use allowed in so many words; silent on programs; same robots.txt (addresses with a query string closed); list of posts not read |
| jobs.lu | unclear | Terms not read; no robots.txt (404) |
| Moovijob | unclear | Could not be read (blocked host) |
| Jobfinder.lu | unclear | Terms not read; robots.txt closes only `/backoffice/*` |
| Monster.lu | unclear | Site gone: 301 to monster.com/fr/; terms there not read |
| Indeed | no | Forbidden: "Utiliser un système automatisé (bots, agrégateurs (« scrapers »), « spiders », IA ou IA agentique) pour accéder, extraire des données" |
| LinkedIn | no | "Use bots or other unauthorized automated methods to access the Services" |
| STATEC and ADEM labour-market tables | no | Counts only, no adverts |
| STATEC annual-accounts files (company high-value datasets) | yes | CC BY, no key; each filer's name and RCS number with its accounts; no address, activity or website |
| LBR - register search on lbr.lu | unclear | Terms not read; one entity at a time |
| LBR - extracts and certificates | no | Paid: "Extracts, certificates or certified copies [...] are available for a fee" |

## Found beyond the research

- **ADEM lists a daily dataset of all declared vacancies - but not as open data.** On data.europa.eu, in the
  catalogue `nsip-lu` ("National Single Information Point Luxembourg"): "Offres d'emploi", publisher ADEM,
  "Informations sur les offres d'emplois déclarés à l'ADEM par les employeurs", frequency "daily", from
  2015-01-01, `access_right` "non-public" (GET
  https://data.europa.eu/api/hub/search/datasets/2deb97de-9787-11f0-ab9c-bee5960d250d -> 200, 10,075 bytes).
  The same catalogue lists "Demandeurs d'emploi - caractéristiques". How access is asked for was not read.
- **The JobBoard's structure** (claim 1): offers load from `/ctie/jobboard...` on adem.public.lu, 20 a page, with
  six filters. The second version due in early December 2026 may change this.
- **The press release names three stages**: offers with direct application now, a second version in early
  December 2026, employers' access to candidates' profiles in a third.
- **The skills dataset's record gives its coverage** as 2015-01-01 to 2025-04-07 (`temporal_coverage`) although
  the newest file is named 2025-2026, and says the last two to three months are incomplete.
- **GovJobs and ADEM share one robots.txt** (529 bytes, identical): every address with a query string is closed
  to all robots on both.

## Check of the add-on (2026-12-12)

Scope: only the research file's sections "Archives of past adverts (added 2026-12-12)" and "Paid products (added
2026-12-12)". Checked on 2026-12-12. Client: curl 8.14.1 with its default User-Agent, no added headers, no `-L`,
every transfer capped (`--max-filesize 20000000 -m 30`), one request at a time; web search only to find
addresses. No account, key or login. Requests of this check for Luxembourg, per host: data.public.lu 3,
data.europa.eu 1, jobdatafeeds.com 1, aws.amazon.com 1 (the free dataset's listing), d7umqicpi7263.cloudfront.net 1
(the listing's EULA), docs.aws.amazon.com 1 (whether AWS Data Exchange needs an account; the AWS MCP tools did not
load in this session), lbrcontent.public.lu 1; shared: www.advertsdata.com, www.textkernel.com, lightcast.io 1
each. Every request is in `evidence/request-logs/western-europe-de-at-addon-check.tsv`. Claims are numbered L1...
to keep them apart from the check of 2026-11-28.

### Corrections and unverified claims (apply these first)
- L14 CORRECTED - Techmap's free Luxembourg dataset: the research's "unclear - [...] behind an AWS account and the
  listing's terms (not read)" no longer holds. The listing read today says "Free. A $0 subscription that renews
  monthly - no meters, plans or fees. The data is licensed for the subscriber's own internal use and may not be
  resold."; its EULA is AWS Marketplace's "DATA SUBSCRIPTION AGREEMENT FOR AWS MARKETPLACE", which grants "a
  nonexclusive, worldwide, nontransferable license to receive, retain, use, and modify the Data" and restricts
  only passing it on (2.3). Right verdict: usable for own job search - yes, with an AWS account. Its clause 1.4
  makes "Third Party Terms" (terms of the sites the data comes from) apply where the offer references them; the
  listing references none.
- L18 CORRECTED - the gap "the marketplace serves a script shell to this client": today
  https://aws.amazon.com/marketplace/pp/prodview-p2554p3tczbes answered 200 with the listing's full text.
- L4 CORRECTED (detail) - the dataset description is not cut at "NACE economic sector cod": today it ends with
  "NACE_code: NACE economic sector code that best fits the vacancy" and "NACE_label: NACE economic sector code
  label for the vacancy".
- L12 UNVERIFIED - `company.url` in Techmap's data dictionary: not read (the listing names "company" only).

### Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| L1 | "Skills required in ADEM job vacancies": `license` "cc-zero", `frequency` "quarterly", `created_at` 2024-09-04, `last_modified` 2026-11-20; `temporal_coverage` 2015-01-01 to 2025-04-07 | CONFIRMED | https://data.public.lu/api/1/datasets/skills-required-in-adem-job-vacancies/ -> 200, application/json, 10,579 bytes: all values as given; publisher "Agence pour le développement de l'emploi" | |
| L2 | Description: "This dataset contains data on the skill requirements identified in each job vacancy that was transferred to ADEM's database between 2015 and now. Employers in Luxembourg are legally obliged to transfer their open job vacancies to ADEM."; "Each row of the dataset corresponds to a vacancy-skill combination"; "Active job ads [...] are not displayed. [...] the data for the last 2-3 months covered in the database are typically incomplete." | CONFIRMED | Same record, word for word | |
| L3 | Six CSV files by two-year period, all dated 2026-11-20: 2015-2016 61,421,772 bytes; 2017-2018 97,317,719; 2019-2020 99,575,921; 2021-2022 146,764,770; 2023-2024 134,802,258; 2025-2026 130,986,979 | CONFIRMED | Same record: six resources "Luxembourg skill vacancy microdata [years]", every size as given, each `last_modified` 2026-11-20 | |
| L4 | Names the employer: no. Variables "Vacancy_id", "Skill", "Skill_uri", "Positions", "Month", "Year", "Canton", "Occupation_code", "Occupation_label", "NACE_code" (the description "cut at 'NACE economic sector cod'"); no employer name or RCS number | CORRECTED (detail) | Same record: those variables and also "NACE_label", the text complete; no employer variable | The variable list ends with "NACE_code" and "NACE_label"; nothing is cut |
| L5 | Skills by "an algorithm that automatically reads the job vacancy description [...] based on fuzzy text matching"; ROME occupation; NACE sector "based on information declared by the employers" | CONFIRMED | Same record, word for word | |
| L6 | Bulk CSV, no key; CC0 | CONFIRMED | Licence "cc-zero"; files not requested today (a range was read without a key on 2026-11-28) | |
| L7 | Portal search `q=vacancies` -> `total` 1 (this dataset); `q=offres emploi` -> `total` 0 | CONFIRMED | https://data.public.lu/api/1/datasets/?q=vacancies&page_size=30 -> 200, 10,673 bytes, `total` 1, that title; `?q=offres%20emploi&page_size=30` -> 200, 94 bytes, `total` 0 | |
| L8 | ADEM "Offres d'emploi" on data.europa.eu: description "Informations sur les offres d'emplois déclarés à l'ADEM par les employeurs", publisher ADEM, `accrual_periodicity` "daily", `temporal` from 2015-01-01, `access_right` "non-public", `is_hvd` false; catalogue `nsip-lu` "National Single Information Point Luxemburg", "National catalogue of Datasets and Data services with non-public or restricted access."; no distribution, licence or fields; contact ADEM by name only | CONFIRMED | https://data.europa.eu/api/hub/search/datasets/2deb97de-9787-11f0-ab9c-bee5960d250d -> 200, application/json, 10,075 bytes: every value; `distributions` and `licence` absent; `contact_point` [{"name": "Agence pour le développement de l'emploi (ADEM)"}] | |
| L9 | Techmap Luxembourg: "In November 2026, Techmap collected 12,972 new job postings from Luxembourg on 61 portals, and 720.8K since January 2020. The largest sources were LinkedIn (8.8K), EURES (1.3K) and HelloWork (1.0K)."; top portals LinkedIn, EURES, HelloWork, Techmap, XING; "Each posting includes job title, description, company name, location, employment type, skills, source portal, and many more." | CONFIRMED | https://jobdatafeeds.com/data/countries/lu -> 200, text/html, 67,179 bytes: all as quoted | |
| L10 | "Data feed Free", "Historical dataset Free" ("All postings since January 2020."), on AWS Data Exchange (prodview-p2554p3tczbes the dataset, prodview-fsbtggc4sskze the feed); "Jobs API $1 / 1,000 jobs" | CONFIRMED | Same page: both "Free", the two listing links ("Luxembourg historical dataset" -> p2554p3tczbes, "Luxembourg job data feed" -> fsbtggc4sskze), "$1 / 1,000 jobs" | |
| L11 | Years January 2020 on; 720.8K postings; employer by name; no registration number | CONFIRMED / NOT DISPROVED | L9; the listing (L14) names "company" among the fields and no registration number | |
| L12 | `company.url` and ESCO-linked skills per the data dictionary (EU-wide file) | UNVERIFIED | Data dictionary not read | |
| L13 | How to get it: an AWS account and a subscription on AWS Data Exchange, at no charge | CONFIRMED | https://docs.aws.amazon.com/data-exchange/latest/userguide/subscribe-to-data-sets.html -> 200: "Create an AWS account – You must sign up for AWS and create a user before you can subscribe to data products."; listing: "Access: Free - $0 monthly subscription that renews automatically" | |
| L14 | Usable for own job search: unclear - behind an AWS account and the listing's terms (not read); most of it from LinkedIn and HelloWork | CORRECTED | https://aws.amazon.com/marketplace/pp/prodview-p2554p3tczbes -> 200, text/html, 501,226 bytes: "Historical Job Postings for Luxembourg (LU)", "Sold by: Techmap", "694.1K job postings since 2020 (as of Sept. 2026)", "The data is licensed for the subscriber's own internal use and may not be resold.", "Upon subscribing to this product, you must acknowledge and agree to the terms [...] (EULA)". EULA https://d7umqicpi7263.cloudfront.net/eula/slK904JkkKlPCY4pY7CfGXLQMFrKBnDJAgNQKt_yXMI -> 200, application/pdf, 158,001 bytes, 12 pages: 2.1 and 2.3 as quoted in the corrections. LinkedIn 8.8K and HelloWork 1.0K were 76 % of November 2026's 12,972 | yes, with an AWS account - internal use is licensed |
| L15 | LBR "TARIFS", "VERSION 16.0" (PDF of 2025-09-19), "(Montants en EUR hors TVA) Tarifs soumis à TVA au taux de 17 %": "Consultation par voie électronique certifié conforme 5,00 €"; "Frais d'accès à la plateforme électronique" "Annuellement : 5.000 €"; paper extract "21,43 €"; electronic extract "10,43 €"; "Mise à disposition d'informations publiques [...] 10,43 €"; electronic certificate "4,75 €" | CONFIRMED | https://lbrcontent.public.lu/dam-assets/informations/fr/tarifs-rcs.pdf -> 200, application/pdf, 658,806 bytes, 7 pages, created 2025-09-19: every line and figure. Buyers not limited in the list | |
| L16 | LBR's yearly "5.000 €": what it gives is not explained in the price list | CONFIRMED | Same PDF: the fee stands alone under "3.1 Demande de consultation" | |
| L17 | index Salesdriver covers Luxembourg; Textkernel, Lightcast on request | CONFIRMED | https://www.advertsdata.com/faq/: "Luxembourg" in its list of job markets; see check/FR-France.md A41-A43 | |
| L18 | Gap: Techmap's AWS listings not opened because "the marketplace serves a script shell to this client" | CORRECTED | L14: the listing answered with its full text today | The listing is readable |
| L19 | No board in Luxembourg publishes an archive; no paid product of ADEM | NOT DISPROVED | L7, L8 | |

### For a personal job search and applications

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| ADEM "Skills required in ADEM job vacancies" | yes | CC0; closed vacancies 2015-2026 with occupation, skills, canton and sector - no employer |
| ADEM "Offres d'emploi" (NSIP record) | unclear | "non-public"; no access route or conditions named |
| Techmap free Luxembourg dataset and feed | yes (with an AWS account) | "licensed for the subscriber's own internal use and may not be resold" |
| LBR extracts and platform access | no | Paid: e.g. "Extrait sous format électronique avec signature qualifiée 10,43 €", platform "5.000 €" a year |
| index Salesdriver, Textkernel Market IQ, Lightcast | no | Paid, price on request |

### Found beyond the research
- The Techmap listing: "Format: JSON Lines (gzip) via Amazon S3", "~1 MB (gzip) per file on average", "Free
  subscriptions have no end date and may be canceled any time.", "We do not offer refunds."; a related Techmap
  listing offers a DACH feed with "Liechtenstein (LI) and Luxembourg (LU) at no extra cost".
- ADEM's dataset description links a dashboard (https://skillopendata.shinyapps.io/skillopendata_dashboard/) and
  its method paper ("Evaluating ESCO Skill Classifiers", https://doi.org/10.1177/18747655251395229); it adds
  "Positions" (open positions per vacancy) to the variables.
