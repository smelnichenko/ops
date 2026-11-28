# Hungary (HU) - free online job data sources: research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`, no added headers, one
capped GET per URL, redirects not followed automatically) and web search for finding pages. No account, key or
login was used. Requests made, per host: www.profession.hu 2, ivsz.hu 2 (one 404), data.europa.eu 1 (plus those
shared with the other files of this pass), and 1 each to vmp.munka.hu, nfsz.munka.hu and
kozszolgallas.ksz.gov.hu (all three failed on the certificate), kozigallas.gov.hu (redirect), www.cvonline.hu,
jobline.hu, www.e-cegjegyzek.hu and e-justice.europa.eu; for the paid products, 1 each to njt.jog.gov.hu and
www.opten.hu.

## Takeaway

Hungary has no free vacancy data for programs that this pass could confirm. The two state portals - the
employment service's Virtual Labour Market Portal (vmp.munka.hu) and the public-service job portal, which now
redirects from kozigallas.gov.hu to kozszolgallas.ksz.gov.hu - could not be read at all: their servers' certificate
chains do not verify for a plain client, and verification was not switched off. No vacancy dataset and no company
dataset from Hungary is in the European data portal; the only Hungarian catalogue there holds statistics. The
largest commercial board, Profession.hu, publishes one RSS feed of its newest adverts and admits robots to it by
name in robots.txt, while closing its terms pages to robots. The company register is free only as a look-up, one
company at a time, on a script-built page; everything further is charged. EURES lists only 1,154 vacancies for
Hungary. Of the five countries of this pass Hungary offers the least.

## Sources

### Nemzeti Foglalkoztatási Szolgálat - Virtuális Munkaerőpiac Portál (VMP)
- Publisher: Nemzeti Foglalkoztatási Szolgálat (NFSZ; National Employment Service).
- Documentation: none read.
- Data or endpoint: https://vmp.munka.hu/ (web portal).
- Holds: vacancies registered with the employment service; search, registration, CV upload and application
  (EURES Hungary's page, search summary). Not examined.
- Access: web only as far as known; no open-data dump, API or feed turned up in search.
- Registration or key: not established. Cost: free.
- Licence or terms (exact wording, with URL): not read.
- Usable for own job search: unclear - the portal could not be read (certificate chain not verifiable), so its
  terms and robots.txt are unknown.
- Volume: not read. On EURES 1,154 vacancies had a workplace in Hungary on 2026-11-28 (EU-wide file).
- Update cycle: not read.
- Seen on 2026-11-28: GET https://vmp.munka.hu/robots.txt -> no answer: curl error 60 ("SSL certificate problem:
  unable to get local issuer certificate"). GET https://nfsz.munka.hu/ -> the same error. Verification was not
  switched off; both hosts were dropped after one request each.
- Caveats: third-party statements, not checked: a scraper listing on apify.com says the portal "doesn't expose
  a JSON API", "does rate-limit by IP", and that the employer's name "is not available to anonymous
  (non-logged-in) users".

### Közszolgálati Állásportál (KÖZSZOLGÁLLÁS) - public-service vacancies
- Publisher: the government's Personnel Centre (a decree defines KÖZSZOLGÁLLÁS as "közszolgálati állásportál,
  amely a személyügyi központ által üzemeltetett elektronikus rendszer és portál" - search summary of
  net.jogtar.hu).
- Data or endpoint: https://kozigallas.gov.hu redirects to https://kozszolgallas.ksz.gov.hu .
- Access: web only as far as known; no feed found by search.
- Licence or terms (exact wording, with URL): not read.
- Usable for own job search: unclear - the portal could not be read.
- Seen on 2026-11-28: GET https://kozigallas.gov.hu/robots.txt -> 302 to https://kozszolgallas.ksz.gov.hu ; GET
  https://kozszolgallas.ksz.gov.hu/robots.txt -> no answer: curl error 60 (certificate chain not verifiable).
  The host was dropped.
- Caveats: press reported the portal unreachable for days in July 2023 (search results).

### Vacancy datasets on the national open data portal
- None found. A search of data.europa.eu limited to Hungary (`álláshirdetés állás cégjegyzék`) returned 15
  records, all tables of the Central Statistical Office (KSH) from the catalogue "kozadatportal": registered job
  seekers, vacancy counts and rates by industry and occupation group, earnings. No dataset of adverts and no
  company register. No Hungarian dataset is flagged high-value there.
- Seen on 2026-11-28: one search request -> 200, application/json, 349,673 bytes.

### Profession.hu
- Publisher: profession.hu Kft. (name from the board's own premium-service terms, search summary).
- Documentation: user terms at https://www.profession.hu/ff/contract/ and general terms under
  `/aszf/contract/` - not requested: robots.txt closes both paths, and the terms' PDF copies, to robots.
- Data or endpoint: RSS feed https://www.profession.hu/allasok?rss ; the site https://www.profession.hu .
- Holds: the feed - RSS 2.0, the 15 newest adverts, each with `title`, `link` (the advert's page; its address
  contains the employer's name), `guid`, `pubDate` and a `description` holding the first lines of the duties;
  no employer, place or salary field. The channel title gives the board's size: "Állások, munkák és
  állásajánlatok - 16734 db - 2026 November".
- Access: feed (RSS) for the newest adverts; otherwise web only. No API for reading was found.
- Registration or key: none. Cost: free for job seekers.
- Licence or terms (exact wording, with URL): terms not read. robots.txt (https://www.profession.hu/robots.txt),
  all agents: account, application and employer-area paths closed; "Disallow: /en/"; "Disallow: /cegek?*page=";
  "Disallow: *?rss$" with "Allow: /allasok?rss$"; "Disallow: /ff/contract/", "Disallow: /aszf/contract/",
  "Disallow: *felhasznalasi*feltetelek*.pdf" and other terms and privacy PDFs; six sitemaps. List and advert
  pages (`/allasok...`, `/allas/...`) are not closed.
- Usable for own job search: unclear - the terms were not read (the board closes them to robots); the feed of
  the newest adverts is published and admitted to robots by name.
- Volume: 16,734 adverts by the feed's own title; 15 in the feed.
- Update cycle: continuous (items stamped 17:00 to 18:05 UTC on the day).
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 1,896 bytes; GET /allasok?rss -> 200,
  application/rss+xml, 13,236 bytes, 15 items.
- Caveats: a feed of 15 items shows a few hours of new adverts only; other RSS addresses are closed to robots.

### CVonline.hu and Jobline.hu
- CVonline.hu (Alma Career's Hungarian board per its terms' file names in search results; publisher not
  confirmed on a page read): robots.txt (https://www.cvonline.hu/robots.txt) is the Drupal default with
  "User-agent: * Crawl-delay: 10" and "Disallow: /search/", "/admin/", "/user/..." paths. Terms not read.
- Jobline.hu: robots.txt (https://jobline.hu/robots.txt) holds only a preamble of comments on "content signals"
  and no rule line (1,248 bytes). Terms not read.
- Usable for own job search: unclear for both - terms not read; no feed found.
- Seen on 2026-11-28: one GET each -> 200, text/plain (2,189 and 1,248 bytes).

### No Fluff Jobs (Hungarian edition)
- The Polish board's Hungarian edition (`/hu/`): robots.txt closes `/hu/posting/` and `/api/` to every agent -
  see this study's Poland file. Usable for own job search: no (same clause).

### EURES
- 1,154 vacancies with a workplace in Hungary on 2026-11-28 - "far below what their employment services list
  at home" in the words of this study's EU-wide file. Whether the employment service passes its vacancies on in
  full was not established.

### Official vacancy statistics
- Skipped by the brief.

## Through the employers

### Business register
- Publisher: Igazságügyi Minisztérium (Ministry of Justice), Céginformációs és az Elektronikus Cégeljárásban
  Közreműködő Szolgálat (Company Information Service); the register is kept by the courts of registration.
- Documentation: Hungary's own text on the European e-Justice Portal,
  https://e-justice.europa.eu/topics/registers-business-insolvency-land/business-registers-eu-countries/hu_en
  (last update 19/09/2016).
- Data or endpoint: https://www.e-cegjegyzek.hu/ ("Cégszolgálat Ingyenes Céginformáció"; the free look-up at
  `https://www.e-cegjegyzek.hu/?ceginformacio`).
- Holds: per the e-Justice text, free for each company: "corporate registration number; company name; head
  office (székhely); business facility(ies) (telephelyek); branch(es) (fióktelepek); activity(ies); issued share
  capital; tax number; whether bankruptcy, liquidation or final settlement proceedings have been initiated";
  and, updated "on the first day of each week", the stored company extract ("tárolt cégkivonat") with owners
  and representatives. Against the eight minimum attributes: name, number, registered office and activity are
  named; status only as proceedings; legal form and registration date are not named in that list. A website or
  e-mail field is not named there (the company extract was not seen).
- Access: **web look-up, one company per request, on a page built by script**; no bulk file and no documented
  free API. Documents and certified copies "can be obtained against payment of an administrative fee".
- Registration or key: none for the look-up (not tested).
- Cost: "The contents of the Hungarian business register are accessible to the above mentioned extent, free of
  charge [...]. Accessing all further content is subject to a charge."
- Licence or terms (exact wording, with URL): not read on the publisher's site (script page).
- Usable for own job search: unclear - free for single look-ups by a person; nothing was found that offers it
  to programs, and the page gave no text to a plain client.
- High-value dataset: not published as one as far as found - no Hungarian dataset on data.europa.eu carries the
  high-value flag, and no bulk or API offer was seen.
- Volume: not stated. Update cycle: weekly for the stored extract.
- Seen on 2026-11-28: GET https://www.e-cegjegyzek.hu/ -> 200, text/html, 2,514 bytes (a shell that loads
  `/js/occsz/occsz.js`; no content); GET of the e-Justice page -> 200, text/html, 66,333 bytes.
- Caveats: third-party statements, not checked: the free service is "informational only", sits behind a
  CAPTCHA, and Hungarian law excludes from it requests that would yield all or a significant part of the
  register; machine access is paid, "by agreement or through a reseller" (companydata.com, infobelpro.com;
  search summaries). Paid resellers named in search results: Opten, Dun & Bradstreet. The official text read is
  ten years old.

### Applicant-tracking vendors seen in the country

| Vendor | Local or international | Public feed for an employer's board (format, key?) | Documentation URL | Basis for "used here" |
|---|---|---|---|---|
| (none listed) | - | - | - | No vendor's own documentation or customer page for Hungary was opened today |

### Links to employers' own pages
- Profession.hu's feed and sitemaps point to adverts on the board, not to employers' pages; the board has
  company pages (`/cegek`, paged lists partly closed in robots.txt; not requested).
- EURES: the vacancy record carries the employer's name, legal ID and website (EU-wide file) - for the 1,154
  Hungarian vacancies there.
- The company register's free look-up: whether it shows a website was not seen.

### Employer directories
- IVSZ (the ICT association of Hungary), https://ivsz.hu/tagok/ ("Az IVSZ tagvállalatai"): member companies
  with the date each joined (e.g. "A(z) 4iG Nyrt. 1994.09.02 óta az IVSZ tagja."), some with a link to the
  company's site (19 distinct outside links in the page received, a few of them the association's own
  partners). Terms and robots.txt not read. GET /tagjaink/ -> 404; GET /tagok/ -> 200, text/html, 174,127 bytes.
- No other directory was opened.

### Archives of past adverts
None found: no dataset on data.europa.eu, and neither state portal could be read. No search of Kaggle, Zenodo
or Hungarian research repositories was made.

## Paid products

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| Company information from the register (Céginformációs Szolgálat, Ministry of Justice) | Official documents on one company from the national company register system: certificate of single data ("cégbizonyítvány"), a card with name, seat, statistical and tax numbers ("névjegy"), extract of all current data ("cégkivonat"), copy with current and deleted data ("cégmásolat"), filed documents and accounts; notices of changes; and data grouped by chosen criteria ("csoportosított céginformáció") | Decree 1/2006. (VI. 26.) IRM, § 9(1), as in the national law database on 2026-11-28: "a) [...] 2300 Ft-ot, illetve névjegyenként 1700 Ft-ot"; "b) [...] cégenként 3400 Ft-ot" (extract); "c) [...] cégenként 5700 Ft-ot" (copy); "d) a 2. § (2) bekezdésében megjelölt esetben cégbizonyítványonként 700 Ft-ot, névjegyenként 350 Ft-ot, cégkivonatonként 1000 Ft-ot, valamint cégmásolatonként 1700 Ft-ot"; "f) [...] cégiratonként 1700 Ft-ot"; accounts "beszámolónként 4600 Ft-ot"; change notices free for up to ten companies, otherwise "cégenként havi 35 Ft-ot". The fee for grouped information was not found in the passages read | Anyone, on a form to the service; issued after the fee is paid | https://njt.jog.gov.hu/jogszabaly/2006-1-20-1U |
| Company Database, contact data, marketing lists, API (OPTEN Informatikai Kft., opten.hu) | A commercial company-information database: "Company Database" services, a "Contact data form" ("you can easily view the contact data information of your potential customers and suppliers"), "Marketing list", "Market Map – self-service marketing database", and "Database consolidation (API, SOAP), data cleaning" | Not published on the page read (2026-11-28) | Not stated on the page | https://www.opten.hu/ceginformacios-szolgaltatasok?lang=en |

Checked and nothing sold: (2) the employment service - nothing could be read (its sites do not pass
certificate verification) and no paid or partner feed turned up in search; (3) Profession.hu - no official
data, feed or API product for reading adverts was found by search; its "Profession Connect" takes adverts in
from employers' systems as XML (search summary of dev-connect.profession.hu). Which case § 2(2) of the decree
describes (the cheaper set of fees) was not read. Cross-border data vendors are left to this study's EU-wide
file.

## Not free or not allowed

- No Fluff Jobs (Hungarian edition): adverts' pages and API closed to every robot in robots.txt.
- Company register beyond the single look-up: charged; bulk and machine access by paid agreement or reseller
  (third-party statements).
- The two state portals: not readable by a client that verifies certificates (a technical obstacle, not a
  clause).
- Profession.hu: terms closed to robots; RSS addresses other than `/allasok?rss` closed to robots.

## Gaps

- **VMP and KÖZSZOLGÁLLÁS**: nothing read - terms, robots.txt, feeds, fields and volume are all unknown. A
  client with the missing intermediate certificate would be needed; that was outside this pass's rules.
- **Profession.hu**: user terms unread (closed to robots); whether further feeds exist per category. Jobline's
  and CVonline's terms unread; Állás.hu-type boards, Indeed's and LinkedIn's Hungarian pages, Jooble: not
  checked.
- **Company register**: the look-up itself was not operated; fields of the free extract (website, e-mail),
  CAPTCHA and the legal bar on bulk requests are from third parties. Tax-authority (NAV) and statistical-office
  (KSH) company lists were not looked at.
- **Vendors**: none examined. **Directories**: only IVSZ's first page.
- **Archives**: none found; research repositories not searched.
- **EURES**: why Hungary's count is so low was not established.
