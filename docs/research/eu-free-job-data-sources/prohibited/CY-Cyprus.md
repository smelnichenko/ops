# Cyprus (CY) - explicitly prohibited sources

Status: checked - both first-pass rows confirmed by the Cyprus check (check/CY-Cyprus.md, claims 15 and 20); the Ergodotisi row added from the terms the check read (claims 21 and 22)
Date: 2026-12-12

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| www.psc.gov.cy | Επιτροπή Δημόσιας Υπηρεσίας (Public Service Commission; notices of public posts) | all crawling (robots.txt Disallow: / for every agent; only Googlebot is admitted) | "User-agent: *" / "Disallow: /" | https://www.psc.gov.cy/robots.txt | robots.txt |
| www.data.gov.cy | data.gov.cy (national open data portal) | for every agent: the search addresses /search/, /search?, /en/search/, /el/search/ (and their /index.php/ twins), the account and admin pages; dataset pages and files stay open | "User-agent: *" / "Disallow: /search/" / "Disallow: /search?" / "Disallow: /en/search/" / "Disallow: /el/search/" | https://www.data.gov.cy/robots.txt | robots.txt-partial |
| ergodotisi.com, www.ergodotisi.com | Ergodotisi.com (Melior Capital LTD, HE 305965) | bots or automated systems to scrape or misuse platform data; copying, reproducing or reusing any content without express written consent | 5: "You may not: [...] Use bots or automated systems to scrape or misuse Platform data;" and 7: "Users may not copy, reproduce, or reuse any content without express written consent." | https://ergodotisi.com/en-CY/terms-and-conditions | terms |

Notes for the reader of this file (not rows):
- Ergodotisi's terms name "the website https://ergodotisi.com (the "Platform")"; www.ergodotisi.com is listed
  because it redirects there (308, seen by the research on 2026-11-28; not re-requested today). The terms carry
  no date. Its robots.txt closes only "/employee-dashboard/" and "/employer-dashboard/" to every agent; the terms
  are the stricter text. It was "unclear" in the first pass only because the terms had not been read.
- data.gov.cy holds no vacancies (only vacancy statistics); its row matters for the company register published
  there, whose dataset page and CSV files are not closed. The site's own search links have the form
  `/el/search?f%5B0%5D=...`, which the rules as written ("/el/search/" with a slash, "/search?" at the root) do
  not match literally; the search was not used.
- www.psc.gov.cy: the first request of the check ended in a broken pipe, the second returned the file (458
  bytes, Last-Modified 14 Jan 2026). Its other groups close the site to AhrefsBot, dotbot, MJ12bot, PetalBot,
  facebookexternalhit, AliyunSecBot, Bingbot, Applebot and ChatGPT-User; "User-agent: Googlebot" / "Disallow:".
- Rules that name particular agents only, not rows: CyprusJobs.com (31 groups, 32 agents) and the Chamber of
  Commerce (ccci.org.cy, 32 agents, Cloudflare's managed file) set "Disallow: /" for ClaudeBot, anthropic-ai,
  Claude-Web, GPTBot, CCBot and others, while admitting every other agent ("User-agent: *" / "Content-Signal:
  search=yes,ai-train=no,use=reference" / "Allow: /"). This check is run by Claude and requested nothing but
  robots.txt from those two hosts.
- Left out on purpose: the employment service's platform (www.pescps.dl.mlsi.gov.cy) - behind the government's
  personal login, a terms page that is only a disclaimer ("Αποποίηση"), no robots.txt (302): unavailable, not
  prohibited. Carierista.com (403 on its home page; its robots.txt "User-agent: *" / "Disallow:" closes nothing)
  and Kariera.com.cy (403 even on robots.txt): technical refusals, no clause read. The registrar
  (www.companies.gov.cy) - its robots.txt closes only "/includes", "/modules", "/templates", "/tools"; the
  detailed search is paid (EUR 10), not prohibited. www.eures.gov.cy - TLS name mismatch, nothing read.
- Jooble's terms are said to forbid spiders, bots and crawlers (a search summary only, host refused): not a row;
  an aggregator for the EU-wide file.
- Indeed and LinkedIn are the same in every country and go in the EU-wide file.
