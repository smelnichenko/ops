# Cyprus (CY) - check of the research

Checked on 2026-12-12 (11:34-11:39 EET, 09:34-09:39 UTC). Client: curl 8.14.1 with its default User-Agent
(`curl/8.14.1`), no added headers, no `-L`, one request at a time, transfers capped at 20 MB (the register's
CSV files were asked for with HEAD only: each is larger than the cap); one web search, for finding the address
of a notice. No account, key or login; no form was submitted. Requests per host: www.pescps.dl.mlsi.gov.cy 6,
www.data.gov.cy 6 (three of them HEAD), www.companies.gov.cy 3, ergodotisi.com 3, data.europa.eu 3,
zenodo.org 2, www.psc.gov.cy 2 (robots.txt; the first try ended in a broken pipe), www.carierista.com 2 (the
second 403), infocreditgroup.com 2, and 1 each to www.kariera.com.cy (403), www.cyprusjobs.com (robots.txt),
ccci.org.cy (robots.txt), efiling.drcor.mcit.gov.cy and www.eures.gov.cy (TLS name mismatch). No employer's
board and no vendor's data endpoint was requested. Where robots.txt closes the whole site to every agent
(www.psc.gov.cy) or shuts out Anthropic's agents by name with "Disallow: /" (www.cyprusjobs.com, ccci.org.cy),
nothing but robots.txt was requested. Terms were read whole and searched for bot, robot, automat, scrap, crawl,
spider, copy, reproduc, database, extract (English) and ρομπότ, αυτοματ, αυτόματ, αντιγραφ, αναπαραγωγ,
επαναχρησιμοπ (Greek). Request log: `evidence/request-logs/southeast-europe-check.tsv`.

**A rule broken, recorded here:** the Zenodo record `https://zenodo.org/api/records/11636825` (claim 63) was
requested before zenodo.org's robots.txt was read. That robots.txt (read by the Croatia check five minutes
later, at 09:43 UTC) closes "/api" to every agent ("User-agent: *" / "Disallow: /api"), with "Allow:
/api/records/*/files" - so the record's metadata address is closed, while the file address used for the CSV is
open. Nothing further was requested from the host; the same record is also readable at
`https://zenodo.org/records/11636825`, which robots.txt leaves open.

The research file has the section "Through the employers"; it is checked below (claims 38-63).

## Corrections and unverified claims (apply these first)

- CORRECTED (claims 21, 22): **Ergodotisi's terms forbid bots.** https://ergodotisi.com/en-CY/terms-and-conditions
  (read whole today): the publisher is "Melior Capital LTD, a private company registered under the laws of the
  Republic of Cyprus with registration number HE 305965", Nicosia. Clause 5, "ACCEPTABLE USE": "You may not:
  [...] Use bots or automated systems to scrape or misuse Platform data;". Clause 7: "Users may not copy,
  reproduce, or reuse any content without express written consent." The verdict becomes **no**.
- CORRECTED (claim 23): Ergodotisi's advert addresses are `/en-CY/jobs/<title>-<eight digits>` (for example
  `/en-CY/jobs/bookkeeper-18381933`), not `/en-CY/jobs/vacancy-<id>`; the site also has company pages
  `/en-CY/companies/<name>-<eight digits>` and a list `/en-CY/companies`.
- CORRECTED (claim 27, volume): Ergodotisi's home page states "2,542 open jobs in Cyprus" today.
- CORRECTED (claim 7): the employment platform's home page reaches CY Login through its two registration links
  (employers; unemployed and employed persons) only. The button "Πρόσβαση" leads to the platform's own login step
  `/CPSWeb/f004w.jsp`, and asylum seekers register through `/CPSWeb/f015w.jsp`.
- CORRECTED (claim 9): the counters today read "Θέσεις Εργασίας: 3680, Αιτητές Εργασίας: 17433, Εργοδότες: 2230".
- CORRECTED (claim 13): the platform's announcements page (`/CPSWeb/common/global/anakinosisProkiriksis.jsp`,
  not opened by the research) holds training programmes and partners' notices - the ICT Re-Up Skilling
  programme of 2024, items dated 13/01/2023 - and no vacancies.
- CORRECTED (claims 53, 55): the register has had a new monthly issue since the research: page "Modified
  02/12/2026", "Temporal Coverage 29/11/2026"; files `organisations_104.csv` (93,320,612 bytes),
  `registered_office_105.csv` (21,450,210 bytes), `organisation_officials_90.csv` (128,086,927 bytes), all
  Last-Modified 2 December 2026.
- CORRECTED (claim 63): **an archive of Cypriot adverts exists.** Zenodo record 11636825, "Job Ads in Retail and
  E-commerce sectors for INAIR project countries" (published 2024-06-13, `cc-by-4.0`, open), has
  `cyprusworkcom.csv` (433,534 bytes): 40 adverts collected in March-May 2024, 25 employers named in
  `jobCompanyName`, title and full text, no registration number, no occupation code. Retail and e-commerce only.
- CORRECTED (claim 68): who may buy API4ALL is stated on its product page: "a REST API for regulated
  institutions, fintechs and corporates"; access starts with "Request sandbox access" or "Book Demo".
- CORRECTED (claim 69): the registrar's "Forms & Fees" page lists "Form for obtaining company's certified copies"
  with "FEE: variable" - no single price.
- UNVERIFIED: that access has been through CY Login only since 2 June 2025 (search summary). The one web search
  points to the platform's login page (`/CPSWeb/f004w.jsp?lang=en`); the host's six requests were spent. The
  news page today carries only a notice of a CY Login upgrade on 25-26/09/2026.
- UNVERIFIED: the Public Service Commission's notices and application route (third party) - the site is closed
  to every agent by robots.txt, so nothing beyond it was requested.
- UNVERIFIED: CyprusJobs' terms and the Chamber of Commerce's directory and terms - their robots.txt shuts out
  Anthropic's agents by name.
- UNVERIFIED (blocked): Carierista.com (403 again on its home page) and Kariera.com.cy (403 on robots.txt) -
  terms not read.
- UNVERIFIED: www.eures.gov.cy - "SSL: no alternative certificate subject name matches target hostname"; not
  bypassed.
- UNVERIFIED: the EURES count of 3,713 and that the service sends its vacancies to EURES in full (EU-wide check
  1.11, not recounted; no document seen); that the EURES record carries the employer's website (EU-wide file,
  not requested here); Jooble's terms (jooble.org refused the research; EU-wide check 4.7);
  Indeed and LinkedIn (EU-wide file); Ergodotisi's older "Policy for posts" page and its `www.` and `/`
  redirects (the host's three requests went to robots.txt, the terms and `/en-CY/`); the portal's 404 on
  `/api/1/search` (not re-requested); the marketplace statement on Infocredit's prices (third party).

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | Publisher: Δημόσια Υπηρεσία Απασχόλησης of the Τμήμα Εργασίας, Υπουργείο Εργασίας και Κοινωνικών Ασφαλίσεων | CONFIRMED | https://www.pescps.dl.mlsi.gov.cy/CPSWeb/ -> 200, text/html, 23,832 bytes: "Καλωσορίσατε στη Διαδικτυακή Πλατφόρμα της Δημόσιας Υπηρεσίας Απασχόλησης του Τμήματος Εργασίας, του Υπουργείου Εργασίας και Κοινωνικών Ασφαλίσεων." | - |
| 2 | The "Όροι Χρήσης" page, `/CPSWeb/common/global/terms.jsp`, is a disclaimer titled "Αποποίηση": "Oι πληροφορίες που παρέχονται από την ιστοσελίδα αυτή είναι συμβουλευτικού και μόνο χαρακτήρα ..."; nothing on reuse, copying or robots | CONFIRMED | https://www.pescps.dl.mlsi.gov.cy/CPSWeb/common/global/terms.jsp -> 200, 17,073 bytes: heading "Αποποίηση", three short paragraphs (advisory information; official documents prevail; external links not endorsed); none of the Greek search words occurs | - |
| 3 | No robots.txt: GET /robots.txt -> 302 to the platform's root | CONFIRMED | https://www.pescps.dl.mlsi.gov.cy/robots.txt -> 302, text/html, 277 bytes, Location `http://www.pescps.dl.mlsi.gov.cy/CPSWeb/` | - |
| 4 | The pages behind the home page ask for a login: `/CPSWeb/f010w.jsp` -> 302 to `/CPSWeb/f004w?loginRequired=1&requestedUri=...` | CONFIRMED | https://www.pescps.dl.mlsi.gov.cy/CPSWeb/f010w.jsp -> 302, 403 bytes, Location `http://www.pescps.dl.mlsi.gov.cy/CPSWeb/f004w?loginRequired=1&requestedUri=L0NQU1dlYi9mMDEwdy5qc3A=`; not followed | - |
| 5 | No dump, API or feed of the platform's vacancies | NOT DISPROVED | Home page: no RSS, feed, API or open-data link; news, announcements and terms pages: none. data.europa.eu (claims 18, 19): statistics only | - |
| 6 | The home page links "Ανακοινώσεις/Προκηρύξεις από διάφορους φορείς/συνεργάτες" (`/CPSWeb/common/global/anakinosisProkiriksis.jsp`) and "Πολιτική Απορρήτου EURES" | CONFIRMED | Home page links: that address, and `/CPSWeb/common/global/euresterms.jsp` "Πολιτική Απορρήτου EURES"; also a link to EURES | - |
| 7 | Access to the platform for job and staff search is offered "through links to `login.cylogin.cyprus.gov.cy` only" | CORRECTED | Home page: "Εγγραφή Εργοδότη" and "Εγγραφή Ανέργων και Εργαζομένων ατόμων" -> `https://login.cylogin.cyprus.gov.cy/connect/authorize?...`; "Εγγραφή Αιτητών Ασύλου" -> `/CPSWeb/f015w.jsp`; button "Πρόσβαση" -> `cpsweb.goPage("/CPSWeb/f004w.jsp")` | Registration goes through CY Login (asylum seekers aside); access goes through the platform's login step |
| 8 | "Για τις δημοσιευμένες κενές θέσεις εργασίας στην παρούσα ιστοσελίδα ... μπορούν να έχουν πρόσβαση Κύπριοι και Κοινοτικοί που διαμένουν στην Κύπρο, όπως και άλλα άτομα που διαμένουν στην Κύπρο ... έχουν δικαίωμα ελεύθερης πρόσβασης στην αγορά εργασίας της Κύπρου." | CONFIRMED | Home page, word for word | - |
| 9 | Home page counters "Θέσεις Εργασίας: 3648, Αιτητές Εργασίας: 16446, Εργοδότες: 2209" | CORRECTED | Home page today: "Θέσεις Εργασίας: 3680, Αιτητές Εργασίας: 17433, Εργοδότες: 2230" | 3,680 vacancies on 2026-12-12 |
| 10 | Registration: CY Login, the government's personal sign-in; cost free | CONFIRMED | Home page: registration links to CY Login; "χρησιμοποιώντας τα στοιχεία πρόσβασης σας μέσω του CY-Login"; no fee named on the four pages read | - |
| 11 | The redirects of this host point to plain `http://` addresses | CONFIRMED | Both 302 answers (claims 3, 4): Location `http://www.pescps.dl.mlsi.gov.cy/...` | - |
| 12 | Access for job seekers and employers through CY Login only since 2 June 2025 (search summary of an official notice) | UNVERIFIED | Not on the home or news page; https://www.pescps.dl.mlsi.gov.cy/CPSWeb/common/global/news.jsp -> 200, 16,338 bytes: one notice, of a CY Login upgrade on 25-26/09/2026. A web search names the login page `/CPSWeb/f004w.jsp?lang=en` as the source; not requested (the host's six requests were spent) | - |
| 13 | The announcements page was not opened (gap) | CORRECTED | https://www.pescps.dl.mlsi.gov.cy/CPSWeb/common/global/anakinosisProkiriksis.jsp -> 200, 27,930 bytes: the "ICT RE-UP SKILLING" training programme (applications until 16 February 2024), items dated 13/01/2023 (IDEA innovation centre, the Productivity Centre's courses) | Training and partners' notices, no vacancies |
| 14 | Public Service Commission: notices of public posts appear in the Official Gazette, applications go through its website (third party) | UNVERIFIED | Nothing requested beyond robots.txt (claim 15) | - |
| 15 | www.psc.gov.cy robots.txt: "User-agent: * Disallow: /", the same for AhrefsBot, dotbot, MJ12bot, PetalBot, facebookexternalhit, AliyunSecBot, Bingbot, Applebot, ChatGPT-User, and "User-agent: Googlebot Disallow:" | CONFIRMED | https://www.psc.gov.cy/robots.txt -> first try curl error 56 "Send failure: Broken pipe"; second -> 200, text/plain, 458 bytes, Last-Modified 14 Jan 2026: those groups exactly, "User-agent: *" / "Disallow: /" before "User-agent: Googlebot" / "Disallow:" | - |
| 16 | PSC: no documentation for reading by program | NOT DISPROVED | The site may not be read beyond robots.txt. On data.europa.eu the Commission's one record is "Μόνιμες Θέσεις στη Δημόσια Υπηρεσία" (`8e6ae2e7-...`), described "Ετήσιες Εκθέσεις Επιτροπής Δημόσιας Υπηρεσίας" (annual reports) | - |
| 17 | The employment service "appears to send its vacancies to EURES in full" (not confirmed in a document) | UNVERIFIED | No page read states it; the home page links EURES and a EURES privacy policy | - |
| 18 | data.europa.eu, Cyprus, "κενές θέσεις εργασίας": 134 hits; the first three are the Statistical Service's "Vacancies and vacancy rate by NACE" tables; the rest unrelated; catalogue `national-open-data-portal-cyprus`; none high-value | CONFIRMED | https://data.europa.eu/api/hub/search/search?q=κενές θέσεις εργασίας&filter=dataset&limit=40 (country cy) -> 200, application/json, 481,771 bytes: count now 139; 1-3 "Κενές Θέσεις και Ποσοστό Κενών Θέσεων κατά Οικονομική Δραστηριότητα NACE" (annual, quarterly Rev. 2, quarterly Rev. 2.1), Στατιστική Υπηρεσία; 4-40 hydrographic and topographic positions, unemployment tables, accidents at work, the PSC's annual reports; facet `is_hvd`: false 139; one catalogue | - |
| 19 | No dataset of the employment service's vacancies on the open data portal | NOT DISPROVED | Second search, "Υπηρεσία Απασχόλησης" (country cy) -> 200, 599,064 bytes, count 1,133 (fuzzy), 40 read: employment statistics, public-sector staffing, a register of child-care centres; the Τμήμα Εργασίας is not among the top fifteen publishers. The portal's own search was not used (robots.txt) | - |
| 20 | www.data.gov.cy robots.txt (a Drupal file) closes "/search/", "/search?", "/en/search/", "/el/search/" to every agent and names no agent | CONFIRMED | https://www.data.gov.cy/robots.txt -> 200, text/plain, 2,495 bytes, Last-Modified 26 Nov 2026: one group "User-agent: *" with those four rules, "/index.php/..." twins, "/admin/", "/user/..." and Drupal's core folders; no other group | - |
| 21 | Ergodotisi: terms at https://ergodotisi.com/en-CY/terms-and-conditions , not read; publisher not read | CORRECTED | https://ergodotisi.com/en-CY/terms-and-conditions -> 200, text/html, 81,270 bytes (5,469 characters of text, read whole): "a legally binding agreement between you and Melior Capital LTD, a private company registered under the laws of the Republic of Cyprus with registration number HE 305965 and registered office at 8 Michalaki Karaoli Street, Anemomylos Building, 3rd Floor, 1095 Nicosia"; 14 clauses; no date | Publisher Melior Capital LTD (HE 305965) |
| 22 | Ergodotisi: usable unclear - terms not read | CORRECTED | Same page: "5. ACCEPTABLE USE / You may not: [...] Use bots or automated systems to scrape or misuse Platform data;"; "7. INTELLECTUAL PROPERTY [...] Users may not copy, reproduce, or reuse any content without express written consent."; 4: job seekers "Use the services solely for legitimate employment search purposes" | Usable: no - clause 5 bans bots |
| 23 | Adverts at `/en-CY/jobs/vacancy-<id>`; home https://ergodotisi.com/en-CY/ | CORRECTED | https://ergodotisi.com/en-CY/ -> 200, text/html, 107,671 bytes: advert links `/en-CY/jobs/bookkeeper-18381933`, `/en-CY/jobs/senior-accountant-24459444` and the like; searches `/en-CY/jobs?q=...`; company pages `/en-CY/companies/<name>-<id>`; no `vacancy-` address | `/en-CY/jobs/<title>-<id>` |
| 24 | No feed or API link in the home page | CONFIRMED | Same page: no RSS, Atom, feed or `/api/` link ("atom" occurs only in `aria-atomic`) | - |
| 25 | Ergodotisi robots.txt, whole file: "User-agent: * Disallow: /employee-dashboard/ Disallow: /employer-dashboard/ Sitemap: https://ergodotisi.com/sitemap.xml" | CONFIRMED | https://ergodotisi.com/robots.txt -> 200, text/plain, 190 bytes: those lines and a comment "# Block all crawlers for /employee-dashboard and /employer-dashboard" | - |
| 26 | `www.ergodotisi.com/robots.txt` -> 308 to the bare host; `ergodotisi.com/` -> 307 to `/en-CY/` | UNVERIFIED | Not requested again: the host's three requests went to robots.txt, the terms and `/en-CY/` | - |
| 27 | No registration to browse; free for job seekers; volume not read | CORRECTED | Home page and adverts readable without a login; terms 6: "Employers may purchase paid services such as: Job advertisements; Featured listings; CV database access." Home page: "2,542 open jobs in Cyprus" | 2,542 open jobs on 2026-12-12 |
| 28 | An older page "ergodotisi.com Policy for posts" (`/en/jobpostingconditions.aspx`) sets rules for employers' adverts (search result) | UNVERIFIED | Not requested (three requests to the host) | - |
| 29 | CyprusJobs.com robots.txt: for every agent "Content-Signal: search=yes,ai-train=no,use=reference Allow: /" and "Disallow:"; "Disallow: /" for about thirty named agents, among them ClaudeBot, anthropic-ai, Claude-Web, GPTBot, CCBot | CONFIRMED | https://www.cyprusjobs.com/robots.txt -> 200, text/plain, 2,749 bytes (server cloudflare): both "User-agent: *" groups; 31 groups (32 agents) with "Disallow: /", among them ClaudeBot, anthropic-ai, Claude-Web, GPTBot, CCBot, Amazonbot, Bytespider; curl not named; "Sitemap: https://www.cyprusjobs.com/sitemap.xml" | - |
| 30 | CyprusJobs' terms not read | UNVERIFIED | Not requested: robots.txt shuts out Anthropic's agents by name | - |
| 31 | Carierista.com: robots.txt "User-agent: * Disallow:" (24 bytes); GET / -> 403, Cloudflare "Attention Required!" | CONFIRMED | https://www.carierista.com/robots.txt -> 200, text/plain, 24 bytes, those two lines; https://www.carierista.com/ -> 403, 4,548 bytes, "Attention Required! / Cloudflare / Sorry, you have been blocked / You are unable to access carierista.com". Host dropped | - |
| 32 | Kariera.com.cy: robots.txt -> 403, the same Cloudflare page | CONFIRMED | https://www.kariera.com.cy/robots.txt -> 403, text/html, 4,548 bytes: "Sorry, you have been blocked / You are unable to access kariera.com.cy". Host dropped | - |
| 33 | Indeed and LinkedIn forbid automated reading (EU-wide file) | UNVERIFIED | Not requested here | - |
| 34 | Jooble's terms name a Limassol company among its contracting entities and forbid "any web spiders, bots, indexers, robots, crawlers, harvesters" (search summary) | UNVERIFIED | jooble.org refused the research on 2026-11-28 and was not requested by the EU-wide check (its claim 4.7) or here | - |
| 35 | 3,713 EURES vacancies with a workplace in Cyprus on 2026-11-28 | UNVERIFIED | EU-wide check 1.11: not recounted | - |
| 36 | The EURES vacancy record carries the employer's name and website (EU-wide file) | UNVERIFIED | Not requested here; see the EU-wide check | - |
| 37 | EURES Cyprus has its own site, www.eures.gov.cy (search result) | UNVERIFIED | https://www.eures.gov.cy/ -> no answer, curl error 60 "SSL: no alternative certificate subject name matches target hostname 'www.eures.gov.cy'"; not bypassed | - |
| 38 | Register publisher: Τμήμα Εφόρου Εταιρειών και Διανοητικής Ιδιοκτησίας, on the national portal run by the Deputy Ministry of Research, Innovation and Digital Policy | CONFIRMED | https://www.data.gov.cy/el/dataset/1026 -> 200, text/html, 120,531 bytes: organisation "Τμήμα Εφόρου Εταιρειών και Διανοητικής Ιδιοκτησίας"; the portal's footer (developer page, claim 45): "Υφυπουργείο Έρευνας, Καινοτομίας και Ψηφιακής Πολιτικής, Διεύθυνση Ψηφιακής Πολιτικής και Επικοινωνιών, Εθνική Διαδικτυακή Πύλη Ανοικτών Δεδομένων" | - |
| 39 | Dataset "Μητρώο Εγγεγραμμένων Εταιρειών, Εμπορικών Επωνυμιών και Συνεταιρισμών στην Κύπρο" at `/el/dataset/1026` | CONFIRMED | Same page: that title. The slug address was not requested | - |
| 40 | Metadata as DCAT-AP at `/el/dataset/1026/dcat-ap-2.0/json` | CONFIRMED | Same page: links "DCAT-AP 2.0 XML" and "DCAT-AP 2.0 JSON" to `/el/dataset/1026/dcat-ap-2.0/xml` and `/json`; not requested | - |
| 41 | Three CSV files `organisations_103.csv`, `registered_office_102.csv`, `organisation_officials_89.csv`; the numbers change with each issue | CONFIRMED | Same page today: `/sites/default/files/organisations_104.csv`, `registered_office_105.csv`, `organisation_officials_90.csv` - the numbers have changed, as stated | - |
| 42 | "Το Μητρώο αποτελείται από 3 αρχεία (πόρους)"; organisations: `ORGANISATION_NAME` ... `ADDRESS_SEQ_NO`; registered offices: `ADDRESS_SEQ_NO`, `STREET`, `BUILDING`, `TERRITORY`; officials: name, number, type, "Person or Organisation Name", "Official Position" | CONFIRMED | Same page: the sentence and the three field lists; the 50-row preview of the organisations file carries the eleven column names | - |
| 43 | Five kinds of entity, struck-off ones included; first preview rows from 1923 and 1948, status "Διαγραμμένη" | CONFIRMED | Same page: "(α) Εταιρείες (β) Αλλοδαπές Εταιρείες (γ) Εμπορικές Επωνυμίες (δ) Συνεταιρισμοί (ε) Παλαιοί Συνεταιρισμοί (BN)"; first row "CYPRUS MINES CORPORATION", 1, "Αλλοδαπή Εταιρεία", 20/06/1923, "Διαγραμμένη"; the 1948 row was not looked for | - |
| 44 | Against the minimum attributes: no activity code, no Member State field; no website, e-mail, telephone or number of employees | CONFIRMED | The three field lists hold none of these | - |
| 45 | Bulk files only; no API for the data | NOT DISPROVED | https://www.data.gov.cy/el/ypostirixi-gia-programmatistes -> 200, 38,095 bytes: "DKAN API / You can find the API documentation here. The first two listings are what you need – the Dataset REST API and the Datastore API." (links to dkan.readthedocs.io, 7.x); the portal "Λειτουργεί με EKAN". Whether the register's files can be queried through the Datastore API was not tested | A metadata API and a datastore API are named by the portal; not tested for this dataset |
| 46 | The registrar's e-search gives one entity per query; look-up at https://efiling.drcor.mcit.gov.cy/DrcorPublic/SearchForm.aspx | CONFIRMED | https://efiling.drcor.mcit.gov.cy/DrcorPublic/SearchForm.aspx?sc=0&cultureInfo=en-AU (the link on the registrar's page) -> 200, 29,762 bytes: "Organisation and Name Search", criteria "Name" or "Reg. Number", "Login", "Orders Basket (0)". Nothing was searched | - |
| 47 | No key: the HEAD answered without one | CONFIRMED | HEAD of the three files -> 200, text/csv, no credentials | - |
| 48 | "Άδεια Χρήσης: Creative Commons Attribution 4.0 International (CC BY 4.0)" | CONFIRMED | Dataset page: "Άδεια Χρήσης" / "Creative Commons Attribution 4.0 International (CC BY 4.0)", and "License" the same in the metadata table | - |
| 49 | Registrar's page: "the following basic information is accessible free of charge: Organisation name, Registration date, Organisation type, Organisation status, Registered office address of company, Name of current directors and secretary/partner/owner of business name, Preview of pending services for filing to the register, Preview of documents filed, Last annual report filing date" | CONFIRMED | https://www.companies.gov.cy/en/company-lifecycle/search-for-company-information -> 200, text/html, 115,061 bytes: word for word | - |
| 50 | www.companies.gov.cy robots.txt closes only `/includes`, `/modules`, `/templates`, `/tools` | CONFIRMED | https://www.companies.gov.cy/robots.txt -> 200, text/plain, 595 bytes: "User-agent: *" with those four rules ("#Disallow: /layout" commented out) and a sitemap | - |
| 51 | The portal tags the dataset "Δεδομένα Υψηλής Αξίας" / "High Value Data" | CONFIRMED | Dataset page: both tags, the first linking `/el/search?f%5B0%5D=tags%3A587` | - |
| 52 | On data.europa.eu no Cypriot dataset is in the high-value category "Companies and company ownership" (29 datasets over GR, CY, HR, RO, BG, all Greek) | CONFIRMED | https://data.europa.eu/api/hub/search/search?filter=dataset&limit=50 with facets country cy, is_hvd true -> 200, 1,416 bytes, count 0: no Cypriot dataset is flagged high-value at all. The 29 of the five-country query were not recounted; the same facet query for Croatia returned 91 high-value datasets, 14 of them in the company sub-category "basic company information" (check/HR-Croatia.md, claim 32), so "all Greek" no longer holds for the five countries | - |
| 53 | The organisations file is 93,089,618 bytes, Last-Modified 2 November 2026; row count not read | CORRECTED | HEAD https://www.data.gov.cy/sites/default/files/organisations_104.csv -> 200, text/csv, content-length 93,320,612, Last-Modified 2 Dec 2026 07:56:07 GMT; officials 128,086,927 bytes; registered offices 21,450,210 bytes. No file downloaded (each is over the cap) | The December issue: 93.3 MB, 128.1 MB and 21.5 MB |
| 54 | "Frequency: Μηνιαία"; first released 29/08/2018 | CONFIRMED | Dataset page: "Frequency" "Μηνιαία", "Release Date" "29/08/2018" | - |
| 55 | "Modified 02/11/2026"; "Temporal Coverage 28/10/2026" | CORRECTED | Dataset page: "Modified" "02/12/2026"; "Temporal Coverage" "29/11/2026 - 29/11/2026" | The next monthly issue is out |
| 56 | A guessed `/api/1/search` answered 404 | UNVERIFIED | Not requested again. The portal runs EKAN/DKAN (claim 45), whose API addresses differ | - |
| 57 | The page lists an application built on the data, "EntityLedger - Cyprus counterparty intelligence search" (https://entityledger.io/) | CONFIRMED | Dataset page: "Εφαρμογή: EntityLedger - Cyprus counterparty intelligence search", link `entityledger.io/`; not requested | - |
| 58 | Applicant-tracking vendors: none listed | CONFIRMED | The table has no vendor row; nothing to check | - |
| 59 | Links to employers' own pages: none in a free source a program may read; the register has no website field | NOT DISPROVED | Register: no website field (claim 44). Ergodotisi has company pages (claim 23) but its terms ban bots | - |
| 60 | ccci.org.cy robots.txt admits every agent ("Content-Signal: search=yes,ai-train=no,use=reference Allow: /") and sets "Disallow: /" for about thirty named agents, among them ClaudeBot, anthropic-ai, Claude-Web | CONFIRMED | https://ccci.org.cy/robots.txt -> 200, text/plain, 2,676 bytes ("Cloudflare Managed Content"), header `cf-mitigated: challenge`: the "User-agent: *" group as quoted; 32 agents with "Disallow: /", ClaudeBot, anthropic-ai and Claude-Web among them | - |
| 61 | The Chamber's members' directory and terms not seen | UNVERIFIED | Not requested: robots.txt shuts out Anthropic's agents by name | - |
| 62 | No other directory was opened | NOT DISPROVED | Ergodotisi's company list (`/en-CY/companies`) is a directory under the board's terms (claim 22) | - |
| 63 | Archives of past adverts: none found; Kaggle and Zenodo not searched | CORRECTED | https://zenodo.org/api/records/11636825 (an address zenodo.org's robots.txt closes to every agent; requested before robots.txt was read - see the header) -> 200, application/json, 6,039 bytes: "Job Ads in Retail and E-commerce sectors for INAIR project countries", 2024-06-13, `cc-by-4.0`, open, "job advertisements from the retail and e-commerce sectors in Cyprus, Germany, Italy, Poland, and Romania"; `.../files/cyprusworkcom.csv/content` -> 200, 433,534 bytes: 40 rows, columns `jobTitle`, `jobDescAll`, `jobCompanyName`, `jobCandidate`, `txt`, `is_english`, `trans`; 25 distinct employers, none empty (found by the EU-wide check) | One small open archive: 40 Cypriot adverts of 2024, employer named |
| 64 | Paid: "upon payment of a ten euro (€10) fee, you may conduct a detailed search in the electronic file of the business entity of your choice"; names, addresses, directors and secretaries, members, share capital, charges, overview of filed documents | CONFIRMED | Registrar's page (claim 49): the sentence word for word; per company "Name (history) Registeredofficeaddress (history) Directorsandsecretaries (history) Members (history) Share capital (history) Charges and mortgages (post year 2000 registrations) Overview of all filed documents" | - |
| 65 | Who can buy the detailed search: anyone using the e-search (no condition on the page) | CONFIRMED | No condition on the registrar's page; the e-search site shows "Login" and "Orders Basket" | - |
| 66 | API4ALL (Infocredit Group): "Company data & KYB APIs", "Company search across global registries", "Credit, KYB and structure reports", "REST API with OAuth2 authentication" | CONFIRMED | https://infocreditgroup.com/ -> 200, 128,325 bytes: the last three phrases together; the menu "API4ALL Company data & KYB APIs". https://infocreditgroup.com/api4all -> 200, 77,660 bytes: "KYC API, company search and credit reports in one integration", "135+" countries, OAuth2, docs at api4all.readme.io | - |
| 67 | API4ALL's price is not published on the home page | CONFIRMED | Neither page names a price or a euro amount | - |
| 68 | Who can buy API4ALL: not stated on the home page | CORRECTED | Product page: "API4ALL v3 is a REST API for regulated institutions, fintechs and corporates"; "Request sandbox access", "Book Demo" | For regulated institutions, fintechs and corporates, by contact |
| 69 | The registrar issues certified copies and certificates for a fee; prices not read | CORRECTED | https://www.companies.gov.cy/en/knowledgebase/forms-fees -> 200, 132,729 bytes, first page of 82 entries: "Form for obtaining company's certified copies" - "FEE: variable"; beside it "Application for Beneficial Ownership report of a Legal Entity" "3,50" | Fee "variable"; no single price |
| 70 | A marketplace listing says Infocredit "has not published pricing information" for its Cyprus company profiles (search summary) | UNVERIFIED | Third party, not requested; Infocredit's own two pages publish no price (claim 67) | - |
| 71 | The employment service offers no paid or partner feed | NOT DISPROVED | Home, terms, news and announcements pages: none | - |

## For a personal job search and applications

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| Employment service's platform (pescps.dl.mlsi.gov.cy) | unclear | Vacancies behind CY Login, for residents of Cyprus; its "terms" are a disclaimer, no robots.txt (302) |
| Public Service Commission (psc.gov.cy) | no | robots.txt: "User-agent: *" "Disallow: /" (only Googlebot admitted) |
| Ergodotisi.com | no | Terms 5: "You may not: [...] Use bots or automated systems to scrape or misuse Platform data" |
| CyprusJobs.com | unclear | Terms not read (robots.txt shuts out Anthropic's agents); robots.txt closes nothing to other agents |
| Carierista.com | unclear | 403 (Cloudflare); no terms read |
| Kariera.com.cy | unclear | 403 (Cloudflare) even on robots.txt |
| Indeed, LinkedIn | no | Their terms (EU-wide file); not requested here |
| Jooble | unclear | EU-wide layer; its terms were not read (host refused) |
| EURES (Cypriot vacancies) | yes | See the EU-wide file |
| Company register on data.gov.cy (three CSV files) | yes | CC BY 4.0, no key, monthly; no activity code, website or e-mail |
| Registrar's free e-search | unclear | One entity per query; the site's terms were not read |
| Registrar's detailed search | no | Paid: "upon payment of a ten euro (€10) fee" |
| Infocredit API4ALL | no | Paid, no published price; for "regulated institutions, fintechs and corporates" |
| Chamber of Commerce (ccci.org.cy) | unclear | Not read (robots.txt shuts out Anthropic's agents) |
| Zenodo INAIR archive (`cyprusworkcom.csv`) | yes | Archive: CC BY 4.0, open; 40 Cypriot adverts of 2024 with the employer's name |

The Statistical Service's vacancy tables are left out: statistics, not adverts.

## Found beyond the research

- **Ergodotisi's terms ban bots and copying** (clauses 5 and 7) and name the operator, Melior Capital LTD (HE
  305965). The board has 2,542 open jobs and a company directory (`/en-CY/companies`), both under those terms.
- **An open archive with Cypriot adverts**: Zenodo record 11636825, file `cyprusworkcom.csv` - 40 adverts of
  March-May 2024 from retail and e-commerce, 25 employers named, CC BY 4.0. The depositor's licence does not
  change the terms of the board the adverts were collected from.
- **The national portal names APIs**: its developer page points to DKAN's "Dataset REST API and the Datastore
  API"; the portal runs EKAN. Whether the register's CSV files are loaded into the datastore (queryable row by
  row) was not tested.
- **No Cypriot dataset is flagged high-value on data.europa.eu** (count 0), although the national portal tags
  the register "High Value Data".
- The register's other two files are large too: officials 128 MB, registered offices 21.5 MB (December issue).
- The employment platform's news page announces a CY Login upgrade (25-26/09/2026) during which the platform
  was unreachable - the platform depends on CY Login.
- The Chamber of Commerce's site (ccci.org.cy) now answers even robots.txt with a Cloudflare challenge header
  (`cf-mitigated: challenge`).
