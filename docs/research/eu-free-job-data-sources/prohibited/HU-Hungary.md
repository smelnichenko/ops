# Hungary (HU) - explicitly prohibited sources

Status: checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| profession.hu, www.profession.hu | Profession.hu | for every agent: crawling every RSS address except `/allasok?rss`, the English edition (`/en/`), paged company lists with further parameters (`/cegek?*page=`, `/cegek?page=*&`), the terms pages and their PDF copies, the imprint, and the account, application and employer-area paths; the Hungarian list and advert pages (`/allasok...`, `/allas/...`) and the feed `/allasok?rss` are not closed, and six sitemaps are offered | "User-agent: *", "Disallow: /en/", "Disallow: /cegek?*page=", "Disallow: /cegek?page=*&", "Allow: /cegek?page=*", "Disallow: *?rss$", "Allow: /allasok?rss$", "Disallow: /ff/contract/", "Disallow: /aszf/contract/", "Disallow: /impresszum", "Disallow: */jelentkezes/" | https://www.profession.hu/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- Profession.hu stays a row of the kind `robots.txt-partial`: a rule for every agent that closes some
  addresses. Its user terms were not read, because robots.txt closes the terms pages (`/ff/contract/`,
  `/aszf/contract/` and the terms' PDF copies) to robots. The main jobs feed is allowed by name and held 15
  items today.
- Left out on purpose: the employment service's portal vmp.munka.hu and the public-service portal
  kozszolgallas.ksz.gov.hu (not readable - the certificate chain does not verify; no clause read); CVonline.hu
  (job seekers' terms not read; robots.txt is Drupal's default with "Crawl-delay: 10" and "Disallow: /search/"
  among administrative paths - Drupal's own site search, not shown to be the job search); Jobline.hu (terms not
  read; robots.txt has no rule line, only a comment preamble on content signals); the company register's free
  look-up (single look-ups free, the rest charged: unavailable, not prohibited); OPTEN (a paid product).
- CVonline.hu's employers' terms (CVO Digital Kft., in force from 1 February 2022) say, 2.3: "Az önéletrajz
  adatbázis adatainak kinyerése, illetve lementése automata szoftverekkel nem engedélyezett." That clause binds
  employer clients and concerns the CV database, not the adverts, so it is not a row.
- No Fluff Jobs' Hungarian edition (`/hu/posting/`, `/api/`) is covered by the row in the Poland file; its
  adverts' pages (`/hu/job/...`) are not closed.
- Indeed and LinkedIn are the same in every country and go in the EU-wide file.
