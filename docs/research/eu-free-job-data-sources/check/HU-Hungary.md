# Hungary (HU) - check of the research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`), no added headers, no
`-L`, one request at a time, every transfer capped at 2 MB. Two web searches (run by the search service, not
from this address) to look for an official feed or dataset. No account, key or login.
Requests per host: www.profession.hu 2, www.cvonline.hu 2 (robots.txt twice, ten seconds apart as its
Crawl-delay asks), data.europa.eu 1 (plus those shared with the other files of this pass), and 1 each to
vmp.munka.hu, nfsz.munka.hu and kozszolgallas.ksz.gov.hu (all three failed on the certificate, as for the
researcher), kozigallas.gov.hu (redirect), jobline.hu, blog.cvonline.hu, www.e-cegjegyzek.hu,
e-justice.europa.eu, ivsz.hu, njt.jog.gov.hu and www.opten.hu. No employer's board and no vendor data endpoint
was requested. Request log: `evidence/request-logs/central-europe-check.tsv`.

The research file has the section "Through the employers"; it is checked below (claims 9-14).

## Corrections and unverified claims (apply these first)

- UNVERIFIED (blocked by the certificate), and it is the main finding: **nothing official with vacancies can be
  read from Hungary by a client that verifies certificates.** vmp.munka.hu, nfsz.munka.hu and
  kozszolgallas.ksz.gov.hu each ended the one request allowed with curl error 60, "SSL certificate problem:
  unable to get local issuer certificate"; verification was not switched off. So everything about the Virtual
  Labour Market Portal and the public-service job portal - terms, robots.txt, feeds, fields, volume - stays
  unknown. The EU data portal holds 15 Hungarian records for the search, all statistical tables, and two
  searches found no official feed, API or dataset of vacancies.
- CORRECTED (claim 6): CVonline.hu's publisher can be named from its own document: the employers' terms on
  blog.cvonline.hu (20 pages, "hatályos 2022. február 1-től") are those of "CVO Digital Kft. (székhelye: 1138
  Budapest, Madarász Viktor utca 47-49.)" for "a www.cvonline.hu internetes álláskereső portál". The research
  has "Alma Career's Hungarian board [...] publisher not confirmed". The job seekers' terms stay unread.
- CORRECTED (claim 13): the fee for grouped company information is in the decree, as a reference: § 12 "Az 5. §
  szerinti csoportosított céginformációért a céginformációs szolgálat honlapján közzétett – a kért adatok
  mennyiségétől, illetve a csoportosítás jellegétől függő – költségtérítést kell fizetni." The amount is on the
  service's site, which was not read.
- CORRECTED (claim 8): No Fluff Jobs' Hungarian edition - the adverts' pages are not closed by robots.txt (see
  the Poland check, claim 17); the verdict "no" becomes "unclear".
- CORRECTED (claim 5): the feed was 12,952 bytes at 19:20 UTC (13,236 for the researcher), its 15 items stamped
  17:06 to 19:15 UTC; the board's count in the title is unchanged, 16,734.
- UNVERIFIED: Profession.hu's user terms and publisher (robots.txt closes `/ff/contract/`, `/aszf/contract/`,
  the terms' PDF copies and `/impresszum` to every agent; none was requested); Jobline's terms; the free
  company look-up itself (a script page; not operated) and what its extract shows; every third-party statement
  in the research (CAPTCHA, the legal bar on bulk requests, resellers, the scraper listing, the 2023 outage);
  the EURES count of 1,154 (EU-wide file).
- UNVERIFIED: the count of member statements and of outside links on IVSZ's page (the page was read; the
  sentence "óta az IVSZ tagja" was not found in the HTML by a plain search, 22 distinct outside hosts are
  linked).

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | The employment service's portal vmp.munka.hu and its site nfsz.munka.hu cannot be read: curl error 60, certificate chain not verifiable | CONFIRMED | GET https://vmp.munka.hu/robots.txt -> no HTTP answer: TLS handshake to 84.206.41.99, then "SSL certificate problem: unable to get local issuer certificate" (curl exit 60, CA file /etc/ssl/certs/ca-certificates.crt). GET https://nfsz.munka.hu/ -> the same, same address. One request each | - |
| 2 | The public-service job portal: kozigallas.gov.hu redirects to kozszolgallas.ksz.gov.hu, which cannot be read (certificate) | CONFIRMED | GET https://kozigallas.gov.hu/robots.txt -> 302, `Location: https://kozszolgallas.ksz.gov.hu`. GET https://kozszolgallas.ksz.gov.hu/robots.txt -> no HTTP answer, curl exit 60, the same message | - |
| 3 | No vacancy dataset and no company dataset from Hungary on data.europa.eu: 15 records for `álláshirdetés állás cégjegyzék`, all tables of the Central Statistical Office from the catalogue "kozadatportal"; no Hungarian dataset is flagged high-value | CONFIRMED | GET of the same search, country hu -> 200, application/json, 349,868 bytes, count 15, publisher facet "Központi Statisztikai Hivatal 15", catalogue facet "kozadatportal 15": registered job seekers, vacancy counts and rates, earnings. High-value facet (Poland check, claim 12b): no "hu" among flagged records | - |
| 4 | No open-data dump, API or feed of the employment service's vacancies | NOT DISPROVED | Claim 3; two web searches found none (they return the third-party scraper listing the research names, and decrees) | - |
| 5 | Profession.hu publishes one RSS feed of its newest adverts, https://www.profession.hu/allasok?rss : RSS 2.0, 15 items with `title`, `link`, `guid`, `pubDate`, `description`; no employer, place or salary field; channel title "Állások, munkák és állásajánlatok - 16734 db - 2026 November" | CORRECTED | GET -> 200, application/rss+xml, 12,952 bytes: `<rss version="2.0">`, channel title "Állások, munkák és állásajánlatok - 16734 db - 2026 November - Profession.hu", 15 items, each with exactly those five elements; links of the form `https://www.profession.hu/allas/<post>-<employer>-<town>-<number>?utm_source=rss`; `pubDate` from 17:06 to 19:15 UTC today | Size and times as seen at the later hour; the rest stands. |
| 6 | Profession.hu robots.txt, all agents: account, application and employer-area paths closed; "Disallow: /en/"; "Disallow: /cegek?*page="; "Disallow: *?rss$" with "Allow: /allasok?rss$"; "Disallow: /ff/contract/", "Disallow: /aszf/contract/", "Disallow: *felhasznalasi*feltetelek*.pdf" and other terms and privacy PDFs; six sitemaps; list and advert pages not closed. CVonline.hu: Drupal default with "Crawl-delay: 10" and "Disallow: /search/". Jobline.hu: only a preamble on "content signals", no rule line | CORRECTED | GET https://www.profession.hu/robots.txt -> 200, 1,896 bytes: one group "User-agent: *" with those lines (also "Disallow: /cegek?page=*&", "Allow: /cegek?page=*", "Disallow: /impresszum", "*/jelentkezes/", "*/munkaado/", "*/munkavallalo/", "/job/send"), six "Sitemap:" lines, and a group for AdsBot-Google; no line closes `/allasok` or `/allas/`. GET https://www.cvonline.hu/robots.txt -> 200, 2,189 bytes: "User-agent: *", "Crawl-delay: 10", Drupal's standard lines ("/admin/", "/search/", "/user/login/", "/?q=search/" ...). GET https://jobline.hu/robots.txt -> 200, 1,248 bytes of comments on content signals, no rule. GET https://blog.cvonline.hu/wp-content/uploads/2024/06/ALTALANOS-SZERZODESI-FELTETELEK-CVonline.pdf -> 200, 473,558 bytes: the employers' terms of CVO Digital Kft. | The robots statements stand. CVonline.hu's provider, by its employers' terms, is CVO Digital Kft., Budapest. |
| 7 | Profession.hu's terms were not read because robots.txt closes them | CONFIRMED | The two paths and the PDF patterns are closed to every agent (claim 6); not requested here either | - |
| 8 | No Fluff Jobs (Hungarian edition): robots.txt closes `/hu/posting/` and `/api/` to every agent, so "no" | CORRECTED | Poland check, claims 16-17: the lines are there, but the adverts are at `/<cc>/job/...`, which no line closes | Not shown to be closed to robots; terms unread: "unclear". |
| 9 | Company register: https://www.e-cegjegyzek.hu/ ("Cégszolgálat Ingyenes Céginformáció") is a shell of 2,514 bytes that loads scripts; no content for a plain client | CONFIRMED | GET -> 200, text/html, 2,514 bytes, that title, script tags only (`checkLocation.js`, jQuery), no text | - |
| 10 | Hungary's text on the e-Justice portal (last update 19/09/2016): free for each company "corporate registration number; company name; head office (székhely); business facility(ies) (telephelyek); branch(es) (fióktelepek); activity(ies); issued share capital; tax number; whether bankruptcy, liquidation or final settlement proceedings have been initiated"; the stored company extract updated "on the first day of each week"; "The contents of the Hungarian business register are accessible to the above mentioned extent, free of charge [...]. Accessing all further content is subject to a charge."; copies "against payment of an administrative fee" | CONFIRMED | GET https://e-justice.europa.eu/topics/registers-business-insolvency-land/business-registers-eu-countries/hu_en -> 200, 66,333 bytes: each passage; "free of charge, at < https://www.e-cegjegyzek.hu/?ceginformacio >"; search "by company name; corporate registration number; tax number"; "Last update: 19/09/2016" | - |
| 11 | The register is free only as a look-up, one company at a time; no bulk file and no documented free API; not published as a high-value dataset | NOT DISPROVED | Claims 3, 9, 10; nothing found that offers it to programs | - |
| 12 | IVSZ member directory at https://ivsz.hu/tagok/ ("Az IVSZ tagvállalatai"), 174,127 bytes, some members with a link to their site | CONFIRMED | GET -> 200, text/html, 174,127 bytes, title "Az IVSZ tagvállalatai", filters by size and section; 22 distinct outside hosts linked | - |
| 13 | Paid: company information from the register - Decree 1/2006. (VI. 26.) IRM, § 9(1): "a) [...] 2300 Ft-ot, illetve névjegyenként 1700 Ft-ot"; "b) [...] cégenként 3400 Ft-ot"; "c) [...] cégenként 5700 Ft-ot"; "d) a 2. § (2) bekezdésében megjelölt esetben cégbizonyítványonként 700 Ft-ot, névjegyenként 350 Ft-ot, cégkivonatonként 1000 Ft-ot, valamint cégmásolatonként 1700 Ft-ot"; "f) [...] cégiratonként 1700 Ft-ot"; accounts "beszámolónként 4600 Ft-ot"; change notices free for up to ten companies, otherwise "cégenként havi 35 Ft-ot"; the fee for grouped information not found | CORRECTED | GET https://njt.jog.gov.hu/jogszabaly/2006-1-20-1U -> 200, text/html, 107,811 bytes: § 9 (1) a)-g) with every amount as quoted, also "e) [...] cégenként 1200 Ft-ot" and, for accounts, "a beszámoló egyes részeinként 2300 Ft-ot, amennyiben elektronikus úton kérik, cégiratonként 550 Ft-ot"; § 9 (3) the ten-company rule and "cégenként havi 35 Ft-ot"; § 5 (1) defines "csoportosított céginformáció"; § 12 as quoted at the top. Who can buy: an application on a form to the service (§ 6) | The grouped-information fee is set by a tariff on the service's site (§ 12), not in the decree. |
| 14 | Paid: OPTEN - "Company Database", "Contact data form" ("you can easily view the contact data information of your potential customers and suppliers"), "Marketing list", "Market Map – self-service marketing database", "Database consolidation (API, SOAP), data cleaning"; no price on the page | CONFIRMED | GET https://www.opten.hu/ceginformacios-szolgaltatasok?lang=en -> 200, 396,012 bytes: each name and the quoted sentence; "Request for quotation", "Request of free trial password"; no price and no statement of who may buy | - |
| 15 | EURES listed 1,154 vacancies with a workplace in Hungary | UNVERIFIED | From the EU-wide file; not re-requested | - |
| 16 | No applicant-tracking vendor documented for Hungary; no archive of past adverts found | NOT DISPROVED | None looked for (vendors); claim 3 (no dataset) | - |

## For a personal job search and applications

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| Virtual Labour Market Portal (vmp.munka.hu) | unclear | Not readable: the server's certificate chain does not verify; terms and robots.txt unknown |
| Public-service job portal (kozszolgallas.ksz.gov.hu) | unclear | Not readable, same reason |
| Profession.hu (site and its RSS feed of the 15 newest adverts) | unclear | Terms unread - robots.txt closes them to every agent; the feed `/allasok?rss` is published and allowed by name, every other RSS address is closed |
| CVonline.hu | unclear | Job seekers' terms unread; robots.txt is Drupal's default with "Crawl-delay: 10"; its employers' terms forbid automated software on the CV database only |
| Jobline.hu | unclear | Terms unread; robots.txt has no rule line |
| No Fluff Jobs (Hungarian edition) | unclear | Terms unread; robots.txt closes `/api/` and `/hu/posting/`, not the adverts' pages |
| Company register - free look-up (e-cegjegyzek.hu) | unclear | Free for single look-ups by a person; a script page, nothing offered to programs |
| IVSZ member list | unclear | No terms read; members by name, some with a link |
| Company information on application (Céginformációs Szolgálat) | no | Paid: "cégenként 3400 Ft-ot" for an extract, "cégenként 5700 Ft-ot" for a copy |
| OPTEN | no | A commercial product; price on quotation |

## Found beyond the research

- CVonline.hu's employers' terms (CVO Digital Kft., in force from 1 February 2022), point 2.3: "Az önéletrajz
  adatbázis adatainak kinyerése, illetve lementése automata szoftverekkel nem engedélyezett." It binds employer
  clients and concerns the CV database, not the adverts: not a clause against reading adverts, and not a row in
  `prohibited/`.
- Profession.hu's robots.txt also closes `/impresszum` (the imprint) to every agent, so the publisher's name
  cannot be read by a robot either.
- The fee decree's § 12 and § 5: grouped company information ("csoportosított céginformáció") is sold at a
  tariff published by the service - the one official route to a list of companies, and a paid one.
- No official vacancy source was found by a different route: the search results name only the two portals, a
  third-party scraper listing and legislation.
