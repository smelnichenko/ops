# Romania (RO) - check of the research

Checked on 2026-12-12 (11:34-11:40 EET, 09:34-09:40 UTC). Client: curl 8.14.1 with its default User-Agent
(`curl/8.14.1`), no added headers, no `-L`, one request at a time, transfers capped
(`--max-filesize 20000000 -m 30`); one redirect followed by hand on the same host. Three web searches, for
finding pages (BestJobs' API documentation, eJobs' terms, OLX's terms). No account, key or login; no form
submitted; no API key requested. Requests per host: data.gov.ro 6 (each more than ten seconds after the last, as
its robots.txt asks), posturi.gov.ro 5, www.bestjobs.eu 3, ajutor.olx.ro 3, data.europa.eu 3, www.olx.ro 2,
www.ejobs.ro 2 (the second 403), termene.ro 2 (the second 403), listafirme.ro 2 (the second 403), and 1 each to
www.anofm.ro and mediere.anofm.ro (both timed out), www.onrc.ro (a maintenance page), oc.gov.ro (500 "Access
denied!"), arhivaposturi.gov.ro (403), e-justice.europa.eu and developer.olxgroup.com. Not requested: the trade
register's data files (up to 699 MB each), the catalogue API of data.gov.ro (closed by its robots.txt), BestJobs'
API server, any employer's board or vendor's data endpoint. Terms were searched in Romanian and English
(scraping, automat, robot, crawl, colectare, extrag, copie, reproduc, baze de date, interzis, API, Webhook,
credit). Request log: `evidence/request-logs/southeast-europe-check.tsv`.

The research file has the section "Through the employers"; it is checked below (claims 41-71).

## Corrections and unverified claims (apply these first)

- WRONG (claim 29): BestJobs' API is documented, publicly:
  https://www.bestjobs.eu/api/doc/public (200, an OpenAPI 3.0 page "BestJobs API", version 1.0.0, server
  `https://api.bestjobs.eu`, licence field "unlicensed"); the address is given by BestJobs' help centre.
- CORRECTED (claim 30): **the API is for an account that hires, not a reading route for job seekers.** Its
  operations publish, update, activate and suspend the account's own jobs ("Save and activate a new job"), list
  the account's own jobs ("List jobs", filtered by "Job status filter" all / active / inactive), list and
  download applicants' CVs, and unlock a CV "by neuro consumption". Credits are spent by activating a job ("Set
  it`s value to 1 if you dont want to activate your job (thereby consuming from your credits)"; bundles carry a
  "Bundle price in credits"). Authentication is the account's e-mail and password; "Send `business` if you intend
  to use our platform for hiring". There is no job search for candidates, and the word "webhook" does not occur
  in the specification.
- CORRECTED (claims 55, 56): **the trade register's open data is current and monthly.** The portal holds 65
  editions today (sorted by last change): 03.12.2026 (published 9 December 2026), 04.11.2026, 19.10.2026,
  02.09.2026, 08.07.2026, 03.06.2026, 06.05.2026, 03.04.2026, 02.03.2026, 03.02.2026, 09.01.2026, 08.12.2025,
  13.11.2025, 06.10.2025, ... The research's "newest edition seen is dated October 2025" and "no edition of 2026"
  no longer describe the portal.
- CORRECTED (claim 43): the newest edition has **six** files, not three: `od_firme.csv` (698,962,892 bytes),
  `od_stare_firma.csv`, `od_caen_autorizat.csv`, and new `od_reprezentanti_legali.csv` (legal representatives,
  341,487,799 bytes), `od_reprezentanti_if.csv` (representatives of family businesses) and
  `od_sucursale_alte_state_membre.csv` (branches in other member states). Its description adds "iar în cazul
  sucursalelor, statul membru în care este înregistrată societatea care a deschis sucursala în România, [...]
  reprezentantii legali ai persoanelor juridice și reprezentanții întreprinderii familiale".
- CORRECTED (claims 49, 50): the dataset's licence is stated in the page's machine-readable markup:
  `"schema:license": "https://creativecommons.org/licenses/by/4.0/"` - on the 06.10.2025 edition and on the
  03.12.2026 edition. No licence line is shown in the visible page. So the register's files are CC BY 4.0.
- CORRECTED (claims 7, 12): posturi.gov.ro is readable by program beyond its HTML. Every page names its JSON in
  the WordPress REST API in its head (an advert: `<link rel="alternate" title="JSON" type="application/json"
  href="https://posturi.gov.ro/wp-json/wp/v2/pg_job/64379" />`); that address answered 200, application/json,
  with the advert's title, text, `pg_publish_date`, `pg_deadline_date`, the attached file's id and the county,
  level, category and type as term ids. Each advert page also carries schema.org `JobPosting` markup. No RSS
  link; none of this is documented as an API.
- CORRECTED (claim 58): the register's own site did not show a firewall page today but a maintenance notice:
  https://www.onrc.ro/robots.txt -> 200 (server "BigIP"), "Va informam ca site-ul www.onrc.ro este indisponibil
  ca urmare a efectuarii unor lucrari de mentenanta." Nothing readable either way.
- CORRECTED (claim 14): the terms address is not given beside the sentence on terms (which carries no link); it
  is the link on the name "posturi.gov.ro" in the first paragraph of the about page:
  `<a href="http://oc.gov.ro/termeni-si-conditii-2/">`.
- UNVERIFIED: posturi.gov.ro's terms - http://oc.gov.ro/robots.txt -> 500, a page "Access denied!"; the host was
  not asked again.
- UNVERIFIED: ANOFM, everything beyond the timeouts (claims 2-3) - both hosts timed out again today.
- UNVERIFIED: eJobs' terms and publisher (claim 37; the 403 itself is confirmed) - the home page answered 403, Cloudflare "Sorry, you have
  been blocked"; a web search found no address of the terms.
- UNVERIFIED: OLX's terms (claim 40) - located (footer link "Conditii de utilizare",
  https://ajutor.olx.ro/olxhelpro/s/article/condi%C8%9Bii-de-utilizare-V31 ) but served as a script shell: a
  plain client gets "Loading" and no text.
- UNVERIFIED: the columns, separator, byte order mark and sample row of `od_firme.csv`, the family associations
  (claim 45), and the server ignoring a Range header (claim 57) - the 699 MB file was not requested.
- UNVERIFIED: the price of RECOM online (claim 64; e-Justice confirms the paid subscription, without a price;
  the register's site is under maintenance); termene.ro's and listafirme.ro's products and prices (claims 65,
  66; both 403 with a Cloudflare challenge again); the "anofm" search count of 196 on data.gov.ro (claim 22, not
  repeated); BestJobs' list page (claim 31); the press figure of 30,465 vacancies; the EURES count of 4,524 and
  EURES' employer fields (EU-wide check, not recounted); the scrapers on apify.com; Indeed and LinkedIn
  (EU-wide file).

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | ANOFM's hosts www.anofm.ro and mediere.anofm.ro did not answer (timeouts) | CONFIRMED | GET https://www.anofm.ro/robots.txt -> no answer, curl error 28 "Connection timed out after 30002 milliseconds"; GET https://mediere.anofm.ro/robots.txt -> the same after 30000 ms. One try each | - |
| 2 | ANOFM: a section "Locuri de Muncă Vacante"; "30.465 locuri de muncă vacante la nivel naţional" in a release of 25 March 2026 (search summary) | UNVERIFIED | The host did not answer (claim 1) | - |
| 3 | ANOFM: free by its releases; access, registration, terms and robots.txt not established | UNVERIFIED | No answer from either host | - |
| 4 | Scrapers of ANOFM's and of eJobs' adverts are sold on apify.com (search results; not offers of the publishers) | UNVERIFIED | Third-party listings; not requested | - |
| 5 | 4,524 EURES vacancies with a workplace in Romania on 2026-11-28 | UNVERIFIED | EU-wide check; not recounted | - |
| 6 | posturi.gov.ro: publisher Guvernul României, Direcția pentru Tehnologia Informației, Palatul Victoria, București | CONFIRMED | https://posturi.gov.ro/ -> 200, text/html, 279,194 bytes, footer: "Guvernul României / Direcția pentru Tehnologia Informației / Palatul Victoria – Piața Victoriei nr. 1, sector 1, București / email: posturi@gov.ro" | - |
| 7 | Documentation: the about page; nothing for reading by program | CORRECTED | https://posturi.gov.ro/despre/ -> 200, 147,910 bytes: no API or feed named. But the head of every page read links its WordPress JSON; https://posturi.gov.ro/wp-json/wp/v2/pg_job/64379 -> 200, application/json, 6,493 bytes (see the corrections); the advert page's `application/ld+json` holds `JobPosting`, `Organization`, `Place`, `PostalAddress` | Each advert is served as JSON (WordPress post type `pg_job`) and carries JobPosting markup; neither is documented |
| 8 | All posts at `/toate-posturile/` with filters such as `?pg_city=cluj&pg_page=1`; adverts at `/joburi/<slug>/` | CONFIRMED | The home page links `https://posturi.gov.ro/toate-posturile/?pg_city=cluj&pg_page=1` (and seven other counties) and 30 adverts under `https://posturi.gov.ro/joburi/...`. The list itself was not requested | - |
| 9 | A separate archive, https://arhivaposturi.gov.ro/cauta-in-arhiva/ , linked from the home page | CONFIRMED | The home page links that address | - |
| 10 | Per advert on the list: county and place, institution, title, kind ("Funcție contractuală"), "Permanent" or "Temporar", "Data publicării" | CONFIRMED | Home page entries, e.g. "BUCUREŞTI, București / Spitalul Universitar de Urgență Militar Central [...] / Infirmieră debutant (minim studii generale) / Funcție contractuală / Temporar / Data publicării: 11.12.2026"; a third value "Nespecificat" also occurs | - |
| 11 | About page: "portalul centralizează posturile vacante de personal contractual din toate entitățile publice din România", under H.G. 1.336 of 28 October 2022; adverts "prezintă în detaliu postul [...], modalitatea de aplicare și informații despre dosarul de concurs" | CONFIRMED | The about page: both, word for word; it also says posts can be searched by distance, keywords, level, employer or date | - |
| 12 | A WordPress site, server-rendered; no feed link in the page head | CORRECTED | Home, about and advert pages: server-rendered HTML; no RSS or Atom link; the head carries oEmbed links and `rel="alternate" type="application/json"` to `/wp-json/wp/v2/...` | No feed, but a JSON alternate for every page |
| 13 | No registration to read; free | CONFIRMED | Home, about, an advert and its JSON answered without login; an "Autentificare" link is offered | - |
| 14 | "Continuarea navigării implică acceptarea termenilor şi condiţiilor."; terms on http://oc.gov.ro/termeni-si-conditii-2/ (not read) | CORRECTED | The sentence stands in the footer of every page read, with no link on it. The about page's first paragraph links the name "posturi.gov.ro" to `http://oc.gov.ro/termeni-si-conditii-2/` | The terms address is that link on the about page |
| 15 | The terms on oc.gov.ro were not read | UNVERIFIED | http://oc.gov.ro/robots.txt -> 500, text/html, 441 bytes, "Access denied!"; host not asked again | - |
| 16 | robots.txt, whole file: "User-agent: * Disallow: /wp-admin/ Allow: /wp-admin/admin-ajax.php Sitemap: https://posturi.gov.ro/wp-sitemap.xml" | CONFIRMED | https://posturi.gov.ro/robots.txt -> 200, text/plain, 115 bytes: those four lines | - |
| 17 | "2,991 posturi active", "4,240 instituții", "42 județe"; list headed "3311 anunțuri"; București 466, Cluj 159, Constanța 147 | CONFIRMED | The same counters on the home page, today "2,623 posturi active", "4,392 instituții", "42 județe"; "2966 anunțuri — cele mai recente"; București 412, Cluj 134, Timiș 99, Constanța 98 | The figures move daily |
| 18 | Continuous; newest adverts dated 27.11.2026 | CONFIRMED | Newest today "Data publicării: 11.12.2026" | - |
| 19 | arhivaposturi.gov.ro answered 403 | CONFIRMED | https://arhivaposturi.gov.ro/robots.txt -> 403, 199 bytes, "403 Forbidden" (one fresh try) | - |
| 20 | Contractual posts; competitions for civil servants proper run through another agency (not examined) | CONFIRMED | All 30 entries on the home page say "Funcție contractuală"; the about page names H.G. 1.336/2022 on contractual staff. The other agency was not examined | - |
| 21 | data.gov.ro, search "locuri de munca vacante": "1 set de date găsit", on teachers' contracts | CONFIRMED | https://data.gov.ro/dataset?q=locuri+de+munca+vacante -> 200, 24,851 bytes: "1 set de date găsit", "Numărul de cadre didactice per grad cu contracte de muncă active la 18.08.2021". The variant with diacritics was not repeated | - |
| 22 | Search "anofm": "196 seturi de date"; the first twenty are the training plan (2019) and registered unemployment (2018-2023) | UNVERIFIED | Not repeated on data.gov.ro (six requests kept for the register). On data.europa.eu (claim 23) ANOFM's records are monthly "Programul National de Ocupare a Fortei de Munca" files | - |
| 23 | No vacancy dataset; the lead that ANOFM's vacancy files are on the portal does not hold | NOT DISPROVED | https://data.europa.eu/api/hub/search/search?q=locuri de munca vacante (Romania, limit 40) -> 200, application/json, 4,717,069 bytes, count 5,095: the 40 read are ANOFM's monthly "Programul National de Ocupare a Fortei de Munca" (2022-2025, CSV) and one "Conditii de munca"; no title or description contains "vacant" | - |
| 24 | data.gov.ro robots.txt, whole file: "User-agent: * Disallow: /dataset/rate/ Disallow: /revision/ Disallow: /dataset/*/history Disallow: /api/ Crawl-Delay: 10" | CONFIRMED | https://data.gov.ro/robots.txt -> 200, text/plain, 122 bytes: those six lines | - |
| 25 | No Romanian dataset in the high-value category "Companies and company ownership" on data.europa.eu | CONFIRMED | https://data.europa.eu/api/hub/search/search?q=firme inregistrate registrul comertului (Romania, limit 20) -> 200, count 332: the 18 trade-register editions among the first 20 all carry `is_hvd` false and no `hvd_category`. https://data.europa.eu/api/hub/search/search?filter=dataset&limit=50&facets={"country":["ro"],"is_hvd":["true"]} -> 200, 1,416 bytes, `count` 0: no Romanian dataset is flagged high-value at all. The facet works: the same query for Croatia, the same day, returned 91 (Croatia check, claim 32); it also returned 0 for Cyprus and Bulgaria. (Re-judged once the Croatia result was seen: a first wording took the zeros for a broken filter) | - |
| 26 | BestJobs: BestJobs Recrutare S.A., Târgu Mureș, Str. Poștei nr. 1, CUI RO27661233 | CONFIRMED | https://www.bestjobs.eu/legal/terms -> 200, text/html, 61,663 bytes: "Operatorul platformei: BestJobs Recrutare S.A. (Sediul: Târgu Mureș, Str. Poștei nr. 1, Etaj 1, J2010000717260, CUI RO27661233)." | - |
| 27 | Section 3: "Strict interzise: Frauda, hărțuirea, discriminarea, informațiile false, colectarea neautorizată de date (scraping), [...] Prin excepție, colectarea sau transferul automat de date este permis exclusiv utilizatorilor (persoane fizice sau juridice) prin intermediul integrărilor tehnice oficiale (API / Webhooks) puse la dispoziție de BestJobs, cu respectarea limitei creditelor deținute și a [Acordului General DPA]." | CONFIRMED | Same page, "3. REGULI DE CONDUITĂ ȘI MODERAREA CONȚINUTULUI": word for word. The page carries no date; it says "BestJobs poate modifica periodic acești termeni" | - |
| 28 | Section 4: "Toate elementele platformei (mărci, design, baze de date, cod sursă) aparțin BestJobs. Reproducerea sau distribuirea lor fără acord este interzisă." | CONFIRMED | Same page, "4. PROPRIETATE INTELECTUALĂ ȘI LICENȚE": word for word | - |
| 29 | The official integrations (API / Webhooks): no documentation found | WRONG | https://www.bestjobs.eu/api/doc/public -> 200, text/html, 91,136 bytes: "BestJobs API", OpenAPI 3.0.0, server `https://api.bestjobs.eu`, 24 operations | See the corrections |
| 30 | Access: web, and an API and webhooks for users holding credits; whether a job seeker can get the API is not said | CORRECTED | Same specification: operations under `/v1/job-operation/...`, `/v1/resume-operation/...`, `/v1/user-unlock-view/{slug}`, `/v1/static-lists/...`; `POST /v1/openapi_authenticate` with `email`, `password`, `walletType` ("Send `business` if you intend to use our platform for hiring"); "insufficient credits" among errors; no "webhook" | The API manages a hiring account's own adverts and applicants; it gives a job seeker no search |
| 31 | List of adverts at https://www.bestjobs.eu/locuri-de-munca (not opened) | UNVERIFIED | Not requested: the host's three requests went to robots.txt, the terms and the API page | - |
| 32 | robots.txt: "User-agent: * Disallow:" (nothing closed), "Disallow: /" for named SEO crawlers (MJ12bot, AhrefsBot, SemrushBot, Yandex and others); two sitemaps | CONFIRMED | https://www.bestjobs.eu/robots.txt -> 200, text/plain, 884 bytes: all of it; also a Googlebot group closing `/estimated-salary-info/*` and the benefits pages; Last-Modified 10 Dec 2026 | - |
| 33 | BestJobs usable for own job search: no | CONFIRMED | Claims 27, 29, 30 | - |
| 34 | Paid: the integrations - price not published on the terms page; no price page found | CONFIRMED | No amount on the terms page; the specification prices job bundles only in credits ("Bundle price in credits", example "150"), with no money amount | - |
| 35 | eJobs robots.txt, every agent: "Disallow: */pagina" with "Allow: */pagina2$" to "Allow: */pagina10$", "Disallow: */sort-publish", "Disallow: */sort-geo", "Disallow: *workModels=OFFICE*", "Disallow: *workModels=HYBRID*", "Disallow: /oauth/" | CONFIRMED | https://www.ejobs.ro/robots.txt -> 200, text/plain, 901 bytes (server cloudflare): all of it, each rule also for `/en*`; also "Disallow: /intake/v2/rum/events" | - |
| 36 | eJobs robots.txt lists three sitemaps: `sitemap-listings-index.xml`, `sitemap-expired-listings.xml`, `rss-listings.xml` | CONFIRMED | Same file: the three "Sitemap:" lines. None requested | - |
| 37 | eJobs: GET / -> 403, a Cloudflare page "Attention Required!"; publisher and terms not read | CONFIRMED | https://www.ejobs.ro/ -> 403, text/html, 4,542 bytes: "Attention Required! / Cloudflare", "Sorry, you have been blocked / You are unable to access ejobs.ro" (one fresh try). Terms and publisher stay unread | - |
| 38 | OLX robots.txt, every agent: "Disallow: /api/", "*/rss/", "*/ajax/", "/*?q=", "/*&q=", "*/i2/*", account and payment addresses, then "Allow: /" | CONFIRMED | https://www.olx.ro/robots.txt -> 200, text/plain, 608 bytes: all of these, also "/adminpanel/", "*/facebook/", "/adprint/", "/searchform/", "/adding/confirm/", "/m/ad/abuse/", "*/landingbundles/", "/i2/oferta/contact/*", "/api/open/oauth/token/", "/cont/" | - |
| 39 | The OLX group runs a developers' site with its own API terms (developer.olxgroup.com) for partners who post adverts | CONFIRMED | https://developer.olxgroup.com/ -> 200, 25,471 bytes: "Offer your professional users access to a vast network of trading customers with our APIs"; "Integrate with our classified marketplaces by posting and managing adverts as well as communicating with OLX users, in your users behalf"; a link "Terms & Conditions" (`/terms-and-conditions`, not opened) | - |
| 40 | OLX's terms not read (a web search did not return them) | UNVERIFIED | Found today: www.olx.ro footer -> "Conditii de utilizare" https://ajutor.olx.ro/olxhelpro/s/article/condi%C8%9Bii-de-utilizare-V31 -> 200, 99,217 bytes, a Salesforce page whose visible text is "OLX RO Help Center / Loading"; no clause served. ajutor.olx.ro's robots.txt admits every agent | The address is known; the text loads by script |
| 41 | Register: ONRC on the open data portal; dataset "Firme înregistrate la Registrul Comerțului până la data de 06.10.2025", https://data.gov.ro/dataset/firme-06-10-2025 | CONFIRMED | That page -> 200, text/html, 32,760 bytes: the title; "Instituție: Oficiul Național al Registrului Comerțului" | - |
| 42 | The licence page https://data.gov.ro/pages/licence | CONFIRMED | -> 200, 26,510 bytes (claims 51, 52) | - |
| 43 | Three files per edition: `.../resource/5d13a0f8-.../download/od_firme.csv`, `.../25349aa5-.../od_stare_firma.csv`, `.../9b3bde8e-.../od_caen_autorizat.csv` | CORRECTED | The 06.10.2025 page: exactly those three download addresses. https://data.gov.ro/dataset/firme-03-12-2026 -> 200, 39,566 bytes: six files | Three in the 06.10.2025 edition; six in the 03.12.2026 edition (see the corrections) |
| 44 | "Setul de date conține informații despre profesioniști, sediul social, starea firmei și activitățile autorizate."; codes explained by a nomenclature dataset published the same day | CONFIRMED | 06.10.2025 page: that sentence, then "se utilizează setul de date "Nomenclatoare utilizate în decodificarea stării firmei, a obiectului de activitate și a versiunii CAEN" publicat în data de 06.10.2025" | - |
| 45 | `od_firme.csv`: separator "^", a byte order mark, the 18 columns `DENUMIRE` ... `ADR_COMPLETARE`, the sample row; family associations (legal form "AF") included | UNVERIFIED | The file was not requested (699 MB in the newest edition; the host's six requests went to pages) | - |
| 46 | Against the eight minimum attributes all but status and activity are in the main file, those two in the companion files; nothing beyond - no website, e-mail, telephone or number of employees | NOT DISPROVED | The descriptions of both editions name no contact field; the newest adds legal representatives and branches. Columns not sampled | - |
| 47 | Bulk CSV files; no API of the register; the portal's own API closed by its robots.txt | NOT DISPROVED | robots.txt closes `/api/` (claim 24); the dataset pages' footer links "API CKAN" (`http://docs.ckan.org/en/2.8/api/`), which that rule closes. The register's own site showed a maintenance notice (claim 58) | - |
| 48 | Registration: none; cost: free | CONFIRMED | Both dataset pages offer "Descărcare" links straight to the files, with no login asked. Files not requested | - |
| 49 | The dataset page shows no licence line | CORRECTED | No licence in the visible text of either page; the `application/ld+json` of both: `"schema:license": "https://creativecommons.org/licenses/by/4.0/"` | CC BY 4.0, in the page's markup |
| 50 | Usable for own job search: yes; which licence (OGL-ROU-1.0 or CC BY 4.0) was not seen | CORRECTED | Claim 49 | Yes - CC BY 4.0 |
| 51 | Licence page: "Portalul data.gov.ro a integrat Licența pentru o Guvernare Deschisă - OGL ROU 1.0, emisă în 2014 de Secretariatul General al Guvernului."; "Începând cu luna iulie 2020 [...] Secretariatul General al Guvernului recomandă utilizarea licenței Creative Commons Atribuire 4.0 Internațional (CC BY 4.0)"; "Seturile de date publicate anterior sub licența OGL-ROU 1.0 rămân în continuare sub această licență." | CONFIRMED | https://data.gov.ro/pages/licence : all three, word for word | - |
| 52 | OGL-ROU-1.0 lets users "să copieze, publice, distribuie informația; să adapteze informația; să refolosească informația în scop comercial sau necomercial", with the source named | CONFIRMED | Same page: "Prin OGL-ROU-1.0, utilizatorilor seturilor de date le este permis: să copieze, publice, distribuie informația; să adapteze informația; să refolosească informația în scop comercial sau necomercial; Respectând următoarele condiții: să declare sursa informației [...]" | - |
| 53 | The portal has a page "HVDs" (`/pages/hvds`, not opened) | CONFIRMED | The dataset pages' menu: `/pages/hvds` "HVDs". Not opened | - |
| 54 | `od_firme.csv` is 660,263,229 bytes | CONFIRMED | 06.10.2025 page markup: `"schema:contentSize": 660263229`; companion files 88,564,456 (status) and 391,878,470 (activities). Newest edition: 698,962,892 | - |
| 55 | 64 editions under the search words used, from "03 februarie 2014" on | CORRECTED | https://data.gov.ro/dataset?q=firme+inregistrate+registrul+comertului&sort=metadata_modified+desc -> 200, 55,434 bytes: "65 seturi de date găsite". The oldest edition was not seen (newest first) | 65 today; the start year not re-read |
| 56 | Editions of 2025: 05 mai, 02.06, 02.07, 07.08, 06.10.2025; "Ultima actualizare: Octombrie 7, 2025"; no edition of 2026 among the twenty results read | CORRECTED | The 06.10.2025 page: "Ultima actualizare Octombrie 7, 2025, 09:47 (UTC)". The search above, first page: eleven editions of 2026 (newest 03.12.2026, "Ultima actualizare Decembrie 9, 2026") and 13.11.2025, 08.12.2025 | Monthly editions; newest 03.12.2026, published 2026-12-09 |
| 57 | The server ignored a Range header ("Content-Range: bytes 0-660263228/660263229") | UNVERIFIED | Not tested: no file requested | - |
| 58 | The register's own site refused this client with a firewall page "Request Rejected" | CORRECTED | https://www.onrc.ro/robots.txt -> 200, 374 bytes, no content type, server "BigIP": a page "Mentenanta" - "site-ul www.onrc.ro este indisponibil ca urmare a efectuarii unor lucrari de mentenanta" (one fresh try) | Today a maintenance notice; nothing readable either way |
| 59 | Applicant-tracking vendors: none listed | CONFIRMED | The table has no vendor row; nothing to check | - |
| 60 | Links to employers' own pages: none found in a free source a program may read; the register's files carry no website | NOT DISPROVED | No website field named in the register's descriptions (claim 46). posturi.gov.ro adverts give the employer's e-mail and telephone (claim 61), not a website | - |
| 61 | posturi.gov.ro names the hiring institution of each post and holds the advert itself | CONFIRMED | https://posturi.gov.ro/joburi/manager-de-proiect-5/ -> 200, 154,912 bytes: "Primăria Berceni · Prahova", "Publicat pe 2026-12-11 · Termen 2026-12-31", the text ("1 post MANAGER DE PROIECT – COR 242101", conditions, timetable), "Contact / Angajator" with an e-mail address and a telephone number, and "Deschide anunțul" linking the advert document (`/wp-content/uploads/2026/12/...anunt_742579.doc`) | - |
| 62 | EURES: the vacancy record carries the employer's name and website | UNVERIFIED | EU-wide file; not requested here | - |
| 63 | Directories: termene.ro and listafirme.ro answered their product pages with a challenge page (403) | CONFIRMED | https://termene.ro/produs-api -> 403, "Just a moment...", `cf-mitigated: challenge`; https://listafirme.ro/baze-date.asp -> 403, the same (one fresh try each) | - |
| 64 | Paid: RECOM online, subscription part (ONRC) - round-the-clock access after a contract (e-Justice text, search summary); price not read | CONFIRMED | https://e-justice.europa.eu/topics/registers-business-insolvency-land/business-registers-eu-countries/ro_en -> 200, 117,971 bytes: "The 'Recom online' service, which is a subscription-based component, is accessible after a contract has been concluded [...], 24 hours a day, and provides the following information on professionals, for a fee: [...] company contact details (telephone, fax) [...] data regarding the balance sheet (turnover, average number of employees, gross profit)"; "Last update: 04/06/2026". No price on the page; the register's tariffs unreadable (claim 58) | Price still not read |
| 65 | Paid: termene.ro's API with plans "Starter" and "Growth" (titles in a search result); page 403 | UNVERIFIED | Product page 403 again (claim 63) | - |
| 66 | Paid: listafirme.ro's lists and API sold by credits; "from 193 RON/month" (a competitor's comparison); page 403 | UNVERIFIED | Product page 403 again (claim 63) | - |
| 67 | No price in the paid table was read on the seller's own page | CONFIRMED | Still true today: BestJobs names credits only, ONRC is under maintenance, termene.ro and listafirme.ro refused | - |
| 68 | Archives: arhivaposturi.gov.ro - years, size and fields unknown; eJobs' sitemap of expired adverts (not requested) | UNVERIFIED | arhivaposturi.gov.ro 403 (claim 19); the eJobs sitemap is in robots.txt (claim 36), the site refuses this client | - |
| 69 | No archive of the employment agency's vacancies on the open data portal | NOT DISPROVED | Claims 21-23: statistics only | - |
| 70 | termene.ro robots.txt closes "/abonamente" (its subscriptions page) and internal folders; names ClaudeBot, PerplexityBot, OAI-SearchBot, ChatGPT-User and Google-Extended with "Allow: /" | CONFIRMED | https://termene.ro/robots.txt -> 200, text/plain, 957 bytes: those lines, under "# Allow AI user-agents (legacy policy)."; Last-Modified 11 Sep 2026 | - |
| 71 | listafirme.ro robots.txt closes "/api/" and "/frontdesk/" | CONFIRMED | https://listafirme.ro/robots.txt -> 200, text/plain, 1,442 bytes: "User-agent: *" "Disallow: /inc/" "Disallow: /frontdesk/" "Disallow: /api/" "Disallow: /cdn-cgi/" "Content-Signal: ai-train=yes, search=yes, ai-input=yes"; "Disallow: /" for about forty named SEO and data crawlers | - |
| 72 | Indeed and LinkedIn forbid automated reading (EU-wide file) | UNVERIFIED | Not requested here | - |

## For a personal job search and applications

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| ANOFM (www.anofm.ro, mediere.anofm.ro) | unclear | Both hosts time out; nothing read |
| posturi.gov.ro (public-sector contractual posts) | unclear | Pages and each advert's JSON answer without a login; robots.txt closes only `/wp-admin/`; the terms it points to (oc.gov.ro) answered "Access denied!" |
| arhivaposturi.gov.ro (archive of public posts) | unclear | 403; nothing read |
| BestJobs (board) | no | Terms 3: "Strict interzise: [...] colectarea neautorizată de date (scraping)"; automated collection only "prin intermediul integrărilor tehnice oficiale (API / Webhooks)" |
| BestJobs API | no | For a hiring account's own adverts and applicants, paid in credits ("thereby consuming from your credits"); no search for job seekers |
| eJobs | unclear | 403 (Cloudflare); terms not read; robots.txt closes list pages beyond the tenth and sorted or filtered lists |
| OLX (jobs among its classifieds) | unclear | Terms located but served by script; robots.txt closes `/api/`, RSS addresses and keyword searches |
| OLX Developer Hub | no | For partners posting adverts: "Integrate with our classified marketplaces by posting and managing adverts [...] in your users behalf" |
| Indeed | no | Its terms (EU-wide file) |
| LinkedIn | no | Its user agreement (EU-wide file) |
| EURES (Romanian vacancies) | yes | See the EU-wide file |
| Trade register files on data.gov.ro (ONRC) | yes | CC BY 4.0 (page markup); bulk CSV, monthly, no key; no website or contact field |
| RECOM online (ONRC, paid part) | no | Paid: "subscription-based component, is accessible after a contract has been concluded [...] for a fee" |
| termene.ro, listafirme.ro (company data) | unclear | Product pages refused (403 challenge); sold as paid plans by third-party accounts |

The data.gov.ro vacancy search is left out of the table: it found no vacancy dataset.

## Found beyond the research

- **posturi.gov.ro serves each advert as JSON** through the WordPress REST API, named in every page's head
  (`/wp-json/wp/v2/pg_job/<id>`): title, text, publication and deadline dates, the attached advert document and
  term ids for county, level, category and type; and each advert page carries schema.org `JobPosting` markup. The
  advert page shows the deadline ("Termen"), the employer's e-mail and telephone, the occupation code in the text
  (e.g. "COR 242101") and the advert document. Only one advert's JSON was requested; the list route and its terms
  were not.
- **The trade register's open data is monthly and current** (newest 03.12.2026), now with legal
  representatives, family-business representatives and branches in other member states, under CC BY 4.0 by the
  page markup; on data.europa.eu every edition seen has `is_hvd` false, and no Romanian dataset at all is
  flagged high-value (claim 25).
- **BestJobs' API documentation** (https://www.bestjobs.eu/api/doc/public): an employer's API - so the only
  automated route BestJobs' terms allow is not a route for reading adverts as a job seeker.
- **OLX's terms address** and two further footer documents: "Declarație privind IA" (an AI statement) and
  "Liste de prețuri" (price lists) on ajutor.olx.ro; not read (script pages).
- **The register's paid RECOM part includes telephone, fax and the average number of employees** (e-Justice
  page, last update 04/06/2026); the free part of RECOM and the e-services portal need a free user account.
- **listafirme.ro's robots.txt signals "ai-train=yes, search=yes, ai-input=yes"** for every agent while its
  pages answer a plain client with a challenge.
- The register's site (www.onrc.ro) was under maintenance today.
- **An open archive with Romanian adverts** (the research did not search Zenodo): Zenodo record 11636825, "Job
  Ads in Retail and E-commerce sectors for INAIR project countries" (published 2024-06-13, `cc-by-4.0`, open)
  holds `ejobsro.csv` (11.3 MB), adverts collected from eJobs three times in March-May 2024, with the employer's
  name (`jobCompanyName`), title and full text; no registration number, no occupation code; retail and
  e-commerce only. Source: the EU-wide check (check/00-EU-wide.md, "Found beyond the research") and the record
  as read today by the Cyprus check (claim 63); the Romanian file itself was not requested. The depositor's
  licence does not change eJobs' own terms, which could not be read.
