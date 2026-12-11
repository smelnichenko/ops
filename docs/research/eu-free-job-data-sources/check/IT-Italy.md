# Italy (IT) - check of the research

Checked on 2026-11-28 (19:43-19:49 UTC). Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`), no
added headers except one `Range`, no `-L`, one request at a time. Data files: a 2 MB cap, a HEAD request or a
sample cut by the client; terms of use, price lists and documentation: a 20 MB cap, read whole and searched in
Italian (robot, automat, scrap, crawler, spider, estrazion, estrarre, riproduz, riprodurre, copia, banca dati,
banche dati, database, vietat, divieto, sistematic, data mining, intelligenza artificiale, massiv). Two web
searches, for finding pages only. No account, key or login. Requests per host: www.dati.gov.it 8,
www.registroimprese.it 3, regione.lazio.it 3, data.europa.eu 1 (and two shared), 2 each to www.subito.it,
www.inpa.gov.it, www.cliclavoro.gov.it, siisl.lavoro.gov.it, inrecruiting.freshdesk.com, atoka.io and
www.bakeca.it (its second request answered 403 with a block page: host dropped), and 1 each to www.unito.it (403
with a challenge: host dropped), www.lavoro.gov.it, www.infojobs.it, www.funzionepubblica.gov.it,
www.cliclavoroveneto.it, info.subito.it and dati.regione.sicilia.it. No request to startup.registroimprese.it:
what depends on it is UNVERIFIED (blocked). No employer's board and no vendor data endpoint was requested.
Request log: `evidence/request-logs/southwest-europe-check.tsv`.

The research file has the section "Through the employers"; it is checked below (claims 31-48).

## Corrections and unverified claims (apply these first)

- WRONG (claim 44): **an archive of past adverts exists as data.** The national catalogue hosts on its own
  address the file "Gli annunci di lavoro per studenti e laureati/e dell'Università di Torino"
  (https://www.dati.gov.it/sites/default/files/unito_gli-annunci-di-lavoro-per-studenti-e-laureati-e-dell-universita-di-torino.json ;
  CC BY 4.0 on its record; `"creationdate":"05\/12\/2025"`). Each record has `ID OFFERTA`, `NUMERO OFFERTA`,
  `TIPO OFFERTA`, `RAGIONE SOCIALE` (the employer's name), `SETTORE AZIENDALE`, `RAPPORTO DI LAVORO`,
  `DATA INIZIO`, `DURATA IN MESI`, `ORARIO`, `LUOGO`, `SCADENZA DELL'ANNUNCIO`. The first 600,000 bytes hold 1,450
  adverts from March 2013 to July 2017, in order of date, with the employer named in all of them (623 distinct
  names); the largest sector there is "produzione di software, consulenza informatica e attività connesse"
  (185). No job title, no text, no registration number, no occupation code. The file is larger than 2 MB (a
  capped read stopped at 2,000,000 bytes), not the 3,427 bytes the record states.
- CORRECTED (claim 17): the research took the two Turin records the wrong way round. The record with XML and
  CSV on www.unito.it is the history - "Dataset contenente lo storico degli annunci di lavoro e stage per
  studenti e neolaureati dell'Università degli Studi di Torino a partire dall'anno 2013", issued 2013-01-01,
  last modified 2019-06-04, "Italian Open Data License 2.0"; "2026-11-28" is the catalogue's harvest stamp. Its
  files could not be read: HEAD of the CSV -> 403 with a Cloudflare challenge. The JSON is the newer one (2025).
- CORRECTED (claim 26): **Subito's terms were found, and they forbid automated access in a clause.**
  https://info.subito.it/policies/condizioni-generali.htm ("Condizioni Generali del Servizio", "Ultimo
  aggiornamento: 22 Settembre 2026"), end of section 5: "Resta infine inteso che ogni eventuale utilizzo di
  robot, spider, scraper e/o ulteriori strumenti automatici per accedere al sito e/o per estrapolare i relativi
  dati, contenuti, informazioni è espressamente vietato." Section 10: "Subito.it S.r.l. vieta l’utilizzo da
  parte di software/applicazioni/siti cd. aggregatori e/o terzi, non espressamente e previamente autorizzati, di
  qualunque contenuto afferente al Servizio." The verdict "no" stands - on that clause, not on the comment in
  robots.txt. The research had guessed another address (404).
- CORRECTED (claim 27): Subito's publisher is Subito.it S.r.l., Via B. Crespi 19, Milan, of the Adevinta Group
  (its terms, sections 1 and 10).
- CORRECTED (claim 21): **the Lazio region's terms were read, and they forbid copying.**
  https://regione.lazio.it/note-legali , "Restrizioni di utilizzo": "Salvo quanto altrimenti specificato, il
  Portale ed i relativi servizi sono destinati ad un uso personale e non commerciale. E' espressamente vietato
  modificare, copiare, distribuire, trasmettere, mostrare, rappresentare, riprodurre, pubblicare, cedere, vendere
  o creare materiale correlato da qualsiasi informazione, software, prodotti o servizi ottenuti tramite il
  Portale e/o i suoi servizi." Under "Copyright": "I Contenuti del Portale ... possono essere visualizzati,
  scaricati e stampati esclusivamente ad uso personale." No word on robots or automated means. The verdict
  "unclear" becomes "no" by the ban on copying; a reader who sets more store by the personal-use sentence would
  say "unclear".
- CORRECTED (claim 12): inPA's legal notes were read. Its footer links
  https://www.funzionepubblica.gov.it/it/note-legali/ : "Salvo ove diversamente indicato, i contenuti pubblicati
  sul presente sito (testi, immagini, fotografie, video, ecc.) sono messi a disposizione con licenza CC-BY 3.0
  ... liberamente distribuibili e riutilizzabili, a patto che sia sempre citata la fonte". No word on robots or
  automated reading. The notes speak of the department's own site; inPA links them as its legal notes. Verdict
  "unclear" becomes "yes".
- CORRECTED (claim 42): In-recruiting's feed is not public. Its help article on LinkedIn job wrapping says the
  customer adds the feed "After receiving the specific XML feed for Job Wrapping from Inrecruiting" and "to
  activate this feature, you must request enablement from Inrecruiting customer support"; no address is given.
- UNVERIFIED: Bakeca's terms (claim 30) - https://www.bakeca.it/info/regole -> 403, "Attenzione: sei stato
  bloccato!" (a protection page); the host was dropped.
- UNVERIFIED (blocked): the register's section for innovative startups (claim 39) - no request made.
- UNVERIFIED: the prices of extracts and company files (claims 36 and 48) - the Telemaco page carries no
  amount; the register's legal notes (claim 37; the host's three requests were spent).
- UNVERIFIED: the figures "14 per 133 risultati" on Lazio's page (the line "Numero pagine" is there; its
  numbers were not re-read); whether Lazio's RSS page lists a feed of offers; who runs SIISL (claim 5); the
  decree of 2026 on publishing vacancies there; the other regions' portals; the EURES count of 4,266; Indeed and
  LinkedIn (EU-wide file); the sentence on Monster in the vendor's release note (the name occurs four times
  there, the sentence was not re-read); that Zucchetti owns In-recruiting; the chamber's page and the
  procurement notice on bulk access; openapi.it; scrapers on apify.com.

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | The ministry's note of 18 December 2024: "I cittadini italiani e stranieri possono infatti accedere alla piattaforma SIISL per navigare tra le offerte di lavoro o formazione ... Per farlo è sufficiente disporre di uno degli strumenti di certificazione della propria identità digitale, come ad esempio lo SPID o la CIE." | CONFIRMED | https://www.lavoro.gov.it/notizie/pagine/piattaforma-siisl-aperta-cittadini-e-imprese -> 200, 74,836 bytes, "Piattaforma SIISL aperta a cittadini e imprese", "18 dicembre 2024": word for word | - |
| 2 | Employers publish "direttamente o attraverso i soggetti da loro delegati"; an "indice di affinità" matches posts and CVs | CONFIRMED | Same page: both | - |
| 3 | siisl.lavoro.gov.it gives a plain client an empty script page; no robots.txt | CONFIRMED | https://siisl.lavoro.gov.it/ -> 200, text/html, 12,990 bytes: one character of visible text, three script files; `/robots.txt` -> 404 | - |
| 4 | The offers are behind a login; no feed, API or dataset | NOT DISPROVED | The login is the ministry's statement (claim 1); the site shows a plain client nothing; nothing of SIISL in five searches of the national catalogue (claims 14-16) | - |
| 5 | The platform was designed by the ministry and is run by INPS (search summary) | UNVERIFIED | The note names INPS once; the sentence was not read | - |
| 6 | Cliclavoro is now an information site with no vacancy search; it links to SIISL and to "Servizi Lavoro" (a login) | CONFIRMED | https://www.cliclavoro.gov.it/ -> 200, 55,942 bytes: menus "Barometro", "Concorsi", "News", "FAQ"; "Servizi Lavoro" -> `https://servizi.lavoro.gov.it/Public/login?...`; a link to https://siisl.lavoro.gov.it/ ; the words "offerte di lavoro" do not occur ("Cerca lavoro" occurs once, as a heading; not opened) | - |
| 7 | Cliclavoro's robots.txt: for every agent "Content-Signal: search=yes,ai-train=no,use=reference" and "Allow: /"; whole site closed to named crawlers | CONFIRMED | https://www.cliclavoro.gov.it/robots.txt -> 200, text/plain, 4,703 bytes: those lines; "Disallow: /" for Amazonbot, Applebot-Extended, Bytespider, CCBot, ClaudeBot, Diffbot, Google-Extended, GPTBot, omgili, anthropic-ai, Claude-Web, cohere-ai, MistralAI-Training, meta-externalagent and others | - |
| 8 | inPA's robots.txt, every agent: "Disallow: /wp-admin/", "/wp-login.php", "/xmlrpc.php", "/admin-area/", "/wp-json/"; "Allow: /wp-admin/admin-ajax.php" | CONFIRMED | https://www.inpa.gov.it/robots.txt -> 200, text/plain, 202 bytes: exactly those, and a sitemap | - |
| 9 | inPA's list of calls: filters "Categoria", "Area geografica", "Stato" (Aperto, Chiuso), "Settore", "Periodo di pubblicazione", "Salario" ("Fino a 20.000 €" to "Oltre 100.000"), "Ente di riferimento"; the results are filled in by script | CONFIRMED | The list address -> 200, text/html, 98,490 bytes: each label once; 1,178 characters of visible text, no result in the HTML | - |
| 10 | inPA: no feed or dataset | NOT DISPROVED | No occurrence of RSS or "open data" on the page; nothing of inPA in the catalogue searches | - |
| 11 | The status filter keeps closed calls searchable - by hand | CONFIRMED | "Aperto" and "Chiuso" are options of the filter | - |
| 12 | inPA's legal notes were not read | CORRECTED | The footer's "Note legali" -> https://www.funzionepubblica.gov.it/it/note-legali/ -> 200, 85,886 bytes (8,498 characters, read whole): the CC-BY 3.0 clause quoted above; none of the search terms on automation or extraction occurs | Reuse allowed with the source named |
| 13 | Sicily's file: `id`, `Scadenza`, `URL`, `Titolo`, `Posti`, `EnteDitta`, `Sede`, `SedeCODISTATComune`; 3,141 bytes; "Last-Modified: Thu, 17 Mar 2022"; closing dates of February and March 2022; CC BY 4.0; byte ranges honoured | CONFIRMED | https://dati.regione.sicilia.it/download/dataset/offerte-lavoro/filesystem/offerte-lavoro_csv.csv with `Range: bytes=0-5999` -> 206, text/csv, `Content-Range: bytes 0-3140/3141`, `Last-Modified: Thu, 17 Mar 2022 10:01:40 GMT`: 18 rows, `EnteDitta` filled in all, closing dates 2022-02-15 to 2022-03-31, `URL` on lavoro.regione.sicilia.it. Licence on the catalogue record | 18 offers of early 2022, with the employer's name |
| 14 | The national catalogue: 3 records for the phrase "offerte di lavoro" | CONFIRMED | https://www.dati.gov.it/opendata/api/3/action/package_search?q=%22offerte+di+lavoro%22&rows=40 -> 200, 21,402 bytes, count 3: Regione Siciliana (CSV, JSON, TTL; CC BY 4.0; record of 2026-10-17), Provincia Autonoma di Trento ("Offerte di lavoro Eures - test #ODHB2019", ODS, CC0), Università di Torino (JSON, CC BY 4.0) | - |
| 15 | 5 records by title (offerte or annunci + lavoro, posti vacanti); 7 with bandi or concorsi | CONFIRMED | Second search -> count 5: the three, INPS "Posti vacanti per attivita economica 2005-2013" (a rate, a statistic) and the Turin history. Third search -> count 7: a hospital trust (three records), Regione Toscana (PDF), Comune di Milano 2018, two Apulian municipalities | - |
| 16 | No vacancy dataset of regional or national scope | NOT DISPROVED | Those searches, one more by title (count 2: the two Turin records) and data.europa.eu, first 30 results for "offerte di lavoro annunci" (Italy): the same records and a Turin file of internship adverts | - |
| 17 | Turin: "Annunci di lavoro e stage ..." (XML on unito.it, IODL 2.0, record changed 2026-11-28) and "the same university's older JSON" | CORRECTED | https://www.dati.gov.it/opendata/api/3/action/package_show?id=annunci-di-lavoro-e-stage-per-studenti-e-neolaureati-delluniversita-degli-studi-di-torino -> 200, 8,328 bytes: the notes quoted above, `issued` 2013-01-01, `modified` 2019-06-04, `frequency` UPDATE_CONT, holder "Città di Torino", harvested from aperTO; `metadata_modified` 2026-11-28. HEAD https://www.unito.it/sites/default/files/open_data_annunci_unijob.csv -> 403, `cf-mitigated: challenge` | The XML and CSV are a history since 2013, unreadable for a plain client today; the JSON is of 2025 |
| 18 | The Trento record is by its title a test file of 2019 | CONFIRMED | Its notes: "Contiene una selezione (test) di offerte di lavoro pubblicata nell'ambito della rete Eures"; not opened | - |
| 19 | Lazio's page lists offers handled by the employment centres, agencies and companies: title, "Sede di lavoro", "Data di pubblicazione", "Data di scadenza", a detail link; public without a login | CONFIRMED | https://regione.lazio.it/cittadini/lavoro/offerte-lavoro -> 200, 353,122 bytes: ten entries, each "Posizione lavorativa: ID ... ", "Sede di lavoro", "Data di pubblicazione", "Data di scadenza", "Vedi dettaglio"; newest 25/11/2026; no employer's name. "Numero pagine" is on the page; its figures were not re-read | - |
| 20 | The page advertises "AppLI l'IA del Ministero del Lavoro" | CONFIRMED | Same page: "Accedi ad AppLI l'IA del Ministero del Lavoro ... https://appli.lavoro.gov.it" | - |
| 21 | Lazio's terms were not read | CORRECTED | https://regione.lazio.it/note-legali -> 200, 121,894 bytes (23,744 characters, read whole): the two passages quoted above; "riprodurre" three times, "vietat" once; no occurrence of robot, automat, scrap, estrazion, banca dati | Personal, non-commercial use; copying what is obtained through the portal is expressly forbidden |
| 22 | Lazio: no feed found | NOT DISPROVED | https://regione.lazio.it/rss -> 200, 102,896 bytes, a page on the site's RSS service; whether it lists a feed of offers was not established | - |
| 23 | ClicLavoro Veneto's robots.txt: for every agent "Disallow: /documents/*"; a sitemap | CONFIRMED | https://www.cliclavoroveneto.it/robots.txt -> 200, text/plain, 89 bytes | - |
| 24 | InfoJobs.it is closed: "Questa piattaforma è ufficialmente chiusa e non più disponibile." | CONFIRMED | https://www.infojobs.it/ -> 200, text/html, 3,948 bytes, "InfoJobs - Grazie Italia": that sentence | - |
| 25 | Subito's robots.txt opens with "# It is expressively forbidden to use search robots or other automatic methods to access Subito.it. Only if Subito.it has given such permission can be accepted."; its rules for every agent: "Allow: /", then "Disallow: /vi/", "/vim/", "/li?", "/lim?", "/annunciutente/", "/utente/", "/hades/", "*/?o=*", "*&o=*" | CONFIRMED | https://www.subito.it/robots.txt -> 200, text/plain, 590 bytes: the comment (two lines), "User-agent: *", "Allow: /", 14 Disallow lines, then "#Pagination" with the two patterns and "#User profile" with "/utente/"; "User-agent: grapeshot" with an empty Disallow. The comment is no rule; the rules close later pages of every list and some older addresses | - |
| 26 | Subito's terms were not found | CORRECTED | The home page (https://www.subito.it/ -> 200, 163,270 bytes) links "Condizioni" -> https://info.subito.it/policies/condizioni-generali.htm -> 200, 77,269 bytes (44,692 characters, read whole): the two clauses quoted above; "Ultimo aggiornamento: 22 Settembre 2026" | Automated access and extraction are expressly forbidden by the terms |
| 27 | Subito's legal entity was not read | CORRECTED | Same terms, section 1: "Subito.it S.r.l. società di servizi informatici e telematici con sede legale in Via B. Crespi 19 (MI)"; section 10: "Adevinta Group (cui appartiene Subito.it S.r.l.)" | - |
| 28 | Subito: usable "no" | CONFIRMED | By the clause of the terms (claim 26) | - |
| 29 | Bakeca's robots.txt: for every agent "Content-signal: search=yes, ai-train=no" and closed sorted and filtered lists (`/*/sorting/*`, `/*/sort/*`, `/lws/filter/*`), `/*/tutte-le-categorie/*` except with a keyword, account actions; whole site closed to GPTBot, Yandex and "Screaming Frog SEO Spider" | CONFIRMED | https://www.bakeca.it/robots.txt -> 200, text/plain, 1,089 bytes: those, with "/*/SBSPONS/*", "/be/*", "/*/nope/true/*", "/info/antitruffe/" and others; a sitemap | - |
| 30 | Bakeca's job section and terms were not examined | UNVERIFIED | https://www.bakeca.it/info/regole -> 403, 14,453 bytes, a block page; host dropped | - |
| 31 | Register: registroimprese.it is "by InfoCamere SCpA"; a free search by company name or activity and province; "Il sistema suggerisce fino a 10 risultati affini alla ricerca" | CONFIRMED | https://www.registroimprese.it/ -> 200, 256,354 bytes: "RI-Ricerca Imprese Gratuita", "Nome Impresa o Attività", that sentence, "Provincia"; footer "© 2012 by InfoCamere SCpA", "Note Legali e Privacy Policy" | - |
| 32 | Lists: "Indirizzi Imprese" - "contiene denominazione e indirizzo completo della sede legale e, se esistenti e dichiarate dall'impresa, ulteriori informazioni come sito internet, recapito telefonico, indirizzo email (NON indirizzo domicilio digitale / PEC)"; "Esteso Imprese" adds tax code, REA number, employees, capital, activity, status | CONFIRMED | https://www.registroimprese.it/elenchi-di-imprese -> 200, 153,864 bytes: both descriptions, each "Per tutti gli utenti Telemaco e la Pubblica Amministrazione" | - |
| 33 | Selection by territory, activity, status, size, legal form, dates; registered offices only; "fino a 10.000 posizioni"; a CSV file; a quote before purchase | CONFIRMED | Same page: "CRITERI DI SELEZIONE ..."; "elenchi contenenti fino a 10.000 posizioni"; "un file di testo in formato csv"; "Prima di procedere con l'acquisto, è possibile conoscere il numero di corrispondenze trovate e il preventivo di costo"; "Solo sedi legali" | - |
| 34 | "i recapiti di contatto diretto (telefono, e-mail ordinaria, sito web) sono dati facoltativi e pertanto raramente presenti (meno del 10% delle imprese registrate)" | CONFIRMED | Same page, word for word | - |
| 35 | No Italian high-value dataset in "Companies and company ownership"; 696 Italian high-value datasets | CONFIRMED | data.europa.eu (Spain check, claim 72): Italy 696; none of the 24 in the category is Italian | - |
| 36 | The prices of extracts were not read | UNVERIFIED | https://www.registroimprese.it/telemaco -> 200, 164,271 bytes: no amount and no word of a price list | - |
| 37 | The register's legal notes were not read | UNVERIFIED | Not requested: the host's three requests were spent | - |
| 38 | INI-PEC is linked from the register's menu | CONFIRMED | "INI-PEC" occurs three times on the home page | - |
| 39 | The startup section answered with a human check | UNVERIFIED | Blocked: no request | - |
| 40 | Sicily's `URL` field leads to the region's own page for the offer | CONFIRMED | Claim 13 | - |
| 41 | Atoka: "i dati di oltre 6 milioni di aziende italiane"; "1.2 mln siti internet analizzati"; employees "aggiornato ogni trimestre da fonte INPS"; Cerved Group data | CONFIRMED | https://atoka.io/pages/it/atoka-api/ -> 200, 62,698 bytes: each phrase; footer "© 2026 SpazioDati S.r.l. ... Società soggetta a direzione e controllo da parte di Cerved Group" | - |
| 42 | In-recruiting: an XML feed per company for LinkedIn job wrapping; several feeds on request; address and key not stated in the note | CORRECTED | https://inrecruiting.freshdesk.com/support/solutions/articles/14000159312--2025-07-release-note -> 200, 172,956 bytes: "Inrecruiting provides a specific XML feed, which can be added to LinkedIn"; "each company can now, upon request to activate this feature, distribute job postings across multiple distinct XML feeds". The article it cites (`.../14000140221-linkedin-job-wrapping` -> 200, 195,789 bytes): the two sentences quoted above | No public feed: the feed is handed to each customer for LinkedIn. "Used here" is not sourced: drop |
| 43 | inPA keeps closed calls searchable; Sicily's file is a 2022 snapshot; INPS's vacancy table is a statistic | CONFIRMED | Claims 11, 13 and 15 | - |
| 44 | Archives of past adverts: none found as data | WRONG | https://www.dati.gov.it/sites/default/files/unito_gli-annunci-di-lavoro-per-studenti-e-laureati-e-dell-universita-di-torino.json -> 200, application/json; a capped read stopped at 2,000,000 bytes; a second read cut by the client after 600,000 bytes: 1,450 complete records, the fields and counts given above | An archive exists: Turin university's adverts since March 2013, with employers' names |
| 45 | Paid: "Indirizzi Imprese" lists - "un importo fisso di 5€, a cui vanno sommati 0,02€ per ogni posizione estratta nell'Elenco Indirizzi Imprese ... Gli importi sono esenti IVA. Ad esempio, un elenco con 100 posizioni avrà un prezzo di 7€" | CONFIRMED | Page of claim 32: "Il costo di un elenco è costituito da un importo fisso di 5€, a cui vanno sommati 0,02€ per ogni posizione estratta nell'Elenco Indirizzi Imprese, oppure 0,12€ per ogni posizione estratta nell'Elenco Esteso Imprese. Gli importi sono esenti IVA. Ad esempio, un elenco con 100 posizioni avrà un prezzo di 7€ per l'Elenco Indirizzi Imprese e di 17€ per l'Elenco Esteso Imprese." Buyers: Telemaco users and the public administration | - |
| 46 | Paid: "Esteso Imprese" lists - 5€ plus 0,12€ a company; 100 companies, 17€ | CONFIRMED | Same sentence | - |
| 47 | Paid: Atoka's APIs - no price published ("Contattaci per ottenere un token gratuito", "Richiedi informazioni") | CONFIRMED | Page of claim 41: both phrases; no amount (the one euro sign is the company's share capital) | - |
| 48 | Paid: extracts, accounts and company files through Telemaco - price not read | UNVERIFIED | Claim 36 | - |
| 49 | 4,266 EURES vacancies with a workplace in Italy | UNVERIFIED | EU-wide check, claim 1.11: not recounted | - |

## For a personal job search and applications

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| SIISL (national system) | unclear | Behind a personal digital-identity login (SPID, CIE); a script application; no terms read |
| inPA (public competitions) | yes | The legal notes it links license the content CC-BY 3.0 and say nothing against automated reading; web only, the list is filled by script; robots.txt closes `/wp-json/` |
| Sicily - "Offerte di Lavoro" file | yes | CC BY 4.0, no key - but 18 offers of early 2022 |
| Turin university - adverts since 2013 (JSON on the national catalogue; past adverts) | yes | CC BY 4.0 on its record, no key; employers named; no job titles |
| Turin university - history files on unito.it (past adverts) | yes | "Italian Open Data License 2.0" on its record - but the files answered a plain client with a challenge (403) |
| Trento - EURES test file | yes | CC0 on its record; a test selection of 2019; not opened |
| Lazio - regional offers page | no | "E' espressamente vietato modificare, copiare, distribuire, trasmettere, mostrare, rappresentare, riprodurre, pubblicare ... qualsiasi informazione ... ottenuti tramite il Portale" (the same notes allow viewing, downloading and printing for personal use) |
| The other regional portals | unclear | Not examined |
| InfoJobs.it | no | Closed: "Questa piattaforma è ufficialmente chiusa e non più disponibile." |
| Subito | no | "ogni eventuale utilizzo di robot, spider, scraper e/o ulteriori strumenti automatici per accedere al sito e/o per estrapolare i relativi dati, contenuti, informazioni è espressamente vietato" |
| Bakeca | unclear | Terms unread (a block page); robots.txt closes sorted and filtered lists to every agent |
| Indeed (it.indeed.com) | no | Its terms (EU-wide file); not requested here |
| LinkedIn | no | Its user agreement (EU-wide file); not requested here |
| Registro Imprese - free search | unclear | Legal notes unread; one company at a time |
| Registro Imprese - lists of companies | no | Paid: "un importo fisso di 5€, a cui vanno sommati 0,02€ per ogni posizione" |
| Atoka APIs | no | Sold on request: "Richiedi informazioni"; no price published |
| Employers' boards on In-recruiting | unclear | No public feed documented; the XML feed is handed to each customer |

Cliclavoro is left out of the table: it holds no vacancies.

## Found beyond the research

- **The Turin adverts file as an archive of past adverts** (see the corrections): employers by name and sector
  since March 2013, open, on the national catalogue's own address. A sister record holds internship adverts
  ("Gli annunci di stage per studenti e neolaureati/e dell'Università di Torino", JSON, CC BY 4.0; seen on
  data.europa.eu, not opened).
- **Subito's clause against robots, spiders and scrapers**, and its ban on aggregators, in terms last updated
  on 22 September 2026.
- **Lazio's legal notes** forbid copying what is obtained through the portal while allowing personal use.
- **inPA's legal notes are the Department's**, under CC-BY 3.0.
- www.unito.it and www.bakeca.it answered a plain client with a challenge or a block page (403) on a file and on
  a rules page; both were dropped at once.
- regione.lazio.it has a page on its RSS service (`/rss`); unread beyond its first lines.
