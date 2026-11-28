# Croatia (HR) - explicitly prohibited sources

Status: first pass - not yet independently checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| www.hzz.hr | Hrvatski zavod za zapošljavanje (Croatian Employment Service) - general terms of its website | partial or complete reproduction of the content without prior written permission (press use excepted); commercial use of the data or passing it to third parties without written permission | "Djelomična ili potpuna reprodukcija sadržaja, bez prethodnog pisanog dopuštenja Zavoda, strogo je zabranjena, isključujući reprodukciju izvršenu u skladu s potrebama tiska." and "Bilo koji podaci ili dijelovi bilo kojih podataka dostupni na ovoj stranici ne smiju se koristiti u komercijalne svrhe niti distribuirati trećim osobama bez prethodnog pisanog dopuštenja Zavoda." | https://www.hzz.hr/uvjeti-koristenja/ | terms |
| www.posao.hr | Posao.hr | for every agent: the addresses below /poslovi/ other than the paged list (the filtered lists), and /affiliate/, /prijava/, /zivotopis/; advert pages (/oglasi/) and the RSS feeds stay open | "User-agent: *" / "Disallow: /poslovi/*/" / "Allow: /poslovi/stranica/*" | https://www.posao.hr/robots.txt | robots.txt-partial |
| www.njuskalo.hr | Njuškalo (classifieds with a jobs section) | for every agent: /search, /brza-pretraga (quick search), /hitro-iskanje, addresses with ctl=browse_ads, /papi/, contact and report addresses; category and advert pages stay open to agents not named | "User-agent: *" / "Disallow: /search" / "Disallow: /brza-pretraga" / "Disallow: /*ctl=browse_ads" / "Disallow: /papi/" | https://www.njuskalo.hr/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- The HZZ row is its general terms, which speak of "stranice www.hzz.hr" and have no clause on robots. The
  vacancies are on another host, burzarada.hzz.hr, whose own pages and terms were not read; HZZ itself lists the
  RSS feeds of that host as its datasets on the national open data portal, with no licence stated. Reading the
  feeds for one's own job search is not what the reproduction clause is aimed at, but the clause is quoted here
  because it forbids copying in so many words.
- Rules that name particular agents only, not rows: Njuškalo adds "Disallow: /*-oglas-" (advert pages) for
  GPTBot, ClaudeBot, anthropic-ai, Claude-Web, CCBot, Google-Extended and others, and "Disallow: /" for Diffbot,
  Webzio-Extended, Omgilibot, ImagesiftBot and Timpibot. MojPosao sets "Disallow: /" for Amazonbot only.
- Left out on purpose: MojPosao (Alma Career Croatia) - its terms let a job seeker read adverts and employers'
  data free of charge; the ban on "automatskih aplikacija" binds employers and the CV database; the clause
  "Korištenje podataka u bilo koje druge svrhe (kopiranje, prijepis, distribuiranje itd.) [...] je strogo
  zabranjeno" forbids uses other than those the terms provide for, and robots are not mentioned; its robots.txt
  closes only addresses with tracking parameters. The court register's API - free under the Open Licence after
  registration: not prohibited. CompanyWall - its robots.txt closes search, export and some internal addresses
  ("/Home/Search*", "/Home/Company*", "/Home/ExportCsv*") and admits the rest; a paid directory, not a vacancy
  source. Fina - two timeouts, a technical failure.
- Indeed and LinkedIn are the same in every country and go in the EU-wide file.
