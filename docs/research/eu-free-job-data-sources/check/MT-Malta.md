# Malta (MT) - check of the research

Checked on 2026-11-28 (19:52-19:54 UTC). Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`), no
added headers, no `-L` (one redirect of the Malta Business Registry followed by hand, same publisher), one request
at a time. Data: a 2 MB cap and small samples; terms of use, price lists and documentation: a 20 MB cap, read
whole and searched in English (robot, automat, scrap, crawl, spider, extract, reproduc, copy, database, prohibit,
data mining, systematic, artificial intelligence, bulk, harvest). One web search, for finding the registry's fee
page. No account, key or login. Requests per host: openapi.baros.mbr.mt 4, jobsinmalta.com 3,
keepmeposted.com.mt 3, www.mbr.mt 3, jobsplus.gov.mt 2, data.europa.eu 2 (and two shared with the other files of
this pass). No request to recruitment.gov.mt, portal.data.gov.mt or support.talexio.com: what depends on them is
UNVERIFIED (blocked). No vacancy page of Jobsplus, no feed of JobsinMalta, no employer's board and no vendor data
endpoint was requested. Request log: `evidence/request-logs/southwest-europe-check.tsv`.

The research file has the section "Through the employers"; it is checked below (claims 20-34).

## Corrections and unverified claims (apply these first)

- WRONG (claims 11 and 13, and the takeaway): **JobsinMalta has terms of use, and they forbid automated data
  collection.** The home page's footer links "Privacy Policy and Terms & Conditions" to
  https://jobsinmalta.com/privacy-policy , a page titled "Privacy Policy, Terms & Conditions and Cookie Policy
  for jobsinmalta.com" ("Last updated: 03/03/2023"). Its "Terms of use" say: "You must not conduct any
  systematic or automated data collection activities (including without limitation scraping, data mining, data
  extraction and data harvesting) on or in relation to this website without jobsinmalta’s express written
  consent." The same words stand in its list of prohibited uses ("... on or in relation to this Site or any
  services provided via or in relation to our Site"). The research's verdict "unclear - no terms of use were
  found" becomes "no"; its takeaway, that JobsinMalta is Malta's best free vacancy source, falls. The site still
  links an "RSS Feed" (`/jobs.rss`) from its home page; whether reading that feed is within the consent the
  terms ask for is the publisher's to say.
- CORRECTED (claim 12): JobsinMalta's publisher is named in those terms: "Jobsinmalta is owned and operated by
  Talexio Ltd ... a limited liability company registered in Malta with company registration number C50568",
  Capital Business Centre, San Gwann. Talexio is the owner, not only the vendor of the employers' side.
- CORRECTED (claim 24): the registry's activity field is filled for a recent company: `C 90000` (registered
  2018-12-20) has `area_of_activity` "Activities of holding companies" - a label in words, not a code. The two
  oldest companies show "No Activity".
- CORRECTED (claim 32): the registry's published price list was read:
  https://www.mbr.mt/website-pages/fee-structure ("Fee Structure") gives only the fee for registering a
  commercial partnership by authorised share capital, in electronic format - "Up to €1,500: €100" up to "Over
  €2,500,000: €1,900". It names no price for documents, extracts, searches or the API packages.
- UNVERIFIED: JobsinMalta's feed itself (claim 10) - its fields, the 20 items, the total of 1,594. Not requested
  once the clause above had been read; the link to it and the count on the home page ("1592 Jobs") were seen.
- UNVERIFIED: the prices of the registry's API packages (claim 31). No amount on the post. The research's search
  summary gave prices per call (EUR 0.01, 0.02, 0.05); today's search summary of the same onboarding document
  speaks of a subscription fee a year for each API. The document's address answered the researcher 404 and was
  not requested again (the host's three requests were spent).
- UNVERIFIED: Keepmeposted's terms (claim 17) - the home page links only `/blog/privacy-policy`, which answered
  301 to `/blog/privacy-policy/`; the host's three requests were then spent. As JobsinMalta keeps its terms on
  such a page, this one may too.
- UNVERIFIED (blocked): the Public Service recruitment portal (claim 7), the national open data portal itself
  (claim 8) and Talexio's documentation of a public jobs interface (claim 28) - no request made. The vendor row
  is not sourced from the vendor's page: drop.
- UNVERIFIED: Jobsplus's vacancy pages, fields and volume (not requested, given its terms); the EURES count of
  5,331; LinkedIn (EU-wide file); the scraper of jobsplus.gov.mt on apify.com; the name of the registry's bulk
  file (it is in neither the specification nor the catalogue record, and none was guessed).

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | Jobsplus's terms: "Not to use any “page-scrape”, “robot”, “spider” or other automatic device, program, algorithm or methodology, or any similar or equivalent manual process, to access, acquire, copy or monitor any portion of the services or any content provided through this website ..." | CONFIRMED | https://jobsplus.gov.mt/terms-of-use -> 200, text/html, 53,558 bytes (23,510 characters, read whole): those words, in a list that follows "You also agree:" under "PROHIBITED USES" | - |
| 2 | Also: "Not to reproduce, duplicate, copy or re-sell any part of the website in contravention of the provisions of these terms and conditions." | CONFIRMED | Same page; and "You may print off copies, and may download extracts, of any page(s) from the website for your personal reference" | - |
| 3 | Jobsplus's robots.txt: "User-agent: * Disallow:" (nothing closed) and a sitemap | CONFIRMED | https://jobsplus.gov.mt/robots.txt -> 200, text/plain, 71 bytes | - |
| 4 | The terms carry no date | CONFIRMED | No date in the text; the footer says "©2025 - Jobsplus" | - |
| 5 | Jobsplus: usable "no" | CONFIRMED | By the clause of claim 1 | - |
| 6 | Jobsplus publishes vacancies on its website only; no feed, API or dataset | NOT DISPROVED | No such thing named in the terms; data.europa.eu (claim 9): four Jobsplus records, all registers of persons, none of vacancies. The vacancy pages were not requested | - |
| 7 | recruitment.gov.mt blocked the client (403, Cloudflare) | UNVERIFIED | Blocked: no request | - |
| 8 | portal.data.gov.mt blocked the client (403) | UNVERIFIED | Blocked: no request | - |
| 9 | No vacancy dataset of Malta on data.europa.eu; Jobsplus's records there are registers of scheme beneficiaries | NOT DISPROVED | data.europa.eu search "vacancies jobs recruitment employment", Malta -> 200, count 25: the statistics office's employment tables and four Jobsplus records without files ("Register of Persons Attending Jobsplus Courses", "Personal Details of Job Seekers", "Register of Beneficiaries Benefiting from the Access to Employment Scheme", "Personal Details of Employed Persons") | - |
| 10 | JobsinMalta's feed: RSS 2.0 with its own fields (categories, specialisations, company id, job type, levels, locality, closing date), 20 items, total 1,594 | UNVERIFIED | Not requested, given the terms read today (claim 11) | - |
| 11 | JobsinMalta: no terms of use are linked from the home page (only `/privacy-policy`) | WRONG | https://jobsinmalta.com/ -> 200, 65,624 bytes: the link's text is "Privacy Policy and Terms & Conditions". https://jobsinmalta.com/privacy-policy -> 200, 77,672 bytes (38,775 characters, read whole): "Terms of use", the two sentences quoted above; also "You are prohibited from using this Site to: sell, rent or sub-license material from the website; reproduce, duplicate, copy or otherwise exploit material on this website for a commercial purpose"; printing pages "for your own personal use" is allowed | Terms exist and forbid systematic or automated data collection without written consent |
| 12 | JobsinMalta's publisher was not read | CORRECTED | Same page: "Jobsinmalta is owned and operated by Talexio Ltd (‘We’, ‘Us’) ... company registration number C50568 ... San Gwann SGN3000, Malta"; the terms "govern your use of the website accessible on www.jobsinmalta.com" | Talexio Ltd |
| 13 | JobsinMalta: usable "unclear" | WRONG | By the clause of claim 11 | no |
| 14 | The home page links the feed (`href="/jobs.rss"`) and shows "View Jobs 1594 Jobs"; employers are sent to account.talexiohr.com and to a help centre on support.talexio.com | CONFIRMED | Home page: "RSS Feed" -> `/jobs.rss`; "1592 Jobs" today; "For employers" -> `https://account.talexiohr.com/...`; "Help Centre for Employers" -> `https://support.talexio.com/hc/en-us/categories/...` | - |
| 15 | JobsinMalta's robots.txt, whole: "Sitemap: https://jobsinmalta.com/sitemap.xml User-Agent: * Allow: /" | CONFIRMED | https://jobsinmalta.com/robots.txt -> 200, text/plain, 68 bytes | - |
| 16 | Keepmeposted's robots.txt, every agent: "Crawl-delay: 30", "Disallow: /blog/wp-admin", "/blog/wp-content/cache", "/trackback", "/*~*", "/*(nav-footer)*" | CONFIRMED | https://keepmeposted.com.mt/robots.txt -> 200, text/plain, 247 bytes: those, and "Allow: /blog/wp-admin/admin-ajax.php" | - |
| 17 | Keepmeposted: a script page with little text; no feed or terms link | UNVERIFIED | https://keepmeposted.com.mt/ -> 200, 57,530 bytes, 1,082 characters of text ("Loading..."); one legal link, `/blog/privacy-policy` -> 301 to the same address with a slash; not read | The terms may sit on the privacy page, as JobsinMalta's do |
| 18 | LinkedIn forbids scraping; Indeed's Maltese presence unchecked; recruiters' boards not examined | UNVERIFIED | Not requested here | - |
| 19 | 5,331 EURES vacancies with a workplace in Malta | UNVERIFIED | EU-wide check, claim 1.11: not recounted | - |
| 20 | Register: a Swagger page and a specification "MBR Open Data API", version 0.1.0 | CONFIRMED | https://openapi.baros.mbr.mt/swaggerui -> 200, text/html, 2,094 bytes; https://openapi.baros.mbr.mt/api/v1/openapi -> 200, application/json, 7,579 bytes: `"title": "MBR Open Data API", "version": "0.1.0"` | - |
| 21 | Three operations: list ("List all compaies", `limit` and `after`), one company by registration number, and "Download a file, such as a complete companies open data in CSV format" | CONFIRMED | Same specification: `GET /api/v1/companies`, `GET /api/v1/companies/{registration_number}`, `GET /api/v1/companies/download/{file_name}` | - |
| 22 | Fields: `name`, `registration_number`, `registration_date`, `type`, `state`, `status_effective_date`, `address`, `street`, `locality`, `postcode`, `country`, `area_of_activity`; no website, e-mail, telephone or number of employees | CONFIRMED | Schema `Company`: exactly those twelve | - |
| 23 | No key: no security scheme, and the list answers without one | CONFIRMED | Specification: `"security": []`, no `securitySchemes`. https://openapi.baros.mbr.mt/api/v1/companies?limit=2 -> 200, application/json, 818 bytes, no key sent: "C 1" (registered 1965-04-19, "Struck Off") and "C 10" (1965-04-23, "Active"), `"pagination":{"limit":2,"has_more":true,"next_cursor":...}` | - |
| 24 | In the two records seen `area_of_activity` was "No Activity"; how well the field is filled is not established | CORRECTED | https://openapi.baros.mbr.mt/api/v1/companies/C%2090000 -> 200, 397 bytes: registered 2018-12-20, "Active", `area_of_activity` "Activities of holding companies", `country` "MALTA", a street address in `address` | Filled, in words, for the one recent company looked up |
| 25 | Licence: "https://creativecommons.org/licenses/by/4.0/" on the catalogue record's distribution | CONFIRMED | https://data.europa.eu/api/hub/search/datasets/4b07f8fa-1df6-4aa4-be73-7d68cef3938f -> 200, 27,963 bytes: distribution "Basic Company Ownership", format API, that licence, access address the Swagger page | - |
| 26 | A high-value dataset: `is_hvd` true, category "Companies and company ownership", Regulation (EU) 2023/138; issued 2025-07-14, modified 2025-09-11; the description lists the regulation's eight attributes; the only such record of a national register among Spain, Portugal, Italy and Malta | CONFIRMED | Same record: all of it. Of the 24 records of the four countries in that category, it is the one from a business register (Spain check, claim 72) | - |
| 27 | The bulk file's name is in neither the specification nor the catalogue record | CONFIRMED | Both read: the path parameter is described as "File name to download" only; the record has one distribution, the Swagger page. No name was guessed | - |
| 28 | Vendors: Talexio's documentation answered 403 with a challenge; a search summary describes a "CareerSites Public Jobs API" | UNVERIFIED | Blocked: no request. Not sourced from the vendor's page: drop | - |
| 29 | Talexio is behind JobsinMalta's employer side | CONFIRMED | Claims 12 and 14; the terms also name "Talexio ATS - refer to the terms of use for using the Talexio applicant tracking system (ATS)" | Talexio Ltd owns and runs the board |
| 30 | Paid: the registry's API packages "for Subject Persons": Company Search, Basic Company Details, Full Company Details ("plus involvements, share capital data and a list of document filings"), Bundle; no price on the page | CONFIRMED | https://www.mbr.mt/post/mbr-s-launch-of-the-api-packages-for-subject-persons -> 200, 1,142,898 bytes: "Package 1 - Company Search API ... Package 2 - Basic Company Details API ... Package 3 - Full Company Details API ... Package 4 - Bundle API: Gives the user access to all the 3 APIs in one application"; no euro amount | - |
| 31 | Paid: EUR 0.01, 0.02 and 0.05 a call (from a search summary of the onboarding document; its address answered 404) | UNVERIFIED | Not requested again. Today's search summary of the same document speaks of a yearly subscription fee for each API; neither was read at source | - |
| 32 | The register's price list for documents and extracts was not read | CORRECTED | https://www.mbr.mt/fees -> 301 to https://www.mbr.mt/website-pages/fee-structure -> 200, 1,156,001 bytes (2,402 characters of text): the table of registration fees quoted above and nothing else | The published fee page covers registration only |
| 33 | Links and directories: the feed's link leads to the advert on the board; JobsinMalta has a `/companies` section; the registry's data has no website field | CONFIRMED | Home page: "Companies" -> `/companies`, with pages like `/companies/<name>-jobs/<number>`; schema of claim 22. The feed's own `link` was not seen (claim 10) | - |
| 34 | No archive of past adverts was found | NOT DISPROVED | data.europa.eu (claim 9): none; the national portal was not requested; JobsinMalta and Jobsplus forbid automated reading | - |

## For a personal job search and applications

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| Jobsplus (public employment service) | no | "Not to use any “page-scrape”, “robot”, “spider” or other automatic device, program, algorithm or methodology ... to access, acquire, copy or monitor any portion of the services or any content provided through this website" |
| Public Service recruitment portal (recruitment.gov.mt) | unclear | Not checked: no request allowed to its host today |
| JobsinMalta (website and feed) | no | "You must not conduct any systematic or automated data collection activities (including without limitation scraping, data mining, data extraction and data harvesting) on or in relation to this website without jobsinmalta’s express written consent." |
| Keepmeposted | unclear | Terms unread; robots.txt asks 30 seconds between requests and closes no vacancy address |
| LinkedIn | no | Its user agreement (EU-wide file); not requested here |
| Malta Business Registry - open data API | yes | Open data, CC BY 4.0, no key; every company with legal form, status, registration date, address and area of activity; no websites |
| Malta Business Registry - API packages | no | For "Subject Persons" only; price not published on the pages read |
| Employers' career sites on Talexio | unclear | The vendor's documentation was not read (no request allowed) |

## Found beyond the research

- **JobsinMalta's terms of use** (see the corrections): on the page the footer calls "Privacy Policy and Terms &
  Conditions". They turn the country's picture round: both Maltese vacancy sources that could be read today
  forbid automated reading - Jobsplus by its terms of use, JobsinMalta by its terms - and what stays usable is the
  registry's company data. Written consent from Talexio Ltd would reopen JobsinMalta's feed.
- **Talexio Ltd (C50568) owns and operates JobsinMalta.**
- **The registry's single-company operation** answers by registration number with a space, written `C%2090000`,
  and shows the activity in words for a recent company.
- **The registry's "Fee Structure" page** lists registration fees only; the redirect from `/fees` leads there.
- data.europa.eu carries Malta's national catalogue: no vacancy or recruitment dataset in it, and Jobsplus's four
  records are registers of persons with no files.
