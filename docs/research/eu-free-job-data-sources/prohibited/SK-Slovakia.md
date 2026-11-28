# Slovakia (SK) - explicitly prohibited sources

Status: checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| profesia.sk, www.profesia.sk | Profesia.sk (Alma Career) | for every agent: crawling search addresses with a form parameter (`/*search_offers*form=`), the similar-offers list (`/*list_similar_offers.php`), `/*export.php`, `/*ajax`, `/*redirect.php`, `/partner/`, print and company-detail addresses and the old language paths (`/sk/`, `/cz/`, `/de/`, `/en/*?`, `/hu/*?`); no other list or advert address is closed, and two sitemaps are offered | "User-agent: *", "Disallow: /sk/", "Disallow: /cz/", "Disallow: /de/", "Disallow: /en/*?", "Disallow: /hu/*?", "Disallow: /partner/", "Disallow: /*company_details.php", "Disallow: /*list_similar_offers.php", "Disallow: /*search_offers*form=", "Disallow: /*print=1", "Disallow: /*ajax", "Disallow: /*export.php", "Disallow: /*redirect.php" | https://www.profesia.sk/robots.txt | robots.txt-partial |
| kariera.zoznam.sk | Kariéra / Kariera.sk (Zoznam, s.r.o. and Kariera.sk, s.r.o.) | for every agent: crawling query addresses (`/*?q=*`), `/rss/`, `/export/`, `/redirect.php`, the reply address (`/*?page=offer_reply&offer_id=`), the language paths (`/sk/`, `/en/`, `/de/`, `/cs/`, `/pl/`, `/hu/`, `/ua/`, `/ro/`, `/ru/`) and the English edition's list and advert pages (`/job-offers/`, `/job-offer/`, `/company-offers/`); the Slovak list and advert pages (`/pracovne-ponuky/...`) are not closed, and two sitemaps are offered | "User-agent: *", "Disallow: /de/", "Disallow: /en/", "Disallow: /rss/", "Disallow: /export/", "Disallow: /*?q=*", "Disallow: /sk/", "Disallow: /*?page=offer_reply&offer_id=", "Disallow: /redirect.php", "Disallow: /job-offers/", "Disallow: /job-offer/", "Disallow: /company-offers/" | https://kariera.zoznam.sk/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- Both rows rest on robots.txt alone and close some addresses only; both stay rows of the kind
  `robots.txt-partial` (a rule for every agent, with the addresses named and what stays open).
- Profesia.sk: its terms of use were not read - they sit on Alma Career's legal-documents site, a script page
  with no text for a plain client. Which addresses its lists and adverts use was not seen (no page of the board
  was requested), so "what stays open" is stated from the rule alone. robots.txt has a second group for one
  named crawler (Mediapartners-Google) with a shorter list.
- Kariéra: its terms of use ("Obchodné podmienky Kariera.sk") were read today and hold no clause on robots,
  automated reading or copying of the adverts; they call browsing the offers open "všetkým návštevníkom
  Webstránky". The home page links its adverts under `pracovne-ponuky`. robots.txt has a second group for
  Mediapartners-Google with nothing closed.
- Left out on purpose: the employment-services portal sluzbyzamestnanosti.gov.sk (no terms found; robots.txt
  closes only the reply action `/pracovne-ponuky/*/reagovat`); the ministry's open-data vacancy file (CC BY
  4.0); the Register of Legal Persons API (CC BY 4.0 in its own answer; the 429 the researcher met was a
  technical refusal); the Register of Financial Statements API (CC0); the selection-procedures register (not
  reachable); FinStat (a paid product).
- The commercial register orsr.sk is not a job source; its robots.txt closes the extract pages (`/vypis.asp?`),
  `/zbl.asp?` and `/hladaj_osoba.asp?` to every agent.
- No Fluff Jobs' Slovak edition (`/sk/posting/`, `/api/`) is covered by the row in the Poland file; its adverts'
  pages (`/sk/job/...`) are not closed.
- Indeed and LinkedIn are the same in every country and go in the EU-wide file.
