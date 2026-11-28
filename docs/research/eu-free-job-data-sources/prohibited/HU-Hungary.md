# Hungary (HU) - explicitly prohibited sources

Status: first pass - not yet independently checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| profession.hu, www.profession.hu | Profession.hu | crawling, for every agent, of every RSS address except `/allasok?rss`, of the English edition (`/en/`), of paged company lists with further parameters (`/cegek?*page=`), of the terms pages and of account, application and employer-area paths; the Hungarian list and advert pages and the feed `/allasok?rss` stay open, and six sitemaps are offered | "User-agent: * [...] Disallow: /en/ [...] Disallow: /cegek?*page= Disallow: /cegek?page=*& Allow: /cegek?page=* [...] Disallow: *?rss$ Allow: /allasok?rss$ Disallow: /ff/contract/ Disallow: /aszf/contract/" | https://www.profession.hu/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- Profession.hu: robots.txt only; its user terms were not read, because robots.txt closes the terms pages
  (`/ff/contract/`, `/aszf/contract/` and the terms' PDF copies) to robots. The main jobs feed is admitted by
  name. Whether a program needs the closed addresses is for the operator to judge.
- Left out on purpose: the employment service's portal vmp.munka.hu and the public-service portal
  kozszolgallas.ksz.gov.hu (not readable - certificate chain not verifiable; no clause read); CVonline.hu
  (terms not read; robots.txt is the Drupal default with "Crawl-delay: 10" and "Disallow: /search/" among
  administrative paths - not confirmed to be the job search); Jobline.hu (terms not read; robots.txt has no rule
  line, only a comment preamble on content signals); the company register's free look-up (single look-ups free,
  the rest charged: unavailable, not prohibited).
- No Fluff Jobs' Hungarian edition (`/hu/posting/`) is covered by the row in the Poland file.
- Indeed and LinkedIn are the same in every country and go in the EU-wide file.
