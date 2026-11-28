# Cyprus (CY) - explicitly prohibited sources

Status: first pass - not yet independently checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| www.psc.gov.cy | Επιτροπή Δημόσιας Υπηρεσίας (Public Service Commission; notices of public posts) | all crawling (robots.txt Disallow: / for every agent; only Googlebot is admitted) | "User-agent: *" / "Disallow: /" | https://www.psc.gov.cy/robots.txt | robots.txt |
| www.data.gov.cy | data.gov.cy (national open data portal) | for every agent: the search addresses /search/, /search?, /en/search/, /el/search/ and the account and admin pages; dataset pages and files stay open | "User-agent: *" / "Disallow: /search/" / "Disallow: /search?" / "Disallow: /en/search/" / "Disallow: /el/search/" | https://www.data.gov.cy/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- data.gov.cy holds no vacancies (only vacancy statistics); its row matters for the company register published
  there, whose dataset page and CSV files are not closed. The site's own search links have the form
  `/el/search?s=...`, which the rules as written ("/el/search/" with a slash) do not match literally; the search
  was not used.
- Rules that name particular agents only, not rows: CyprusJobs.com and the Chamber of Commerce (ccci.org.cy) set
  "Disallow: /" for ClaudeBot, anthropic-ai, Claude-Web, GPTBot, CCBot and about thirty more, while admitting
  every other agent. This pass is run by Claude and requested nothing but robots.txt from those two hosts.
- Left out on purpose: the employment service's platform (www.pescps.dl.mlsi.gov.cy) - behind the government's
  personal login, with a terms page that is only a disclaimer: unavailable, not prohibited. Ergodotisi.com -
  terms located (https://ergodotisi.com/en-CY/terms-and-conditions) but not read; its robots.txt closes only
  two dashboards. Carierista.com and Kariera.com.cy - HTTP 403 with a Cloudflare page, technical refusals.
  The Registrar of Companies' detailed search - paid (EUR 10), not prohibited.
- Jooble's terms forbid spiders, bots and crawlers (seen in a search summary only, so not a row here); it is an
  aggregator for the EU-wide file.
- Indeed and LinkedIn are the same in every country and go in the EU-wide file.
