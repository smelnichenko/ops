# Greece (GR) - free online job data sources: research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`, no added headers, one
capped GET per URL, redirects not followed automatically; followed by hand where they stayed on the same site)
and web search for finding pages. No account, key or login was used; no API key was requested. Requests made,
per host: www.dypa.gov.gr 7 (two of them a second read of the terms and a redirect), opendata.businessportal.gr 7
(two of them second reads), data.europa.eu 5, diavgeia.gov.gr 4, opendata-api.businessportal.gr 3 (documentation
only), www.jobfind.gr 3, data.gov.gr 2 (robots.txt twice), mitos.gov.gr 2, www.findbiz.gr and findbiz.gr 2 each
(redirects), and 1 each to www.kariera.gr, www.skywalker.gr, www.asep.gr, publicity.businessportal.gr (robots.txt
only), www.xe.gr (405, CAPTCHA) and elevategreece.gov.gr (403).

This pass is run by Claude. Where a robots.txt shuts out Anthropic's agents by name with "Disallow: /"
(data.gov.gr, www.kariera.gr, www.skywalker.gr), or closes the whole site to every agent (www.asep.gr,
publicity.businessportal.gr), nothing but robots.txt was requested from that host.

## Takeaway

No Greek source hands out private-sector vacancies as data. The employment service (DYPA) has a search form on
its site and no dump, API or vacancy feed; its terms do not mention robots and allow isolated copies for
strictly personal use. What is open by program is the public sector: the transparency portal Diavgeia answers
without a key and lists every "notice for the filling of posts" of public bodies (5,697 in the last six
months), though its robots.txt closes the addresses of the documents themselves. Of the boards read, Jobfind.gr
forbids bots in its terms; Kariera.gr and Skywalker.gr could not be read beyond robots.txt, and xe.gr answered
with a CAPTCHA. For the employer route Greece is better placed: the business register (GEMI) has a documented
API under ODC-BY-1.0 whose company record carries a website (`url`) and an `email` field, and search by
activity code - but only with a key the register issues after accepting a request, and with no bulk file.

## Sources

### Δ.ΥΠ.Α. (DYPA) - vacancy search on dypa.gov.gr
- Publisher: Δημόσια Υπηρεσία Απασχόλησης (Δ.ΥΠ.Α.; Public Employment Service, DYPA), Εθνικής Αντιστάσεως 8,
  Άλιμος. The lead "formerly OAED" fits what the site shows: it links its "Προηγούμενος Ιστότοπος" (previous
  site) at prev2016.oaed.gr and its Diavgeia address is `diavgeia.gov.gr/f/oaed`.
- Documentation: none for reading by program. Terms: "Όροι Χρήσης - Προσωπικά Δεδομένα - Κανόνες Ασφαλείας
  Διαδικτυακής Πύλης",
  https://www.dypa.gov.gr/oroi-xrisis-prosopika-dedomena-kanones-asfalias-diadiktiakis-pylis
- Data or endpoint: the page "Ψάχνω για... Θέση Εργασίας" (I am looking for... a job),
  https://www.dypa.gov.gr/psakhno-ghiathesi-erghasias , leads to "Hot Jobs" (`/el/hotjobs`, not opened) and to
  "Όλες οι Θέσεις Εργασίας" (all vacancies), https://www.dypa.gov.gr/anazitisi-thesis-ergasias . The home page
  also links "JOBmatch" (`/jobmatch`, not opened) and two feeds, `/feed` and `/feed-pr` (site news by their
  place in the page; not opened). No open-data dump, documented API or vacancy feed was found.
- Holds: the all-vacancies page is a search form with three criteria - "Ειδικότητα" (specialty), "Περιφερειακή
  Ενότητα" (regional unit; 74 listed) and "Εντός προγράμματος / Εκτός προγράμματος / Εντός & εκτός
  προγράμματος" (inside / outside / inside and outside a subsidy programme). The page's HTML holds no vacancy:
  results come only after a search. Fields of a vacancy were therefore not seen.
- Access: web only.
- Registration or key: none to open the form (searching not tried).
- Cost: free.
- Licence or terms (exact wording, with URL): the terms page above: "Ρητά απαγορεύεται οποιαδήποτε εμπορική
  χρήση του περιεχομένου της διαδικτυακής πύλης, όπως και οποιαδήποτε άλλη χρήση αυτού χωρίς την προηγούμενη
  γραπτή άδεια της ΔΥΠΑ." (any commercial use of the portal's content is expressly forbidden, as is any other
  use of it without DYPA's prior written permission); "απαγορεύεται ρητά η αναπαραγωγή, αναδημοσίευση,
  αντιγραφή, αποθήκευση, πώληση, μετάδοση, διανομή, έκδοση, εκτέλεση, φόρτωση (download), μετάφραση,
  τροποποίηση με οποιονδήποτε τρόπο, τμηματικά ή περιληπτικά αυτών χωρίς την προηγούμενη ρητή συναίνεση της
  ΔΥΠΑ. Κατ’ εξαίρεση επιτρέπεται η μεμονωμένη αποθήκευση και αντιγραφή τμημάτων του περιεχομένου σε απλό
  προσωπικό υπολογιστή για αυστηρά προσωπική χρήση χωρίς πρόθεση εμπορικής ή άλλης εκμετάλλευσης και πάντα υπό
  την προϋπόθεση της αναγραφής της πηγής προέλευσής του" (reproduction, copying, storing, downloading and the
  like are expressly forbidden without DYPA's prior express consent; by exception, isolated storing and copying
  of parts of the content on a simple personal computer for strictly personal use, with no commercial or other
  exploitation and with the source named, is allowed). The terms have no clause on robots, scripts or automated
  queries. robots.txt (https://www.dypa.gov.gr/robots.txt), whole file: "User-agent: * Disallow:" (nothing
  closed).
- Usable for own job search: unclear - strictly personal copies of parts are allowed in so many words and
  robots.txt closes nothing, but "any other use" needs written permission and nothing says whether a program's
  regular reading counts as "isolated" copying.
- Volume: not stated on the pages read. A press release of June 2024 spoke of more than 3,000 postings on "Hot
  Jobs" (search summary of a news site; third party).
- Update cycle: not stated.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 24 bytes; GET / -> 200, text/html, 174,370 bytes; GET
  of the terms -> 200, 99,042 bytes (read twice: the first print was cut short); GET
  /el/psakhno-ghiathesi-erghasias -> 302 to /psakhno-ghiathesi-erghasias -> 200, 62,026 bytes; GET
  /anazitisi-thesis-ergasias -> 200, 75,798 bytes.
- Caveats: the result list is filled by script; how it is fetched was not looked at. Seven requests went to this
  host, more than the three kept for job boards.

### Diavgeia - notices for the filling of public posts (open data API)
- Publisher: Υπουργείο Ψηφιακής Διακυβέρνησης (Ministry of Digital Governance), "ΠΡΟΓΡΑΜΜΑ ΔΙΑΥΓΕΙΑ" (the
  programme under which public bodies must post their acts online).
- Documentation: https://diavgeia.gov.gr/api/help - a script page; a plain client gets only its shell (no text
  of the documentation).
- Data or endpoint: `https://diavgeia.gov.gr/opendata/types.json` (the types of act) and
  `https://diavgeia.gov.gr/opendata/search.json?type=Γ.3.1&size=1` (search).
- Holds: acts of public bodies by type. The type list has "Γ.3.1 ΠΡΟΚΗΡΥΞΗ ΠΛΗΡΩΣΗΣ ΘΕΣΕΩΝ" (notice for the
  filling of posts), "Γ.3.2 ΠΙΝΑΚΕΣ ΕΠΙΤΥΧΟΝΤΩΝ, ΔΙΟΡΙΣΤΕΩΝ & ΕΠΙΛΑΧΟΝΤΩΝ" (lists of successful candidates) and
  "Γ.3.3 ΔΙΟΡΙΣΜΟΣ" (appointment). One record of type Γ.3.1 carried: `subject` (the notice's title, here a
  call for one fixed-term post in a research project), `protocolNumber`, `issueDate`, `organizationId`,
  `unitIds`, `signerIds`, `decisionTypeId`, `thematicCategoryIds`, `extraFieldValues.vacancyOpeningType`, `ada`
  (the act's number), `publishTimestamp`, `status`, `url`
  (`https://diavgeia.gov.gr/luminapi/api/decisions/<ada>`) and `documentUrl`
  (`https://diavgeia.gov.gr/doc/<ada>`; the notice itself, a document). The employer is an organisation
  identifier, not a name; no occupation code, place or deadline field.
- Access: API (JSON), paged (`page`, `size`).
- Registration or key: none - both requests answered without one.
- Cost: free.
- Licence or terms (exact wording, with URL): not read - the site's terms link ("Όροι χρήσης – Πολιτική
  Προστασίας Προσωπικών Δεδομένων") is part of the script page. robots.txt (https://diavgeia.gov.gr/robots.txt),
  whole file: "User-agent: * Disallow: /decision/view Disallow: /doc/* Disallow: /luminapi/api/decisions/*
  Disallow: /f/all/ada/*".
- Usable for own job search: unclear - the search API answers without a key and robots.txt leaves `/opendata/`
  open, but no terms were read, and robots.txt closes to every agent the two addresses a search answer points
  to for the notice itself (`/doc/*`, `/luminapi/api/decisions/*`).
- Volume: 5,697 acts of type Γ.3.1 in the window the API applied by itself (the answer's `query`:
  `submissionTimestamp` and `issueDate` from 2026-06-01 to 2026-11-28, status "Αναρτημένη" - posted).
- Update cycle: continuous (the record seen was published on 2026-11-27).
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 120 bytes; GET /api/help -> 200, text/html, 22,187
  bytes (shell only); GET /opendata/types.json -> 200, application/json, 5,743 bytes; GET the search above ->
  200, application/json, 2,006 bytes, `"total": 5697`, one record.
- Caveats: public bodies only, and the title is free text - a notice may cover one research post or thousands
  of posts. The page shell carries a notice "Λόγω έκτακτης τεχνικής συντήρησης αυτή την στιγμή η αναζήτηση
  πράξεων είναι δυνατή μόνο βάσει του ΑΔΑ" (because of emergency maintenance, search is possible only by act
  number); whether it is shown to visitors today is not known - the API search did answer.

### ΑΣΕΠ (ASEP) - public-sector recruitment
- Publisher: Ανώτατο Συμβούλιο Επιλογής Προσωπικού (ΑΣΕΠ; Supreme Council for Civil Personnel Selection).
- Documentation: none found for reading by program (web search: no feed, API or developer page).
- Data or endpoint: https://www.asep.gr (not opened beyond robots.txt). Three datasets published by ΑΣΕΠ on the
  national open data portal are in the next block.
- Holds: the council's notices of competitions (not examined).
- Access: web only. Registration or key: not examined. Cost: free.
- Licence or terms (exact wording, with URL): robots.txt (https://www.asep.gr/robots.txt), whole file:
  "User-agent: * Disallow: / Disallow: /*.xls$ Disallow: /*.zip$ Disallow: /*.rar$ Disallow: /*.pdf$".
- Usable for own job search: no - robots.txt: "User-agent: * Disallow: /" (the whole site is closed to every
  agent).
- Volume: not read. Update cycle: not read.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 101 bytes. Nothing else was requested.
- Caveats: ASEP's notices are also acts of a public body, so they should appear on Diavgeia under type Γ.3.1;
  this was not checked.

### data.gov.gr - vacancy datasets on the national open data portal
- Publisher: the national open data portal (Ministry of Digital Governance), read here only through its
  catalogue on data.europa.eu (catalogue id `data-gov-gr`).
- Documentation: https://data.gov.gr was not opened (see robots.txt below).
- Data or endpoint: three datasets of publisher "ΑΣΕΠ": "Προκηρύξεις (για θέσεις εργασίας)" (notices (for
  jobs)), data.europa.eu id `2ed4b0d6-4158-4cc8-9987-f1c7175e7586`, landing page
  https://data.gov.gr/dataset/prokhry3eis-gia-8eseis-ergasias ; and two shown by data.europa.eu only under
  machine-translated titles, id `4a9bf918-a9dd-4036-a2a5-e2431cbe00ba` ("Pozvánky (na pracovní místa)" -
  invitations (for jobs); 2 files, format JSPX) and id `4e7a492a-7764-4f23-8ab2-aec4230ca713` ("Anunțuri
  (pentru locuri de muncă)" - announcements (for jobs); 1 file).
- Holds: the first is 45 files (PDF and RAR), each one ASEP notice with its number in the title - for example
  "3Κ/2018 Πλήρωση με σειρά προτεραιότητας 8.166 θέσεων ΠΕ, ΤΕ, ΔΕ και ΥΕ σε διάφορους φορείς" (filling of 8,166
  posts in various bodies), "15Κ/2017 Πλήρωση με σειρά προτεραιότητας 335 θέσεων ΠΕ και ΤΕ στον ΟΑΕΔ"; the
  numbers seen run from 2016 to 2019. Description: "Προκηρύξεις πλήρωσης θέσεων προσωπικού." Keywords include
  "Από μετάπτωση" (from migration) and "repository.data.gov.gr". It is an archive, not a live list.
- Access: files on data.gov.gr (for example
  `https://data.gov.gr/dataset/2ed4b0d6-4158-4cc8-9987-f1c7175e7586/resource/509d61ec-42db-46e6-bea8-7c778841c4a4/download/2019-4k.pdf`,
  392,506 bytes by the record). No file was fetched.
- Registration or key: none stated in the record.
- Cost: free.
- Licence or terms (exact wording, with URL): every file of the record: "Creative Commons Attribution 4.0
  International" (`CC_BY_4_0`). The portal's robots.txt (https://data.gov.gr/robots.txt): for every agent
  "Disallow: /api/", "Disallow: /revision/", "Disallow: /stats/", "Disallow: /dataset/rate/", "Disallow:
  */dataset/*?*q=" and the other filtered dataset, organisation and group listings, "Crawl-delay: 10", with the
  plain paged lists allowed ("Allow: /dataset/?page="); and "Disallow: /" for named agents, among them "HTTrack,
  Wget, curl, libwww-perl, Nutch, Scrapy, Java, python-requests, Go-http-client", "GPTBot", and "ClaudeBot,
  Claude-User, Claude-SearchBot, Claude-Web, anthropic-ai".
- Usable for own job search: yes by licence (CC BY 4.0) for the old ASEP notices - but robots.txt shuts out
  common program clients by name (curl, Java, python-requests, Go-http-client) and closes the catalogue API to
  every agent.
- Volume: 45 files in the notices dataset; update frequency "not planned"; record modified 2026-11-26.
- Update cycle: none planned.
- Seen on 2026-11-28: GET https://data.gov.gr/robots.txt -> 200, text/plain, 3,373 bytes (requested twice; no
  other request to the host, since the client used is named in it). On data.europa.eu: a search for "θέσεις
  εργασίας ΔΥΠΑ" limited to Greece -> 200, 902 hits, the three ASEP records among the first twelve, the rest
  of those twelve unrelated (work permits, parking places, tree positions); GET of the record `2ed4b0d6-...` ->
  200, application/json, 92,441 bytes.
- Caveats: no dataset of the employment service's vacancies appeared among the twelve results read; the other
  890 hits were not paged through. A news item on data.europa.eu (search result) says the portal was relaunched
  with more than 22,000 datasets.

### Jobfind.gr
- Publisher: ΒΑΔΑΣΗΣ Α. - ΠΑΤΟΥΧΑΣ Λ. Ο.Ε., Γληνού 32, Θεσσαλονίκη (named in the terms).
- Documentation: terms of use, https://www.jobfind.gr/content/GR/Oroi_Hrisis
- Data or endpoint: https://www.jobfind.gr/JobAdsSearch/GR/Theseis_Ergasias (list; not opened); the home page
  links a feed, `http://www.jobfind.gr/rss/rssjobfind_recentads.ashx` (recent adverts by its name; not
  requested), and a list of vacancies by company, `/companies/list/all/gr/etaireies` (not opened).
- Holds: adverts of private employers (not examined).
- Access: web pages and an RSS feed linked from both pages read.
- Registration or key: none to browse. Cost: free for job seekers.
- Licence or terms (exact wording, with URL): terms, 4.2: "Η Ιστοσελίδα σας παρέχει περιορισμένη, μη
  αποκλειστική, και ελεύθερα ανακλητέα άδεια χρήσης για χρήση, παρακολούθηση, εκτύπωση ή κατέβασμα του
  περιεχομένου της Ιστοσελίδας για αυστηρά προσωπική σας χρήση [...] Συγκεκριμένα η περιορισμένη άδεια δεν
  περιλαμβάνει το δικαίωμα να: [...] (ε) χρησιμοποιείτε bots, spiders, crawlers ή οποιοδήποτε παρεμφερές
  εργαλείο πρόγραμμα ή εφαρμογή, ή προβείτε σε οποιαδήποτε ενέργεια που ενδέχεται να υποβάλει ασυνήθιστο ή
  δυσανάλογο βάρος στα πληροφοριακά μας συστήματα και στην υποδομή της Ιστοσελίδας." (a limited licence for
  strictly personal use, which does not include the right to use bots, spiders, crawlers or any similar tool,
  program or application). 4.3: "η Jobfind, απαγορεύει την εξαγωγή ή/και επαναχρησιμοποίηση του συνόλου ή
  ουσιώδους μέρους του περιεχομένου της βάσης δεδομένων" and "δεν επιτρέπεται η επανειλημμένη και συστηματική
  εξαγωγή ή/και επαναχρησιμοποίηση ουσιωδών ή επουσιωδών μερών του περιεχομένου της βάσης δεδομένων" (Jobfind
  forbids extraction or re-use of the whole or a substantial part of the database; repeated and systematic
  extraction of even insubstantial parts is not allowed). robots.txt (https://www.jobfind.gr/robots.txt), whole
  file: "User-agent: * Allow: /".
- Usable for own job search: no - 4.2(ε): the licence does not include the right to "χρησιμοποιείτε bots,
  spiders, crawlers ή οποιοδήποτε παρεμφερές εργαλείο πρόγραμμα ή εφαρμογή".
- Volume: not read. Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 23 bytes; GET / -> 200, text/html, 70,421 bytes; GET
  of the terms -> 200, text/html, 133,887 bytes.
- Caveats: the terms and robots.txt disagree (robots.txt admits every agent); the terms are the stricter text.
  The site offers an RSS feed while its terms forbid programs - the feed's own terms, if any, were not found.

### Kariera.gr
- Publisher: not read (a search summary names "Kariera Group", with boards in other countries).
- Documentation: none found for reading. A help-centre article of the vendor Workable, "Integrating with
  Kariera.gr" (search result, not opened), describes an API key from the employer's Kariera account for
  posting adverts - the employers' side.
- Data or endpoint: https://www.kariera.gr (not opened beyond robots.txt).
- Access: web only as far as found. Registration or key: not examined. Cost: free for job seekers.
- Licence or terms (exact wording, with URL): terms not read. robots.txt (https://www.kariera.gr/robots.txt):
  two groups for every agent - "User-agent: * Content-Signal: search=yes,ai-train=no,use=reference Allow: /"
  and "User-agent: * Allow: / Allow: /*?*remote=FULLY_REMOTE,PARTIALLY_REMOTE,TEMPORARILY_REMOTE Disallow:
  /admin/ Disallow: /api/ Disallow: /*.json Disallow: /*?*seniority= Disallow: /*?*industry= Disallow:
  /*?*company= Disallow: /*?*salary= Disallow: /*?*event= Disallow: /*?*,"; then "Disallow: /" for more than thirty
  named agents, among them ClaudeBot, anthropic-ai, Claude-Web, GPTBot, CCBot, Amazonbot, Bytespider; "Sitemap:
  https://www.kariera.gr/sitemap.xml".
- Usable for own job search: unclear - terms not read; robots.txt leaves advert and plain list pages open to
  every agent and closes `/api/`, `*.json` and lists filtered by seniority, industry, company or salary.
- Volume: not read. Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 3,034 bytes. Nothing else was requested: the file
  shuts out Anthropic's agents by name.
- Caveats: scrapers of the site are sold on apify.com (search result); they are not an offer of the board.

### Skywalker.gr
- Publisher: not read.
- Documentation: none found for reading.
- Data or endpoint: https://www.skywalker.gr (not opened beyond robots.txt). robots.txt lists four sitemaps:
  `https://www.skywalker.gr/sitemaps/index/sitemap-index.xml`, `.../sitemap-companies-index.xml`,
  `.../sitemap-big-ads-index.xml` and `.../sitemap-big-ads-archived-index.xml` (adverts, companies and archived
  adverts by their names; none requested).
- Access: web only as far as found. Registration or key: not examined. Cost: free for job seekers.
- Licence or terms (exact wording, with URL): terms not read (a web search returned only their introduction).
  robots.txt (https://www.skywalker.gr/robots.txt): for every agent "Content-Signal:
  search=yes,ai-train=no,use=reference Allow: /" and a second group closing `/manage/`, `/emails/`, storage
  folders, the login and password pages, "Disallow: /*/apply", "Disallow: /*/contact", "Disallow:
  /*/delete-account"; "Disallow: /" for about thirty named agents, among them ClaudeBot, anthropic-ai, Claude-Web, GPTBot,
  CCBot; at the end "User-agent: ClaudeBot Crawl-delay: 10" and "User-agent: Claude-SearchBot Crawl-delay: 5".
- Usable for own job search: unclear - terms not read; robots.txt leaves advert pages open to every agent and
  closes only the apply, contact and account addresses.
- Volume: not read. Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 3,785 bytes. Nothing else was requested: the file
  shuts out Anthropic's agents by name.
- Caveats: a scraper's listing on apify.com says the site sits behind a Cloudflare challenge (search result;
  third party, not tested).

### xe.gr (Χρυσή Ευκαιρία) and the boards that are the same everywhere
- xe.gr: GET https://www.xe.gr/robots.txt -> **405**, an HTML page titled "Human Verification" (an AWS WAF
  challenge with a CAPTCHA script), 2,107 bytes. The host was dropped. Usable for own job search: unclear - the
  site refused this client; no terms read.
- Indeed and LinkedIn: see the EU-wide file (both forbid automated reading in their terms).

### EURES
- 208 vacancies with a workplace in Greece were on the EURES portal on 2026-11-28 (EU-wide file) - far fewer
  than the employment service's own pages suggest. DYPA's site has a EURES section (`/eures`, not opened).

### Official vacancy statistics
- Skipped by the brief.

## Through the employers

### Business register
- Publisher: Κεντρική Υπηρεσία Γ.Ε.ΜΗ. (the central service of the General Commercial Registry, ΓΕΜΗ / GEMI),
  at the Κεντρική Ένωση Επιμελητηρίων Ελλάδος (ΚΕΕΕ; Union of Hellenic Chambers of Commerce).
- Documentation: https://opendata.businessportal.gr/ (about), https://opendata.businessportal.gr/techdocs/
  (technical documentation), https://opendata-api.businessportal.gr/opendata/docs/ (Swagger screen) and the
  specification it loads, https://opendata-api.businessportal.gr/api-docs (Swagger 2.0, "ΓΕΜΗ Open Data",
  version 1.0.0).
- Data or endpoint: `https://opendata-api.businessportal.gr/api/opendata/v1` - `GET /companies` (search),
  `GET /companies/{arGemi}` (one company), `GET /companies/{arGemi}/documents`, `GET /metadata/...` (activities,
  legal types, statuses, prefectures, municipalities, register offices). No data endpoint was called.
- Holds: by the specification, the `Company` record has `arGemi` (register number), `afm` (tax number),
  `coNameEl`, `coNamesEn`, `coTitlesEl`, `coTitlesEn`, `municipality`, `prefecture`, `city`, `street`,
  `streetNumber`, `zipCode`, `poBox`, **`url`**, **`email`**, `isBranch`, `objective`, `legalType`,
  `gemiOffice`, `assemblySubjects`, `incorporationDate`, `lastStatusChange`, `status`, `autoRegistered`,
  `activities` (each with `activity`, `type`, `dtFrom`, `dtTo`; the activity list carries `kadVersion`),
  `persons` (name, role, dates, percentage), `capital`, `stocks`, `branch`. Against the eight minimum
  attributes: name, status, registration date, address, legal form, registration number and activity code are
  all there; the Member State is not a field. Beyond them: website, e-mail, tax number, purpose, persons and
  capital. No telephone and no number of employees.
- Access: **API only** (JSON). The search takes `arGemi`, `afm`, `name`, `legalTypes`, `gemiOffices`,
  `municipalities`, `prefectures`, `statuses`, `isActive`, `activities`, `resultsSortBy`, `resultsOffset`,
  `resultsSize` - so companies can be listed by activity code and place, page by page. No bulk file was found.
- Registration or key: a key in the header `api_key`. "Θα πρέπει να συμπληρώσει την φόρμα εγγραφής (register)
  και αφού η ΚΥ ΓΕΜΗ αποδεχτεί το αίτημα πρόσβασης να παραλάβει ειδικό api_key" (one fills in the registration
  form and, after the central service accepts the access request, receives a key). The form at
  https://opendata.businessportal.gr/register/ is drawn by script and showed only "Loading…". The Swagger
  screen works with a published test key ("το δοκιμαστικό κλειδί api-docs-key"), "υπόκειται σε περιορισμένο
  αριθμό κλήσεων ανά IP" (limited calls per IP), and "Δεν υποκαθιστά [...] τη διαδικασία αιτήματος πρόσβασης"
  (it does not replace the access request). It was not used.
- Cost: free (no price is named anywhere on the portal).
- Licence or terms (exact wording, with URL): https://opendata.businessportal.gr/license/ : "Η χρήση των API
  και τα ανοικτά δεδομένα ΓΕΜΗ χορηγούνται με άδεια ODC-BY-1.0" (the use of the APIs and GEMI's open data are
  granted under ODC-BY-1.0). The home page: "ώστε οποιοσδήποτε ενδιαφερόμενος να μπορεί να αναπτύξει τρίτες
  υπηρεσίες με χρήση αυτών των δεδομένων" (so that anyone interested can build third-party services with these
  data) and "Η αίτηση πρόσβασης και η έναρξη χρήσης των API σημαίνουν την πλήρη αποδοχή του χρήστη" (the access
  request and the start of use mean the user's full acceptance). The register's public search site,
  publicity.businessportal.gr, has robots.txt "User-agent: * Disallow: /*" (whole file).
- Usable for own job search: yes by its licence (ODC-BY-1.0) - but only with a key the register grants on
  request; none was requested, so who is accepted is not known.
- High-value dataset: yes as a catalogue entry - data.europa.eu lists "Γενικό Εμπορικό Μητρώο (ΓΕΜΗ)" (id
  `02673dbf-fe3d-4501-97b5-7e92ee9faf03`, issued 2026-01-30) as high-value, category "Companies and company
  ownership", applicable legislation Regulation (EU) 2023/138, landing page https://opendata.businessportal.gr/ -
  with no file attached. So Greece publishes it as an API behind an approved key and without a bulk download.
- Volume: not stated.
- Update cycle: not stated.
- Seen on 2026-11-28: opendata.businessportal.gr - /robots.txt -> 404; / -> 200, 13,906 bytes; /license/ -> 200,
  9,406 bytes; /techdocs/ -> 200, 15,617 bytes; /register/ -> 200, 9,597 bytes. opendata-api.businessportal.gr -
  /opendata/docs/ -> 200, 4,008 bytes (header `Swagger-API-Docs-URL: /api-docs`, server "kong/3.9.0");
  /api-docs -> 200, application/json, 39,966 bytes. data.europa.eu - the record above -> 200, 10,636 bytes.
- Caveats: third parties disagree on who gets a key: one directory says "a free api_key", a vendor's guide says
  only public bodies and financial institutions may sign up, and one puts the limit at 8 requests a minute
  (search summaries; none confirmed on the register's pages, which say "anyone interested"). Whether `url` and
  `email` are filled for many companies is not known.

### Applicant-tracking vendors seen in the country

| Vendor | Local or international | Public feed for an employer's board (format, key?) | Documentation URL | Basis for "used here" |
|---|---|---|---|---|
| (none listed) | - | - | - | No vendor's own documentation or customer page for Greece was opened today. Workable, founded in Greece, is in the EU-wide file (its host is read by the production system and was not requested here) |

### Links to employers' own pages
- The GEMI API's `url` field (the company's website) and `email`: the only free register field of this kind
  found, behind the approved key.
- Jobfind.gr's help page offers employers an "External ATS / Career Site Redirect" - adverts that send the
  applicant to the employer's own system (search summary; the site's terms forbid bots).
- Diavgeia names the public body by identifier and links the notice document, not a careers page.
- EURES: the vacancy record carries the employer's name and website (EU-wide file); 208 Greek vacancies.

### Employer directories
- findbiz.gr (ICAP CRIF): a business directory searchable by keyword over "κύριο NACE-2.1, Κλάδο ICAP,
  Περιγραφή Εταιρείας" (main NACE 2.1 code, ICAP sector, company description), with company pages
  (`/el/company/<name>/<number>`). robots.txt: only "Sitemap: https://findbiz.gr/sitemap.xml". Terms at
  `/el/terms-and-conditions/` (not read). Whether a company page shows the website was not looked at.
- Elevate Greece (the national register of startups, "Εθνικό Μητρώο Νεοφυών Επιχειρήσεων Α.Ε."): GET
  https://elevategreece.gov.gr/robots.txt -> **403**; host dropped. Its entry on the open data portal (id
  `12412deb-6a6b-4135-be50-ce62db3ef8d4`) is the company's decision on which datasets it makes available, a PDF
  and a CSV table of datasets - not the list of startups.
- Jobfind.gr's "Θέσεις Εργασίας ανά Εταιρεία" (vacancies by company) page: under the same terms as the board.
- No list of members of the IT employers' federation (ΣΕΠΕ) was found by search.

### Archives of past adverts
- ASEP notices on data.gov.gr (see the block above): 45 files (PDF, RAR), notices numbered 2016 to 2019, CC BY
  4.0, no update planned. Each file is one notice of a public competition; the employer is the public body in
  the title; no registration number, no occupation or skills field (the title gives education categories ΠΕ, ΤΕ,
  ΔΕ, ΥΕ and the number of posts).
- Diavgeia: the search API returns posted acts of type Γ.3.1 with dates; the window applied by default was six
  months. Whether an older window can be asked for was not tested (the documentation is a script page).
  Employer: `organizationId`; title as free text; no occupation field.
- Skywalker.gr lists a sitemap of archived adverts in its robots.txt (not requested; terms not read).
- The employment service publishes no archive of adverts that was found. Kaggle, Zenodo and Greek research
  repositories were not searched.

## Paid products

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| Certificate or copy from the register (Γ.Ε.ΜΗ.) | An official certificate or a copy of a filed document for one company - not data in bulk | The page's field "Κόστος" (cost) reads "5 €"; "Οι επιχειρήσεις που είναι εγγεγραμμένες στο ΓΕΜΗ δικαιούνται να λάβουν ατελώς το πρώτο πιστοποιητικό που αιτούνται κατ΄ έτος, μετά την εξόφληση του ετήσιου τέλους ΓΕΜΗ" (registered businesses get the first certificate they ask for each year free, once the annual register fee is paid). Page last changed 10 November 2026 | Not established from the lines read | https://mitos.gov.gr/index.php/ΔΔ:Διαδικασία_λήψης_πιστοποιητικού_ή_αντιγράφου_από_το_Γ.Ε.ΜΗ. |
| Findbiz reports (ICAP CRIF) | The directory's home page: "αγοράστε Κλαδικές Μελέτες και Business Reports με την πιστωτική σας κάρτα" (buy sector studies and business reports by credit card), over "την μεγαλύτερη βάση δεδομένων στα Βαλκάνια" (the largest database in the Balkans) | Not published on the home page (2026-11-28) | By card on the site; a university library page lists Findbiz as a subscription with user id and password (search summary) | https://findbiz.gr/ |

Checked and nothing sold: the register sells no data product that was found - its API is free and the paid item
is the certificate; the employment service offers no paid or partner feed that was found; Kariera.gr - no data
or API product for reading was found (site not read; the API key in its employers' accounts is for posting
adverts through vendors, by a search result). No price list of ICAP CRIF for company lists or an API was found.

## Not free or not allowed

- www.asep.gr: the whole site closed to every agent by robots.txt.
- publicity.businessportal.gr (the register's search site): the whole site closed to every agent by robots.txt.
- Jobfind.gr: bots, spiders and crawlers excluded from the licence by the terms (4.2); extraction of the
  database forbidden (4.3).
- Diavgeia: document and single-act addresses closed to every agent by robots.txt; the search API is open.
- data.gov.gr: the catalogue API and filtered listings closed to every agent; curl, Java, python-requests,
  Go-http-client, Wget and Scrapy shut out by name, as are Anthropic's and OpenAI's agents.
- GEMI's API: free, but the key is granted on request (an approval step).
- xe.gr: a CAPTCHA page (405); elevategreece.gov.gr: 403 (technical refusals).

## Gaps

- **DYPA**: vacancy fields and volume not seen (results load after a search); "Hot Jobs" and JOBmatch not
  opened; no partner or EURES feed described on the pages read; the news feeds not opened.
- **Diavgeia**: terms and licence not read; API documentation unreadable for a plain client; older date windows
  and the per-act endpoint under `/opendata/` not tested; organisation names need a second look-up.
- **ASEP**: nothing read beyond robots.txt; the two smaller datasets' Greek titles and files not seen.
- **data.gov.gr**: not opened; the search ran on data.europa.eu's copy and only twelve of 902 hits were read,
  so a vacancy dataset of the employment service cannot be ruled out.
- **Kariera.gr, Skywalker.gr**: terms not read (robots.txt names Anthropic's agents); fields, volume and
  Skywalker's archive sitemap unknown. **xe.gr**: refused. Careerjet, Jooble and agency sites: not checked.
- **GEMI**: no key requested, so the approval criteria, limits and real content of `url` and `email` are
  unknown; the registration form's text was not readable; update cycle and number of companies not stated.
- **Vendors**: none examined. **Directories**: Findbiz's terms unread; Elevate Greece refused.
- **Paid**: who may order a GEMI certificate, and ICAP CRIF's prices, were not established.
