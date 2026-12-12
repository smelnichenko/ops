# Croatia (HR) - explicitly prohibited sources

Status: checked - every row read again by the Croatia check on 2026-12-12 (check/HR-Croatia.md); the HZZ row narrowed to its reproduction clause, the CompanyWall row added
Date: 2026-12-12

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| www.hzz.hr | Hrvatski zavod za zapošljavanje (Croatian Employment Service) - general terms of its website | partial or complete reproduction of the site's content without prior written permission (reproduction for the press excepted) | "Djelomična ili potpuna reprodukcija sadržaja, bez prethodnog pisanog dopuštenja Zavoda, strogo je zabranjena, isključujući reprodukciju izvršenu u skladu s potrebama tiska." | https://www.hzz.hr/uvjeti-koristenja/ | terms |
| www.posao.hr | Posao.hr (Oglasnik group) | for every agent: the addresses below /poslovi/ other than the paged list /poslovi/stranica/ (the filtered lists), and /affiliate/, /prijava/, /zivotopis/; advert pages (/oglasi/), the RSS feeds (/rss/) and the rest of the site stay open | "User-agent: *" / "Disallow: /affiliate/" / "Disallow: /prijava/" / "Disallow: /zivotopis/" / "Disallow: /poslovi/*/" / "Allow: /poslovi/stranica/*" | https://www.posao.hr/robots.txt | robots.txt-partial |
| www.njuskalo.hr | Njuškalo (classifieds with a jobs section) | for every agent: /search, /brza-pretraga (quick search), /hitro-iskanje, addresses with ctl=browse_ads, ctl=show_saved_ads, ctl=compare_ads, ctl=contact, ctl=seller_contact or ctl=report_ad, /papi/, /contact-us, /report-ad/, image sizes and internal addresses; category and advert pages stay open to agents not named | "User-agent: *" / "Disallow: /*ctl=browse_ads" / "Disallow: /papi/" / "Disallow: /search" / "Disallow: /hitro-iskanje" / "Disallow: /brza-pretraga" | https://www.njuskalo.hr/robots.txt | robots.txt-partial |
| www.companywall.hr | CompanyWall Business (CompanyWall d.o.o.; company directory, paid lists) | automated, robotic, scripted, mass or systematic downloading of data, including scraping, crawling, indexing or any form of mass extraction, without prior written consent | "b. Strogo zabranjene aktivnosti" / "Korisniku je izričito zabranjeno [...] a osobito: [...] Automatizirano, robotski, skriptirano, masovno ili sustavno preuzimati podatke, uključujući scraping, crawling, indeksiranje ili bilo koji oblik masovnog izvlačenja informacija bez prethodne pisane suglasnosti CompanyWalla." | https://www.companywall.hr/uvjeti-koristenja | terms |

Notes for the reader of this file (not rows):
- HZZ: the row now carries only the reproduction clause. The terms' other clause, "Bilo koji podaci ili dijelovi
  bilo kojih podataka dostupni na ovoj stranici ne smiju se koristiti u komercijalne svrhe niti distribuirati
  trećim osobama bez prethodnog pisanog dopuštenja Zavoda.", restricts commercial use and redistribution only and
  does not count by itself. The terms ("Zadnja izmjena: 1. prosinac 2020.") speak of "stranice www.hzz.hr" and
  say nothing on robots; the same page's footer reads "Sadržaji se mogu prenositi uz navođenje izvora" (contents
  may be passed on with the source named), which softens the ban. The vacancies are on another host,
  burzarada.hzz.hr (job exchange and RSS feeds), which timed out three times on 2026-12-12: no robots.txt or terms
  of its own were read there, so it has no row. HZZ lists those feeds as its datasets on data.gov.hr with no
  licence.
- CompanyWall's terms are dated "Posljednje ažurirano: 03.09.2026. godine" and govern "portala
  https://www.companywall.hr/". Its robots.txt also closes to every agent `/Home/Search*`, `/Home/Company*`,
  `/Home/ExportExcel*`, `/Home/ExportCsv*`, document downloads and the login pages, and admits the rest; the
  terms are the stricter text. It is a company directory for the employer route, not a vacancy source.
- Posao.hr's terms (https://www.posao.hr/terms-of-use/, linked from the footer) were not read - the host's three
  requests went to robots.txt, the feed and the home page; a clause there could add a `terms` row.
- Njuškalo's terms were not read: the session's web-search tool refused the domain ("not accessible to our user
  agent"), and nothing beyond robots.txt was requested. Rules that name particular agents only, not rows:
  Njuškalo adds "Disallow: /*-oglas-" (advert pages) for GPTBot, ClaudeBot, anthropic-ai, Claude-Web, CCBot,
  Google-Extended, Bytespider and others, closes account and search pages to user fetchers and search agents
  (Claude-User, ChatGPT-User, Claude-SearchBot, OAI-SearchBot and others), and sets "Disallow: /" for Diffbot,
  Webzio-Extended, Omgilibot, ImagesiftBot and Timpibot. MojPosao sets "Disallow: /" for Amazonbot only.
- Left out on purpose: MojPosao (Alma Career Croatia d.o.o.; https://mojposao.hr/info/uvjeti-koristenja , "Zagreb,
  24. travnja 2025.") - section 4 lets a job seeker read adverts, employers' names and contact data free of
  charge; the only clause on automation (section 3) binds employers ("neće spremati podatke iz baze profila
  MojPosao na svoja računala korištenjem automatskih aplikacija"); section 7's "Korištenje podataka u bilo koje
  druge svrhe (kopiranje, prijepis, distribuiranje itd.) [...] je strogo zabranjeno" forbids uses other than
  those the terms provide for - a limit by purpose, with nothing on robots; robots.txt closes only addresses with
  tracking parameters. The court register's API (sudreg-data.gov.hr) - free under the Open Licence after
  self-service registration: not prohibited. TalentLyft - a vendor's documented public endpoint; its robots.txt
  closes only `/wordpress/wp-admin/`. burzarada.hzz.hr, infobiz.fina.hr - timed out, technical failures.
  selekcija.gov.hr - a script application whose robots.txt address returns the page shell (no rules). Fininfo and
  Fina info.BIZ - paid, not prohibited.
- Zenodo (not a Croatian source) closes "/search" and "/api" to every agent in https://zenodo.org/robots.txt ;
  noted here because it blocks a search for archives of adverts by program.
- Indeed and LinkedIn are the same in every country and go in the EU-wide file; hr.indeed.com (named by the check, not
  requested) is among the hosts of the EU-wide Indeed row.
