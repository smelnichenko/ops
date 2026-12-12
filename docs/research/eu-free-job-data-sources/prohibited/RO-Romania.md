# Romania (RO) - explicitly prohibited sources

Status: checked - the four first-pass rows confirmed by the Romania check of 2026-12-12 (check/RO-Romania.md, claims 24, 27-28, 35, 38), each clause re-read that day
Date: 2026-12-12

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| bestjobs.eu, www.bestjobs.eu | BestJobs (BestJobs Recrutare S.A.) | unauthorised collection of data (scraping); automated collection or transfer of data other than through the board's own official integrations (API / Webhooks), within the credits held; reproduction or distribution of the platform's databases without consent | 3: "Strict interzise: Frauda, hărțuirea, discriminarea, informațiile false, colectarea neautorizată de date (scraping), testarea vulnerabilităților sistemului, hacking-ul și transmiterea de malware. Prin excepție, colectarea sau transferul automat de date este permis exclusiv utilizatorilor (persoane fizice sau juridice) prin intermediul integrărilor tehnice oficiale (API / Webhooks) puse la dispoziție de BestJobs, cu respectarea limitei creditelor deținute și a [Acordului General DPA]." and 4: "Toate elementele platformei (mărci, design, baze de date, cod sursă) aparțin BestJobs. Reproducerea sau distribuirea lor fără acord este interzisă." | https://www.bestjobs.eu/legal/terms | terms |
| data.gov.ro | data.gov.ro (national open data portal; holds the trade register's company files) | for every agent: the catalogue API /api/, /revision/, /dataset/rate/ and dataset history; dataset pages, search pages and files stay open, with Crawl-Delay: 10 | "User-agent: *" / "Disallow: /dataset/rate/" / "Disallow: /revision/" / "Disallow: /dataset/*/history" / "Disallow: /api/" / "Crawl-Delay: 10" | https://data.gov.ro/robots.txt | robots.txt-partial |
| www.ejobs.ro | eJobs | for every agent: list pages beyond the tenth (*/pagina, with pagina2 to pagina10 allowed), lists sorted (*/sort-publish, */sort-geo) or filtered by work model (workModels=OFFICE, workModels=HYBRID), /oauth/ and a telemetry address, each also under /en; advert pages and the first ten pages of a list stay open | "User-agent: *" / "Allow: */pagina10$" / "Disallow: /oauth/" / "Disallow: */pagina" / "Disallow: */sort-publish" / "Disallow: */sort-geo" / "Disallow: /intake/v2/rum/events" / "Disallow: *workModels=OFFICE*" / "Disallow: *workModels=HYBRID*" | https://www.ejobs.ro/robots.txt | robots.txt-partial |
| www.olx.ro | OLX Romania (classifieds with a jobs category) | for every agent: /api/, */rss/, */ajax/, keyword searches (/*?q=, /*&q=), */i2/*, /searchform/, /adprint/ and account, payment, contact and admin addresses; category and advert pages stay open | "User-agent: *" / "Disallow: */ajax/" / "Disallow: /api/" / "Disallow: */rss/" / "Disallow: /searchform/" / "Disallow: */i2/*" / "Disallow: /*?q=" / "Disallow: /*&q=" / "Allow: /" | https://www.olx.ro/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- BestJobs' robots.txt admits every agent ("User-agent: *" / "Disallow:"); its terms are the stricter text. The
  terms page carries no date. The "official technical integrations" the clause allows are documented at
  https://www.bestjobs.eu/api/doc/public : an API for a hiring account's own adverts and applicants, paid in
  credits, with no search for job seekers - so the exception opens no reading route for a job search.
- eJobs' and OLX's terms were not read today: eJobs answered 403 (Cloudflare) again; OLX's terms
  (https://ajutor.olx.ro/olxhelpro/s/article/condi%C8%9Bii-de-utilizare-V31) are served by script and showed no
  text to a plain client. Their rows rest on robots.txt alone and say nothing about what the terms add.
  ajutor.olx.ro's own robots.txt admits every agent.
- data.gov.ro's row matters for the trade register's files (bulk CSV under CC BY 4.0): dataset pages and the
  download addresses are not closed; the portal asks ten seconds between requests.
- Rules that name particular agents only, not rows: BestJobs sets "Disallow: /" for SEO crawlers (MJ12bot,
  AhrefsBot, SemrushBot, Yandex, PetalBot and others) and closes salary and benefits pages to Googlebot.
  termene.ro names ClaudeBot, PerplexityBot, OAI-SearchBot, ChatGPT-User and Google-Extended with "Allow: /".
  listafirme.ro sets "Disallow: /" for about forty named SEO and data crawlers.
- Left out on purpose: the employment agency (www.anofm.ro, mediere.anofm.ro) - no answer at all, no clause
  read. posturi.gov.ro - pages open, robots.txt closes only "/wp-admin/"; its terms (oc.gov.ro) answered "Access
  denied!", no clause read. arhivaposturi.gov.ro - 403. The trade register's own site (www.onrc.ro) - a
  maintenance page today, no clause read. termene.ro and listafirme.ro - product pages 403 (challenge);
  termene.ro's robots.txt closes "/abonamente" and internal folders, listafirme.ro's closes "/inc/",
  "/frontdesk/", "/api/" and "/cdn-cgi/" - company directories, not vacancy sources, and those addresses hold no
  vacancies. OLX's Developer Hub - an API for partners who post adverts: closed to readers, not prohibited.
- Indeed and LinkedIn are the same in every country and go in the EU-wide file.
