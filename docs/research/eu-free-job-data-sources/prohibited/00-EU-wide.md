# EU-wide (00) - explicitly prohibited sources

Status: checked - both rows confirmed by the France check (check/FR-France.md, claims 27 and 28); the German wording of the Indeed clause comes from the first pass; the four rows after them were read by the EU-wide check on 2026-11-28 (check/00-EU-wide.md, claims 6.10, 7.8 and 4.20); es.indeed.com was added to the Indeed row from the Spain check (check/ES-Spain.md, claim 85)
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| indeed.com, de.indeed.com, at.indeed.com, fr.indeed.com, be.indeed.com, nl.indeed.com, ie.indeed.com, es.indeed.com, it.indeed.com, pt.indeed.com, gr.indeed.com, hr.indeed.com | Indeed (every country site) | any automated system (bots, scrapers, spiders, AI or agentic AI) to access the site, mine data or submit content without Indeed's express written permission (crawling is permitted only as its robots.txt describes; that file was not read); crawling, scraping, extracting data from, or copying any part of the site | French terms, "Dernière mise à jour : 1er avril 2026" (confirmed by the check): "Utiliser un système automatisé (bots, agrégateurs (« scrapers »), « spiders », IA ou IA agentique) pour accéder, extraire des données ou soumettre du contenu au Site [...] sans l'autorisation écrite expresse d'Indeed". German terms (first pass, read at https://de.indeed.com/legal): "ein beliebiges automatisiertes System (Bots, Scraper, Spider, KI oder agentische KI) verwenden, um ohne die ausdrückliche schriftliche Erlaubnis von Indeed auf die Website zuzugreifen, Data-Mining durchzuführen oder Inhalte an die Website zu übermitteln" and "Sie dürfen keinen Teil der Website crawlen, scrapen, Daten extrahieren, reproduzieren, duplizieren, kopieren" | https://fr.indeed.com/legal | terms |
| linkedin.com, www.linkedin.com | LinkedIn | software, devices, scripts, robots or any other means or processes (crawlers, browser plugins and add-ons among them) to scrape or copy the Services | 8.2 "Develop, support or use software, devices, scripts, robots or any other means or processes (such as crawlers, browser plugins and add-ons or any other technology) to scrape or copy the Services" | https://www.linkedin.com/legal/user-agreement | terms |
| wellfound.com | Wellfound | copying, disclosing or distributing content, including by automated or non-automated harvesting, collection or scraping; automated access (spider, robot, offline reader) heavier than a human's | "copy, disclose or distribute Content except as expressly permitted by the Terms (including through the use of automated or non-automated harvesting, collection or “scraping”) or otherwise use the Site or Services for competitive purposes" and "use any automated system (including a spider, robot, or offline reader) to access the Site or Services in a manner that takes more bandwidth or produces greater load on Wellfound's network or servers than a human can reasonably produce in the same period of time" | https://wellfound.com/terms | terms |
| arc.dev | Arc.dev | software, devices, scripts, robots or other means to access, scrape, crawl or spider the platform; repeated access for monitoring | "(k) deep-link, use software, devices, scripts, robots, or other means to access, scrape, crawl, or spider the Platform, or repeatedly access it for monitoring purposes" (terms "last modified on August 31, 2026") | https://arc.dev/terms | terms |
| euraxess.ec.europa.eu | EURAXESS (research jobs) | for every agent: crawling `/jobs/*` (the job search `/jobs/search` and every offer's page), any address with a query string (`/*?`), and `*/api/*`, `*/rest/*`; the landing page `/jobs` and the information pages stay open | robots.txt, one group "User-agent: *": "Disallow: /jobs/*", "Disallow: /*?", "Disallow: */api/*", "Disallow: */rest/*", "Disallow: /*?_format=json"; and "Allow: /jobs" (shorter than "/jobs/*", so it opens the landing page only); file last modified 27 November 2026 | https://euraxess.ec.europa.eu/robots.txt | robots.txt-partial |
| www.talent.com | Talent.com (formerly Neuvoo) | for every agent: crawling the site's own interfaces (`/api/`, `/services/api-new/search`, `/ajax/*`), `/search-jobs/*` and the apply redirects (`/redirect*`, also under each language prefix); the result and advert pages named in its sitemaps (`serp-en`, `view-en`) stay open | robots.txt, one group "User-Agent: *": "Disallow: /services/api-new/search", "Disallow: /search-jobs/*", "Disallow: /api/", "Disallow: /redirect*" (with the comment "# Block redirect this is the apply form"), "Disallow: /ajax/*" | https://www.talent.com/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- The first two rows come from the country files, as boards that are the same everywhere, and stand exactly as
  the France check confirmed them. Indeed: quoted from the Germany research file, which read the German terms
  ("Letzte Aktualisierung: 29. Juni 2026") on de.indeed.com; the French terms on https://fr.indeed.com/legal
  ("Dernière mise à jour : 1er avril 2026") and LinkedIn's agreement (User Agreement "Effective on November 3,
  2025") were each read once by the France check. The two Indeed pages carry different dates; not resolved.
  Neither host was requested by the EU-wide check.
- Indeed hosts: de.indeed.com and fr.indeed.com were read; es.indeed.com was read by the Spain check (claim 85,
  Spanish terms "Última actualización: 1 de abril de 2026": "use ningún sistema automatizado (bots, scrapers,
  arañas, IA o Agentic AI) para acceder, extraer datos o enviar contenido al Sitio [...] sin el permiso expreso
  por escrito de Indeed"); at.indeed.com, be.indeed.com, nl.indeed.com, ie.indeed.com, it.indeed.com,
  pt.indeed.com, gr.indeed.com and hr.indeed.com are named in the country files as Indeed's country editions under
  this row and were not requested; indeed.com is their common parent. Other country sites are not named in any
  file.
- Wellfound, Arc.dev: each terms page was read once by the EU-wide check on 2026-11-28; until then the clauses
  were known only from the production system's notes. Wellfound's second clause forbids automated
  access only where it loads the site more than a person would; the first forbids copying its content by
  scraping outright.
- EURAXESS and Talent.com are narrow rows resting on robots.txt alone (their terms were not read). EURAXESS
  closes every page that holds an offer; Talent.com closes its interfaces, one search path and the apply
  redirects, not its advert pages. Only `www.talent.com` was read, not Talent.com's country hosts.
- Rules naming only particular crawlers, not rows: https://europa.eu/robots.txt (the EURES portal's host) has a
  group for bingbot closing one customs path; nothing else of the kind was seen in the files read.
- Left out on purpose, with what the EU-wide check saw:
  - the EURES portal: no clause on automated reading. Its legal notice allows re-use of ELA's content with
    acknowledgement; its privacy statement says use is logged "to detect web crawlers" and that "misuse/abuse"
    may be investigated; https://europa.eu/robots.txt names no `/eures/` path and asks "Crawl-delay: 10";
  - Careerjet's partner API: a publisher key is needed and its terms forbid collecting listings in bulk "for
    purposes unrelated to displaying them to jobseekers" and building "an independent job database" - a
    partner-only service with a limit on purpose, not a source closed to programs; its site's robots.txt was
    not read;
  - Adzuna's, Himalayas', Jobicy's and Remotive's API terms: conditions on display, credit, apply links and
    passing on, not a ban on reading (Adzuna names "Personal job search" as a permitted use);
  - Himalayas' and Jobicy's site terms (said by the production system's notes to forbid scraping outside their
    APIs), Remotive's robots.txt (`Disallow: /api/*` in the same notes) and Remote OK: not read on 2026-11-28 -
    the one request allowed to each of these hosts went to its API documentation, and none to Remote OK;
  - technical refusals, no clause read: Jooble, The Muse, We Work Remotely, Cedefop, LinkUp, Kompass (refused
    the research and were not requested again), Glassdoor's terms page and Adzuna's German site's robots.txt
    (403 to the check); Facebook: not requested;
  - Landing.jobs: its row is in the Portugal file - one board on one host, researched and checked as a Portugal
    source; both the EU-wide check (claim 6.10) and the Portugal check (claims 25-28, with the clause numbers
    8.2(vii), 8.2(ix) and 5.7) read its terms on 2026-11-28;
  - Welcome to the Jungle / Otta: its row is in the France file; No Fluff Jobs and JustJoin.it: their rows
    (robots.txt, `/api/` and some list or advert addresses) are in the Poland file;
  - Web Data Commons ("We publish the corpora for research purposes only."): a limit on purpose; paid data
    sellers: unavailable without payment, not prohibited.
