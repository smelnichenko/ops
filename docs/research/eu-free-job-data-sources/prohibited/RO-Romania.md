# Romania (RO) - explicitly prohibited sources

Status: first pass - not yet independently checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| bestjobs.eu, www.bestjobs.eu | BestJobs (BestJobs Recrutare S.A.) | unauthorised collection of data (scraping); automated collection or transfer of data other than through the board's own official integrations (API / Webhooks), within the credits held; reproduction or distribution of the platform's databases without consent | 3: "Strict interzise: Frauda, hărțuirea, discriminarea, informațiile false, colectarea neautorizată de date (scraping), testarea vulnerabilităților sistemului, hacking-ul și transmiterea de malware. Prin excepție, colectarea sau transferul automat de date este permis exclusiv utilizatorilor (persoane fizice sau juridice) prin intermediul integrărilor tehnice oficiale (API / Webhooks) puse la dispoziție de BestJobs, cu respectarea limitei creditelor deținute" | https://www.bestjobs.eu/legal/terms | terms |
| data.gov.ro | data.gov.ro (national open data portal; holds the trade register's company files) | for every agent: the catalogue API /api/, /revision/, /dataset/rate/ and dataset history; dataset pages, search pages and files stay open, with Crawl-Delay: 10 | "User-agent: *" / "Disallow: /dataset/rate/" / "Disallow: /revision/" / "Disallow: /dataset/*/history" / "Disallow: /api/" / "Crawl-Delay: 10" | https://data.gov.ro/robots.txt | robots.txt-partial |
| www.ejobs.ro | eJobs | for every agent: list pages beyond the tenth (*/pagina, with pagina2 to pagina10 allowed), lists sorted (*/sort-publish, */sort-geo) or filtered by work model (workModels=OFFICE, workModels=HYBRID), /oauth/; advert pages and the first ten pages of a list stay open | "User-agent: *" / "Allow: */pagina10$" / "Disallow: */pagina" / "Disallow: */sort-publish" / "Disallow: */sort-geo" / "Disallow: *workModels=OFFICE*" / "Disallow: *workModels=HYBRID*" | https://www.ejobs.ro/robots.txt | robots.txt-partial |
| www.olx.ro | OLX Romania (classifieds with a jobs category) | for every agent: /api/, */rss/, */ajax/, keyword searches (/*?q=, /*&q=), */i2/* and account, payment and contact addresses; category and advert pages stay open | "User-agent: *" / "Disallow: */ajax/" / "Disallow: /api/" / "Disallow: */rss/" / "Disallow: /*?q=" / "Disallow: /*&q=" / "Allow: /" | https://www.olx.ro/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- BestJobs' robots.txt admits every agent ("User-agent: * Disallow:"); its terms are the stricter text. The
  terms were read whole, in Romanian.
- eJobs' and OLX's terms were not read (eJobs answered 403 to a page request; OLX's terms were not located), so
  their rows rest on robots.txt alone and say nothing about what the terms add.
- Rules that name particular agents only, not rows: BestJobs sets "Disallow: /" for SEO crawlers (MJ12bot,
  AhrefsBot, SemrushBot, Yandex, PetalBot and others). termene.ro names ClaudeBot, PerplexityBot, OAI-SearchBot,
  ChatGPT-User and Google-Extended with "Allow: /".
- Left out on purpose: the employment agency (www.anofm.ro, mediere.anofm.ro) - no answer at all, no clause
  read. posturi.gov.ro - pages open, robots.txt closes only the administration folder, terms on another host not
  read. The trade register's own site (www.onrc.ro) - a firewall page "Request Rejected", a technical refusal;
  its files on data.gov.ro are open data. arhivaposturi.gov.ro, termene.ro, listafirme.ro - HTTP 403, technical
  refusals (termene.ro's robots.txt closes "/abonamente", its subscriptions page, and internal folders;
  listafirme.ro's closes "/api/" and "/frontdesk/": company directories, not vacancy sources).
- Indeed and LinkedIn are the same in every country and go in the EU-wide file.
