# Czechia (CZ) - explicitly prohibited sources

Status: checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| prace.cz, www.prace.cz | Prace.cz (Alma Career Czechia) | for every agent: crawling the search pages (`/hledat/`) and the account and reply-form paths (`/auth/`, `/muj/`, `/asmt/`, `/odpovedni-formular/`, `/presmerovani-na-formular/`, `/odpoved-odeslana/`); the rest of the site is not closed and a sitemap index is offered | "User-Agent: *", "Disallow: /auth/", "Disallow: /muj/", "Disallow: /asmt/", "Disallow: /hledat/", "Disallow: /odpovedni-formular/", "Disallow: /presmerovani-na-formular/", "Disallow: /odpoved-odeslana/" | https://www.prace.cz/robots.txt | robots.txt-partial |
| jobs.cz, www.jobs.cz | Jobs.cz (Alma Career Czechia) | for every agent: crawling the site's own interface paths `/api/` and `/iapi/` and `/nabidky-podle-cv/` (by its name the offers matched to a CV; none of the three was opened), also account and technical paths (`/muj/`, `/asmt/`, `/status/`, `/translations/`, `/js/`, `/session-log/`) and two addresses with a query; search, list and advert pages are not closed | "User-agent: *", "Disallow: /muj/", "Disallow: /asmt/", "Disallow: /api/", "Disallow: /iapi/", "Disallow: /status/", "Disallow: /translations/", "Disallow: /js/", "Disallow: /nabidky-podle-cv/", "Disallow: /session-log/", "Disallow: /prihlasit-se/?ref=", "Disallow: /kontakt/?reportJobAdId=" | https://www.jobs.cz/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- Both rows rest on robots.txt alone and close some addresses only. The product terms of Jobs.cz and Prace.cz
  (in force from 1. 8. 2022) have no clause on robots or copying; Alma Career's general terms, to which they
  refer, could not be read by a plain client (a script page with no text), so no row rests on terms.
- Jobs.cz was left out in the first pass because its rule closes no search, list or advert page. It is a row
  here by the rule applied to every file of this pass: a robots.txt rule for every agent that closes a job
  board's own interface (`/api/`) or a list of offers is a `robots.txt-partial` row that names those addresses
  and says what stays open. A reader who counts only search, list and advert pages would drop this row and
  keep Prace.cz.
- Left out on purpose: StartupJobs.cz (terms silent; robots.txt closes `/admin/` and `/superadmin/` only); the
  ISoSS civil-service portal (HTTP 403 for the researcher - a technical refusal, no clause read); Recruitis
  boards (a token of the employer is needed: unavailable, not prohibited); Merk (a paid product).
- No Fluff Jobs' Czech edition (`/cz/posting/`, `/api/`) is covered by the row in the Poland file; its adverts'
  pages (`/cz/job/...`) are not closed.
- The official sources carry no prohibition: the MPSV vacancy files are declared free of copyright and
  database rights; the statistical register is CC BY 4.0; ARES sets operating limits (more than 500 queries a
  minute, repeated identical queries, querying from many addresses to get round the limits or random probing
  of the database may lead to a block) and answers a search only when it matches at most 1,000 subjects.
- Indeed and LinkedIn are the same in every country and go in the EU-wide file.
