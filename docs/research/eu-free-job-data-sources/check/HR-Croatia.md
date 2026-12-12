# Croatia (HR) - check of the research

Checked on 2026-12-12 (11:34-11:44 EET, 09:34-09:44 UTC). Client: curl 8.14.1 with its default User-Agent
(`curl/8.14.1`), no added headers, no cookies, no `-L`, one request at a time, transfers capped at 20 MB; two web
searches, for finding pages (one of them refused, see claim 55). No account, key or login; no API key or token was
requested and no form was submitted. 40 requests. Requests per host: data.gov.hr 5, burzarada.hzz.hr 3 (all three
timed out), www.hzz.hr 3, sudreg-data.gov.hr 3, www.posao.hr 3, mojposao.hr 3, developers.talentlyft.com 3,
www.talentlyft.com 3, www.companywall.hr 3, data.europa.eu 2, www.fininfo.hr 2, and 1 each to www.moj-posao.net,
www.njuskalo.hr (robots.txt), www.fina.hr, infobiz.fina.hr (timed out), selekcija.gov.hr, eures.hzz.hr and
zenodo.org (robots.txt). No request to an employer's board, to a vendor's data endpoint (TalentLyft's
`api.talentlyft.com` was not requested) or to the court register's data methods. Terms were read in Croatian and
searched with robot, automat, scrap, crawl, spider, pauk, softver, kopir, preuzim, masovn, sustavn, ekstrakc,
izvla, pretraživač, RSS, API. Request log: `evidence/request-logs/southeast-europe-check.tsv`.

The research file has the section "Through the employers"; it is checked below (claims 59-91), with the paid
products (claims 92-102).

**The employment service's job exchange, burzarada.hzz.hr, did not answer today.** Three requests (robots.txt, a
feed over https, the same feed over http as the catalogue lists it) each timed out after 30 seconds, while
www.hzz.hr and eures.hzz.hr answered at once. Everything the research saw in the feed is therefore UNVERIFIED;
the catalogue that lists the feeds was read.

## Corrections and unverified claims (apply these first)

- CORRECTED (claim 4): the county dataset holds 22 feeds, `rsszup1.xml` to `rsszup21.xml` and `rsszup1000.xml`
  (the last presumably the European Union one; not read). The research had seen eight addresses.
- CORRECTED (claim 20): **HZZ's feeds: usable "unclear", not "yes".** No licence is stated on the catalogue records
  (`license_id` null, `isopen` false); the general terms of www.hzz.hr forbid "Djelomična ili potpuna reprodukcija
  sadržaja, bez prethodnog pisanog dopuštenja Zavoda", while the same page's footer says "Sadržaji se mogu
  prenositi uz navođenje izvora" (contents may be passed on with the source named); and the feed host did not
  answer today. The service does list the feeds itself as its datasets on the open data portal.
- CORRECTED (claim 24): the civil-service recruitment system's address is **https://selekcija.gov.hr** (found
  by a web search whose results cite the Tax Administration's notices of competitions). Its robots.txt address
  answers 200 with the application's HTML shell, title "Centralizirani sustav za zapošljavanje" (1,536 bytes) -
  no robots rules; the content is drawn by script and nothing was readable to a plain client.
- CORRECTED (claim 32): data.europa.eu lists 91 Croatian high-value datasets, 14 of them in "Basic company
  information: key attributes" (the companies category) - but they are registers of the agriculture ministry
  (disinfection firms, hatcheries, cattle fairs, feed businesses, zoos, veterinary pharmacies and the like) and
  one municipality's list of its companies. The court register is not among them. So "no Croatian dataset in the
  category" is wrong in the letter; "the court register is not flagged" stands.
- CORRECTED (claim 38): **Posao.hr links its terms.** The home page's footer has "Terms of use" (`/terms-of-use/`),
  "Privacy policy" (`/privacy-policy/`), "Cookie policy" and "About us" (`//posao.hr/tvrtka/posao-hr/`). Not read:
  the host's three requests were spent on robots.txt, the feed and the home page.
- CORRECTED (claim 47): the old address now leads to the job seekers' site: GET https://www.moj-posao.net/ -> 301
  to `https://mojposao.hr` (not to poslodavci.mojposao.hr). The research's exact request (scheme, path) is not
  known; this is today's answer for the https root.
- CORRECTED (claim 89): CompanyWall's terms were read today ("Posljednje ažurirano: 03.09.2026. godine"). Under
  "Korištenje Portala", "b. Strogo zabranjene aktivnosti": "Automatizirano, robotski, skriptirano, masovno ili
  sustavno preuzimati podatke, uključujući scraping, crawling, indeksiranje ili bilo koji oblik masovnog
  izvlačenja informacija bez prethodne pisane suglasnosti CompanyWalla." Use is allowed "isključivo za svoje osobne
  ili interne poslovne potrebe". CompanyWall becomes **no** and a row of the prohibited list.
- CORRECTED (claim 95): CompanyWall's package table was read: every package has name, town, tax number (OIB)
  and activity; "Simple" adds telephone numbers only; **websites and e-mail addresses come only in "Basic"**,
  "0,038 EUR +PDV / tvrtka" ("Ukupno: 23.940,00 EUR +pdv" for all 630,000).
- CORRECTED (claim 98): Fina's info.BIZ product page answered today (200): packages MINI, EXPERT, PREMIUM, PREMIUM
  PLUS (MINI: data of 5 entities; the others without limit), a "Packages and Prices" link to
  https://infobiz.fina.hr/Paketi - which timed out (one request). The price stays UNVERIFIED.
- CORRECTED (claim 102): www.fina.hr answered at once today; only infobiz.fina.hr (the price page) timed out.
- CORRECTED (claim 101): Fininfo.hr publishes its prices: the price list "Cjenik Fininfo usluga" (a CSV linked
  from the home page, file of 17 Nov 2026) gives, VAT included, "Fininfo Exclusive paket;1.475,00 EUR", "Fininfo
  Premium paket;762,50 EUR", "Fininfo Napredni paket;550,00 EUR", "Fininfo Osnovni paket;468,75 EUR", "Fininfo
  pojedinačni pristup;35,00 EUR", and foreign credit reports from 150,00 EUR for ten. The period of a package is
  not in the file. Not "prices on request".
- UNVERIFIED: everything read from the HZZ feed and from burzarada.hzz.hr - format, encoding, channel, item fields,
  the empty title of the first item, 448 items, Last-Modified, the copyright line, the cookie-check redirect,
  robots.txt 404, the advert address (claims 3, 5-8, 10, 14, 16, 18, 79) - the host timed out three times.
- UNVERIFIED: the names of the occupation groups (claim 3) - the catalogue's 18 resources carry no names.
- UNVERIFIED: the civil-service system's public part (claim 23) - a third-party article; the application is a
  script page.
- UNVERIFIED: the catalogue search "natječaj zapošljavanje radna mjesta" (claim 28) - not re-run; the search
  "natječaj" was (claim 22).
- UNVERIFIED: Njuškalo's terms (claim 55) - not requested: the session's web-search tool refused the domain
  ("The following domains are not accessible to our user agent: ['njuskalo.hr']"), and that was taken as the
  site's refusal of this agent. Only robots.txt was read.
- UNVERIFIED: Indeed and LinkedIn (claim 56, EU-wide file); the EURES count of 6,345 and the EURES record's
  fields (claims 57, 80; EU-wide check, not recounted).
- UNVERIFIED: the text of the Open Licence (claim 71) - its address answers 303 to `/otvorena-dozvola` on the
  portal, whose pages are a script shell; not followed.
- UNVERIFIED: the third-party statements on the court register's limits (claim 76) and that sole traders are not
  in the court register (claim 77).
- UNVERIFIED: Fina info.BIZ's price and who can buy (claim 99) - https://infobiz.fina.hr/Paketi timed out.
- UNVERIFIED: TalentLyft's terms (claim 85; located at https://help.talentlyft.com/en/articles/21993-terms-and-conditions
  , not requested) and which Croatian employers use it; CompanyWall's free company pages (claim 88; none opened).

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | Two catalogue records of HZZ: "Slobodna radna mjesta po zanimanju" (`slobodna-radna-mjesta-po-zanimanju`) and "Slobodna radna mjesta po županijama u Hrvatskoj i u Europskoj uniji" (`slobodna-radna-mjesta-po-zupanijama-u-rh-i-eu`), read through the portal's API | CONFIRMED | https://data.gov.hr/ckan/api/3/action/package_search?q=slobodna%20radna%20mjesta&rows=20 -> 200, application/json, 44,873 bytes: both records, organisation "Hrvatski zavod za zapošljavanje", notes "Evidencija slobodnih radnih mjesta po zanimanju" / "... po županijama u Republici Hrvatskoj i u Europskoj uniji" | - |
| 2 | 18 feeds by occupation group, `http://burzarada.hzz.hr/rss/rsskat<NNNN>.xml`, 1001-1005, 1011-1018, 1020-1024 | CONFIRMED | Same answer: 18 resources, format XML, exactly those numbers | - |
| 3 | Group names: 1002 "Stručnjaci iz područja informatike i tehničkih znanosti", 1001 "Direktori, menadžeri i čelnici" | UNVERIFIED | The catalogue's resources have no name (null); the feeds did not answer | - |
| 4 | 22 feeds by county and for the EU, `.../rss/rsszup<N>.xml`; eight seen, `rsszup1` to `rsszup8` | CORRECTED | Same answer: 22 resources, `rsszup1.xml` to `rsszup21.xml` and `rsszup1000.xml` | 21 numbered feeds and `rsszup1000` |
| 5 | Search site https://burzarada.hzz.hr/ ; advert pages `http://burzarada.hzz.hr/RadnoMjesto_Ispis.aspx?WebSifra=<number>` | UNVERIFIED | www.hzz.hr's pages link "Burza rada" to https://burzarada.hzz.hr/ ; the host itself timed out (curl error 28) on https://burzarada.hzz.hr/robots.txt and on the feed by https and by http | - |
| 6 | The feed: RSS 2.0, iso-8859-2, channel "Hrvatski zavod za zapošljavanje", "Pregled slobodnih radnih mjesta", `ttl` 60; items `title`, `subject`, `pubDate`, `description` ("Opis posla:", cut short), `link`, `guid`; first item's title and subject empty; no employer, place, salary or occupation field | UNVERIFIED | GET https://burzarada.hzz.hr/rss/rsskat1002.xml and http://burzarada.hzz.hr/rss/rsskat1002.xml -> no answer within 30 s | - |
| 7 | A client without a cookie is redirected to `?AspxAutoDetectCookieSupport=1` and given a cookie; with it the file is served | UNVERIFIED | No answer (claim 6). This check sends no cookies | - |
| 8 | Registration or key: none; free | UNVERIFIED | The catalogue lists the feeds openly, with no key; the feeds themselves did not answer | - |
| 9 | The catalogue records state no licence (`license_id` empty, "isopen: False") | CONFIRMED | Claim 1's answer: `license_id` null, `license_title` null, `isopen` false for both records | - |
| 10 | The feed: "Copyright 2010, Hrvatski zavod za zapošljavanje, burzarada.hzz.hr" | UNVERIFIED | Feed not reached | - |
| 11 | HZZ's general terms: "Bilo koji podaci ili dijelovi bilo kojih podataka dostupni na ovoj stranici ne smiju se koristiti u komercijalne svrhe niti distribuirati trećim osobama bez prethodnog pisanog dopuštenja Zavoda." | CONFIRMED | https://www.hzz.hr/uvjeti-koristenja/ -> 200, text/html, 52,300 bytes: word for word, under "Opći uvjeti korištenja ove internetske stranice"; "Zadnja izmjena: 1. prosinac 2020." | - |
| 12 | Same terms: "Djelomična ili potpuna reprodukcija sadržaja, bez prethodnog pisanog dopuštenja Zavoda, strogo je zabranjena, isključujući reprodukciju izvršenu u skladu s potrebama tiska." | CONFIRMED | Same page, under "Prava intelektualnog vlasništva", word for word. The page's footer also says "© 2022. Hrvatski zavod za zapošljavanje. Sadržaji se mogu prenositi uz navođenje izvora." | - |
| 13 | The terms speak of "stranice www.hzz.hr" and have no clause on robots or automated reading | CONFIRMED | Same page: "Svako korištenje stranice www.hzz.hr uvjetovano je poštovanjem općih uvjeta"; the only "automat" is "Moguće je da automatski dobijemo podatke" (the site's own logging); no robot, scrap, crawl, RSS or API | - |
| 14 | burzarada.hzz.hr has no robots.txt (404) | UNVERIFIED | https://burzarada.hzz.hr/robots.txt -> timed out | - |
| 15 | www.hzz.hr's robots.txt closes only the administration folder | CONFIRMED | https://www.hzz.hr/robots.txt -> 200, text/plain, 117 bytes: "User-agent: *", "Disallow: /wp/wp-admin/", "Allow: /wp/wp-admin/admin-ajax.php", a sitemap | - |
| 16 | 448 items in the feed read (402,932 bytes) | UNVERIFIED | Feed not reached | - |
| 17 | Statistics page: 14,128 "Trenutno objavljena slobodna radna mjesta"; 199,048 published January to October 2026 | CONFIRMED | https://www.hzz.hr/statistika/ -> 200, 69,125 bytes, "Statistika tržišta rada - otvoreni podaci": today "13601 Trenutno objavljena slobodna radna mjesta" and "213620 Ukupno objavljena slobodna radna mjesta 01-11/2026" | - |
| 18 | Feed Last-Modified Sat, 28 Nov 2026 03:31:05 GMT; newest item 26.11.2026 | UNVERIFIED | Feed not reached | - |
| 19 | The catalogue lists the feeds under `http://`; files touched in 2023, metadata in April 2026 | CONFIRMED | Claim 1's answer: every resource URL begins `http://`; resources created 2023-03-02; `metadata_modified` 2026-04-15 for both records (created 2021-05-05) | - |
| 20 | HZZ feeds usable for own job search: yes | CORRECTED | Claims 9, 11-13 and the footer line; the host did not answer | unclear: listed by HZZ as its open datasets, but no licence, a ban on reproduction without written permission in the general terms, a footer that allows passing contents on with the source |
| 21 | No documentation beyond the two catalogue records | NOT DISPROVED | Nothing on www.hzz.hr's terms, statistics or EURES pages; data.europa.eu (claim 33) holds the same two records only | - |
| 22 | No feed, API or dataset of public-sector vacancies | NOT DISPROVED | https://data.gov.hr/ckan/api/3/action/package_search?q=natje%C4%8Daj&rows=40 -> 200, 33,995 bytes, count 5: architecture competitions, grants to associations, farmland - none on employment. data.europa.eu, Croatia, "radna mjesta": only HZZ's two among 40 read (claim 33) | - |
| 23 | A legal publisher's article (search summary): the civil-service system's public part shows open competitions without a login, each post numbered; bodies also publish in Narodne novine and on their sites | UNVERIFIED | Third party. Today's search summary says the same from informator.hr and gov.hr; neither page was read, and the system's own address serves a script application (claim 24) | - |
| 24 | The address of the civil-service recruitment system was not established | CORRECTED | Web search: https://selekcija.gov.hr ; https://selekcija.gov.hr/robots.txt -> 200, text/html, 1,536 bytes: `<title>Centralizirani sustav za zapošljavanje</title>`, an application shell (no robots rules) | https://selekcija.gov.hr - a script application; nothing readable to a plain client |
| 25 | The open data portal has no dataset of public competitions | NOT DISPROVED | Claim 22 | - |
| 26 | The portal is CKAN at `https://data.gov.hr/ckan/`; `package_search` and `package_show` | CONFIRMED | Claims 1, 22 and 59: both methods -> 200, application/json | - |
| 27 | "slobodna radna mjesta" -> four records: HZZ's two, parking places, nursery places | CONFIRMED | Claim 1's answer: count 4 - HZZ's two, "Slobodna parkirna mjesta na parkiralištima u Rijeci" (Grad Rijeka, cc-by), "Slobodna mjesta u vrtićima i obrtima za čuvanje djece Grada Zagreba" (Grad Zagreb, open-license) | - |
| 28 | "natječaj zapošljavanje radna mjesta" -> the same two records only | UNVERIFIED | Not re-run (see claim 22 for "natječaj") | - |
| 29 | The catalogue API needs no key; licence per dataset; the two vacancy records state none | CONFIRMED | Four catalogue calls answered without credentials; licences per record (claims 9, 27) | - |
| 30 | data.gov.hr/robots.txt -> 200 but text/html (the portal's page shell, no rules) | CONFIRMED | https://data.gov.hr/robots.txt -> 200, text/html, 1,291 bytes, `<title>Portal otvorenih podataka</title>` | - |
| 31 | Catalogue API answers 200, application/json | CONFIRMED | Claims 1, 22, 59 | - |
| 32 | data.europa.eu lists no Croatian dataset in the high-value category "Companies and company ownership" | CORRECTED | https://data.europa.eu/api/hub/search/search?filter=dataset&limit=100&facets={"country":["hr"],"is_hvd":["true"]} -> 200, 4,281,509 bytes, count 91; facet `hvdCategory`: `c_56a1bf47` "Osnovni podaci o trgovačkom društvu: ključni atributi" 14 - thirteen registers of Ministarstvo poljoprivrede, šumarstva i ribarstva and "Evidencija Trgovačkih društava u vlasništvu ili suvlasništvu Općine Drnje" | 14 Croatian datasets carry the company category; none is the court register |
| 33 | The EU-wide file counts two Croatian datasets under "job vacancies" | CONFIRMED | https://data.europa.eu/api/hub/search/search?q=radna%20mjesta&filter=dataset&limit=40&facets={"country":["hr"]} -> 200, count 58: HZZ's two first (18 and 22 distributions); the other 38 read are councils, parking, nurseries and the like | - |
| 34 | Posao.hr is of the "Oglasnik group"; legal name not read | CONFIRMED | https://www.posao.hr/ -> 200, text/html, 350,415 bytes: footer "Partner sites Oglasnik group ↗" (link https://www.oglasnik.hr/info/o-nama); "Plavi Oglasnik is one of the oldest classifieds in Croatia". Legal name not on the page read | - |
| 35 | The home page declares three feeds: `/rss/`, `/rss/djelatnosti/`, `/rss/zupanije/` | CONFIRMED | Same page: three `<link type="application/rss+xml">`, titled "posao.hr latest job postings", "... by category", "... by region" | - |
| 36 | The feed has 30 items, each with `title`, `description` ("Poslodavac:", "Mjesto rada:", "Rok za prijavu:"), `link`, `guid`, `pubDate`; no salary, advert text or occupation code | CONFIRMED | https://www.posao.hr/rss/ -> 200, application/xml, 14,074 bytes: 30 items, for example "Kućni majstor (m/ž)", "Poslodavac: Anker Grupa d.o.o. / Hilton Lopud Beach Resort &amp; Spa", "Mjesto rada: Lopud", "Rok za prijavu: 01.01.2027." | - |
| 37 | Adverts at `https://www.posao.hr/oglasi/<slug>/<number>/` | CONFIRMED | Same feed: `https://www.posao.hr/oglasi/kucni-majstor-m-z/1261447/` | - |
| 38 | No terms page was found; the footer links only "About us" | CORRECTED | Claim 34's page, footer: "Terms of use" -> `/terms-of-use/`, "Privacy policy" -> `/privacy-policy/`, "Cookie policy" -> `//posao.hr/cookie-policy/14`, "About us" -> `//posao.hr/tvrtka/posao-hr/` | A terms page exists at https://www.posao.hr/terms-of-use/ ; not read |
| 39 | The feed carries "Copyright: (C) www.posao.hr" | CONFIRMED | Claim 36's feed: `copyright` "Copyright: (C) www.posao.hr"; also `webMaster` kontakt@posao.hr | - |
| 40 | robots.txt, whole file: "User-agent: * Disallow: /affiliate/ Disallow: /prijava/ Disallow: /zivotopis/ Disallow: /poslovi/*/ Allow: /poslovi/stranica/* Sitemap: https://www.posao.hr/sitemaps-main.xml.gz" | CONFIRMED | https://www.posao.hr/robots.txt -> 200, text/plain, 179 bytes: exactly those lines; Last-Modified 26 Mar 2025; server cloudflare | - |
| 41 | Volume: "Search through 4517 active ads" | CONFIRMED | Claim 34's page: today "Search through 3787 active ads to find your ideal job" | - |
| 42 | Continuous; `ttl` 60 | CONFIRMED | Claim 36's feed: `ttl` 60, items of 10 and 11 December 2026 | - |
| 43 | No registration or key for the feed; free for job seekers | CONFIRMED | The feed answered a plain client without a cookie or key | - |
| 44 | MojPosao: Alma Career Croatia d.o.o., Strojarska cesta 20, Zagreb | CONFIRMED | https://mojposao.hr/info/uvjeti-koristenja -> 200, 64,786 bytes: "Alma Career Croatia d.o.o. za informatiku, Zagreb, Strojarska cesta 20, OIB: 14273924910" | - |
| 45 | Terms at that address, dated "Zagreb, 24. travnja 2025." | CONFIRMED | Same page, last line of the terms | - |
| 46 | No feed or API for reading on the pages read | NOT DISPROVED | https://mojposao.hr/ -> 200, 197,815 bytes: no `alternate` link, no "rss" or "feed" in the HTML, no API address | - |
| 47 | The old address www.moj-posao.net redirects to poslodavci.mojposao.hr | CORRECTED | https://www.moj-posao.net/ -> 301, location `https://mojposao.hr` (server CloudFront) | It redirects to https://mojposao.hr (today, https root) |
| 48 | Terms: "Posloprimac se može bez ikakve nadoknade, upoznati s objavama, njihovim trajanjem, opisom svakog pojedinačnog nepopunjenog radnog mjesta, nazivima pojedinačnih autora objava (Poslodavcima), kao i njihovim kontakt podacima i drugim sadržajem." | CONFIRMED | Claim 44's page, section "4. Posloprimci", word for word; it goes on "Za vrijeme trajanja objave Posloprimac može preuzimati podatke o Poslodavcu" | - |
| 49 | Terms: "Osobni podaci, ali i svi drugi podaci se mogu koristiti samo na način kako je to propisano u ovim Uvjetima korištenja. Korištenje podataka u bilo koje druge svrhe (kopiranje, prijepis, distribuiranje itd.) bez privole Društva, Posloprimca i Poslodavca fizičke osobe, a osobito za masovnu distribuciju priopćenja, promotivnih poruka i sličnih informacija, je strogo zabranjeno." | CONFIRMED | Same page, section "7. Zaštita i obrada osobnih podataka", word for word | - |
| 50 | The one clause on automation binds employers: "Poslodavac se obavezuje da neće spremati podatke iz baze profila MojPosao na svoja računala korištenjem automatskih aplikacija." | CONFIRMED | Same page, section "3. Poslodavci"; no occurrence of robot, scrap, crawl, spider, bot or softver anywhere in the terms | - |
| 51 | robots.txt: "User-agent: * Allow: /" with only tracking-parameter addresses closed (`/*?source=...`, `/*?utm_source`); "User-agent: Amazonbot Disallow: /" | CONFIRMED | https://mojposao.hr/robots.txt -> 200, text/plain, 559 bytes: eight `/*?source=` lines and `/*?utm_source`; Allow for facebookexternalhit and Facebot; Amazonbot "Disallow: /"; a sitemap; "Crawl-delay: 1" at the end | - |
| 52 | Web only; no registration to browse; free for job seekers | CONFIRMED | Claim 46's page lists adverts with place and deadline without a login | - |
| 53 | Njuškalo robots.txt (6,997 bytes): for every agent image sizes, "/search", "/brza-pretraga", "/*ctl=browse_ads", "/papi/", contact and report addresses | CONFIRMED | https://www.njuskalo.hr/robots.txt -> 200, text/plain, 6,997 bytes: group "User-agent: *" with those lines and also "/hitro-iskanje", "/*ctl=show_saved_ads", "/*ctl=compare_ads", "/compare-ads", "/*ctl=contact", "/contact-us", "/*ctl=seller_contact", "/*ctl=report_ad", "/report-ad/", "/util_scripts", "/static/js/v", "/payprotect/ponuda/", the password pages, "/ccap", "/oau" | - |
| 54 | Named groups add "Disallow: /*-oglas-" for GPTBot, ClaudeBot, anthropic-ai, Claude-Web, CCBot and others; "Disallow: /" for Diffbot, Omgilibot and three more | CONFIRMED | Same file: "/*-oglas-" for GPTBot, ClaudeBot, anthropic-ai, Claude-Web, CCBot, Meta-ExternalAgent, Google-Extended, Applebot-Extended, Google-CloudVertexBot, Bytespider, cohere-training-data-crawler, cohere-ai, AI2Bot, ChatGLM-Spider; "Disallow: /" for Diffbot, Webzio-Extended, Omgilibot, ImagesiftBot, Timpibot. Claude-User and Claude-SearchBot are in groups that close account and search pages, not adverts | - |
| 55 | Njuškalo's terms not read | UNVERIFIED | Not requested: the session's web-search tool, asked to find the terms on njuskalo.hr, answered "The following domains are not accessible to our user agent: ['njuskalo.hr']" | - |
| 56 | Indeed and LinkedIn forbid automated reading (EU-wide file) | UNVERIFIED | Not requested here | - |
| 57 | 6,345 EURES vacancies with a workplace in Croatia | UNVERIFIED | EU-wide check; not recounted | - |
| 58 | HZZ's EURES site https://eures.hzz.hr/ | CONFIRMED | https://eures.hzz.hr/ -> 200, text/html, 106,832 bytes: "EURES – The European employment services", "EURES u Hrvatskoj" | - |
| 59 | Court register: publisher Ministarstvo pravosuđa, uprave i digitalne transformacije; record `sudski-registar` | CONFIRMED | https://data.gov.hr/ckan/api/3/action/package_show?id=sudski-registar -> 200, 5,599 bytes: organisation as stated, title "Sudski registar" | - |
| 60 | API description `https://sudreg-data.gov.hr/api/javni/dokumentacija/open_api`: OpenAPI 3.0.1, "Sudski registar api - javni", v3.0.4 | CONFIRMED | -> 200, application/openapi+json, 458,552 bytes: `openapi` "3.0.1", title and version as stated; server `https://sudreg-data.gov.hr/api/javni` | - |
| 61 | Methods `/subjekti`, `/tvrtke`, `/skracene_tvrtke`, `/sjedista`, `/email_adrese`, `/pravni_oblici`, `/pretezite_djelatnosti`, `/predmeti_poslovanja`, `/evidencijske_djelatnosti`, `/temeljni_kapitali`, branch tables, `/gfi`, `/promjene`, `/counts`, `/snapshots`, code lists, `/detalji_subjekta` (`tip_identifikatora`, `identifikator`) | CONFIRMED | Same description: 39 paths, all of those among them (also `/objave_priopcenja`, `/statusni_postupci`, `/postupci`, `/bris_registri` and more) | - |
| 62 | Token at `https://sudreg-data.gov.hr/api/oauth/token` | CONFIRMED | Same description: security scheme `Oauth2`, flow `clientCredentials`, that `tokenUrl`; a second scheme `bearer` | - |
| 63 | A test system https://sudreg-data-test.gov.hr is named in the record | CONFIRMED | Claim 59's record: "(https://sudreg-data.gov.hr/ odnosno za test https://sudreg-data-test.gov.hr)" | - |
| 64 | Fields: `subjekti` (`mbs`, `status`, `oib`, `mb`, `glavna_djelatnost`, `datum_osnivanja`, `datum_brisanja`, `postupak`, court fields); `tvrtke` (`mbs`, `ime`); `sjedista` (county, municipality, settlement, street, house number, `postanski_broj`); `email_adrese` (`mbs`, `adresa`); `pravni_oblici`; `pretezite_djelatnosti` (activity code) | CONFIRMED | Same description, schemas: all of those; also `tvrtke.naznaka_imena`, `sjedista.drzava_id`, `email_adrese.email_adresa_rbr`, `pravni_oblici.vrsta_pravnog_oblika_id`, `pretezite_djelatnosti.nacionalna_klasifikacija_djelatnosti_id`. `/email_adrese`: "Sudski registar ne validira adrese koje subjekti prijave za upis" | - |
| 65 | Of the eight minimum attributes all but the Member State are there | CONFIRMED | Same schemas; the seat table's `drzava_id` is the country of the seat, not the state of registration | - |
| 66 | No website, telephone or number of employees | CONFIRMED | Same description: no property for any of them ("www", "telefon", "zaposlen" do not occur) | - |
| 67 | Whole tables by page (`offset`, `limit`, `snapshot_id`); `/subjekti` also `tvrtka_naziv` and `only_active`; one subject per call by `/detalji_subjekta` | CONFIRMED | Same description: those parameters; `limit` "ako se ne navede vraća se 1000 redaka" (1,000 rows by default); `only_active` "ako se ne zada vraćaju se samo aktivni podaci" | - |
| 68 | No downloadable file was found | NOT DISPROVED | The record has one resource, an HTML link to https://sudreg-data.gov.hr/ ; the description offers only API methods | - |
| 69 | Registration: "Za pristup podacima potrebno je napraviti registraciju. Nakon uspješno predanog registracijskog obrasca korisnik će dobiti e-mail za potvrdu svog korisničkog računa. Verifikacijom računa korisnik će biti preusmjeren na stranice aplikacije te će mu se dodijeliti Client ID, Client Secret i link za dohvat tokena" | CONFIRMED | Claim 59's record, `notes`, word for word ("... koji omogućuju pristup RESTapi sučeljima") | - |
| 70 | Cost: free (no price named) | CONFIRMED | The record and the description name no price or fee | - |
| 71 | Licence: "license_title: Otvorena dozvola (OD)", "license_url: https://data.gov.hr/id/licence/otvorena-dozvola-rh"; its text not opened | CONFIRMED | Claim 59's record: `license_id` "open-license", both values as stated. https://data.gov.hr/id/licence/otvorena-dozvola-rh -> 303 to `/otvorena-dozvola` (not followed: the portal's pages are a script shell); the text stays unread | - |
| 72 | Not flagged high-value: `hvd_category` empty | CONFIRMED | Claim 59's record: `hvd_category` "", `applicable_legislation` "" | - |
| 73 | "data_refresh_frequency: daily" | CONFIRMED | Claim 59's record; the description of `/snapshots`: "Podaci za open data servise se osvježavaju svakog radnog dana" (every working day) | - |
| 74 | robots.txt 404; GET / -> 302 to `/ords/srn_rep/r/vanjski-srn-rep/home` | CONFIRMED | https://sudreg-data.gov.hr/robots.txt -> 404, 761 bytes; https://sudreg-data.gov.hr/ -> 302, location `https://sudreg-data.gov.hr/ords/srn_rep/r/vanjski-srn-rep/home` (not followed) | - |
| 75 | The record says the link to the API description is on the application's home page | CONFIRMED | Claim 59's record: "Na početnoj stranici aplikacije za registraciju korisnika ... dostupan je link na dokumentaciju OpenAPI javni" | - |
| 76 | A third-party client library: single-subject look-ups capped at 6 a minute; data calls answer 401 until the e-mail is confirmed | UNVERIFIED | Third party; the description names no rate limit ("minut", "rate" do not occur) | - |
| 77 | Sole traders (obrt) are not in the court register | UNVERIFIED | Not examined | - |
| 78 | Applicant-tracking vendor TalentLyft is local by origin (Zagreb) | CONFIRMED | https://www.talentlyft.com/contact-us -> 200, 261,829 bytes: "AdoptoTech Ltd., Ulica Ljudevita Posavskog 34 A, 10000 Zagreb, Croatia", "registered at the Commercial Court in Zagreb under registration number (MBS) 080985522". Its robots.txt (264 bytes) closes only `/wordpress/wp-admin/` | - |
| 79 | HZZ's feed links only to its own advert pages | UNVERIFIED | Feed not reached | - |
| 80 | EURES: the vacancy record carries the employer's name and website | UNVERIFIED | EU-wide file; not read here | - |
| 81 | TalentLyft: "Public Customer API - rendering jobs without API token. Good for rendering jobs." | CONFIRMED | https://developers.talentlyft.com/ -> 200, 351,642 bytes: word for word; "If you prefer swagger docs you can visit this url" -> https://api.talentlyft.com/swagger/index.html?urls.primaryName=Public%20(V1) (not requested) | - |
| 82 | `GET /v2/public/{subdomain}/jobs` with `page`, `perPage`, `details`, `departments`, `locations`, `languageCode`; `/departments`, `/locations`; JSON | CONFIRMED | https://developers.talentlyft.com/public-api-reference/jobs -> 200, 371,798 bytes: "get/v2/public/{subdomain}/jobs", those six parameters (page default 1, perPage default 20), answer `Results`, `Count`, `Page`, `PerPage`, `Pages`, `IdResults`, `OriginalCount` (application/json); the menu lists "Departments" and "Locations". The fields of a job in `Results` are not given | - |
| 83 | The description declares a Bearer scheme for the whole document, so "no token" rests on the developers' page | CONFIRMED | The jobs page itself: "Authorizations Bearer", "AuthorizationstringRequired Please enter JWT with Bearer into field", sample "Authorization: YOUR_API_KEY" | - |
| 84 | Basis for "used here": not established | NOT DISPROVED | No customer page was opened (none may be requested) | - |
| 85 | TalentLyft's terms not read | UNVERIFIED | Located: the home page (https://www.talentlyft.com/ -> 200) links "Terms" to https://help.talentlyft.com/en/articles/21993-terms-and-conditions ; not requested | - |
| 86 | Posao.hr's home page links employers' careers pages: `https://www.pliva.hr/your-career`, `https://www.grawe.hr/posao-u-grawe-u`, `https://mcdonalds.hr/posao/`, `https://www.metro-cc.hr/metro-hrvatska/zaposljavanje` | CONFIRMED | Claim 34's page: all four links, labelled "PLIVA Hrvatska d.o.o.", "Grawe Hrvatska d.d.", "McDonald’s Hrvatska", "METRO Cash & Carry Hrvatska" | - |
| 87 | Posao.hr: "Croatian companies" (`/profili/`) and "Employer profiles" (`/tvrtke/upoznaj-poslodavce/`) | CONFIRMED | Claim 34's page: both links with those labels; not opened | - |
| 88 | CompanyWall: free company pages (`/tvrtka/...`) | UNVERIFIED | No company page opened; robots.txt names `/tvrtka/*/racuni` | - |
| 89 | CompanyWall's terms not read | CORRECTED | https://www.companywall.hr/uvjeti-koristenja -> 200, 171,528 bytes, "OPĆI UVJETI KORIŠTENJA WEB PORTALA COMPANYWALL BUSINESS", "Posljednje ažurirano: 03.09.2026. godine": the clause quoted in the corrections; also "Bilo kakav pokušaj preuzimanja, prodaje, redistribucije ili javnog objavljivanja podataka ... bez izričite suglasnosti CompanyWalla" | Read: automated, robotic, scripted, mass or systematic downloading, scraping and crawling forbidden without written consent |
| 90 | CompanyWall robots.txt: "Allow: /" with `/Home/Company*`, `/Home/Search*`, `/Home/ExportExcel*`, `/Home/ExportCsv*` and the login pages closed to every agent | CONFIRMED | https://www.companywall.hr/robots.txt -> 200, text/plain, 653 bytes: those, and `/Home/DownloadCompanyDocuments/`, `/Home/DownloadDocument/`, `/Home/EnoteModal`, `/registracija`, `/Home/GetMapDetails*`, `/image*`, `/Home/AllCompanyChanges*`, `/Home/GraphOwners*`, `/Company/CompanyZKKPUModal*`, `/Home/GeocodisMonetaPayment*`, `/Company/CompanyPersonOwnersTreeData*`; "Allow: /tvrtka/*/racuni" | - |
| 91 | No archive of past adverts; the open data portal has nothing else; Kaggle, Zenodo and Croatian repositories not searched | NOT DISPROVED | data.gov.hr (claims 1, 22) and data.europa.eu (claim 33): live feeds only. Zenodo: https://zenodo.org/robots.txt -> 200: "User-agent: *", "Disallow: /search", "Disallow: /api" - so its search was not used. Kaggle not tried | - |
| 92 | Paid: CompanyWall "Marketing baza podataka" - filters, "više od 630.000 aktivnih tvrtki registriranih u Hrvatskoj", "190.000+ E-mail adresa", "420.000+ Brojeva telefona", "120.000+ Web stranica"; ready to download after purchase | CONFIRMED | https://www.companywall.hr/marketing-baza-podataka -> 200, 729,788 bytes: all of it; "Vaša baza podataka odmah je spremna za preuzimanje nakon kupnje" | - |
| 93 | Prices: "Simple" "0,027 EUR +PDV / tvrtka" ("Ukupno: 17.010,00 EUR +pdv"); "Custom" "0,021 EUR +PDV / tvrtka" ("13.230,00 EUR +pdv"); "Basic" "0,038 EUR +PDV / tvrtka" | CONFIRMED | Same page, today: those figures; "Basic" "Ukupno: 23.940,00 EUR +pdv"; "Simple" holds "Brojevi telefona" only, "Basic" "Brojevi telefona E-mail adresa Web stranica"; every package "Naziv tvrtke Grad OIB Djelatnost" | - |
| 94 | Who can buy: anyone ordering ("Kupi paket"); Custom by request | CONFIRMED | Same page: "Kupi paket" under each; Custom "Odaberite detalje koji su vam potrebni i zatražite ponudu po mjeri!" | - |
| 95 | Which fields each package holds was not read | CORRECTED | Same page, table: see claim 93 | Websites and e-mail addresses come only in "Basic" (0,038 EUR a company before VAT) |
| 96 | Court register: no paid offer found | NOT DISPROVED | Record and description: no price | - |
| 97 | HZZ: no paid or partner feed | NOT DISPROVED | Nothing on the pages read | - |
| 98 | Paid: Fina info.BIZ - page timed out twice on 2026-11-28; packages (search summary) | CORRECTED | https://www.fina.hr/eng/business-information-and-analysis/info.biz -> 200, 91,512 bytes: "Fina Info.BIZ", packages MINI, EXPERT, PREMIUM, PREMIUM PLUS, "Packages and Prices ... Learn more" -> https://infobiz.fina.hr/Paketi -> timed out | Product page read; price not reached |
| 99 | Who can buy info.BIZ: not read | UNVERIFIED | Price page timed out | - |
| 100 | Fininfo.hr named in a search summary | CONFIRMED | https://www.fininfo.hr/ -> 200, 35,415 bytes: "FinInfo – Boniteti, blokade računa i registar poslovnih subjekata"; free registration gives "Osnovnim podacima za više od 740.000 pravnih subjekata" | - |
| 101 | Fininfo: packages, prices on request | CORRECTED | Price list linked as "Cjenik Fininfo usluga": https://www.fininfo.hr/Content/documents/96533691227_Ured_Julija%20Knifera%202%20Zagreb_3_Usluga_1_20261117_1200.csv -> 200, 1,092 bytes: "Fininfo Osnovni paket;468,75 EUR" up to "Fininfo Exclusive paket;1.475,00 EUR", "Fininfo pojedinačni pristup;35,00 EUR" (VAT included) | Prices are published (see the corrections) |
| 102 | Fina's pages timed out for this client | CORRECTED | www.fina.hr answered at once today (claim 98); infobiz.fina.hr timed out | - |

## For a personal job search and applications

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| HZZ - Burza rada RSS feeds (burzarada.hzz.hr) | unclear | Listed by HZZ itself as its datasets, but no licence stated; the general terms forbid reproduction without written permission, the footer allows passing on with the source; the host did not answer today |
| Civil-service recruitment system (selekcija.gov.hr) | unclear | A script application; nothing read, no terms read |
| data.gov.hr catalogue (finding the feeds) | unclear | A public CKAN API without key; the portal's terms not read (script pages); the vacancy records carry no licence |
| Posao.hr - RSS feeds | unclear | The board offers the feeds itself, items name employer, place, deadline; robots.txt leaves feeds and adverts open; its terms (`/terms-of-use/`) not read |
| MojPosao | unclear | Terms let a job seeker read adverts and employers' data free; no clause on robots; "Korištenje podataka u bilo koje druge svrhe (kopiranje, prijepis, distribuiranje itd.)" forbidden; no feed |
| Njuškalo (jobs section) | unclear | Terms not read; robots.txt closes search addresses to every agent and advert pages to named AI crawlers |
| Indeed (hr.indeed.com) | no | Its terms (EU-wide file); not requested here |
| LinkedIn | no | Its user agreement (EU-wide file); not requested here |
| EURES (Croatian vacancies) | yes | See the EU-wide file |
| Court register API (sudreg-data.gov.hr) | yes | "Otvorena dozvola (OD)" on the catalogue record; free; self-service registration and OAuth client credentials; e-mail addresses, no websites |
| TalentLyft public jobs endpoint (per employer) | unclear | Documented for rendering an employer's jobs, "without API token" on the landing page but "Authorization ... Required" on the endpoint's page; the vendor's terms not read |
| CompanyWall (companywall.hr) | no | "Automatizirano, robotski, skriptirano, masovno ili sustavno preuzimati podatke, uključujući scraping, crawling, indeksiranje ili bilo koji oblik masovnog izvlačenja informacija bez prethodne pisane suglasnosti CompanyWalla" |
| CompanyWall "Marketing baza podataka" | no | Paid: "0,038 EUR +PDV / tvrtka" for the package with websites and e-mail |
| Fina info.BIZ | no | Paid packages; the price page timed out |
| Fininfo.hr | no | Paid: "Fininfo Osnovni paket;468,75 EUR" and up |

HZZ's statistics page is left out of the table: a statistic, not adverts.

## Found beyond the research

- **HZZ's footer allows passing contents on**: "© 2022. Hrvatski zavod za zapošljavanje. Sadržaji se mogu prenositi uz
  navođenje izvora." - on the same page as the terms that forbid reproduction without written permission. The
  terms were last changed on 1 December 2020.
- **The civil-service recruitment system is at https://selekcija.gov.hr** (an Angular-style application; the
  robots.txt address returns its shell).
- **The court register's `/objave_priopcenja`**: per company, free text "gdje subjekt objavljuje priopćenja"
  ("npr. web-stranica, novine") - where a company publishes its notices, which may name its website. The only
  place in the API where a website can appear. Also: the register does not validate the e-mail addresses
  companies file; data are refreshed every working day as snapshots kept for a stated time.
- **CompanyWall's terms forbid robots and scraping outright** (and its robots.txt closes search and export
  addresses); its websites and e-mail addresses are sold only in the "Basic" package, 23,940.00 EUR before VAT for
  all 630,000 companies.
- **Fininfo's price list** is a published CSV (see the corrections); its free registration shows basic data of
  more than 740,000 entities.
- **Njuškalo treats AI agents in three groups**: crawlers for training lose the advert pages (`/*-oglas-`); user
  fetchers (Claude-User, ChatGPT-User) and search agents (Claude-SearchBot, OAI-SearchBot) keep them and lose only
  account and search pages. Anthropic's own web-search tool nevertheless refuses the domain.
- **Zenodo closes its search and API to every agent** in robots.txt ("Disallow: /search", "Disallow: /api"), so it
  cannot be searched for archives of Croatian adverts by program.
- **TalentLyft's maker**: AdoptoTech Ltd., Zagreb (MBS 080985522); its terms are on its help centre.
