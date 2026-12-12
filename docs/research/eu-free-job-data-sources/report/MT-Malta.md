## Malta (MT)

| Readable by a program for own job search | Best source | How to read it | Terms in short | Live vacancies | Full text | Update cycle |
|---|---|---|---|---|---|---|
| No | none readable; JobsinMalta's RSS needs written consent | web pages by hand only | Jobsplus and JobsinMalta forbid automated reading | 1,592 on JobsinMalta, its own figure | not established | not established |

**In short.** No vacancy source in Malta may be read by a program. The public employment service Jobsplus forbids any "page-scrape", "robot" or "spider" in its terms of use, and JobsinMalta, owned by Talexio Ltd, forbids "systematic or automated data collection" without its express written consent; the Public Service recruitment portal and the board Keepmeposted are unsettled. The employer route is strong: the Malta Business Registry's open data API gives every company's name, number, legal form, status, dates, address and area of activity, CC BY 4.0, no key, and is on the include list - but it has no websites. What most likely trips a developer up: JobsinMalta links an RSS feed from its home page and its robots.txt allows everything, yet its terms, kept on the page labelled "Privacy Policy and Terms & Conditions", ask for written consent.

[[LISTS]]

### Through the employers

| Company register free | Register and how to get it | Licence | Website or e-mail in the data | Activity codes |
|---|---|---|---|---|
| Yes | MBR Open Data API: JSON, cursor paging, no key | CC BY 4.0 | neither | area of activity in words, no code |

- **Company register:** the Malta Business Registry (MBR) publishes the "MBR Open Data API", version 0.1.0 (https://openapi.baros.mbr.mt/swaggerui ; specification `https://openapi.baros.mbr.mt/api/v1/openapi`). Three operations: `GET /api/v1/companies` with `limit` and `after` (cursor paging), `GET /api/v1/companies/{registration_number}` (a number with a space is written `C%2090000`), and `GET /api/v1/companies/download/{file_name}`, "Download a file, such as a complete companies open data in CSV format" - the file's name is in neither the specification nor the catalogue record, so the bulk file was not located. Fields: `name`, `registration_number`, `registration_date`, `type` (legal form), `state` (e.g. "Active", "Struck Off"), `status_effective_date`, `address`, `street`, `locality`, `postcode`, `country`, `area_of_activity`; no website, e-mail, telephone or number of employees. The activity is a label in words, filled ("Activities of holding companies") for a company registered in 2018 and "No Activity" for the two oldest. The specification declares no security scheme and the list answered without a key. The catalogue record (data.europa.eu id `4b07f8fa-1df6-4aa4-be73-7d68cef3938f`, issued 2025-07-14, modified 2025-09-11) gives the licence https://creativecommons.org/licenses/by/4.0/ and marks it a high-value dataset under Regulation (EU) 2023/138; its distribution is called "Basic Company Ownership". Volume and update cycle are not stated. On the include list. The MBR also sells API packages "for Subject Persons" (paid list); its published "Fee Structure" page (https://www.mbr.mt/website-pages/fee-structure) lists only fees for registering a partnership, no price for documents, extracts, searches or the API packages.
- **Where links to employers' own pages come from:** none found free. The MBR data has no website field. JobsinMalta's adverts link to the board, and its `/companies` section lists employers with profiles, but its terms forbid automated collection. Cross-border, EURES carries the employer's name with its website field often empty (EU-wide list for future investigation).
- **Past adverts (which employers hire for which skills):** none found. Searched: data.europa.eu, which carries Malta's national catalogue (25 records for vacancies, jobs, recruitment and employment: statistical tables and four Jobsplus registers of persons without files); the national portal itself was not requested, and Jobsplus and JobsinMalta forbid automated reading. The Web Data Commons sample of sites with job markup holds no `.mt` host (EU-wide section).

| Applicant-tracking vendor | Public feed for an employer's board | Documentation | Check |
|---|---|---|---|
| Talexio (Talexio Ltd; owns JobsinMalta; "Talexio ATS" named in its terms) | not established: the vendor's documentation was not read | https://support.talexio.com/hc/en-us/articles/38344908704146-ATS-API-Documenataion | unverified |

No other vendor was examined; the cross-border vendors with documented public feeds are in the EU-wide section.

### Caveats and recent changes

- Jobsplus (https://jobsplus.gov.mt/terms-of-use, undated) forbids automated reading of its whole website, although its robots.txt closes nothing; printing copies and downloading extracts "for your personal reference" is allowed. It publishes vacancies on its website; no feed, API or dataset was found (its four records on data.europa.eu are registers of persons). On the exclude list.
- JobsinMalta's terms ("Last updated: 03/03/2023", https://jobsinmalta.com/privacy-policy) name "Talexio Ltd" (company registration number C50568) as owner and operator. The home page links an "RSS Feed" (`/jobs.rss`) and its robots.txt says "User-Agent: * Allow: /"; the feed was not requested. Written consent from Talexio Ltd would reopen it. On the exclude list.
- Keepmeposted (https://keepmeposted.com.mt/) is a script page for a plain client; its robots.txt asks every agent for "Crawl-delay: 30" and closes no vacancy address; its one legal link, `/blog/privacy-policy/`, was not read, and its terms may sit there as JobsinMalta's do. Not on the include list (for future investigation).
- The Public Service recruitment portal (https://recruitment.gov.mt/en/discoverjob/Index) and the national open data portal portal.data.gov.mt could not be checked (no request made). Not on the include list; the recruitment portal is for future investigation.
- EURES held 5,331 adverts with a workplace in Malta on 28 November 2026 (a first-pass count, not recounted), more than JobsinMalta's own figure of 1,592.
- Could not be verified: the fields and size of JobsinMalta's feed; a "CareerSites Public Jobs API" of Talexio (a search summary only); per-call or yearly prices of the MBR's API packages (search summaries of an onboarding document that was not read); a scraper of jobsplus.gov.mt sold on apify.com; LinkedIn (EU-wide list) and Indeed in Malta; the recruiters' boards Konnekt, VacancyCentre and Castille, the classifieds site Maltapark, and the registers of the Malta Gaming Authority and the Malta Financial Services Authority and the Malta Chamber's member directory (not examined).
