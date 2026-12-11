# Italy (IT) - free online job data sources: research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`, no added headers), one
capped GET per URL (2 MB, 30 s; one byte-range request), redirects not followed automatically and followed by
hand only where they stayed with the same publisher; web search for finding pages. No account, key or login was
used. Requests made, per host: www.dati.gov.it 3, www.inpa.gov.it 3, data.europa.eu 3 (shared with the Spain,
Portugal and Malta files), siisl.lavoro.gov.it 2 (robots.txt 404, the home page), www.cliclavoro.gov.it 2,
www.infojobs.it 2 (both answered with a closing notice), www.registroimprese.it 2, atoka.io 2 (one a redirect),
and 1 each to dati.regione.sicilia.it (a 6 kB range), www.lavoro.gov.it, www.subito.it (robots.txt),
info.subito.it (404), www.bakeca.it (robots.txt), www.cliclavoroveneto.it (robots.txt), regione.lazio.it,
inrecruiting.freshdesk.com and startup.registroimprese.it (a human-check page: host dropped).

## Takeaway

Italy has no free machine-readable source of vacancies, national or regional. The national system for matching
jobs is now SIISL (run by INPS for the Ministry of Labour, open to all citizens since 18 December 2024): its
offers sit behind a login with a personal digital identity (SPID or CIE) and its site gives a plain client an
empty script page; Cliclavoro has become an information site that points to SIISL; MyANPAL was switched off in
March 2025 (search summary). The national open data catalogue holds three small vacancy records - Sicily's
(3 kB, last changed in March 2022, CC BY 4.0, with the employer's name), a test file from Trento and a
university's adverts - and no region publishes its employment centres' offers as open data; Lazio shows 133
offers on web pages. The public-competitions portal inPA is web only, with its WordPress interface closed to
robots. Of the boards, InfoJobs.it is closed ("Questa piattaforma è ufficialmente chiusa"), and Subito's
robots.txt states that robots and other automatic methods are forbidden without its permission. On the employer
route the business register has no open data and no high-value dataset; it sells lists of companies as CSV
through Telemaco at 5 EUR plus 0.02 EUR a company (name, address and, where declared, website, telephone and
e-mail) - an official and cheap route to a list of employers, though few companies declare a website.

## Sources

### SIISL - Sistema Informativo per l'Inclusione Sociale e Lavorativa (national)
- Publisher: Ministero del Lavoro e delle Politiche Sociali; a search summary of INPS's pages says the platform
  was designed by the ministry and is run by INPS.
- Documentation: https://www.lavoro.gov.it/notizie/pagine/piattaforma-siisl-aperta-cittadini-e-imprese (the
  ministry's note of 18 December 2024); none for reading by program.
- Data or endpoint: https://siisl.lavoro.gov.it/
- Holds: job and training offers published by employers ("direttamente o attraverso i soggetti da loro
  delegati") and by employment agencies, matched to CVs by an "indice di affinità".
- Access: web application behind a login. "I cittadini italiani e stranieri possono infatti accedere alla
  piattaforma SIISL per navigare tra le offerte di lavoro o formazione a disposizione nel sistema ... Per farlo
  è sufficiente disporre di uno degli strumenti di certificazione della propria identità digitale, come ad
  esempio lo SPID o la CIE."
- Registration or key: a personal digital identity (SPID, CIE); not used.
- Cost: free.
- Licence or terms (exact wording, with URL): none read. robots.txt: none (404).
- Usable for own job search: unclear - the offers are behind a personal digital-identity login and no terms on
  automated reading were read; no feed, API or dataset was found.
- Volume: not read. On EURES 4,266 vacancies had a workplace in Italy on 2026-11-28 (EU-wide file).
- Update cycle: continuous.
- Seen on 2026-11-28: GET https://siisl.lavoro.gov.it/robots.txt -> 404; GET / -> 200, text/html, 12,990 bytes,
  a script application with no text for a plain client. GET of the ministry's note -> 200, 74,836 bytes.
- Caveats: search summaries (ministry and trade press, not opened) say that since 1 April 2026 employers'
  contribution benefits depend on publishing the vacancy on SIISL (ministerial decree no. 134 of 2026, with a
  trial phase to 30 November 2026) and that compulsory hiring notices moved to the platform on that date - so
  its vacancy base should be growing; none of that was read at source today.

### Cliclavoro
- Publisher: Ministero del Lavoro e delle Politiche Sociali.
- Data or endpoint: https://www.cliclavoro.gov.it/
- Holds: today an information site ("Tematiche", "Guide", "Barometro del lavoro", "Concorsi", news); its home
  page has no vacancy search and links out to SIISL and to "Servizi Lavoro"
  (`servizi.lavoro.gov.it/Public/login...`, a login).
- Access: web pages; no vacancy data found on it.
- Licence or terms (exact wording, with URL): robots.txt (https://www.cliclavoro.gov.it/robots.txt): for every
  agent "Content-Signal: search=yes,ai-train=no,use=reference" and "Allow: /"; the whole site is closed to named
  crawlers (Amazonbot, Bytespider, CCBot, ClaudeBot, GPTBot, anthropic-ai, Claude-Web, meta-externalagent and
  others).
- Usable for own job search: no vacancies on it - the lead that it is the national vacancy portal is out of
  date.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 4,703 bytes; GET / -> 200, text/html, 55,942 bytes.
- Caveats: the former open-data section of Cliclavoro was not looked for; nothing about it is on the home page.

### inPA - Portale del Reclutamento (public competitions)
- Publisher: Dipartimento della Funzione Pubblica.
- Documentation: https://www.inpa.gov.it/ ; FAQ and "Note legali" in the footer (not opened).
- Data or endpoint:
  `https://www.inpa.gov.it/bandi-e-avvisi/?text=&categoriaId=&regioneId=&status=&settoreId=&periodo=&ral=&ente=&page_num=0`
- Holds: calls and notices of public administrations; filters "Categoria", "Area geografica", "Stato" (Tutti,
  Aperto, Chiuso), "Settore", "Periodo di pubblicazione", "Salario" (bands from "Fino a 20.000 €" to "Oltre
  100.000") and "Ente di riferimento".
- Access: web only; the result list is filled in by script and is not in the HTML a plain client receives. No
  feed or dataset was found (nothing from inPA in the national catalogue).
- Registration or key: none to search; an account (SPID, CIE) to apply.
- Cost: free.
- Licence or terms (exact wording, with URL): legal notes not read. robots.txt
  (https://www.inpa.gov.it/robots.txt), all agents: "Disallow: /wp-admin/", "Disallow: /wp-login.php",
  "Disallow: /xmlrpc.php", "Disallow: /admin-area/", "Disallow: /wp-json/", "Allow: /wp-admin/admin-ajax.php".
- Usable for own job search: unclear - legal notes not read; the pages are open to robots, the site's WordPress
  JSON interface is closed to them.
- Volume: not read (the list did not render).
- Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 202 bytes; GET / -> 200, 149,296 bytes; GET of the
  list address -> 200, text/html, 98,490 bytes (filters, no results).
- Caveats: the status filter keeps closed calls searchable, so the portal is also a record of past public
  calls - by hand.

### Sicily - "Offerte di Lavoro" (Regione Siciliana, open data)
- Publisher: Regione Siciliana.
- Documentation: the record "Offerte di Lavoro" in the national catalogue (dati.gov.it; record changed
  2026-10-17).
- Data or endpoint: https://dati.regione.sicilia.it/download/dataset/offerte-lavoro/filesystem/offerte-lavoro_csv.csv
  (also `offerte-lavoro_ttl.ttl`).
- Holds: `id`, `Scadenza` (closing date), `URL` (the offer's page on lavoro.regione.sicilia.it), `Titolo`,
  `Posti` (number of posts), `EnteDitta` (the employer's or body's name), `Sede`, `SedeCODISTATComune`. No
  description, no occupation code, no registration number.
- Access: bulk file; byte ranges honoured.
- Registration or key: none. Cost: free.
- Licence or terms (exact wording, with URL): "Creative Commons Attribuzione 4.0 Internazionale (CC BY 4.0)"
  (catalogue record).
- Usable for own job search: yes by its licence - but the file is a stale extract.
- Volume: 3,141 bytes - under two dozen rows.
- Update cycle: none in practice: "Last-Modified: Thu, 17 Mar 2022"; closing dates in the rows are of February
  and March 2022.
- Seen on 2026-11-28: GET with `Range: bytes=0-5999` -> 206, text/csv, 3,141 bytes (the whole file).
- Caveats: the region's live vacancy pages were not examined.

### Other vacancy records in the national catalogue (dati.gov.it)
- Data or endpoint: `https://www.dati.gov.it/opendata/api/3/action/package_search?q=...`
- Holds, beyond Sicily's file: "Offerte di lavoro Eures - test #ODHB2019" (Provincia Autonoma di Trento; ODS;
  CC0 1.0; by its title a test file of 2019); "Annunci di lavoro e stage per studenti e
  neolaureati dell'Università degli Studi di Torino" (XML at
  `https://www.unito.it/sites/default/files/open_data_annunci_unijob.xml`, "Italian Open Data License 2.0";
  record changed 2026-11-28) and the same university's older JSON; "Posti vacanti per attivita economica
  2005-2013" (INPS; a statistic). For public competitions only scattered local records (a hospital trust,
  the municipality of Milan for 2018, two Apulian municipalities, a Tuscan consortium).
- Usable for own job search: yes by licence for the university feed (not fetched); nothing of regional or
  national scope.
- Seen on 2026-11-28: three catalogue searches -> 200 (count 3 for the phrase "offerte di lavoro"; 5 for titles
  with offerte/annunci + lavoro, posti vacanti; 7 for titles with bandi/concorsi).
- Caveats: data.europa.eu showed 1 Italian dataset for "job vacancies" (EU-wide file).

### Lazio - regional offers page
- Publisher: Regione Lazio.
- Data or endpoint: https://regione.lazio.it/cittadini/lavoro/offerte-lavoro (pages `?pagina=N`).
- Holds: "le offerte di lavoro e di tirocinio gestite dai Centri per l'impiego, dalle Agenzie per il lavoro,
  da az[iende]..."; per offer a title, "Sede di lavoro", "Data di pubblicazione", "Data di scadenza" and a
  detail link.
- Access: web only; public without a login. No feed or dataset found.
- Licence or terms (exact wording, with URL): not read.
- Usable for own job search: unclear - terms not read.
- Volume: "Numero pagine: 14 per 133 risultati."
- Seen on 2026-11-28: GET of the page -> 200, text/html, 353,122 bytes.
- Caveats: the page advertises "AppLI l'IA del Ministero del Lavoro" (https://appli.lavoro.gov.it) for people
  aged 18 to 35; not examined.

### The other regional employment portals (not examined)
- Veneto's ClicLavoro Veneto: only its robots.txt was read (https://www.cliclavoroveneto.it/robots.txt: for
  every agent "Disallow: /documents/*"; a sitemap). Friuli Venezia Giulia has an online search of the
  employment centres' and EURES offers and Tuscany publishes yearly hiring notifications, not offers, as open
  data (both from search summaries). Lombardy, Emilia-Romagna, Piedmont, Trento, Bolzano and the rest were not
  looked at. The national catalogue has no vacancy dataset of any of them.
- Usable for own job search: unclear - none examined.

### InfoJobs.it
- Publisher: InfoJobs (the notice names no legal entity).
- Data or endpoint: https://www.infojobs.it
- Holds: nothing any more. The site answers with a page titled "InfoJobs - Grazie Italia": "Questa piattaforma
  è ufficialmente chiusa e non più disponibile. Apprezziamo la Vostra fiducia, il Vostro impegno e il Vostro
  supporto durante tutto il nostro percorso e vi auguriamo il meglio per il vostro percorso professionale."
- Usable for own job search: no - the platform is closed.
- Seen on 2026-11-28: GET https://www.infojobs.it/robots.txt -> 200, text/html, 3,948 bytes, twice (that
  notice instead of a robots file).
- Caveats: the date of the closure was not read. The Spanish InfoJobs and its developer API are unaffected (see
  the Spain file).

### Subito (jobs section of the classifieds site)
- Publisher: Subito.it (legal entity not read).
- Documentation: none for reading by program; terms not found (`https://info.subito.it/policies/condizioni.htm`
  answered 404).
- Data or endpoint: https://www.subito.it (job adverts are one category of the classifieds; not requested).
- Access: web only.
- Licence or terms (exact wording, with URL): robots.txt (https://www.subito.it/robots.txt) opens with: "# It
  is expressively forbidden to use search robots or other automatic methods to access Subito.it. Only if
  Subito.it has given such permission can be accepted." Its rules for every agent: "Allow: /", then "Disallow:
  /vi/", "Disallow: /vim/", "Disallow: /li?", "Disallow: /lim?", "Disallow: /annunciutente/", "Disallow:
  /utente/", "Disallow: /hades/" and, under "#Pagination", "Disallow: */?o=*" and "Disallow: *&o=*".
- Usable for own job search: no - "It is expressively forbidden to use search robots or other automatic methods
  to access Subito.it."
- Volume: not read. Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 590 bytes; GET of the guessed terms address on
  info.subito.it -> 404, 21,857 bytes.
- Caveats: the statement is a comment in robots.txt, beside rules that allow the site and close paginated
  lists; the site's terms of use were not read. Scrapers of Subito are sold on apify.com (search results).

### Bakeca
- Only robots.txt was read (https://www.bakeca.it/robots.txt): for every agent "Content-signal: search=yes,
  ai-train=no" and a list of closed addresses (sorted and filtered lists `/*/sorting/*`, `/*/sort/*`,
  `/lws/filter/*`; `/*/tutte-le-categorie/*` except with a keyword; account actions); the whole site is closed
  to GPTBot, Yandex and "Screaming Frog SEO Spider". Its job section and terms were not examined.
- Usable for own job search: unclear - terms not read.

### Indeed (it.indeed.com) and LinkedIn
- Not requested. Indeed's terms forbid automated access and LinkedIn's user agreement forbids scraping (rows of
  the EU-wide prohibited file). Usable for own job search: no. In-recruiting's release note (below) records that
  "Starting July 30, 2025, the paid job board Monster + CareerBuilder has ceased operations in Europe".

### EURES
- 4,266 vacancies with a workplace in Italy on 2026-11-28 (EU-wide file) - few for the size of the country;
  nothing read today explains which national system feeds them.

### Official vacancy statistics
- Skipped by the brief.

## Through the employers

### Business register
- Publisher: the Registro Imprese of the Chambers of Commerce; the site registroimprese.it is "by InfoCamere
  SCpA" (its footer), with Telemaco as the service for paid data.
- Documentation: https://www.registroimprese.it/ ; https://www.registroimprese.it/elenchi-di-imprese
  ("Elenchi di imprese").
- Data or endpoint: the free search on the home page ("RI - Ricerca Imprese Gratuita": by company name or
  activity and province; "Il sistema suggerisce fino a 10 risultati affini alla ricerca"; not used); paid
  documents and lists through Telemaco.
- Holds: free - what the free search shows for a company was not read. Paid - extracts ("Visura camerale e
  certificato"), accounts, the file of deposited documents, and lists:
  - "Indirizzi Imprese": "contiene denominazione e indirizzo completo della sede legale e, se esistenti e
    dichiarate dall'impresa, ulteriori informazioni come sito internet, recapito telefonico, indirizzo email
    (NON indirizzo domicilio digitale / PEC)";
  - "Esteso Imprese": "oltre a quanto presente in Indirizzi Imprese, contiene Codice Fiscale (coincidente con
    il numero Registro Imprese), numero REA ..., numero addetti, capitale sociale, attività, stato impresa,
    eventuali dati economici".
  - Selection by territory (region, province, municipality, postcode), activity, company status, classes of
    capital, turnover and employees, legal form, dates of registration and cancellation; registered offices
    only; "fino a 10.000 posizioni" a list.
  - Against the eight minimum attributes: none is free in bulk or by API. The paid extended list carries name,
    registered office address, registration number, status, activity and number of employees; legal form and
    registration date are selection criteria.
  - Website, e-mail, telephone: in the paid lists, but "i recapiti di contatto diretto (telefono, e-mail
    ordinaria, sito web) sono dati facoltativi e pertanto raramente presenti (meno del 10% delle imprese
    registrate)".
- Access: free search one company at a time on the web; paid CSV lists and documents with a Telemaco account.
- Registration or key: a Telemaco account for anything paid.
- Cost: lists - "un importo fisso di 5€, a cui vanno sommati 0,02€ per ogni posizione estratta nell'Elenco
  Indirizzi Imprese, oppure 0,12€ per ogni posizione estratta nell'Elenco Esteso Imprese. Gli importi sono
  esenti IVA." Extracts: prices not read.
- Licence or terms (exact wording, with URL): not read ("Note Legali e Privacy Policy" in the footer).
- Usable for own job search: unclear for the free search (terms not read; one company at a time); the lists are
  a paid product (see Paid products).
- High-value dataset: **none.** On data.europa.eu the category "Companies and company ownership" holds no
  Italian dataset (Italy has 696 datasets flagged high-value, none in that category).
- Volume: not stated on the pages read (Atoka's page speaks of "oltre 6 milioni di aziende italiane").
- Update cycle: continuous.
- Seen on 2026-11-28: GET https://www.registroimprese.it/ -> 200, text/html, 256,354 bytes; GET
  /elenchi-di-imprese -> 200, 153,864 bytes. GET https://startup.registroimprese.it/isin/home -> 200, 58,471
  bytes: "Identificazione del browser non riuscita. Per accedere al sito desiderato è necessario dimostrare di
  essere un umano." with an image code - a human check; the host was dropped.
- Caveats: the register's section for innovative startups and SMEs (startup.registroimprese.it), which earlier
  references describe as offering free lists with websites, could not be read today. INI-PEC (the index of
  companies' certified e-mail addresses) is linked from the register's menu and was not examined. A chamber's
  page says bulk access needs a standard agreement, and a 2026 procurement notice shows access services to the
  register's databases being awarded to InfoCamere alone (both search summaries).

### Applicant-tracking vendors seen in the country

| Vendor | Local or international | Public feed for an employer's board (format, key?) | Documentation URL | Basis for "used here" |
|---|---|---|---|---|
| Inrecruiting (In-recruiting, Zucchetti group) | Local (Italy) | An XML feed per company exists for LinkedIn "Job Wrapping" ("Inrecruiting provides a specific XML feed, which can be added to LinkedIn"; "each company can now, upon request ..., distribute job postings across multiple distinct XML feeds"); its address and whether it is readable without a key are not in the note | https://inrecruiting.freshdesk.com/support/solutions/articles/14000159312--2025-07-release-note | The vendor's own help centre; no customer page was opened (that Zucchetti bought the Turin company is from search results) |

No other vendor's documentation was opened today (Altamira and others were not examined). The cross-border
vendors with public feeds are in the EU-wide file.

### Links to employers' own pages
- Sicily's file has a `URL` field, but it leads to the region's own page for the offer, and the file is stale.
- SIISL, inPA, the regional pages: not established (login or script pages).
- EURES: the vacancy record carries the employer's name and website where given (EU-wide file).

### Employer directories
- The register's paid "Indirizzi Imprese" list is the official directory with websites where declared (under a
  tenth of companies).
- The register's startup section (startup.registroimprese.it) - not readable today (human check).
- Atoka (SpazioDati, with Cerved Group data): "i dati di oltre 6 milioni di aziende italiane", fed among other
  things by "1.2 mln siti internet analizzati"; commercial (see Paid products).
- Not examined: Assintel's and Anitec-Assinform's member lists, the public-administration index (IPA) for
  public employers.

### Archives of past adverts
- None found as data. inPA keeps closed calls searchable by hand ("Stato: Chiuso"). Sicily's stale file is in
  effect a 2022 snapshot of about two dozen offers with employer names. INPS's "Posti vacanti per attivita
  economica 2005-2013" is a statistic. No search of Kaggle, Zenodo or university repositories was made.

## Paid products

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| "Elenchi di imprese - Indirizzi Imprese" (Registro Imprese through Telemaco; InfoCamere for the Chambers of Commerce) | A CSV list of companies chosen by territory, activity, status, size, legal form and dates: name, full registered-office address and, where declared, website, telephone, e-mail; up to 10,000 companies a list; a quote is shown before purchase | "un importo fisso di 5€, a cui vanno sommati 0,02€ per ogni posizione estratta nell'Elenco Indirizzi Imprese ... Gli importi sono esenti IVA. Ad esempio, un elenco con 100 posizioni avrà un prezzo di 7€"; as on the page on 2026-11-28 | "Per tutti gli utenti Telemaco e la Pubblica Amministrazione" (a Telemaco account) | https://www.registroimprese.it/elenchi-di-imprese |
| "Elenchi di imprese - Esteso Imprese" (same) | The same list plus tax code (the register number), REA number, number of employees, share capital, activity, company status and, where filed, economic figures | "un importo fisso di 5€, a cui vanno sommati ... 0,12€ per ogni posizione estratta nell'Elenco Esteso Imprese. Gli importi sono esenti IVA"; the page's example: 100 companies, 17€; as on the page on 2026-11-28 | Telemaco users and public administrations | https://www.registroimprese.it/elenchi-di-imprese |
| Extracts, accounts and company files (Registro Imprese through Telemaco) | One company's official extract ("Visura camerale"), filed accounts, deposited documents | Not read (the price pages were not opened; a chamber's page quotes fees of 4 to 8 EUR an extract - search summary) | Telemaco users | https://www.registroimprese.it/ |
| Atoka Sales API / Evolution API (SpazioDati, with Cerved Group data) | Company records of "oltre 6 milioni di aziende italiane": registered office, legal form, Ateco code, start date, turnover, employees "aggiornato ogni trimestre da fonte INPS", ownership, and data taken from company websites | Not published ("Contattaci per ottenere un token gratuito", "Richiedi informazioni"); as on the page on 2026-11-28 | Not stated (contact) | https://atoka.io/pages/it/atoka-api/ |

Checked and nothing sold: (2) the employment service - no paid or partner feed of SIISL was found. (3) The
largest board - InfoJobs.it is closed; no data or API product of Subito was found (its terms were not read).
Scrapers of Subito sold on apify.com are third parties' (search results, not opened). openapi.it's company API
turned up in search with per-call prices on a deprecated page; not opened. Cross-border data vendors are left to
the EU-wide file.

## Not free or not allowed

- SIISL: behind a personal digital-identity login.
- Subito: robots and other automatic methods forbidden without permission (robots.txt).
- Indeed, LinkedIn: forbidden by their terms (EU-wide file).
- InfoJobs.it: closed.
- inPA: the WordPress JSON interface is closed to every robot.
- Registro Imprese: nothing free in bulk; lists and extracts are paid; the startup section asked for a human
  check.

## Gaps

- **SIISL**: nothing read from the platform (login; script page): fields, volume, terms, whether an
  interoperability interface for third parties exists. The decree of 2026 on publishing vacancies there was not
  read at source.
- **Cliclavoro**: whether any open-data section survives. **inPA**: legal notes; the list did not render, so
  volume and fields are unknown.
- **Regions**: only Lazio's page and Sicily's file were seen; Veneto, Lombardy, Emilia-Romagna, Piedmont,
  Tuscany, Friuli Venezia Giulia, Trento, Bolzano and the others were not examined; the Trento and Turin
  records were not fetched.
- **Boards**: Subito's terms of use; Bakeca's job section and terms; boards not checked: Helplavoro, Jobrapido,
  the newspapers' job sites, Jooble.
- **Register**: what the free search returns; legal notes; extract prices; INI-PEC; the startup lists.
- **Vendors**: one release note read; Altamira, Zucchetti's own HR suite and others not examined.
- **Archives**: none found; research repositories not searched.
