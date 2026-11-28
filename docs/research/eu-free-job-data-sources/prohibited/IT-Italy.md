# Italy (IT) - explicitly prohibited sources

Status: first pass - not yet independently checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| subito.it, www.subito.it | Subito (classifieds site with a jobs section) | search robots or other automatic methods to access Subito.it without its permission (a statement at the head of robots.txt); and, by its rules for every agent, crawling of paginated lists (`*/?o=*`, `*&o=*`), `/vi/`, `/vim/`, `/li?`, `/lim?`, `/annunciutente/`, `/utente/` and some service addresses, while the same rules say "Allow: /" for the rest | "# It is expressively forbidden to use search robots or other automatic methods to access Subito.it. Only if Subito.it has given such permission can be accepted." and "User-agent: * Allow: / Disallow: /ai?preselect Disallow: /pr/ [...] Disallow: /annunciutente/ Disallow: /annunciutente-mobile/ Disallow: /lim? Disallow: /li? Disallow: /vim/ Disallow: /vi/ Disallow: /hades/ #Pagination Disallow: */?o=* Disallow: *&o=* #User profile Disallow: /utente/" | https://www.subito.it/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- Subito's row rests on robots.txt alone. The statement that automatic methods are forbidden is a comment in
  that file; the rules under it allow the site to every agent and close paginated lists and some addresses. The
  site's terms of use were not read (a guessed address on info.subito.it answered 404), so the row is marked
  partial; the check should read the terms.
- InfoJobs.it is left out: the platform is closed ("Questa piattaforma è ufficialmente chiusa e non più
  disponibile") - unavailable, not prohibited.
- inPA (www.inpa.gov.it): robots.txt closes to every agent "/wp-json/" (the site's WordPress JSON interface),
  "/wp-admin/", "/wp-login.php", "/xmlrpc.php" and "/admin-area/"; the pages with calls stay open, so it is not
  a row - but a program should not read the JSON interface.
- Bakeca (www.bakeca.it): robots.txt closes to every agent sorted and filtered list addresses
  ("/*/sorting/*", "/*/sort/*", "/lws/filter/*", "/*/tutte-le-categorie/*" unless with a keyword) and account
  actions; its job section and terms were not examined, so it is not a row.
- Rules that name particular crawlers only: Cliclavoro closes the whole site to Amazonbot, Bytespider, CCBot,
  ClaudeBot, GPTBot, anthropic-ai, Claude-Web, meta-externalagent and others, and sets for every agent
  "Content-Signal: search=yes,ai-train=no,use=reference"; Bakeca closes the whole site to GPTBot, Yandex and
  "Screaming Frog SEO Spider".
- Left out on purpose: SIISL (behind a personal digital-identity login; no terms read); the register's startup
  section (a human-check page - a technical refusal); the Registro Imprese (paid lists; not a job source).
- Indeed and LinkedIn are the same in every country and go in the EU-wide file; it.indeed.com was not requested.
