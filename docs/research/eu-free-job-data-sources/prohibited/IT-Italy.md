# Italy (IT) - explicitly prohibited sources

Status: checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| subito.it, www.subito.it | Subito (Subito.it S.r.l.; classifieds site with a jobs section) | any use of robots, spiders, scrapers or other automatic tools to access the site or to extract its data, contents or information; also any use of the service's content by aggregator software, applications or sites, or third parties, without prior express authorisation | 5 (last sentence): "Resta infine inteso che ogni eventuale utilizzo di robot, spider, scraper e/o ulteriori strumenti automatici per accedere al sito e/o per estrapolare i relativi dati, contenuti, informazioni è espressamente vietato." and 10: "Subito.it S.r.l. vieta l’utilizzo da parte di software/applicazioni/siti cd. aggregatori e/o terzi, non espressamente e previamente autorizzati, di qualunque contenuto afferente al Servizio." | https://info.subito.it/policies/condizioni-generali.htm | terms |
| regione.lazio.it | Regione Lazio - regional job offers page | modifying, copying, distributing, transmitting, reproducing, publishing, transferring or selling any information obtained through the portal or its services; the same notes allow viewing, downloading and printing the contents for personal use, and say nothing of automated means | "Salvo quanto altrimenti specificato, il Portale ed i relativi servizi sono destinati ad un uso personale e non commerciale. E' espressamente vietato modificare, copiare, distribuire, trasmettere, mostrare, rappresentare, riprodurre, pubblicare, cedere, vendere o creare materiale correlato da qualsiasi informazione, software, prodotti o servizi ottenuti tramite il Portale e/o i suoi servizi." and "I Contenuti del Portale sono di esclusiva proprietà di Regione Lazio e/o degli altri titolari dei diritti e possono essere visualizzati, scaricati e stampati esclusivamente ad uso personale. Gli utenti non possono riprodurre, ritrasmettere, distribuire, vendere, divulgare o diffondere i contenuti del Portale, senza il consenso scritto di Regione Lazio" | https://regione.lazio.it/note-legali | terms |
| www.bakeca.it | Bakeca (classifieds site with a jobs section) | for every agent: crawling sorted lists (`/*/sorting/*`, `/*/sort/*`), the filter and keyword-suggestion interfaces (`/lws/filter/*`, `/lws/keywords/suggestion?*`), the all-categories lists except a keyword search (`/*/tutte-le-categorie/*`), sponsored-position, account and editing addresses and `/info/antitruffe/`; category lists and advert pages are not closed and a sitemap is offered | "User-agent: *", "Content-signal: search=yes, ai-train=no", "Disallow: /*/SBSPONS/*", "Disallow: /be/*", "Disallow: /*/nope/true/*", "Disallow: /info/antitruffe/", "Disallow: /*/tutte-le-categorie/*", "Allow: /*/tutte-le-categorie/?keyword=*", "Disallow: /*/gestione/*", "Disallow: /*/modifica/*", "Disallow: /*/posizioni-link/*", "Disallow: /*/posizione/sponsorizzati", "Disallow: /*/sorting/*", "Disallow: /*/sort/*", "Disallow: /lws/keywords/suggestion?*", "Disallow: /lws/filter/*" | https://www.bakeca.it/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- **Subito's row now rests on its terms** ("Condizioni Generali del Servizio", "Ultimo aggiornamento: 22 Settembre
  2026"), read whole today. The first pass rested it on a comment at the head of robots.txt ("# It is
  expressively forbidden to use search robots or other automatic methods to access Subito.it. Only if Subito.it
  has given such permission can be accepted."); a comment is no rule. The rules of that file, for every agent:
  "Allow: /", then "Disallow: /vi/", "/vim/", "/li?", "/lim?", "/annunciutente/", "/utente/", "/hades/" and,
  under "#Pagination", "Disallow: */?o=*" and "Disallow: *&o=*" (later pages of every list).
- **Lazio's row is a judgment by the letter of the brief**: its notes expressly forbid copying information
  obtained through the portal, which the brief counts; they also allow viewing, downloading and printing "ad uso
  personale" and name no robots or automated means. A reader who holds that a personal job search stays within
  that allowance would drop the row.
- Bakeca's row rests on robots.txt alone and closes some addresses only. Its rules page
  (https://www.bakeca.it/info/regole) answered 403 with a block page - a technical refusal, no clause read.
- inPA (www.inpa.gov.it) is not a row: robots.txt closes to every agent "/wp-json/" (the site's WordPress
  interface), "/wp-admin/", "/wp-login.php", "/xmlrpc.php" and "/admin-area/", and allows
  "/wp-admin/admin-ajax.php"; the pages with calls stay open, and the legal notes it links license the content
  CC-BY 3.0. A program should leave `/wp-json/` alone.
- InfoJobs.it is left out: the platform is closed ("Questa piattaforma è ufficialmente chiusa e non più
  disponibile") - unavailable, not prohibited.
- Rules that name particular crawlers only: Cliclavoro closes the whole site to Amazonbot, Applebot-Extended,
  Bytespider, CCBot, ClaudeBot, Diffbot, Google-Extended, GPTBot, omgili, anthropic-ai, Claude-Web, cohere-ai,
  MistralAI-Training, meta-externalagent and others, and sets for every agent "Content-Signal:
  search=yes,ai-train=no,use=reference" with "Allow: /"; Bakeca closes the whole site to GPTBot, Yandex and
  "Screaming Frog SEO Spider".
- Left out on purpose: SIISL (behind a personal digital-identity login; no robots.txt; no terms read);
  www.unito.it (a challenge page on the history files - a technical refusal; the files are open data by their
  record); the register's startup section (no request made; it had shown the researcher a human check); the
  Registro Imprese (paid lists; legal notes unread; not a job source); ClicLavoro Veneto (robots.txt closes
  "/documents/*" only).
- Indeed and LinkedIn are the same in every country and go in the EU-wide file; it.indeed.com was not requested and is among the hosts of the EU-wide Indeed row.
