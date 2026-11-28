# Malta (MT) - free online job data sources: research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`, no added headers), one
capped GET per URL (2 MB, 30 s), redirects not followed automatically and followed by hand only where they stayed
with the same publisher; web search for finding pages. No account, key or login was used. Requests made, per
host: data.europa.eu 4 (three shared with the Spain, Portugal and Italy files), openapi.baros.mbr.mt 3,
jobsinmalta.com 3, jobsplus.gov.mt 2, keepmeposted.com.mt 2, www.mbr.mt 2 (one 404), and 1 each to mbr.mt
(redirect), www.keepmeposted.com.mt (redirect), recruitment.gov.mt (403: host dropped), portal.data.gov.mt (403:
host dropped) and support.talexio.com (403, a challenge page: host dropped).

## Takeaway

Malta's best free vacancy source is a commercial board: JobsinMalta links an RSS feed from its home page
(`/jobs.rss`: the 20 newest of 1,594 vacancies, with category, specialisation, job type, level, locality, closing
date and a company number), its robots.txt allows everything and no terms of use are linked from the page. The
public employment service, Jobsplus, publishes vacancies on its website only, and its terms of use forbid any
"page-scrape", "robot", "spider" or other automatic device or program - so it is closed to a program. The
public-service recruitment portal and the national open data portal both answered this client with a Cloudflare
block ("You are unable to access gov.mt"). On the employer route Malta is the strongest of the four southern
countries looked at together: the Malta Business Registry publishes its company data as an EU high-value dataset
- an open API without a key, CC BY 4.0, with every company's name, number, legal form, status, registration
date, address and area of activity, and a download operation for the complete file - though without websites. No
archive of past adverts was found.

## Sources

### Jobsplus (public employment service)
- Publisher: Jobsplus, Malta's public employment service.
- Documentation: terms https://jobsplus.gov.mt/terms-of-use ; none for reading by program.
- Data or endpoint: https://jobsplus.gov.mt/vacancy (the vacancy pages, linked from the site's pages; not
  requested).
- Holds: "available vacancies published at Jobsplus"; fields not read. Registered users can also be matched to
  vacancies and apply.
- Access: web only; no feed, API or dataset found (the national open data portal could not be searched, see
  below).
- Registration or key: not established for viewing vacancies; an account (e-ID or a Jobsplus account) for the
  personal services.
- Cost: free.
- Licence or terms (exact wording, with URL): https://jobsplus.gov.mt/terms-of-use - "You also agree: ... Not
  to reproduce, duplicate, copy or re-sell any part of the website in contravention of the provisions of these
  terms and conditions. ... Not to use any “page-scrape”, “robot”, “spider” or other automatic device, program,
  algorithm or methodology, or any similar or equivalent manual process, to access, acquire, copy or monitor any
  portion of the services or any content provided through this website, or in any way reproduce or circumvent
  the navigational structure or presentation of the services or any content, to obtain or attempt to obtain any
  materials, documents or information through any means not purposely made available through the website. We
  reserve the right to bar any such activity." robots.txt (https://jobsplus.gov.mt/robots.txt): "User-agent: *
  Disallow:" (nothing closed) and a sitemap.
- Usable for own job search: no - "Not to use any “page-scrape”, “robot”, “spider” or other automatic device,
  program, algorithm or methodology ... to access, acquire, copy or monitor any portion of the services or any
  content provided through this website".
- Volume: not read. On EURES 5,331 vacancies had a workplace in Malta on 2026-11-28 (EU-wide file).
- Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 71 bytes; GET /terms-of-use -> 200, text/html, 53,558
  bytes. The vacancy pages were not requested, given the clause.
- Caveats: the terms carry no date in the text read. A scraper of jobsplus.gov.mt is sold on apify.com (search
  result; not an offer of the source).

### Public Service recruitment portal (recruitment.gov.mt)
- Publisher: the Government of Malta (People & Standards Division, by a search summary of the portal's pages).
- Data or endpoint: https://recruitment.gov.mt/en/discoverjob/Index (list of calls; individual calls at
  `/en/job/...` - addresses from search results).
- Holds: calls for applications in the Public Service; external posts are also published in the Government
  Gazette (search summary).
- Access: not established - the host refused this client.
- Licence or terms (exact wording, with URL): not read.
- Usable for own job search: unclear - nothing could be read.
- Seen on 2026-11-28: GET https://recruitment.gov.mt/robots.txt -> **403**, text/html, 4,540 bytes, a Cloudflare
  page: "Sorry, you have been blocked. You are unable to access gov.mt". The host was dropped.
- Caveats: the block came on the first request; it is a technical refusal and says nothing about the terms.

### National open data portal (portal.data.gov.mt)
- Data or endpoint: `https://portal.data.gov.mt/api/3/action/package_search?q=...`
- Usable for own job search: unclear - the catalogue could not be searched.
- Seen on 2026-11-28: GET of the search API -> **403**, the same Cloudflare block page (5,654 bytes); host
  dropped.
- Caveats: a search summary lists, for Jobsplus on that portal, a register of beneficiaries of an employment
  scheme and no vacancy dataset; data.europa.eu showed no Maltese dataset for "job vacancies" (EU-wide file).
  The Malta Business Registry's record from this portal was read through data.europa.eu (below).

### JobsinMalta
- Publisher: not read (the home page names none in its text; employers' sign-up and help links lead to
  Talexio's account and support sites).
- Documentation: none; the home page links the feed (`href="/jobs.rss"`).
- Data or endpoint: https://jobsinmalta.com/jobs.rss
- Holds: an RSS 2.0 feed with its own namespace ("Vacancies as published on JobsInMalta.com"): channel fields
  `jobsinmalta:total` (1594) and `jobsinmalta:searchmatch`; per item `title`, `link`, `guid`, `description` (the
  first lines of the advert; in the item seen they name the employer), `pubDate`, `enclosure` (the company's logo),
  `jobsinmalta:categories`, `jobsinmalta:specializations`, `jobsinmalta:companyid`, `jobsinmalta:companytype`
  ("Employer"), `jobsinmalta:jobtype`, `jobsinmalta:joblevels`, `jobsinmalta:locality`,
  `jobsinmalta:closingdate`. No salary field and no employer-name field in the item seen.
- Access: RSS feed (20 items in the answer); web pages (`/jobs`, `/companies`).
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): no terms of use are linked from the home page (only
  `/privacy-policy`). robots.txt (https://jobsinmalta.com/robots.txt), whole file: "Sitemap:
  https://jobsinmalta.com/sitemap.xml User-Agent: * Allow: /".
- Usable for own job search: unclear - a public feed is offered and robots.txt allows everything, but no terms
  of use were found to read.
- Volume: 1,594 vacancies ("View Jobs 1594 Jobs" on the home page; the feed's total); 20 per feed answer.
- Update cycle: continuous (the first item is dated 28 October 2026; the feed's order was not examined).
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 68 bytes; GET / -> 200, text/html, 65,595 bytes; GET
  /jobs.rss -> 200, application/xml, 44,096 bytes, 20 items.
- Caveats: whether the feed takes paging or filter parameters was not tested (no second request). The feed's
  `link` goes to the advert on the board, not to the employer.

### Keepmeposted
- Publisher: not read.
- Data or endpoint: https://keepmeposted.com.mt/ (www.keepmeposted.com.mt redirects to it).
- Access: web application (the home page is a script page with little text for a plain client); no feed or
  terms link found in the HTML received.
- Licence or terms (exact wording, with URL): terms not found. robots.txt
  (https://keepmeposted.com.mt/robots.txt), all agents: "Crawl-delay: 30", "Disallow: /blog/wp-admin",
  "Disallow: /blog/wp-content/cache", "Disallow: /trackback", "Disallow: /*~*", "Disallow: /*(nav-footer)*".
- Usable for own job search: unclear - terms not found; robots.txt asks 30 seconds between requests and closes
  no vacancy address.
- Seen on 2026-11-28: GET https://www.keepmeposted.com.mt/robots.txt -> 301; GET
  https://keepmeposted.com.mt/robots.txt -> 200, text/plain, 247 bytes; GET / -> 200, text/html, 57,530 bytes.
- Caveats: volume not read.

### LinkedIn and others
- LinkedIn: not requested; its user agreement forbids scraping (EU-wide prohibited file). Indeed has no folder
  for Malta in its job-postings index (EU-wide file); its Maltese presence was not checked. Recruiters' boards
  (Konnekt, VacancyCentre, Castille) and the classifieds site Maltapark were not examined.

### EURES
- 5,331 vacancies with a workplace in Malta on 2026-11-28 (EU-wide file) - high for the country's size, and
  more than three times JobsinMalta's count; EURES describes a Jobsplus "summer jobs bank" as an online vacancy
  database open to all users (search summary).

### Official vacancy statistics
- Skipped by the brief.

## Through the employers

### Business register
- Publisher: Malta Business Registry (MBR).
- Documentation: https://openapi.baros.mbr.mt/swaggerui (Swagger page) with its specification at
  `https://openapi.baros.mbr.mt/api/v1/openapi` ("MBR Open Data API", version 0.1.0); the catalogue record
  "Basic Company Information" (data.gov.mt, read through data.europa.eu, id
  `4b07f8fa-1df6-4aa4-be73-7d68cef3938f`; issued 2025-07-14, modified 2025-09-11).
- Data or endpoint: `GET https://openapi.baros.mbr.mt/api/v1/companies?limit=N&after=<cursor>` ("List all
  compaies"), `GET /api/v1/companies/{registration_number}` ("Show a company by registration number"), `GET
  /api/v1/companies/download/{file_name}` ("Download a file, such as a complete companies open data in CSV
  format").
- Holds: per company `name`, `registration_number`, `registration_date`, `type` (legal form, e.g. "Limited
  Liability Company - Private Exempt Single Member"), `state` (e.g. "Active", "Struck Off"),
  `status_effective_date`, `address`, `street`, `locality`, `postcode`, `country`, `area_of_activity`.
  - Against the eight minimum attributes: all eight have a field - name, status (with its date), registration
    date, registered office address, legal form, registration number, country, activity. In the two records
    seen `area_of_activity` was "No Activity" and one had no country, so how well the activity field is filled
    is not established.
  - Beyond them: nothing - no website, e-mail, telephone or number of employees.
- Access: API with cursor paging, and a bulk download operation (the file names are not listed in the
  specification or the catalogue record, so the bulk file was not located).
- Registration or key: none - the specification declares no security scheme and the list answered without a
  key.
- Cost: free.
- Licence or terms (exact wording, with URL): the catalogue record's distribution: licence
  "https://creativecommons.org/licenses/by/4.0/".
- Usable for own job search: yes - open data, CC BY 4.0, no key.
- High-value dataset: **yes.** The record carries `is_hvd: true`, the category "Companies and company
  ownership" and Regulation (EU) 2023/138 as applicable legislation; its description lists the regulation's
  eight attributes. It is the only record in that category from Spain, Portugal, Italy and Malta that comes from
  a national business register.
- Volume: not stated (the first registration numbers are "C 1" and "C 10", registered in 1965; the list has
  more pages).
- Update cycle: not stated in the record.
- Seen on 2026-11-28: GET /swaggerui -> 200, text/html, 2,094 bytes; GET /api/v1/openapi -> 200,
  application/json, 7,579 bytes (three operations, schema `Company`); GET /api/v1/companies?limit=2 -> 200,
  application/json, 818 bytes (two companies and `"pagination":{"limit":2,"has_more":true,"next_cursor":...}`).
  GET of the data.europa.eu record -> 200, 27,963 bytes.
- Caveats: version 0.1.0; the catalogue calls the distribution "Basic Company Ownership" although the data is
  basic company information. Separately the MBR sells API packages to "Subject Persons" (see Paid products).

### Applicant-tracking vendors seen in the country

| Vendor | Local or international | Public feed for an employer's board (format, key?) | Documentation URL | Basis for "used here" |
|---|---|---|---|---|
| (none listed) | - | - | - | The one vendor's documentation requested today answered with a challenge page, so it was not opened |

Talexio is the vendor behind JobsinMalta's employer side: the board's home page sends employers to
`account.talexiohr.com` and to a "Help Centre for Employers" on support.talexio.com (seen in the page today).
Its documentation page
(https://support.talexio.com/hc/en-us/articles/38344908704146-ATS-API-Documenataion) answered 403 with a
Cloudflare challenge. A search summary of that article describes a "CareerSites Public Jobs API": read-only
JSON, `GET /api/jobs` on the employer's career-site domain, documented at `<career site domain>/api-docs.html` -
not confirmed today, and no employer's site was requested.

### Links to employers' own pages
- JobsinMalta's feed: `link` leads to the advert on the board; `jobsinmalta:companyid` and the logo identify the
  employer, and the board has a `/companies` section (not requested).
- The MBR data has no website field. EURES: the vacancy record carries the employer's name and website where
  given (EU-wide file), and Malta has 5,331 vacancies there.

### Employer directories
- The MBR open data API: every registered company with legal form, status, address and area of activity (CC BY
  4.0) - no websites.
- JobsinMalta's `/companies` (employers with profiles on the board; not requested; terms as above).
- Not examined: the Malta Gaming Authority's and the Malta Financial Services Authority's public registers of
  licence holders, the Malta Chamber's member directory.

### Archives of past adverts
None found. The open data portal could not be searched (403), JobsinMalta's feed carries live adverts only, and
Jobsplus's site may not be read by program. No search of Kaggle, Zenodo or university repositories was made.

## Paid products

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| API packages "for Subject Persons" (Malta Business Registry) | "Package 1 - Company Search API" (search by name or number: name, registration number, registration date, state), "Package 2 - Basic Company Details API" (plus registered address), "Package 3 - Full Company Details API" ("plus involvements, share capital data and a list of document filings"), "Package 4 - Bundle API" | Not on the page read (2026-11-28). A search summary of MBR's "API Onboarding" document gives EUR 0.01 a Company Search call, EUR 0.02 a Basic Company Details call and EUR 0.05 a Full Company Details call; that document's address answered 404 today, so the figures are unconfirmed | "Subject Persons" (the post's term for the firms with anti-money-laundering duties it addresses) | https://www.mbr.mt/post/mbr-s-launch-of-the-api-packages-for-subject-persons |

Checked and nothing found: (1) the register's price list for documents and extracts was not read (its portal
was not opened). (2) The employment service - no paid or partner feed of Jobsplus was found. (3) The largest
board - no data or API product of JobsinMalta or Keepmeposted was found; the RSS feed is free. (4) No national
seller of company data with websites was checked. A paid feed of Maltese job postings by a cross-border vendor
turned up in search; cross-border data vendors are left to the EU-wide file.

## Not free or not allowed

- Jobsplus: robots, scrapers and any automatic program forbidden by its terms of use (clause above).
- LinkedIn: forbidden by its user agreement (EU-wide file).
- recruitment.gov.mt, portal.data.gov.mt: blocked this client (HTTP 403, Cloudflare).
- MBR's fuller API packages: for "Subject Persons", paid.

## Gaps

- **Jobsplus**: vacancy fields and volume (not requested, given the terms); the date of the terms; whether its
  vacancies reach EURES in full (5,331 there).
- **Recruitment portal and open data portal**: nothing read (403). Whether data.gov.mt holds any vacancy or
  recruitment dataset is unknown.
- **JobsinMalta**: publisher, terms of use, feed parameters (paging, filters), whether the full advert text is
  available in any feed. **Keepmeposted**: publisher, terms, volume. Boards not checked: Konnekt, VacancyCentre,
  Castille, Maltapark, Indeed.
- **MBR**: the bulk file's name and size, update cycle, how complete `area_of_activity` is; prices of the paid
  packages and of documents.
- **Vendors**: Talexio's documentation not opened (challenge page); no other vendor examined.
- **Directories**: the gaming and financial regulators' registers and the Chamber's directory not opened.
- **Archives**: none found; research repositories not searched.
