# Slovenia (SI) - free online job data sources: research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`, no added headers, one
capped GET per URL, redirects not followed automatically; followed by hand where they stayed on the same site)
and web search for finding pages. No account, key or login was used. Requests made, per host: www.mojedelo.com 3
(one a redirect), data.europa.eu 3 (plus those shared with the other files of this pass; nine in all for the
pass), www.ajpes.si 2, www.ess.gov.si 2, www.gov.si 2, www.bizi.si 2 (one a redirect), and 1 each to
podatki.gov.si (407), www.optius.com and www.deloglasnik.si (403).

## Takeaway

Slovenia's employment service closes its vacancies to programs in plain words: its general terms (last update
December 2025) prohibit "automated browsing, searching or other robots that automatically obtain data" from its
website, applications and portals, the vacancy portal PoiščiDelo.si included. No vacancy dataset was found on the
open data portal, whose catalogue API answered this client with HTTP 407. What is open is small: the government
portal's table of public-sector vacancies, plain HTML with a filter for closed notices, and the private boards'
pages (MojeDelo's terms could not be read; one board answered 403). For the employer route, the business
register (AJPES) gives only a basic list for free - registration number, name, address, legal form, twice a
month on the open data portal - and a look-up limited to 100 hits after free registration; the full register in
bulk or by web service is sold by a published tariff, from 173 EUR for 500 queries to 16,335 EUR a year for
everything with daily changes. A commercial directory (Bizi) sells an API with telephone, e-mail and website
fields.

## Sources

### Zavod RS za zaposlovanje - vacancies on ess.gov.si and PoiščiDelo.si
- Publisher: Zavod Republike Slovenije za zaposlovanje (ZRSZ; Employment Service of Slovenia, ESS), Rožna
  dolina, Cesta IX/6, Ljubljana.
- Documentation: "General Terms and Conditions with Privacy Statement",
  https://www.ess.gov.si/en/general-terms-and-conditions ("Last update: December 2025").
- Data or endpoint: https://www.ess.gov.si (vacancy search) and the portal PoiščiDelo.si. No open-data dump,
  documented API or feed was found.
- Holds: vacancies employers report to the service (157,384 were reported in 2024 - search summary of the
  service's monthly bulletin). Not examined.
- Access: web only, for people.
- Registration or key: none to search (not tested). Cost: free.
- Licence or terms (exact wording, with URL): the terms, section 3: "It is prohibited to use automated browsing,
  searching or other robots that automatically obtain data from the ESS’s website, from web applications,
  portals or programmes of the ESS or in some other way automatically browse the website, applications, portals
  or programmes or communicate with them. Meta searching on the website, applications, portals and programmes of
  the ESS is prohibited, except for searching through the use of general web browsers." Also: "Information and
  documents published on the ESS’s website may not be copied, reproduced, altered, sent by ordinary or
  electronic mail or distributed in some other way without the express written permission of the owner of the
  website." and "the use of any element from the ESS’s website in any way other than exclusively for personal,
  non-commercial purposes is strictly prohibited." robots.txt (https://www.ess.gov.si/robots.txt): "User-agent: *
  Allow: /" with technical paths and parameter addresses (`/*?id=*`, `/*cHash`) closed.
- Usable for own job search: no - "It is prohibited to use automated browsing, searching or other robots that
  automatically obtain data from the ESS’s website, from web applications, portals or programmes of the ESS".
- Volume: not read. On EURES 3,085 vacancies had a workplace in Slovenia on 2026-11-28 (EU-wide file).
- Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 340 bytes; GET of the terms -> 200, text/html, 152,137
  bytes. After reading the terms no further request was made to the site.
- Caveats: the terms and robots.txt disagree (robots.txt admits every agent); the terms are the stricter text.
  A scraper of the service is sold on apify.com, whose listing says it "talks directly to ZRSZ's own public JSON
  API" (search result; not an offer of the service). The terms describe the transfer of jobseekers' profiles to
  the EURES portal under Regulation (EU) 2016/589.

### GOV.SI - "Delovna mesta" (public-sector vacancies)
- Publisher: the Government of Slovenia's portal GOV.SI.
- Documentation: none found for reading by program.
- Data or endpoint: https://www.gov.si/zbirke/delovna-mesta/ (list pages with `?start=`).
- Holds: a table "Seznam razpisov za prosta delovna mesta": title, date of publication, application deadline,
  institution, kind of notice (public competition, internal competition, posts abroad, international
  organisations, other vacancies), kind and type of employment, status. A filter separates notices "V teku"
  (open) from "Zaključeno" (closed). Each notice has its own page.
- Access: web only - but plain server-rendered HTML; no feed link in the page.
- Registration or key: none. Cost: free.
- Licence or terms (exact wording, with URL): the portal's legal notice was not read. robots.txt
  (https://www.gov.si/robots.txt), whole file: "User-agent: * Disallow: /admin Disallow: /resources Disallow:
  /pomoc" and a sitemap.
- Usable for own job search: unclear - no terms were read; robots.txt leaves the collection open.
- Volume: 20 notices a page, 7 pages of open notices (about 140).
- Update cycle: continuous (newest notice dated 27. 11. 2026).
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 112 bytes; GET /zbirke/delovna-mesta/ -> 200,
  text/html, 70,792 bytes.
- Caveats: state bodies only; whether municipalities and public institutes publish there was not established.

### Vacancy datasets on the national open data portal (OPSI, podatki.gov.si)
- None found. The portal's own catalogue API refused this client: GET
  `https://podatki.gov.si/api/3/action/package_search?q=prosta delovna mesta` -> **407** "Proxy Authentication
  Required" (Apache); the host was dropped. Through data.europa.eu, searches limited to Slovenia for `prosta
  delovna mesta` (460 hits) and for the employment service and employers (8,890 hits) showed only the Statistical
  Office's vacancy statistics among relevant records; no record of the employment service's vacancies appeared
  among the first results.
- No Slovenian dataset on data.europa.eu carries the high-value flag.

### MojeDelo.com
- Publisher: not read (the site's pages are script shells).
- Documentation: terms at https://www.mojedelo.com/splosni-pogoji - a script page with no text for a plain
  client.
- Data or endpoint: https://www.mojedelo.com ; no feed or API for reading was found.
- Access: web only. Registration or key: none to browse. Cost: free for job seekers.
- Licence or terms (exact wording, with URL): terms not read. robots.txt (https://www.mojedelo.com/robots.txt),
  whole file: "User-agent: * Disallow: /oglas/predogled/ Disallow: /en/job-ad/preview/ Allow: / Sitemap:
  http://www.mojedelo.com/sitemap.xml".
- Usable for own job search: unclear - the terms could not be read; robots.txt closes only advert previews.
- Volume: not read. Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, 126 bytes; GET /pogoji-uporabe -> 301 to /splosni-pogoji -> 200,
  text/html, 5,323 bytes (title "Moje delo", no text).
- Caveats: none.

### Optius.com and Deloglasnik.si
- Optius.com: robots.txt (https://www.optius.com/robots.txt), whole file: "User-agent: * Disallow: /admin Allow:
  / Sitemap: https://www.optius.com/sitemap.xml". Terms not read. Usable for own job search: unclear.
- Deloglasnik.si: GET https://www.deloglasnik.si/robots.txt -> **403** (an HTML block page of 4,449 bytes); the
  host was dropped. Usable for own job search: unclear - the site refused this client; no terms read.
- Seen on 2026-11-28: one GET each.

### EURES
- 3,085 vacancies with a workplace in Slovenia on 2026-11-28 (EU-wide file). The employment service's terms
  cite the EURES Regulation for passing data on.

### Official vacancy statistics
- Skipped by the brief.

## Through the employers

### Business register
- Publisher: Agencija Republike Slovenije za javnopravne evidence in storitve (AJPES), for the Poslovni
  register Slovenije (PRS; Slovenian Business Register), which covers companies, sole traders, associations and
  other business subjects.
- Documentation: "Uporaba podatkov Poslovnega registra Slovenije (PRS)",
  https://www.ajpes.si/Doc/AJPES/UpravniPostopki_ZDSMA/Uporaba_podatkov_Poslovnega_registra_Slovenije.pdf (file
  last modified 22 July 2026); fees at https://www.ajpes.si/Registri/Poslovni_register/Nadomestila ; the open
  data record "Poslovni register Slovenije" in the national catalogue (read through data.europa.eu).
- Data or endpoint: free - the list on the open data portal,
  `https://podatki.gov.si/dataset/9ee1a9aa-c224-4995-b2ad-3760d7af0748/resource/beb70929-3d0d-41c6-9af2-25d525d906d3/download/opsiprs.csv`
  (also XML and ZIP), and the search application ePRS on ajpes.si. Paid - AJPES's FTP server, the web service
  wsPrsInfo, and extracts prepared by hand.
- Holds: the free list - "Pri posameznem poslovnem subjektu so tako dostopni podatki o matični številki,
  popolnem imenu, poslovnem naslovu, pravnoorganizacijski obliki ter registrskem organu" (registration number,
  full name, business address, legal form, registering authority). Against the eight minimum attributes: name,
  number, address and legal form; no status, registration date or activity code is named. The paid sets come as
  a "minimal", a "narrower" and a "wider" set ("v minimalnem, ožjem in širšem naboru podatkov PRS"); their field
  lists were not read, so whether the wider set carries a website or e-mail address is not confirmed. Extracts
  by hand can be selected "po dejavnostih SKD, [...] po velikosti" (by activity, by size).
- Access: free - **bulk file of the basic list** and a look-up; paid - bulk with daily, weekly or monthly
  changes, and an API per subject.
- Registration or key: the list - none stated. ePRS - "vsem uporabnikom, ki se brezplačno registrirajo, na voljo
  tudi iskalnik ePRS [...] Število zadetkov je omejeno na največ 100" (free registration; at most 100 hits).
  The web service - user name and password ("Na zahtevo pošljemo testno uporabniško ime in geslo").
- Cost: the list and ePRS free; the rest by tariff (see "Paid products").
- Licence or terms (exact wording, with URL): AJPES's document: "Uporabnikom je za ponovno uporabo brezplačno
  javno dostopen seznam subjektov, vpisanih v PRS, z osnovnimi javnimi podatki na portalu OPSI (Odprti podatki
  Slovenije). Seznam se osvežuje dvakrat mesečno." and "Za pridobitev podatkov PRS za pridobitni namen AJPES
  zaračuna nadomestilo na podlagi Tarife nadomestil za ponovno uporabo informacij javnega značaja Poslovnega
  registra Slovenije". The catalogue record names no licence.
- Usable for own job search: yes for the free list (AJPES states it is free for re-use) - but only numbers,
  names, addresses and legal forms; unclear for ePRS (needs a registered account); the rest is paid.
- High-value dataset: not published as one as far as found - the catalogue record is not flagged high-value on
  data.europa.eu, and no Slovenian dataset there is. The free list lacks the activity code, status and
  registration date the EU rule lists; the fuller data is sold.
- Volume: not stated.
- Update cycle: the free list "dvakrat mesečno"; the register itself "Podatki se osvežujejo dnevno".
- Seen on 2026-11-28: GET of AJPES's document -> 200, application/pdf, 267,625 bytes; GET of the fee page -> 200,
  text/html, 61,860 bytes; the catalogue record in a data.europa.eu search answer -> 200. The list file was not
  fetched (its host answered 407 to this client's first request). ePRS was not opened.
- Caveats: a search summary of AJPES's financial plan for 2026 says a decision allowing AJPES to charge for
  re-use of several registers "expires on 24.4.2026"; the fee page read today still lists the fees. AJPES also
  publishes a description of a REST service "restPrsInfo" for developers (search result; not opened).

### Applicant-tracking vendors seen in the country

| Vendor | Local or international | Public feed for an employer's board (format, key?) | Documentation URL | Basis for "used here" |
|---|---|---|---|---|
| (none listed) | - | - | - | No vendor's own documentation or customer page for Slovenia was opened today |

### Links to employers' own pages
- GOV.SI's vacancy table names the institution of each notice and links to the notice on the portal itself.
- The free PRS list has no website field; Bizi's paid API lists "WWW naslov" and "E-pošta" among its attributes.
- EURES: the vacancy record carries the employer's name, legal ID and website (EU-wide file).

### Employer directories
- Bizi.si (TSmedia): a commercial business directory; its paid API is in the table below. Its free pages and
  terms were not read.
- No free directory with websites was opened (no trade association list was looked for).

### Archives of past adverts
None found as data. GOV.SI's collection can show closed notices ("Zaključeno") of state bodies, as web pages.
The employment service publishes none and forbids robots. No search of Kaggle, Zenodo or Slovenian research
repositories was made.

## Paid products

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| PRS data on AJPES's FTP server (AJPES) | All units of the business register, state at month end plus changes, in the narrower or wider data set; txt, Access, xml | Per year, without VAT (with 22% VAT): with daily changes 16,335.00 EUR narrower / 22,052.00 EUR wider (19,928.70 / 26,903.44); weekly 13,068.00 / 17,642.00 (15,942.96 / 21,523.24); monthly 10,890.00 / 14,702.00 (13,285.80 / 17,936.44). Court-register subjects only: 5,445.00 / 7,351.00 (6,642.90 / 8,968.22). Sole traders only: 3,267.00 / 4,410.00 (3,985.74 / 5,380.20). As on the page on 2026-11-28 | Natural or legal persons, by order form; the fee is charged for use "za pridobitni namen" (for gain) | https://www.ajpes.si/Registri/Poslovni_register/Nadomestila |
| PRS web service wsPrsInfo (AJPES) | Data on single business subjects straight into the buyer's system, xml; minimal, narrower or wider set | Per year, without VAT (with VAT), for up to 500 / 1,000 / 2,000 / 5,000 chosen subjects: minimal 247.00 / 445.00 / 889.00 / 2,223.00 EUR (301.34 / 542.90 / 1,084.58 / 2,712.06); narrower 333.00 / 600.00 / 1,200.00 / 3,001.00 (406.26 / 732.00 / 1,464.00 / 3,661.22); wider 450.00 / 810.00 / 1,621.00 / 4,051.00 (549.00 / 988.20 / 1,977.62 / 4,942.22). For up to 500 queries, paid in advance: minimal 173.00 (211.06), narrower 233.00 (284.26), wider 315.00 (384.30). As on the page on 2026-11-28 | As above; a test user name on request | https://www.ajpes.si/Registri/Poslovni_register/Nadomestila |
| PRS selection on a single order (AJPES) | An extract by the buyer's criteria (area, legal form, date of entry, activity, size), Access or Excel | Without VAT (with VAT): 32.00 EUR narrower / 43.00 EUR wider per 500 units begun (39.04 / 52.46); the whole collection 7,623.00 / 10,291.00 (9,300.06 / 12,555.02); summary figures 16.30 EUR per hour of work (19.89). As on the page on 2026-11-28 | As above | https://www.ajpes.si/Registri/Poslovni_register/Nadomestila |
| Bizi API "Clean Basic" / "Clean Premium" (TSmedia, bizi.si) | Company attributes by registration number, synchronised daily; the page's attribute list includes telephone, e-mail, website ("WWW naslov"), activity, number of employees, key persons; Premium adds account blocks and financial figures | "Že od 69 EUR +DDV/mesec" (Basic) and "Že od 138 EUR +DDV/mesec" (Premium); "Zaračunava se letno. Cena osnovnega paketa vključuje 4.000 matičnih številk." As on the page on 2026-11-28 | By enquiry ("Pošlji informativno povpraševanje") | https://www.bizi.si/storitve/api-dostop/ |
| Bizi search API (TSmedia, bizi.si) | Search of all legal subjects by name, address, registration or tax number | "2.299 EUR +DDV/leto". As on the page on 2026-11-28 | By enquiry | https://www.bizi.si/storitve/api-dostop/ |

Amounts are written here with a decimal point; the pages write them in Slovenian notation (for example
"16.335,00"). Checked and nothing sold: the employment service offers no paid or partner feed that was found
(its terms forbid robots and meta-search outright); MojeDelo - no data or API product found (site unreadable for a plain
client, nothing in search). Which attributes belong to Bizi's Basic and which to Premium is shown by marks in the
page's table that the text rendering did not keep. The content of AJPES's "narrower" and "wider" sets was not
read.

## Not free or not allowed

- Employment service (ess.gov.si, PoiščiDelo.si): robots and automated reading prohibited by the terms.
- Business register beyond the basic list and the 100-hit look-up: paid by tariff.
- Open data portal's catalogue API: HTTP 407 to this client; Deloglasnik.si: HTTP 403 (technical refusals).

## Gaps

- **Employment service**: volume, fields and any partner arrangement are unknown (nothing was requested after
  the terms were read).
- **GOV.SI**: the portal's legal notice was not read; coverage beyond state bodies not established.
- **Open data portal**: its catalogue could not be queried directly; the search ran on data.europa.eu's copy
  only, so a vacancy dataset there cannot be ruled out. The free PRS list was not fetched: its size, columns and
  licence text are unconfirmed.
- **Boards**: MojeDelo's terms unreadable; Optius' terms unread; Deloglasnik refused; Zaposlitev.net-type
  boards, Indeed's and LinkedIn's Slovenian pages, Jooble: not checked.
- **AJPES**: field lists of the paid sets (website, e-mail, activity, size) not read; whether a non-commercial
  buyer pays; ePRS not opened; the restPrsInfo description not opened; the status of charging after 24.4.2026
  (search summary) not resolved.
- **Vendors**: none examined. **Directories**: no free one found. **Archives**: none found.
