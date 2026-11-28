# Slovakia (SK) - explicitly prohibited sources

Status: first pass - not yet independently checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| profesia.sk, www.profesia.sk | Profesia.sk (Alma Career) | crawling, for every agent, of search addresses with a form parameter (`/*search_offers*form=`), the similar-offers list (`/*list_similar_offers.php`), `/*export.php`, `/*ajax`, `/partner/` and the old language paths (`/sk/`, `/cz/`, `/de/`, `/en/*?`, `/hu/*?`); the ordinary list and advert pages stay open and two sitemaps are offered | "User-agent: * [...] Disallow: /sk/ Disallow: /cz/ Disallow: /de/ Disallow: /en/*? Disallow: /hu/*? Disallow: /partner/ [...] Disallow: /*list_similar_offers.php Disallow: /*search_offers*form= [...] Disallow: /*ajax [...] Disallow: /*export.php" | https://www.profesia.sk/robots.txt | robots.txt-partial |
| kariera.zoznam.sk | Kariéra (Zoznam) | crawling, for every agent, of query addresses (`/*?q=*`), `/rss/`, `/export/`, the language paths (`/sk/`, `/en/`, `/de/`, `/cs/`, `/pl/`, `/hu/`, `/ua/`, `/ro/`, `/ru/`) and the English edition's list and advert pages (`/job-offers/`, `/job-offer/`, `/company-offers/`); the Slovak list and advert pages stay open and two sitemaps are offered | "User-agent: * Disallow: /de/ Disallow: /en/ [...] Disallow: /rss/ [...] Disallow: /export/ [...] Disallow: /*?q=* Disallow: /sk/ [...] Disallow: /job-offers/ Disallow: /job-offer/ [...] Disallow: /company-offers/" | https://kariera.zoznam.sk/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- Both rows rest on robots.txt alone and close only some addresses; neither site's terms of use were read
  (Profesia's terms sit on Alma Career's legal-documents site, a script page with no text for a plain client).
  Whether a program needs the closed addresses is for the operator to judge.
- Left out on purpose: the employment-services portal sluzbyzamestnanosti.gov.sk (no terms found; robots.txt
  closes only the reply action `/pracovne-ponuky/*/reagovat`); the ministry's open-data vacancy file (CC BY 4.0);
  the Register of Legal Persons API (HTTP 429 - a technical refusal, no clause read); the selection-procedures
  register (not reachable).
- The commercial register orsr.sk is not a job source; its robots.txt closes the extract pages (`/vypis.asp?`),
  `/zbl.asp?` and `/hladaj_osoba.asp?` to every agent.
- Kariéra's robots.txt also has a group for one named crawler (Mediapartners-Google, with nothing closed).
- No Fluff Jobs' Slovak edition (`/sk/posting/`) is covered by the row in the Poland file.
- Indeed and LinkedIn are the same in every country and go in the EU-wide file.
