# Cyprus (CY) - free online job data sources: research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`, no added headers, one
capped GET per URL, redirects not followed automatically; followed by hand where they stayed on the same site
and did not lead to a login) and web search for finding pages. No account, key or login was used. Requests
made, per host: www.data.gov.cy 6 (robots.txt twice, one 404, one HEAD), www.pescps.dl.mlsi.gov.cy 5 (three of
them redirects), ergodotisi.com 3 (one a redirect) and www.ergodotisi.com 1 (a redirect), www.companies.gov.cy 2,
www.psc.gov.cy 2 (robots.txt and one request that timed out - see that block), www.carierista.com 2 (the second
403), infocreditgroup.com 2 and www.infocreditgroup.com 1 (a redirect), data.europa.eu 1 (ten in all for this
pass of five countries), and 1 each to www.cyprusjobs.com, ccci.org.cy (robots.txt only) and www.kariera.com.cy
(403).

This pass is run by Claude. Where a robots.txt shuts out Anthropic's agents by name with "Disallow: /"
(www.cyprusjobs.com, ccci.org.cy) or closes the whole site to every agent (www.psc.gov.cy), nothing more was
requested from that host.

## Takeaway

Cyprus has no free vacancy data for a program. The employment service's platform counts 3,648 vacancies on its
home page, but since the platform moved to the government's personal login (CY Login) the vacancies cannot be
reached without it; about the same number sits on EURES (3,713), which is the practical free route to them. No
vacancy dataset is on the open data portal, only the statistics office's counts. Of the boards, two refused
this client (403), one shuts out Anthropic's agents in robots.txt, and Ergodotisi's terms were located but not
read within the request limit. The employer route has one solid free source: the Registrar of Companies
publishes the whole register monthly on data.gov.cy under CC BY 4.0 - names, numbers, type, status, dates,
registered office addresses and officials, in three CSV files - but with no activity code, website or e-mail,
so it lists companies without saying what they do.

## Sources

### Δημόσια Υπηρεσία Απασχόλησης (Public Employment Service) - "Διαδικτυακή Πλατφόρμα"
- Publisher: Δημόσια Υπηρεσία Απασχόλησης (Δ.Υ.Α.; Public Employment Service) of the Τμήμα Εργασίας (Department
  of Labour), Υπουργείο Εργασίας και Κοινωνικών Ασφαλίσεων (Ministry of Labour and Social Insurance).
- Documentation: none for reading by program. The page called "Όροι Χρήσης" (terms of use),
  https://www.pescps.dl.mlsi.gov.cy/CPSWeb/common/global/terms.jsp , is a disclaimer.
- Data or endpoint: https://www.pescps.dl.mlsi.gov.cy/CPSWeb/ (home). The pages behind it ask for a login: GET
  `/CPSWeb/f010w.jsp` -> 302 to `/CPSWeb/f004w?loginRequired=1&requestedUri=...`. No dump, API or feed was found.
- Holds: vacancies notified to the labour offices (fields not seen). The home page also links
  "Ανακοινώσεις/Προκηρύξεις από διάφορους φορείς/συνεργάτες" (announcements and notices of various bodies and
  partners; `/CPSWeb/common/global/anakinosisProkiriksis.jsp`, not opened) and a "Πολιτική Απορρήτου EURES"
  (EURES privacy policy) page.
- Access: web only, behind a login. The home page offers "Πρόσβαση στη Διαδικτυακή Πλατφόρμα της Δ.Υ.Α για
  υπηρεσίες αναζήτησης εργασίας και προσωπικού" (access to the platform for job and staff search) through links
  to `login.cylogin.cyprus.gov.cy` only.
- Registration or key: CY Login, the government's personal sign-in (not used). The home page: "Για τις
  δημοσιευμένες κενές θέσεις εργασίας στην παρούσα ιστοσελίδα της Δημόσιας Υπηρεσίας Απασχόλησης μπορούν να
  έχουν πρόσβαση Κύπριοι και Κοινοτικοί που διαμένουν στην Κύπρο, όπως και άλλα άτομα που διαμένουν στην Κύπρο
  και με βάση το καθεστώς της νόμιμης παραμονής τους, έχουν δικαίωμα ελεύθερης πρόσβασης στην αγορά εργασίας
  της Κύπρου." (the published vacancies are open to Cypriots and EU citizens living in Cyprus and to others
  living there who have free access to its labour market).
- Cost: free.
- Licence or terms (exact wording, with URL): the terms page, titled "Αποποίηση" (disclaimer): "Oι πληροφορίες
  που παρέχονται από την ιστοσελίδα αυτή είναι συμβουλευτικού και μόνο χαρακτήρα και καταβάλλεται κάθε δυνατή
  προσπάθεια να διατηρούνται ακριβείς και επίκαιρες." (the information on this site is advisory only and every
  effort is made to keep it accurate and current). Nothing on reuse, copying or robots. There is no robots.txt
  (GET /robots.txt -> 302 to the platform's root).
- Usable for own job search: unclear - the vacancies are behind the government's personal login and limited to
  residents of Cyprus; the terms page says nothing on reuse or automated reading.
- Volume: "Θέσεις Εργασίας: 3648, Αιτητές Εργασίας: 16446, Εργοδότες: 2209" (vacancies 3,648; job seekers
  16,446; employers 2,209) on the home page.
- Update cycle: not stated.
- Seen on 2026-11-28: GET /robots.txt -> 302; GET /CPSWeb/languagesetter?lang=en -> 302; GET /CPSWeb/f010w.jsp ->
  302 to the login step (not followed); GET /CPSWeb/ -> 200, text/html, 23,833 bytes; GET the terms page -> 200,
  17,074 bytes.
- Caveats: the redirects of this host point to plain `http://` addresses. A search summary of an official notice
  says access for job seekers and employers has been through CY Login only since 2 June 2025.

### Επιτροπή Δημόσιας Υπηρεσίας (Public Service Commission) - public-sector posts
- Publisher: Επιτροπή Δημόσιας Υπηρεσίας (ΕΔΥ). Notices of vacant public posts appear in the Official Gazette
  and applications go through the Commission's website (search summaries of two notices; third party).
- Documentation: none found. Data or endpoint: https://www.psc.gov.cy (not read).
- Access: web only as far as found. Registration or key: not examined. Cost: free.
- Licence or terms (exact wording, with URL): robots.txt (https://www.psc.gov.cy/robots.txt): "User-agent: *
  Disallow: /", the same for AhrefsBot, dotbot, MJ12bot, PetalBot, facebookexternalhit, AliyunSecBot, Bingbot,
  Applebot and ChatGPT-User, and "User-agent: Googlebot Disallow:" (only Google's crawler is let in).
- Usable for own job search: no - robots.txt: "User-agent: * Disallow: /".
- Volume: not read. Update cycle: not read.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 458 bytes. A GET of the home page had been sent in the
  same step, before the robots.txt answer was read; it timed out after 30 seconds with nothing received. No
  further request was made.
- Caveats: none.

### Vacancy datasets on the national open data portal (data.gov.cy)
- None found. A search of data.europa.eu limited to Cyprus for "κενές θέσεις εργασίας" (vacant jobs) gave 134
  hits; the first three are the Statistical Service's tables "Vacancies and vacancy rate by NACE Economic
  Activity" (quarterly and annual counts), the rest of the fourteen read are unrelated (accidents at work,
  hydrographic points). No dataset of the employment service's vacancies appeared.
- The portal's own search was not used: its robots.txt (https://www.data.gov.cy/robots.txt, a Drupal file)
  closes "/search/", "/search?", "/en/search/" and "/el/search/" to every agent. The portal names no agent.
- Seen on 2026-11-28: the data.europa.eu search -> 200, application/json, 192,810 bytes (catalogue
  `national-open-data-portal-cyprus`, none of the 134 flagged high-value).

### Ergodotisi.com
- Publisher: not read.
- Documentation: terms at https://ergodotisi.com/en-CY/terms-and-conditions (linked from the home page; **not
  read** - the three requests kept for a board were spent on robots.txt, a redirect and the home page).
- Data or endpoint: https://ergodotisi.com/en-CY/ ; adverts at `/en-CY/jobs/vacancy-<id>`. No feed or API link
  in the home page.
- Holds: adverts of private employers (not examined).
- Access: web only. Registration or key: none to browse. Cost: free for job seekers.
- Licence or terms (exact wording, with URL): terms not read. robots.txt (https://ergodotisi.com/robots.txt),
  whole file: "User-agent: * Disallow: /employee-dashboard/ Disallow: /employer-dashboard/ Sitemap:
  https://ergodotisi.com/sitemap.xml".
- Usable for own job search: unclear - the terms were not read; robots.txt closes only the two dashboards.
- Volume: not read. Update cycle: continuous.
- Seen on 2026-11-28: GET https://www.ergodotisi.com/robots.txt -> 308 to https://ergodotisi.com/robots.txt ->
  200, 190 bytes; GET https://ergodotisi.com/ -> 307 to /en-CY/ -> 200, text/html, 106,192 bytes.
- Caveats: an older page "ergodotisi.com Policy for posts" (`/en/jobpostingconditions.aspx`, search result) sets
  rules for employers' adverts, not for readers.

### CyprusJobs.com, Carierista.com, Kariera.com.cy
- CyprusJobs.com: robots.txt (https://www.cyprusjobs.com/robots.txt): for every agent "Content-Signal:
  search=yes,ai-train=no,use=reference Allow: /" and "Disallow:" (nothing closed); "Disallow: /" for about
  thirty named agents, among them ClaudeBot, anthropic-ai, Claude-Web, GPTBot, CCBot. Nothing else was requested.
  Terms not read. Usable for own job search: unclear.
- Carierista.com: GET /robots.txt -> 200, "User-agent: * Disallow:" (24 bytes); GET / -> **403**, a Cloudflare
  page "Attention Required!". The host was dropped. Usable for own job search: unclear - refused; no terms read.
- Kariera.com.cy: GET /robots.txt -> **403**, the same Cloudflare page. The host was dropped. Usable for own job
  search: unclear - refused; no terms read.
- Indeed and LinkedIn: see the EU-wide file. Jooble, whose terms name a Limassol company among its contracting
  entities and forbid "any web spiders, bots, indexers, robots, crawlers, harvesters" (search summary), is an
  aggregator for the EU-wide layer.

### EURES
- 3,713 vacancies with a workplace in Cyprus were on the EURES portal on 2026-11-28 (EU-wide file), against
  3,648 counted on the employment service's home page the same day - the same order of size, so the service
  appears to send its vacancies to EURES in full (not confirmed in a document). EURES Cyprus has its own site,
  www.eures.gov.cy (search result, not opened).

### Official vacancy statistics
- Skipped by the brief (the Statistical Service's tables are the only vacancy records on the open data portal).

## Through the employers

### Business register
- Publisher: Τμήμα Εφόρου Εταιρειών και Διανοητικής Ιδιοκτησίας (Department of Registrar of Companies and
  Intellectual Property), on the national open data portal run by the Deputy Ministry of Research, Innovation
  and Digital Policy.
- Documentation: the dataset page "Μητρώο Εγγεγραμμένων Εταιρειών, Εμπορικών Επωνυμιών και Συνεταιρισμών στην
  Κύπρο" (register of registered companies, business names and partnerships in Cyprus),
  https://www.data.gov.cy/el/dataset/1026 (also
  https://www.data.gov.cy/el/dataset/mitroo-eggegrammenon-etaireion-emporikon-eponymion-kai-synetairismon-stin-kypro );
  metadata as DCAT-AP at `/el/dataset/1026/dcat-ap-2.0/json`. The registrar's own page on searching:
  https://www.companies.gov.cy/en/company-lifecycle/search-for-company-information
- Data or endpoint: three CSV files - `https://www.data.gov.cy/sites/default/files/organisations_103.csv`,
  `.../registered_office_102.csv`, `.../organisation_officials_89.csv` (the numbers in the names change with
  each issue). The look-up: https://efiling.drcor.mcit.gov.cy/DrcorPublic/SearchForm.aspx (not opened).
- Holds: "Το Μητρώο αποτελείται από 3 αρχεία (πόρους)" (the register consists of three files). Organisations:
  `ORGANISATION_NAME`, `REGISTRATION_NO`, `ORGANISATION_TYPE_CODE`, `ORGANISATION_TYPE`,
  `ORGANISATION_SUB_TYPE`, `NAME_STATUS_CODE`, `NAME_STATUS`, `REGISTRATION_DATE`, `ORGANISATION_STATUS`,
  `ORGANISATION_STATUS_DATE`, `ADDRESS_SEQ_NO`. Registered offices: `ADDRESS_SEQ_NO`, `STREET`, `BUILDING`,
  `TERRITORY`. Officials: organisation name, number and type, "Person or Organisation Name", "Official
  Position". It covers five kinds: companies, overseas companies, business names, partnerships and old
  partnerships, struck-off ones included (the first rows of the preview are entities registered in 1923 and
  1948 with status "Διαγραμμένη" - struck off). Against the eight minimum attributes: name, status,
  registration date, registered office address, legal form and registration number are there; the Member State
  is not a field; **no activity code**. Beyond them: the officials. No website, e-mail, telephone or number of
  employees.
- Access: **bulk files** (CSV); no API for the data. The registrar's e-search gives one entity per query.
- Registration or key: none (the HEAD request answered without one).
- Cost: free.
- Licence or terms (exact wording, with URL): the dataset page: "Άδεια Χρήσης: Creative Commons Attribution 4.0
  International (CC BY 4.0)". The registrar's page: "the following basic information is accessible free of
  charge: Organisation name, Registration date, Organisation type, Organisation status, Registered office
  address of company, Name of current directors and secretary/partner/owner of business name, Preview of
  pending services for filing to the register, Preview of documents filed, Last annual report filing date".
  robots.txt of www.companies.gov.cy closes only `/includes`, `/modules`, `/templates`, `/tools`.
- Usable for own job search: yes - open data, CC BY 4.0, no key; but it gives no activity code and no website.
- High-value dataset: the national portal tags it "Δεδομένα Υψηλής Αξίας" / "High Value Data". On
  data.europa.eu no Cypriot dataset is in the high-value category "Companies and company ownership" (a query
  for that category over Greece, Cyprus, Croatia, Romania and Bulgaria returned 29 datasets, all Greek). The
  free data lacks the activity code the EU rule lists and offers no API.
- Volume: the organisations file is 93,089,618 bytes (HEAD; Last-Modified 2 November 2026). Row count not read.
- Update cycle: "Frequency: Μηνιαία" (monthly); "Modified 02/11/2026"; "Temporal Coverage 28/10/2026"; first
  released 29/08/2018.
- Seen on 2026-11-28: GET https://www.data.gov.cy/el/dataset/1026 -> 200, text/html, 120,312 bytes (description,
  the three files, a 50-row preview of each); HEAD of `organisations_103.csv` -> 200, text/csv, Content-Length
  93,089,618; GET of the registrar's page -> 200, 115,061 bytes. No file was downloaded.
- Caveats: the dataset number 1026 came from a third party's source note and was confirmed by the page itself.
  A guessed catalogue address (`/api/1/search`) answered 404 - the portal is not the software that address
  belongs to. The page lists a third-party application built on the data, "EntityLedger - Cyprus counterparty
  intelligence search" (https://entityledger.io/, not opened).

### Applicant-tracking vendors seen in the country

| Vendor | Local or international | Public feed for an employer's board (format, key?) | Documentation URL | Basis for "used here" |
|---|---|---|---|---|
| (none listed) | - | - | - | No vendor's own documentation or customer page for Cyprus was opened today |

### Links to employers' own pages
- None found in a free source a program may read. The register has no website field.
- EURES: the vacancy record carries the employer's name and website (EU-wide file); about 3,700 Cypriot
  vacancies, which makes it the one place where Cypriot employers' links can be had today.

### Employer directories
- Cyprus Chamber of Commerce and Industry (ccci.org.cy): robots.txt admits every agent ("Content-Signal:
  search=yes,ai-train=no,use=reference Allow: /") and sets "Disallow: /" for about thirty named agents, among
  them ClaudeBot, anthropic-ai and Claude-Web. Nothing else was requested, so its members' directory and terms
  were not seen.
- No other directory was opened.

### Archives of past adverts
None found. The open data portal holds vacancy statistics only, and the employment service's platform is
behind a login. Kaggle, Zenodo and Cypriot research repositories were not searched.

## Paid products

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| Detailed search of an entity's electronic file (Registrar of Companies) | All historic data filed for one company, partnership, business name or overseas company: names, addresses, directors and secretaries, members, share capital, charges (history), overview of filed documents | "upon payment of a ten euro (€10) fee, you may conduct a detailed search in the electronic file of the business entity of your choice". As on the page on 2026-11-28 | Anyone using the e-search (the page sets no condition) | https://www.companies.gov.cy/en/company-lifecycle/search-for-company-information |
| API4ALL (Infocredit Group) | "Company data & KYB APIs": "Company search across global registries", "Credit, KYB and structure reports", "REST API with OAuth2 authentication" | Not published on the home page (2026-11-28) | Not stated on the home page | https://infocreditgroup.com/api4all (product page, not opened; read: https://infocreditgroup.com/) |

Checked and nothing sold: the employment service offers no paid or partner feed that was found; no board's data
or API product was found (two boards refused, one was not read beyond robots.txt). The registrar also issues
certified copies and certificates for a fee (pages linked from the one read; prices not read). A marketplace
listing says Infocredit Group "has not published pricing information" for its Cyprus company profiles (search
summary; third party).

## Not free or not allowed

- Employment service's vacancies: behind the government's personal login.
- www.psc.gov.cy: the whole site closed to every agent but Google's by robots.txt.
- data.gov.cy: its search addresses closed to every agent by robots.txt (the datasets themselves are open).
- Carierista.com and Kariera.com.cy: 403 with a Cloudflare page (technical refusals).
- Registrar: the history of an entity's file costs EUR 10 per entity.

## Gaps

- **Employment service**: fields, any feed to partners, and the announcements page were not seen; whether a
  resident's login allows a program to read is not addressed anywhere.
- **Public sector**: nothing read; the Official Gazette's notices and the ministries' pages were not looked at.
- **Open data portal**: its search was not used, so the absence of a vacancy dataset rests on data.europa.eu's
  copy (fourteen of 134 hits read).
- **Boards**: Ergodotisi's terms not read (address known); CyprusJobs' terms not read; Carierista and Kariera
  refused; agencies' sites and Jooble not checked.
- **Register**: number of rows, encoding and the officials file's size not read; whether the EU portal will
  flag it high-value is open; prices of certified copies not read.
- **Vendors**: none examined. **Directories**: the chamber's not seen. **Archives**: none found.
- **Paid**: Infocredit's prices and whether its data carries websites or contacts were not established.
