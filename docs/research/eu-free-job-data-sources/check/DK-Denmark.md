# Denmark (DK) - check of the research

The research file's sections on the employer route and paid products were added later; they are checked in "Check of the added sections, 2026-12-12" at the end of this file.

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent, one capped GET per URL, one at a time;
web search for leads; the Internet Archive for two pages not requested live. No account, key or login. At most
three requests per host. One slip: a request to `www.job-i-staten.dk` was made with redirects followed and ran
through `job.jobnet.dk` and `jobnet.dk` (the third request to jobnet.dk) to the login page of STAR's identity
server; nothing was submitted. Statistics (Jobindsats, Statistics Denmark) were not requested: out of purpose.

## Corrections and unverified claims (apply these first)

- CORRECTED: JobannonceService is not obtainable now. STAR's page "Webservice til import og eksport af
  jobannoncer" ("Sidst opdateret: 24-11-2026") says: "Indtil denne proces er afsluttet, vil der ikke blive indgået
  nye tilslutningsaftaler." Access needs an e-mail to spoc@star.dk, a signed connection agreement
  (tilslutningsaftale), a function certificate, a whitelisted IP address and a CVR (company) number.
- CORRECTED: STAR's wiki is readable (curl: 200, about 1.8 MB of HTML per page). It says the SOAP-based JobAD was
  replaced by a REST version named JobannonceService, in production 16-09-2023 (version 1, release 2023-3);
  version 2 is "release 2024-4". "Version 2 from 2024-12-06" and "HR-XML" were not seen.
- CORRECTED: the conditions for a new importer ARE published (the STAR page above and the wiki page "Procedure for
  tilslutning: Adgang til testmiljø"); the terms are in the connection agreement, whose text was not seen.
- CORRECTED: whether Jobnet adverts go to EURES is stated: the employer chooses for each advert. STAR's rules
  (PDF of 2025-04-22): "Virksomheden kan ved den enkelte annonceoprettelse vælge, om annoncen også skal vises på
  www.workindenmark.dk samt på EURES".
- CORRECTED: the Jobindex v. Google case is over. The appeal (lodged 24 September 2024, straight to the Supreme
  Court) was withdrawn after a settlement in February 2025.
- CORRECTED: Jobindex's volume is on the terms page read: its header shows "35.000 job i dag".
- CORRECTED: it-jobbank.dk does offer the same RSS feed as Jobindex (`/jobsoegning.rss?q=`, 14 items); the
  research had left it untested.
- CORRECTED: Jobnet's content - besides employers' own adverts, "Jobnet høster job fra virksomheders hjemmesider"
  (STAR's rules), i.e. Jobnet also collects jobs from companies' websites by robot.
- WRONG (on archive evidence): Ofir as a live board ("holds job adverts", "free to browse", "continuous"). The
  Internet Archive's copy of `https://www.ofir.dk/` of 2026-10-10 is a 410 page: "Ofir.dk er lukket, besøg
  Jobindex i stedet". The live front page was not requested, because robots.txt disallows everything.
- UNVERIFIED: jobbank.dk's pages and terms - `https://jobbank.dk/job/` and `https://jobbank.dk/` both answered
  500 with an empty body to this client (robots.txt answered 200); stopped at three requests.
- UNVERIFIED: that it-jobbank.dk's publisher is Jobindex A/S - its terms name "Computerworld it-jobbank ... CVR:
  26533880" at Jobindex's address (Carl Jacobsens Vej 29-31, 2500 Valby); "Jobindex A/S" is not named there.
- UNVERIFIED: Jobnet's terms of use for job seekers - no terms link on the page read; three requests used.
- UNVERIFIED: the third-party claim that Jobnet's search runs on `jobnet.dk/bff` without credentials - an
  internal interface, not requested.
- UNVERIFIED: the Jobindsats API block (key by e-mail within 14 days, one per organisation, v2 closed) and the
  Statistics Denmark block (API, CC BY 4.0, LSK11 to 2026Q3) - not requested: statistics.

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | Denmark has no open dump or keyless API of job adverts | NOT DISPROVED | data.europa.eu hub search, country dk: "jobannoncer" count 0; "ledige stillinger stillingsopslag jobopslag Jobnet" count 60, the first 25 all statistics (STAR's counts, Statistics Denmark tables). Web search: only third-party scrapers | - |
| 2 | Jobnet: STAR's job bank; web application at https://jobnet.dk/find-job | CONFIRMED | GET -> 200, text/html, 78 550 bytes, a Next.js shell: menu, "Log ind", empty result rows, no adverts in the HTML. STAR's rules: "Jobnet er en statslig jobportal, som Styrelsen for Arbejdsmarked og Rekruttering har ansvaret for." | - |
| 3 | Jobnet serves no robots.txt: 307 to `/auth/duendebff/login?returnUrl=%2Frobots.txt` | CONFIRMED | GET `https://jobnet.dk/robots.txt` -> 307, Location `https://jobnet.dk/auth/duendebff/login?returnUrl=%2Frobots.txt` (not followed) | - |
| 4 | Jobnet holds adverts entered by employers or delivered by other job databases | CORRECTED | STAR's rules PDF: employers post through JobAG or "webservicen JobannonceService"; "ligesom Jobnet høster job fra virksomheders hjemmesider" | Add: Jobnet also harvests jobs from companies' websites |
| 5 | Web only for the public; a third party says the search runs on an undocumented `jobnet.dk/bff` interface | UNVERIFIED | Not requested. Today's search results list several Apify "Jobnet scraper" actors; one summary says it "talks directly to Jobnet's public search API and needs no login" | - |
| 6 | No registration for searching on the web page; free | CONFIRMED | The search page answered 200 without login; "Alle danske virksomheder kan bruge Jobnet. Det er gratis." is said of employers. Adverts themselves were not seen (script-rendered) | - |
| 7 | Jobnet: no terms page for reuse located | NOT DISPROVED | The page read links only `/hjaelp-og-support`. STAR's rules PDF has terms for EMPLOYERS only (bilag 1, "Vilkår for brug af Jobnet for Arbejdsgivere") | - |
| 8 | info.jobnet.dk no longer resolves | CONFIRMED | curl: "Could not resolve host: info.jobnet.dk" | - |
| 9 | JobannonceService: STAR's page, "Sidst opdateret: 26-01-2026", quote "Jobnet tilbyder en webservice (JobannonceService) der kan sende jobannoncer ind og ud af Jobnet" | CONFIRMED | GET `https://star.dk/.../jobnet-webservice` -> 200, text/html, 60 101 bytes: "Jobnet tilbyder en webservice (JobannonceService) der kan sende jobannoncer ind og ud af Jobnet som en "Event driven service", der giver mulighed for nær-realtids synkronisering med Jobnets data."; "Sidst opdateret: 26-01-2026" | - |
| 10 | The target group includes those who want to import adverts for their own job portal or website | CONFIRMED | "Målgruppen er virksomheder og organisationer, der: ønsker at eksporterer jobannoncer til publicering på Jobnet og/eller ønsker at importere annoncer til udstilling på egen jobportal eller hjemmeside" | The target group is companies and organisations |
| 11 | Access on request to STAR (spoc@star.dk), not self-service | CORRECTED | GET `https://star.dk/.../webservice-til-import-og-eksport-af-jobannoncer` -> 200, 60 021 bytes, "Sidst opdateret: 24-11-2026": new users "skal sende en e-mail til spoc@star.dk" naming who they are, which web service, and what it is for; "Der skal indgås en tilslutningsaftale, som skal være udfyldt og underskrevet, inden serviceaftageren kan få adgang til et testmiljø"; "Med baggrund i den øgede fokus på IT-sikkerhed er styrelsen i gang med at gennemgå procedurerne for indgåelse af tilslutningsaftaler. Indtil denne proces er afsluttet, vil der ikke blive indgået nye tilslutningsaftaler." | No new connection agreements are made at present; when they are, access is by e-mail request plus a signed agreement and a test |
| 12 | Older SOAP/HR-XML JobAdService replaced by JobAnnonceService from release 2023-3; version 2 from 2024-12-06 | CORRECTED | GET `https://starwiki.atlassian.net/wiki/spaces/FYS/pages/3909583640/...` -> 200, text/html, 1 810 468 bytes ("Updated May 20, 2024"): "SOAP basseret JobAD erstattes med REST-version - og hedder fremover: JobannonceService", 16-09-2023; "JobAnnonceService version 1 (release 2023-3)"; "JobAnnonceService version 2 (release 2024-4)", link added 29-07-2024 | REST since 16-09-2023; version 2 = release 2024-4; the date 2024-12-06 and HR-XML were not seen |
| 13 | The wiki returned an empty page; its content is known only from search summaries | CORRECTED | Three wiki pages answered 200 with full text to curl | The wiki is readable without login |
| 14 | "Det er gratis at bruge Jobnets webservices"; own development costs | CONFIRMED | "Det er gratis at bruge Jobnets webservices, men alle nye kunder skal forvente udgifter til den egen udvikling". Wiki: "i alt 5 timers gratis support ... Support ud over 5 timer faktureres" | - |
| 15 | No terms of reuse on the STAR page; conditions presumably set when access is granted | CORRECTED | Wiki page 3926655785 ("Procedure for tilslutning: Adgang til testmiljø", 200, 1 718 251 bytes): "skal alle eksterne aftagere indgå en ny tilslutningsaftale (aftale mellem den enkelte aftager og STAR om brug af JobannonceService)"; the request must give "firmanavn, CVR-nummer, kontaktperson", the "IP-adresse ... som skal whitelistes", the role ("Publicering af jobannoncer på Jobnet.dk", "Afhentning af publicerede jobannoncer fra Jobnet.dk", "Indhentelse af data i forbindelse med statistiske formål") and the "Brugsmønster" | Conditions are in the connection agreement (text not seen); a CVR number, a function certificate and a fixed IP address are required |
| 16 | Event-driven, near real time | CONFIRMED | Claim 9 quote | - |
| 17 | The conditions for approving a new importer are not on the page | CORRECTED | Claims 11 and 15 | They are on the linked STAR page and the wiki |
| 18 | STAR's monthly count of vacancies on Jobnet is on data.europa.eu as `https-data-gov-dk-dataset-y25i07`, CC BY 4.0, CSV/XLSX/JSON, modified 2026-11-05 | CONFIRMED | In the hub search answer: that id, publisher STAR, formats CSV, Excel XLSX, HTML, JSON, licence "Creative Commons Attribution 4.0 International", modified 2026-11-05 | Statistics: of no use for the purpose |
| 19 | Jobindsats API: key by e-mail to jobindsats-api@star.dk within 14 days, one per organisation; v2 closed; page sizes | UNVERIFIED | Not requested: statistics | - |
| 20 | Jobindex terms: https://www.jobindex.dk/betingelser, "Privatlivspolitik og brugsvilkår", "Version 1.0 gældende fra 30. juni 2026" | CONFIRMED | GET -> 200, text/html, 144 385 bytes; "Versionsinformation Version 1.0 gældende fra 30. juni 2026. Mindre tekstrettelser ... (13.08.2026)" | - |
| 21 | Jobindex RSS of a search, `https://www.jobindex.dk/jobsoegning.rss?q=<words>`: public, no key, answered | CONFIRMED | GET `...jobsoegning.rss?q=landinspekt%C3%B8r` -> 200, application/rss+xml, 25 576 bytes, 14 items, `<ttl>1440</ttl>` | - |
| 22 | RSS item: title with employer, link, description with the result card as escaped HTML | CONFIRMED | Item elements: title, link, description, plus `pubDate`, `guid`, `category`. No copyright or licence element in the feed | Add pubDate, guid, category |
| 23 | Jobindex lists adverts placed with it and adverts its robot collects | CONFIRMED | Internet Archive copy of 2026-10-19 of `https://www.jobindex.dk/handelsbetingelser` ("Gældende fra 1. januar 2026"): "Robotscanningsaftale ... Robotannoncer vises på Jobindex i tre uger"; STAR's rules name Jobindex among job banks that "via en robot 'høster' job fra Jobnet" | - |
| 24 | robots.txt quotes (`/api/`, `/jobsoegning*page=`, `*sort=`, `*jobage=`, `*archive=`, `/jobsoegning/*?*&`, `/job/*?`, `/annoncer/`, `/jobannonce/embed/`, `/iframe/`); plain `/jobsoegning?q=` and `/vis-job/` not disallowed; sitemap.gz named | CONFIRMED | GET `https://www.jobindex.dk/robots.txt` -> 200, text/plain, 4 218 bytes; all quoted lines present under "User-agent: *"; "sitemap: https://www.jobindex.dk/sitemap.gz"; six single `/vis-job/` adverts are disallowed by id; no rule matches `/jobsoegning.rss?q=` with one parameter; no Crawl-delay | - |
| 25 | The user terms contain no clause on automated reading, copying of adverts or reuse of the feed; Jobindex states no reuse terms for the feed | NOT DISPROVED | In today's `/betingelser` text: 0 occurrences of robot, crawl, scrap, kopier, RSS; "ophavsret" once (about employer evaluations). The business terms (archive copy of 2026-10-19) address employers: "Jobindex har den fuldstændige ophavsret, adkomst og alle andre rettigheder til sine produkter, herunder retten til personoplysninger og anden data" | - |
| 26 | Jobindex volume: not stated on the pages read | CORRECTED | Header of `/betingelser`: "35.000 job i dag" | About 35 000 jobs on 2026-11-28 |
| 27 | The feed for one narrow query returned 14 items; whether it pages was not tested | CONFIRMED | 14 items. The it-jobbank feed for "java" also returned exactly 14, which suggests a cap of 14 a feed; not tested further | - |
| 28 | Jobindex and Danske Medier appealed the 27 August 2024 ruling that cleared Google for Jobs; reuse is a legal risk | CORRECTED | Ritzau release of 25.9.2024 "Jobindex og Danske Medier anker dom i retssag mod Google" (200). Dansk Erhverv, "Opdateret 27.02.2025" (200): "Dommen blev den 24. september 2024 anket direkte til Højesteret. Jobindex og Danske Medier har dog efterfølgende trukket anken tilbage, da sagens parter i februar 2025 har indgået et forlig." | The appeal was withdrawn after a settlement in February 2025 |
| 29 | Ofir robots.txt, whole file: "User-agent: * Allow: /.well-known/ Disallow: /" | CONFIRMED | GET `https://www.ofir.dk/robots.txt` -> 200, text/plain, 47 bytes, those three lines | - |
| 30 | Ofir: publisher Ofir A/S, holds job adverts, free to browse, continuous | WRONG | Internet Archive copy of 2026-10-10 of `https://www.ofir.dk/`: status 410, title "Ofir.dk er lukket", body "Ofir.dk er lukket, besøg Jobindex i stedet". Jobindex's robots.txt also carries "Disallow: /jobsoegning*q=ofir". Live front page not requested (robots.txt) | Ofir.dk is closed and points to Jobindex (archive copy of 2026-10-10) |
| 31 | jobbank.dk robots.txt: "Host-load: 2", "Allow: /job/", disallows /job-arkiv/, /ajax/, /link/, /redirect/, /profil/ | CONFIRMED | GET -> 200, text/plain, 626 bytes, "# robots.txt for jobbankerne"; also "User-agent: Scrapy / Crawl-delay: 5" | - |
| 32 | jobbank.dk: adverts at https://jobbank.dk/job/, web only, free to browse | UNVERIFIED | GET `https://jobbank.dk/job/` -> 500, 0 bytes; GET `https://jobbank.dk/` -> 500, 0 bytes | - |
| 33 | it-jobbank.dk's robots.txt mirrors Jobindex's | CONFIRMED | GET -> 200, text/plain, 1 889 bytes; same `/api/` and `/jobsoegning*` rules; "sitemap: https://www.it-jobbank.dk/sitemap.gz" | - |
| 34 | it-jobbank.dk is published by Jobindex A/S | UNVERIFIED | Terms (GET `https://www.it-jobbank.dk/betingelser` -> 200, 118 693 bytes, "Betingelser og privatlivspolitik (Gældende fra 15. marts 2023)"): "Den dataansvarlige er: Computerworld it-jobbank Carl Jacobsens Vej 29-31 2500 Valby ... CVR: 26533880" | Same address and software as Jobindex; the company name is not on the page |
| 35 | Whether it-jobbank.dk offers the same RSS was not tested | CORRECTED | GET `https://www.it-jobbank.dk/jobsoegning.rss?q=java` -> 200, application/rss+xml, 36 845 bytes, 14 items, `<ttl>1440</ttl>`, channel "Computerworld it-jobbank - Ledige job indeholdende ordet java" | It does |
| 36 | Statistics Denmark: API without key, tables LSK11-LSK15, LS01, LS02, CC BY 4.0 | UNVERIFIED | Not requested: statistics. The hub search answer lists dst-lsk11 to dst-lsk15, dst-ls01, dst-ls02 with CC BY 4.0 | - |
| 37 | EURES: "Annoncer på Jobnet kan desuden blive vist på Workindenmark.dk og EURES (Den europæiske portal for jobmobility)."; whether all or only marked ones is not stated | CORRECTED | The sentence is on STAR's page (claim 9). STAR's rules PDF (GET `https://star.dk/media/uovn5mx3/2025_04_22_regler-for-kvalitetssikring-af-annoncer-paa-jobnet-og-virksomhedernes-brug-af-cv-banken.pdf` -> 200, application/pdf, 1 088 266 bytes, 24 pages): "Virksomheden kan ved den enkelte annonceoprettelse vælge, om annoncen også skal vises på www.workindenmark.dk samt på EURES, den Europæisk Portal For Jobmobilitet."; such an advert "skal som hovedregel skrives på engelsk" | Only the adverts the employer marks go to Workindenmark and EURES |
| 38 | https://www.workindenmark.dk/robots.txt answers 404 | CONFIRMED | GET -> 404, 0 bytes | - |
| 39 | Jobindex `/api/` and paged or filtered search URLs are disallowed by robots.txt | CONFIRMED | Claim 24 | - |
| 40 | Third-party scrapers of jobnet.dk and jobindex.dk are sold on apify.com | CONFIRMED | Today's search results: `apify.com/studio-amba/jobnet-scraper`, `apify.com/blackfalcondata/jobnet-scraper`, `apify.com/parsebird/jobindex-dk-scraper` and others (not opened) | - |
| 41 | A central portal for state, municipal and regional vacancies with a feed: none found | NOT DISPROVED | `https://www.job-i-staten.dk/` (named in older state documents as the state's job portal) -> 302 to `https://job.jobnet.dk/CV/frontpage`, which leads to Jobnet's login. The state portal's address now ends in Jobnet | - |

## For a personal job search and applications

| Source | Job-seeker use | Automated reading | Private copy | How to apply | Basis (quoted clause, URL) |
|---|---|---|---|---|---|
| Jobnet (jobnet.dk) | not stated - no job-seeker terms found; the search page opens without login | not stated - no robots.txt (307 to login), no terms for readers. STAR's terms for employers describe robots as normal practice: "Job på Jobnet kan også blive vist i andre jobbanker ... Det sker ved, at andre jobbanker via en robot 'høster' job fra Jobnet - ligesom Jobnet høster job fra virksomheders hjemmesider." A statement to employers, not a permission to readers | not stated | not stated on anything read; the employer sets it when posting ("Hvordan vil du modtage ansøgninger?" is one of the advert's fields) | https://jobnet.dk/robots.txt ; https://star.dk/media/uovn5mx3/2025_04_22_regler-for-kvalitetssikring-af-annoncer-paa-jobnet-og-virksomhedernes-brug-af-cv-banken.pdf (bilag 1) |
| JobannonceService (STAR) | forbidden in effect - not offered to a private person: "Målgruppen er virksomheder og organisationer"; the request needs "firmanavn, CVR-nummer"; and "vil der ikke blive indgået nye tilslutningsaftaler" for now | limited - an API client is the intended use, but only under a signed connection agreement, with a function certificate and a whitelisted IP address | not stated - set in the connection agreement (not seen) | not stated | https://star.dk/digital-service/saadan-arbejder-vi-med-it-i-styrelsen/oversigt-over-digitale-platforme-for-eksterne-brugere/styrelsen-for-arbejdsmarked-og-rekrutterings-webservices-og-wiki/webservice-til-import-og-eksport-af-jobannoncer ; https://starwiki.atlassian.net/wiki/spaces/FYS/pages/3926655785 |
| Jobindex (site and RSS feed) | allowed - the terms are written for job seekers ("Denne politik beskriver, hvordan Jobindex behandler dine personoplysninger, når du bruger vores tjenester") | not stated in the terms (no clause; 0 mentions of robot, crawl, RSS). robots.txt: limited - "Disallow: /api/", "Disallow: /jobsoegning*page=", "*sort=", "*jobage=", "*archive=", "Disallow: /job/*?"; the plain search, `/vis-job/` pages and the one-parameter RSS address are not disallowed; no Crawl-delay; agents 008, sogou spider and CariBot are banned outright. These are path rules for all bots, whatever the purpose | not stated for readers. For employers the business terms claim "den fuldstændige ophavsret ... og alle andre rettigheder til sine produkter" (archive copy of 2026-10-19) - a rights claim, not a clause on private copies | "Ansøg" in the advert: "Dine ansøgningsoplysninger håndteres enten i virksomhedens eget ansøgningssystem eller i Jobindex' ansøgningssystem." | https://www.jobindex.dk/betingelser ; https://www.jobindex.dk/robots.txt ; https://www.jobindex.dk/jobsoegning.rss?q=landinspekt%C3%B8r |
| it-jobbank.dk (site and RSS feed) | allowed - terms written for job seekers' profiles | not stated in the terms. robots.txt: limited, the same path rules as Jobindex ("Disallow: /api/", paged and filtered `/jobsoegning` addresses) | not stated | not stated on the terms page (the site has profile-based applications: menu "Ansøgninger") | https://www.it-jobbank.dk/betingelser ("Gældende fra 15. marts 2023") ; https://www.it-jobbank.dk/robots.txt |
| Ofir | not stated - site closed per the archive copy ("Ofir.dk er lukket, besøg Jobindex i stedet") | forbidden - a ban on all bots whatever the purpose: "User-agent: * / Allow: /.well-known/ / Disallow: /" | not stated | not applicable | https://www.ofir.dk/robots.txt ; https://web.archive.org/web/20261010060140id_/https://www.ofir.dk/ |
| Jobbank.dk | not stated - pages answered 500 | limited by robots.txt: "Allow: /job/", "Host-load: 2", disallows for /job-arkiv/, /ajax/, /link/, /redirect/, /profil/; "User-agent: Scrapy / Crawl-delay: 5". Terms not read | not stated | not stated | https://jobbank.dk/robots.txt |
| Workindenmark (job search at workindenmark.jobnet.dk) | allowed - "Workindenmark assists highly qualified and skilled professionals seeking employment in Denmark" | not stated - no robots.txt (404); the site links a privacy policy, a cookie policy and an accessibility statement, no terms of use | not stated | not stated (the job search host was not requested) | https://www.workindenmark.dk/about-workindenmark-eures ; https://www.workindenmark.dk/robots.txt |
| STAR's count of vacancies on Jobnet; Statistics Denmark's tables | not stated - counts only, no adverts: of no use for this purpose | not stated - not read | allowed - CC BY 4.0 per the catalogue | not applicable | data.europa.eu hub search answer (ids `https-data-gov-dk-dataset-y25i07`, `dst-lsk11` ...) |

## Found beyond the research

- STAR has stopped making new connection agreements for its web services (page updated 24-11-2026, four days
  before this check). The route is closed to newcomers until STAR finishes reviewing its procedures.
- STAR's wiki documents the service openly: roles (publish, fetch published adverts, fetch data for statistics),
  REST, function certificates, test and production environments, version 1 and version 2 welcome pages
  (`.../pages/4023386657`, `.../pages/4324458548`, not requested).
- STAR's rules for adverts on Jobnet (PDF of 2025-04-22) hold the employer terms and three facts the research
  lacked: other job banks harvest Jobnet by robot; the employer chooses per advert whether it goes to
  Workindenmark and EURES; "Annoncer slettes automatisk fra Jobnet 12 måneder efter annoncens udløb."
- Ofir.dk is closed (archive copy of 2026-10-10, HTTP 410, pointing to Jobindex).
- it-jobbank.dk has the same RSS feed as Jobindex (`/jobsoegning.rss?q=`), 14 items a feed.
- `www.job-i-staten.dk` redirects to Jobnet (`https://job.jobnet.dk/CV/frontpage`), so the state's own job
  portal is no longer a separate public site.
- Workindenmark's job search lives on a Jobnet host, `https://workindenmark.jobnet.dk/` (linked from its front
  page; not requested). Workindenmark describes itself as "part of the European Employment Services (EURES)".
- Jobindex's business terms let Jobindex pass adverts on: "Jobindex er berettiget, men ikke forpligtet til at
  publicere annoncer i andre medier eller at distribuere annoncer til tredjeparter" (archive copy of 2026-10-19).
- Still unchecked, as in the research: StepStone.dk, Jobfinder, Indeed and LinkedIn in Denmark.

## Check of the added sections, 2026-12-12

The research file's sections "Through the employers" and "Paid products" (added 2026-11-28 in a later pass)
checked claim by claim. Client: curl 8.14.1 with its default User-Agent, one capped GET or HEAD per URL, one at a
time, no account, key or login; web search for leads and for trying to disprove the negative claims. At most three
requests to any vendor or job-board host (Jobindex: one); none to an employer's board or a vendor's data endpoint.
Every request is in `evidence/request-logs/nordics-baltics-addon-check.tsv`. Counts of this section: see the line
after the claims table.

### Corrections and unverified claims of the added sections (apply these first)

- CORRECTED: the order the research read, BEK nr. 2086 of 10 December 2020, is no longer in force. It was repealed
  by BEK nr. 1243 of 29 August 2022 "om Det Centrale Virksomhedsregister og data.virk.dk (CVR-bekendtgørelsen)"
  (§ 19, stk. 2: "Bekendtgørelse nr. 2086 af 10. december 2020 ... ophæves"; in force 4 September 2022), amended by
  BEK nr. 1287 of 9 November 2023 (a footnote only) and BEK nr. 988 of 30 June 2025 (in force 1 September 2025:
  beneficial owners no longer available; § 16, stk. 1 now refers to "§§ 18-18 d og § 22, stk. 3"). The quoted
  §§ 12, 13, 15(3), 16 and 17 read the same in the 2022 order; § 17's ban on crawling is unchanged.
- CORRECTED: DanskCVR's "1 kr per extra 1,000 calls" is not on the page today: "What happens if I hit the quota? The
  API returns 429 quota_exceeded for the rest of the month and we email you. You are never billed for more than
  your plan without asking".
- CORRECTED: DanskCVR's buyers are businesses, not "anyone": "We sell to businesses, so VAT is added at checkout and on
  the invoice." The seller is named: "© 2026 DanskCVRAPI · CVR 41892358", a reseller of CVR data ("Company data and
  filed annual reports from the Central Business Register (CVR) © Danish Business Authority, retrieved via CVR
  distribution and Datafordeleren").
- CORRECTED: the authority's fee page was "not opened" and dated 26 February 2026 by a search summary - it reads
  "Opdateret 17. november 2026"; copies of company documents "150 kr.", "Bekræftede udskrifter af visninger 120 kr.",
  "Registreringscertifikat 300 kr.", express delivery "450 kr.".
- UNVERIFIED: everything taken from Datafordeleren's page (`confluence.kds.dk`): REST per company and file extracts,
  REST ending 15 January 2027, the page's date, the "§19 erklæring". The host timed out twice (45 s each); the
  Internet Archive answered "Temporarily Offline".
- UNVERIFIED: IT-Branchen's "about 800 member companies" and The Hub's "about 11 273 Danish startups" - search
  summaries in the research; neither page requested.

### Claims of the added sections

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| A1 | Publisher Erhvervsstyrelsen, owner of CVR | CONFIRMED | GET `https://erhvervsstyrelsen.dk/hent-oplysninger-fra-cvr` -> 301 to `/det-centrale-virksomhedsregister-cvr` -> 200, 41 203 bytes ("Opdateret 24. august 2026"); data.europa.eu record: "CVR ejes af Erhvervsstyrelsen" | - |
| A2 | Datafordeleren is a second channel: REST per company (`.../CVR/HentCVRData/1/rest/hentVirksomhedMedCVRNummer`), file extracts; its page changed 18 June 2026; "Accept af §19 erklæring ... er påkrævet" | UNVERIFIED | `https://confluence.kds.dk/spaces/DML/pages/17139087/...` and `...viewpage.action?pageId=17139087` -> connection timed out twice; the Internet Archive's availability API -> 503 "Temporarily Offline". data.europa.eu lists the distribution "CVR på Datafordeleren, REST" with that page as access URL | - |
| A3 | Guide to system-to-system access, "Seneste opdatering 3. november 2025", contact cvrselvbetjening@erst.dk | CONFIRMED | GET `https://erhvervsstyrelsen.dk/kom-godt-igang-med-elasticSearch` -> 200, 81 298 bytes: both | - |
| A4 | The order on the register is BEK nr. 2086 of 10 December 2020 | CORRECTED | GET `https://www.retsinformation.dk/eli/lta/2022/1243/pdf` -> 200, 191 827 bytes: BEK nr. 1243 of 29 August 2022, § 19, stk. 2 repeals nr. 2086; in force 4 September 2022. Amendments read: `.../eli/lta/2023/1287/pdf` (200) and `.../eli/lta/2025/988/pdf` (200), both amending "bekendtgørelse nr. 1243 af 29. august 2022" | BEK nr. 1243 of 29 August 2022, as amended in 2023 and 2025 |
| A5 | System-to-system: Elasticsearch v.6.8.23 over REST, `http://distribution.virk.dk/cvr-permanent/virksomhed/_search`, with user id and password | CONFIRMED | Guide: "For tiden anvender vi Elasticsearch v.6.8.23"; `curl -XPOST -u 'BrugerId:Password' ... http://distribution.virk.dk/cvr-permanent/virksomhed/_search` | - |
| A6 | Single look-ups on cvr.dk (`datacvr.virk.dk`) | CONFIRMED | HEAD `https://cvr.dk/` and `https://www.cvr.dk/` -> 301 to `https://datacvr.virk.dk/`; the authority: data "offentliggøres bl.a. via CVR.dk" | - |
| A7 | § 12: "Enhver kan få adgang til følgende oplysninger om juridiske enheder": CVR number, legal form, start, end, name, address, participants, "Branche og eventuelle bibrancher", "Telefonnummer", "Telefaxnummer", "E-mailadresse", "Antal ansatte, hvis enheden har ansatte", P-numbers, bankruptcy, advertising protection; the same contact fields for production units | CONFIRMED | Same list in § 12, stk. 1 and 2 of the 2022 order (and of the 2020 order, GET `.../eli/lta/2020/2086/pdf` -> 200, 179 789 bytes) | In the order in force, BEK nr. 1243/2022 |
| A8 | The index has a `sammensatStatus` field | CONFIRMED | Guide: `Vrvirksomhed.virksomhedMetadata.sammensatStatus` | - |
| A9 | Number of employees, monthly (§ 13) | CONFIRMED | § 13 of both orders: "Oplysningerne om antallet af ansatte og antal årsværk ... er opgjort månedsvis" | - |
| A10 | No website in the order's lists or on the pages read | CONFIRMED | No "hjemmeside", "webadresse" or "internetadresse" in the 2022 order; the authority's page lists "Evt. kontaktoplysninger" | - |
| A11 | A full local copy is foreseen ("Lokal kopi af virksomhedsdata (Scroll søgning)") | CONFIRMED | Guide, section 4 with that title | - |
| A12 | Credentials: "Når du har fået adgang til CVR data (dvs. du har fået udleveret dit brugerId og password)"; § 15(3): "tildeles den enkelte bruger en personlig, fortrolig adgangskode" | CONFIRMED | Both in the guide and in § 15, stk. 3 of the 2022 order | - |
| A13 | How to ask for access could not be read: `datacvr.virk.dk` 403 challenge; `data.virk.dk` certificate expired | CONFIRMED | GET `https://datacvr.virk.dk/artikel/indgange-til-cvr` -> 403, "Just a moment..."; GET `https://data.virk.dk/datakatalog/erhvervsstyrelsen/system-til-system-adgang-til-cvr-data` -> connection timed out (no TLS error this time). Still unreadable; both hosts dropped | - |
| A14 | Cost free: § 17 "I Det Centrale Virksomhedsregister er der adgang til gratis at foretage enkeltopslag"; a search summary says the e-Justice page lists "System-til-system adgang" among the free services | CONFIRMED | § 17 of the 2022 order; GET `https://e-justice.europa.eu/topics/registers-business-insolvency-land/business-registers-eu-countries/dk_da` -> 200 ("Sidste opdatering: 17/12/2019"): under "Er adgang til det danske virksomhedsregister gratis?": "System-til-system adgang og CVR-webservice" | - |
| A15 | data.europa.eu (catalogue "datavejviser") gives both distributions CC BY 4.0 | CONFIRMED | Hub search, country dk, category companies: "CVR på Datafordeleren, REST" and "CVR på ERST Distribution", licence `CC_BY_4_0` | - |
| A16 | § 16: "Enhver, der har fået adgang til oplysninger i Det Centrale Virksomhedsregister, kan anvende og videregive oplysningerne"; advertising-protected units' data "ikke må benyttes af private juridiske enheder med henblik på direkte markedsføring" | CONFIRMED | § 16, stk. 1-3 of the 2022 order; stk. 1's reference changed by BEK 988/2025 to "§§ 18-18 d og § 22, stk. 3" | - |
| A17 | § 17: "Opslag kan alene ske for én enhed ad gangen. Det er ikke tilladt at crawle digitale offentliggørelser i Det Centrale Virksomhedsregister eller anvende andre metoder til automatisk indeksering og opslag." | CONFIRMED | Word for word in § 17, stk. 1 of BEK nr. 1243 of 29 August 2022 (and of the repealed 2020 order); neither amendment touches § 17 | - |
| A18 | High-value dataset: "Det Centrale Virksomhedsregister (CVR)", publisher Erhvervsstyrelsen, modified 2026-11-26, category "Companies and company ownership", Regulation (EU) 2023/138, two distributions, no bulk file; "Regnskabsdata" CC0 | CONFIRMED | Hub search, country dk, category `c_a9135398`: 2 records; CVR record modified now 2026-12-03, legislation `reg_impl/2023/138`, two distributions (XML); "Regnskabsdata" with distributions "CVR Register - PDF" and "CVR - XBRL", licence CC0 | - |
| A19 | Volume: a reseller counts "874,000+ active companies" | CONFIRMED | DanskCVR price page: "Fuzzy live search across 874,000+ active companies" | - |
| A20 | Update cycle "continuous" per the catalogue record | CONFIRMED | `accrual_periodicity`: CONT, "continuous" | - |
| A21 | Beneficial-owner data left public access on 1 September 2025 (search summary) | CONFIRMED | BEK nr. 988 of 30 June 2025, § 1 nr. 3 and 5: "Oplysninger om reelle ejere er ikke tilgængelige, medmindre andet følger af lov om Det Centrale Virksomhedsregister eller regler udsted i medfør heraf."; § 2: in force 1 September 2025 | - |
| A22 | The guide warns that a badly made query can get a user blocked: "kan du komme ud for, at vi midlertidigt bliver nødt til at spærre for din adgang" | CONFIRMED | Guide, word for word; also "Vi forbeholder os retten til at spærre adgangen til Elasticsearch løsningen, hvis man ikke følger retningslinjerne." | - |
| A23 | HR-ON Recruit: JSON feed with a key ("To access the feed, you need to have a key created in our system"), `https://recruit.hr-on.com/api/jobs/KEY` and `.../KEY/JOBID`; fields locale, locationwork, applybefore, title, shortdescription, description, contacts, applyform; standard set-up is a script; a separate API needs a client id and secret; Danish examples | CONFIRMED | GET `https://help.hr-on.com/en/articles/15170-hron-recruit-technical-implementation-guide` -> 200, 275 168 bytes: all quoted; "da_DK", "Odense C", `https://recruit.hr-on.com/frame-api/customers/virksomhedsnavnjs`; "create a Client ID and secret" | - |
| A24 | Emply: no documentation of a public feed found by one search | NOT DISPROVED | One web search for Emply's job feed documentation returned other vendors only | - |
| A25 | Jobnet harvests jobs from companies' websites; JobannonceService closed to new users | CONFIRMED | This file's claims 4 and 11 | - |
| A26 | CVR has no website field; the registered e-mail address gives a domain | CONFIRMED | A7, A10 | - |
| A27 | IT-Branchen's member page has an A-Ø index and links to members' own websites: 669 distinct outside hosts | CONFIRMED | GET `https://itb.dk/medlemmer/` -> 200, 937 926 bytes: index "#", "A" ... "Ø"; 653 distinct outside hosts today (the page is 20 906 bytes smaller than on 2026-11-28) | - |
| A28 | IT-Branchen's "about" page speaks of about 800 member companies | UNVERIFIED | Search summary in the research; the page was not requested | - |
| A29 | No terms for the list on the page | CONFIRMED | No "vilkår", copyright or terms wording in the page; robots.txt still not requested | - |
| A30 | The Hub's directory holds about 11 273 Danish startups | UNVERIFIED | Search summary in the research; the directory was not requested | - |
| A31 | The Hub's robots.txt: "User-agent: * Disallow: /startups/joblistwidget/ Sitemap: https://thehub.io/sitemap.xml" | CONFIRMED | GET `https://thehub.io/robots.txt` -> 200, text/plain, 89 bytes: those lines | - |
| A32 | Jobindex's job ad archive: "we gather together all job ads in Denmark and run the country's largest job ad archive"; "The job ad archive is available to anyone and it currently contains three million job ads"; "Research – what type of employees has the company searched for before?"; "We therefore generally do not remove job ads from our job ad list or archive."; robot-scanned adverts included | CONFIRMED | GET `https://www.jobindex.dk/cms/annoncearkiv?lang=en` -> 200, 76 349 bytes: all quoted; "job ads retrieved from other external sites by our robot scanner" | - |
| A33 | No registration number, occupation or skills field described; years not stated; access by the site's search only; robots.txt disallows `/jobsoegning*archive=`; no licence, file or API | CONFIRMED | None of these on the page; robots.txt rule in this file's claim 24 | - |
| A34 | Jobindex gives "a copy of our job ad data" to Damvad Analytics, HBS Economics, the Ministry of Employment and Børsen | CONFIRMED | "Jobindex cooperates with Damvad Analytics, HBS Economics, the Ministry of Employment, and the daily newspaper Børsen, who we provide with a copy of our job ad data." | - |
| A35 | Jobnet keeps no archive: "Annoncer slettes automatisk fra Jobnet 12 måneder efter annoncens udløb" | CONFIRMED | This file's "Found beyond the research" (STAR's rules PDF) | - |
| A36 | No open dataset of past Danish adverts | NOT DISPROVED | This file's claim 1 (data.europa.eu "jobannoncer", country dk: 0) | - |
| A37 | DanskCVR: "Hobby 0 kr /mo" (1,000 calls), "Basis 99 kr /mo excl. VAT" (50,000), "Pro 299 kr /mo excl. VAT" (300,000), "Enterprise From 599 kr /mo excl. VAT" (2M+) | CONFIRMED | GET `https://danskcvrapi.dk/en/pricing` -> 200, 473 333 bytes: the four prices and the quotas 1,000 / 50,000 / 300,000 / 2M+ | - |
| A38 | Beyond the quota "1 kr" per extra 1,000 calls | CORRECTED | Not on the page. "The API returns 429 quota_exceeded for the rest of the month and we email you. You are never billed for more than your plan without asking" | No overage price; the API stops at the quota |
| A39 | Who can buy: anyone, by sign-up; "No card required to get started, no binding period" | CORRECTED | "No card required to get started, no binding period" is there; also "We sell to businesses, so VAT is added at checkout and on the invoice." | Sold to businesses; sign-up without a card |
| A40 | "Core data & contact: Name, address, status, industry, phone, email, website"; "40+ filters: city, industry, status, founding date"; batch look-up | CONFIRMED | All on the page | - |
| A41 | The company behind DanskCVR was not read | CORRECTED | Footer: "© 2026 DanskCVRAPI · CVR 41892358"; data sources: CVR via "CVR distribution and Datafordeleren" | Sold by DanskCVRAPI (CVR 41892358), a third party reselling CVR data |
| A42 | Copy of Jobindex's job ad data: not published as a product; by agreement | CONFIRMED | A34; no price or offer on the page | - |
| A43 | The authority's fee page not opened; a search summary dates it 26 February 2026 and prices document copies at 150 kr. | CORRECTED | GET `https://erhvervsstyrelsen.dk/gebyrer-og-takster` -> 200, 89 478 bytes: "Opdateret 17. november 2026"; "Kopier af virksomhedsdokumenter" ... "150 kr." | Updated 17 November 2026; copies of company documents 150 kr. |
| A44 | STAR sells no feed; JobannonceService is free and closed to new agreements | CONFIRMED | This file's claims 11 and 14 | - |
| A45 | Jobindex publishes no data, feed or API product for reading adverts | NOT DISPROVED | The archive page offers none; the main check found the business terms addressed to employers (claim 25) | - |
| A46 | Contradiction: the order lists telephone, fax and e-mail but no website, while the reseller advertises "phone, email, website" | CONFIRMED | A10 and A40; the reseller names CVR as its source, so the origin of its website field is still not established | - |
| A47 | Third-party scrapers of jobnet.dk and jobindex.dk are sold on apify.com | CONFIRMED | This file's claim 40 | - |

Counts of this section: 36 confirmed, 5 corrected, 0 wrong, 3 unverified, 3 not disproved.

### For a personal job search and applications (sources of the added sections)

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| CVR web look-ups (cvr.dk, `datacvr.virk.dk`) | no | A ban on automated look-ups: "Opslag kan alene ske for én enhed ad gangen. Det er ikke tilladt at crawle digitale offentliggørelser i Det Centrale Virksomhedsregister eller anvende andre metoder til automatisk indeksering og opslag." (BEK nr. 1243 af 29/08/2022, § 17) |
| CVR system-to-system access (Elasticsearch, `distribution.virk.dk`) | no | Credentials handed out by the authority: "Når du har fået adgang til CVR data (dvs. du har fået udleveret dit brugerId og password)"; free and CC BY 4.0 once granted, but how to apply could not be read |
| CVR on Datafordeleren | unclear | Its page could not be read today (timeouts) |
| HR-ON Recruit employers' feeds | no | Key needed: "To access the feed, you need to have a key created in our system" |
| IT-Branchen member list | unclear | No terms on the page; robots.txt not read |
| The Hub directory | unclear | Terms not read; robots.txt closes only `/startups/joblistwidget/` |
| Jobindex job ad archive | no | For a program: robots.txt closes the archive's search addresses to every agent - "Disallow: /jobsoegning*archive=" under "User-agent: *" (this file's claim 24). For a person it is "available to anyone" through the site's search; no file or API |
| DanskCVR API | no | Paid above 1,000 look-ups a month: "Basis 99 kr /mo excl. VAT" and up; sold to businesses |
| Copy of Jobindex's job ad data | no | Partners only: given to four named partners |

### Found beyond the research (added sections)

- The register order in force is BEK nr. 1243 of 29 August 2022 ("CVR-bekendtgørelsen"), amended in 2023 and 2025;
  its § 17 repeats the 2020 ban on crawling word for word, and BEK 988/2025 made beneficial owners unavailable from
  1 September 2025.
- `datacvr.virk.dk/robots.txt` (200, 2 590 bytes) gives every agent "Crawl-delay: 10" and disallows, among others,
  `/visninger/`, `/offentliggorelse/`, `/produkter/` and `/search/`; company pages are not disallowed. The ban on
  crawling the register's publications is in the order, not in robots.txt.
- Jobindex says it "is the controller of all of the job ads on our websites and in our job ad archive" and that the
  archive "is a so-called publicly accessible information database" under the Mass Media Information Databases Act.
- Other fees on the authority's page: "Bekræftede udskrifter af visninger 120 kr.", "Registreringscertifikat 300 kr.",
  "Navneændringscertifikat 500 kr.", express delivery "450 kr.".
