# Greece (GR) - check of the research

Checked on 2026-11-28 (19:53-19:59 UTC). Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`), no
added headers, no `-L`, one request at a time, transfers capped at 20 MB; two web searches, for finding the
addresses of terms pages. No account, key or login; no API key was requested and no form was submitted.
Requests per host: diavgeia.gov.gr 10 (its limit), opendata.businessportal.gr 4, www.jobfind.gr 3 (one a HEAD),
www.dypa.gov.gr 2 (its limit for this check), opendata-api.businessportal.gr 2 (documentation only),
data.europa.eu 2, findbiz.gr 2, www.kariera.gr 2 (the second 403), www.skywalker.gr 2 (the second 403), and 1
each to data.gov.gr (robots.txt), www.asep.gr (robots.txt), publicity.businessportal.gr (robots.txt),
mitos.gov.gr and docs.google.com (the register's access-request form, viewed only). No request to www.xe.gr or
elevategreece.gov.gr (they refused the researcher today). No employer's board and no vendor's data endpoint
was requested. Terms were read whole, in Greek, and searched with ρομπότ, robot, bot, crawler, spider, scrap,
αυτοματ, αυτόματ, μαζικ, συστηματικ, εξόρυξη, βάση δεδομένων, απαγορεύ.

**Finished on 2026-12-12 (11:32-11:52 EET, 09:32-09:52 UTC).** The check above was stopped by hand on
2026-11-28 at the minute its file was written (22:03 EET): its table ended at claim 52, several claims of the
research had no row, its request log was never written and the prohibited file stayed first pass. The second sitting kept every
row of 2026-11-28 as it stood, except claims 8, 11 and 50 (settled or completed today, marked "2026-12-12"), and
added claims 53-76 for the claims that had no row. Same client (curl 8.14.1, default User-Agent, no `-L`, capped
at 20 MB, one request at a time); three web searches, for finding pages. Requests today: diavgeia.gov.gr 4 (14
for the whole check), www.sepe.gr 3, help.workable.com 2 (robots.txt, one help article), skillscapes.csd.auth.gr
2 (robots.txt 404, one page), and 1 each to www.dypa.gov.gr (robots.txt: the host's third request of the check),
findbiz.gr (robots.txt: its third), data.europa.eu (one record) and stesiam-astro.pages.dev (host name did not
resolve). No request to www.jobfind.gr (three spent on 2026-11-28), www.kariera.gr or www.skywalker.gr (both
refused the check on 2026-11-28, and their robots.txt shut out Anthropic's agents by name), data.gov.gr (its
robots.txt shuts out `curl` by name), www.xe.gr or elevategreece.gov.gr. Request log: the requests of 2026-11-28
were not logged (the stopped writer never wrote the file); those of 2026-12-12 are in
`evidence/request-logs/southeast-europe-check.tsv` (tags `gr-`).

The research file has the section "Through the employers"; it is checked below (claims 38-52 and 67-76).

**data.gov.gr was not read beyond robots.txt.** That file sets "Disallow: /" for a group of named clients that
includes `curl` - the client of this check, under its own name. Its terms page therefore stays unread
(UNVERIFIED); its catalogue was read in data.europa.eu's copy.

## Corrections and unverified claims (apply these first)

- CORRECTED (claims 12, 16, 18): **Diavgeia's terms can be read and they license the content.** The page
  `/termsOfUse` loads its text from https://diavgeia.gov.gr/views/static/termsOfUse.html (a plain file). Clause 3:
  "Το συνολικό περιεχόμενο του παρόντος δικτυακού τόπου διατίθεται στο κοινό δωρεάν με τους ειδικότερους όρους
  της Ελληνικής άδειας Creative Commons Αναφορά Προέλευσης (CC BY v.4.0) [...] εκτός εάν ορίζεται διαφορετικά"
  (the whole content of the site is given to the public free under CC BY 4.0, unless stated otherwise). Clause
  4: "Τα έγγραφα και πληροφορίες δημοσίου τομέα που αναρτώνται στον διαδικτυακό τόπο [...] μπορούν να
  χρησιμοποιηθούν, επαναχρησιμοποιηθούν, διαδοθούν μέσω συνδέσμων και να αναδημοσιευθούν, για εμπορικούς ή μη
  σκοπούς, χωρίς να απαιτείται άδεια ή καταβολή οικονομικού ανταλλάγματος, υπό τους όρους του Ν. 3448/2006
  [...] και σε κάθε περίπτωση υπό τον όρο αναφοράς της πηγής τους" (public-sector documents and information
  posted on the site may be used, reused and republished, commercially or not, without permission or payment,
  with the source named). No clause on robots or automated reading. The verdict becomes **yes**.
- CORRECTED (claim 9): Diavgeia's API documentation is readable by a plain client: the page `/api/help` loads
  https://diavgeia.gov.gr/views/static/apiHelp.html (338,718 bytes). It gives the production base address
  ("για το παραγωγικό σύστημα το API_BASE_URL είναι το https://diavgeia.gov.gr/opendata"), JSON or XML, and the
  search parameters `ada`, `subject`, `protocol`, `term`, `org`, `unit`, `signer`, `type`, `tag`, `from_date`,
  `to_date`, `from_issue_date`, `to_issue_date`, `status`, `page`, `size`.
- CORRECTED (claims 14, 47): the six-month window is a rule of the API, not a limit of the data: "Αν οριστούν
  τιμές για τα from_issue_date και to_issue_date και το διάστημα που ορίζουν ξεπερνά τις 180 ημέρες, το σύστημα
  αυτομάτως εισάγει ως τιμή του to_issue_date την τιμή του from_issue_date "συν" 180 ημέρες" (a window longer
  than 180 days is cut to 180). Older windows answer: the same search for 1 January to 28 June 2012 returned
  `"total": 3166`, newest record issued 2012-06-06. So Diavgeia is also an archive of past public notices, 180
  days per query. Page size: "Για μη εγγεγραμμένους χρήστες το μέγιστο μέγεθος της σελίδας είναι 500
  αποτελέσματα, ενώ για εγγεγραμμένους χρήστες το αντίστιχο όριο είναι 1000" (500 results a page without an
  account, 1,000 with one).
- CORRECTED (claim 11): the employer is an identifier in the search answer, but the documentation gives the
  look-up `GET /organizations/:uid`, whose sample answer carries `label` (the body's name), `abbreviation`,
  `category`, `vatNumber` and `website`. Called on 2026-12-12 for the record seen:
  https://diavgeia.gov.gr/opendata/organizations/50067.json -> 200, `"label":"ΕΘΝΙΚΟ ΑΣΤΕΡΟΣΚΟΠΕΙΟ ΑΘΗΝΩΝ"`,
  `"vatNumber":"090050779"`, `"website":"http://www.noa.gr/"`, `"latinName":"noa"`.
- CORRECTED (claim 73, 2026-12-12): **the IT employers' federation publishes its member list.**
  https://www.sepe.gr/members/sepe-members/ ("Οι Επιχειρήσεις - Μέλη του ΣΕΠΕ") lists member companies with
  name, website, address, telephone and activities, filterable by letter and by category (Cloud Service
  Providers, Distribution and Retail, Hardware Devices, IT Infrastructure, IT Services, Software, Telecom
  services, Άλλες Δραστηριότητες); 12 entries on the first load, the rest by a "load more" script. robots.txt
  closes only `/netvolution/`.
- CORRECTED (claim 5): DYPA's all-vacancies page names three columns of its result table, each with a filter:
  "Επίπεδο Μόρφωσης" (level of education), "Είδος Απασχόλησης" (kind of employment), "Περιοχή Απασχόλησης"
  (area of employment). The table itself (`id="jobs-table"`) is empty in the HTML and is filled by the page's
  script `vendor/core/js/job-search.js`.
- CORRECTED (claim 22): the ASEP notices dataset holds 45 entries: 40 PDF, 1 RAR and 4 links to www.asep.gr
  (a host closed to every agent); 41 files sit on data.gov.gr. The notice numbers run from **2015** to 2019
  (2015: 3, 2016: 4, 2017: 16, 2018: 11, 2019: 11), not from 2016. Sizes recorded add up to 20,781,094 bytes.
- CORRECTED (claim 21): the two datasets shown under machine-translated titles are "Προσκλήσεις (για θέσεις
  εργασίας)" (invitations; two links to pages of asep.gr, 2018 and 2019) and "Ανακοινώσεις (για θέσεις
  εργασίας)" (announcements; one link to asep.gr). A fourth ASEP record exists: "Υποδείγματα ανακοινώσεων (για
  θέσεις εργασίας)" (templates; one link to asep.gr).
- CORRECTED (claim 42): GEMI's access-request form is not "drawn by script": the page embeds a Google Form
  (`docs.google.com/forms/d/e/1FAIpQLSeeIxbN5y1ZAA5hybiFaHZl54OaUM-1_XX-2SZScQEEvHER-w/viewform`), and
  "Loading…" is the frame's placeholder. The form: "Συμπληρώστε τα παρακάτω πεδία. Λόγω του μεγάλου αριθμού
  αιτήσεων παρακαλούμε περιμένετε λίγες μέρες έως ότου το αίτημα εξεταστεί και απαντηθεί στο email που θα
  δώσετε." (fill in the fields; because of the large number of requests, wait a few days until the request is
  examined and answered by e-mail). It asks three things: an e-mail address, "Περιγραφή χρήσης της υπηρεσίας"
  (a description of the application or purpose) and "Αναμενόμενος όγκος χρήσης - σε requests ανά ημέρα"
  (expected requests a day: under 1,000, under 5,000, under 10,000, over 10,000). It names no class of
  applicant and no price. Nothing was submitted.
- CORRECTED (claim 41): the search method returns whole company records (`searchResults`: an array of
  `Company`), at most 200 a call ("Πλήθος αποτελεσμάτων που ζητούνται στο τρέχον request. Μέγιστο 200."), and
  "Πρέπει να εισαχθεί τουλάχιστον ένα κριτήριο" (at least one criterion is required). So website and e-mail come
  with the list, not only with the single-company call.
- CORRECTED (claim 51): who can order a GEMI certificate is on the page: "Κάθε ενδιαφερόμενος μπορεί να λάβει
  αποκλειστικά σε ηλεκτρονική μορφή, πιστοποιητικά, αντίγραφα ή αποσπάσματα" (anyone interested), filed by
  "Νομικά πρόσωπα, Φορείς του Δημοσίου, Φυσικά πρόσωπα" (legal persons, public bodies, natural persons). Price
  "5 €" confirmed.
- CORRECTED (claim 52): Findbiz's terms (read today) describe the paid product: an annual subscription - "Η
  ετήσια συνδρομή για επιχειρήσεις σε Ελλάδα, Βουλγαρία, Ρουμανία και Κύπρο" - open to "Οποιοσδήποτε
  επιχειρηματίας ή επαγγελματίας" (any businessman or professional), "Έναντι συμφέροντος τιμήματος" (for an
  advantageous price; no figure), with single Business Reports and sector studies sold separately. No price is
  published on the home page or in the terms.
- UNVERIFIED (blocked): Kariera.gr's terms. https://www.kariera.gr/documents/terms-and-conditions (address from a
  web search) -> 403, a Cloudflare page "Sorry, you have been blocked". Host dropped.
- UNVERIFIED (blocked): Skywalker.gr's terms, publisher and archive sitemap. https://www.skywalker.gr/ -> 403, a
  Cloudflare challenge ("Just a moment...", header `cf-mitigated: challenge`). Host dropped.
- UNVERIFIED (blocked): xe.gr and Elevate Greece - no request (they refused the researcher today).
- UNVERIFIED: data.gov.gr's own terms and dataset pages - robots.txt shuts out `curl` by name (see above).
- UNVERIFIED: DYPA's home page, "Hot Jobs", JOBmatch, the `/eures` section and the two feeds' content - the
  host's two requests of 2026-11-28 went to the terms and the all-vacancies page, its third (2026-12-12) to
  robots.txt, which is now confirmed (claim 8).
- UNVERIFIED: whether Jobfind's RSS feed is alive. A HEAD of the linked address
  `http://www.jobfind.gr/rss/rssjobfind_recentads.ashx` -> 301 to the same address on https; that was the
  host's third request, so it was not followed. Jobfind's robots.txt was not requested again; nor were its list
  address `/JobAdsSearch/GR/Theseis_Ergasias` and its "External ATS / Career Site Redirect" help page (claims
  60, 61).
- UNVERIFIED: Diavgeia's publisher as the research names it, "Υπουργείο Ψηφιακής Διακυβέρνησης" (claim 53):
  the terms, read again today, say in clause 1 that the site "ανήκει στο Υπουργείο Διοικητικής Μεταρρύθμισης
  και Ηλεκτρονικής Διακυβέρνησης" - an earlier name of the ministry; the research's wording was not seen.
- UNVERIFIED: the EURES count of 208 (EU-wide check, not recounted); the press figure of 3,000 "Hot Jobs"
  postings (claim 56); Kariera's publisher, "Kariera Group" (claim 62); the scrapers on apify.com (claim 64);
  Indeed's and LinkedIn's terms (claim 66, EU-wide file); the third-party statements on who gets a GEMI key and
  on 8 requests a minute (claim 68); how often GEMI's `url` and `email` are filled, its volume and update cycle
  (claim 69, no key); Findbiz's company-page address and whether it shows the website (claim 71); the news item
  on 22,000 datasets (claim 59); the library page on Findbiz (claim 75).

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | DYPA, Εθνικής Αντιστάσεως 8, Άλιμος; the site links its "Προηγούμενος Ιστότοπος" (previous site) | CONFIRMED | https://www.dypa.gov.gr/anazitisi-thesis-ergasias -> 200, text/html, 75,796 bytes: footer "Έδρα: Εθνικής Αντιστάσεως 8, Άλιμος, 17456", link "Προηγούμενος Iστότοπος". The Diavgeia address `f/oaed` was not looked for | - |
| 2 | DYPA terms: "Ρητά απαγορεύεται οποιαδήποτε εμπορική χρήση του περιεχομένου της διαδικτυακής πύλης, όπως και οποιαδήποτε άλλη χρήση αυτού χωρίς την προηγούμενη γραπτή άδεια της ΔΥΠΑ." | CONFIRMED | https://www.dypa.gov.gr/oroi-xrisis-prosopika-dedomena-kanones-asfalias-diadiktiakis-pylis -> 200, text/html, 99,040 bytes: the sentence, word for word, in the first paragraph | - |
| 3 | DYPA terms: "απαγορεύεται ρητά η αναπαραγωγή, αναδημοσίευση, αντιγραφή, αποθήκευση, [...] φόρτωση (download) [...] χωρίς την προηγούμενη ρητή συναίνεση της ΔΥΠΑ. Κατ’ εξαίρεση επιτρέπεται η μεμονωμένη αποθήκευση και αντιγραφή τμημάτων του περιεχομένου σε απλό προσωπικό υπολογιστή για αυστηρά προσωπική χρήση [...]" | CONFIRMED | Same page: both sentences, word for word; the exception ends "χωρίς αυτό να σημαίνει παραχώρηση δικαιωμάτων πνευματικής ιδιοκτησίας", and requests for consent go through the site's contact form | - |
| 4 | DYPA terms have no clause on robots, scripts or automated queries | CONFIRMED | Same page: the only match of the search words is "το σύστημα της ΔΥΠΑ συλλέγει αυτόματα πληροφορίες" (the site's own logging). No occurrence of RSS, feed, API or open data in the terms | - |
| 5 | The all-vacancies page is a search form with three criteria - specialty, regional unit (74 listed), inside/outside a programme; the HTML holds no vacancy; fields of a vacancy not seen | CORRECTED | The vacancies page above: "Ειδικότητα", a selector with 74 options "ΠΕΡΙΦΕΡΕΙΑΚΗ ΕΝΟΤΗΤΑ ...", three check boxes "Εντός προγράμματος", "Εκτός προγράμματος", "Εντός & εκτός προγράμματος", buttons "Καθαρισμός" and "Αναζήτηση"; an empty table `jobs-table` (no cell); column filters "Επίπεδο Μόρφωσης", "Είδος Απασχόλησης", "Περιοχή Απασχόλησης"; scripts `job-search.js`, `datatables.js` | The form is as described; three result columns are named in the page (education level, kind of employment, area) |
| 6 | The pages link JOBmatch and two feeds, `/feed` and `/feed-pr`; "Hot Jobs" at `/el/hotjobs` | CONFIRMED | Both pages read carry `<link rel="alternate" type="application/rss+xml" href="https://www.dypa.gov.gr/feed" title="ΔΥΠΑ">` and `.../feed-pr` titled "ΟΑΕΔ", and a link to https://www.dypa.gov.gr/jobmatch . "Hot Jobs" and the page `/psakhno-ghiathesi-erghasias` were not requested (two requests allowed) | Feeds and JOBmatch confirmed; "Hot Jobs" UNVERIFIED |
| 7 | No open-data dump, documented API or vacancy feed of DYPA | NOT DISPROVED | data.europa.eu, Greece: "θέσεις εργασίας" -> 898 hits, 40 read; "ΓΕΜΗ ΔΥΠΑ ΟΑΕΔ" -> 58 hits, 40 read. The employment service's records are registered unemployment by month, benefits, programmes and one "Εγγεγραμμένοι Άνεργοι" CSV - no vacancies. data.gov.gr itself was not searched (robots.txt) | - |
| 8 | DYPA robots.txt: "User-agent: * Disallow:" | CONFIRMED | 2026-12-12: https://www.dypa.gov.gr/robots.txt -> 200, text/plain, 24 bytes, Last-Modified 10 Jun 2021: "User-agent: *" / "Disallow:" (nothing closed). (Not requested on 2026-11-28: the host's two requests went to the terms and the vacancies page) | - |
| 9 | Diavgeia's documentation at /api/help is a script page whose text a plain client cannot get | CORRECTED | https://diavgeia.gov.gr/api/help -> 200, text/html, 22,187 bytes (the shell); the route table https://diavgeia.gov.gr/js/app.js -> 200 maps `/api/help` to `/views/static/apiHelp.html`; https://diavgeia.gov.gr/views/static/apiHelp.html -> 200, text/html, 338,718 bytes: "Δι@ύγεια - API Ανοιχτών Δεδομένων", the whole documentation | The documentation is a plain file: https://diavgeia.gov.gr/views/static/apiHelp.html |
| 10 | Diavgeia endpoints `opendata/types.json` and `opendata/search.json?type=Γ.3.1&size=1`; types "Γ.3.1 ΠΡΟΚΗΡΥΞΗ ΠΛΗΡΩΣΗΣ ΘΕΣΕΩΝ", "Γ.3.2 ΠΙΝΑΚΕΣ ΕΠΙΤΥΧΟΝΤΩΝ, ΔΙΟΡΙΣΤΕΩΝ & ΕΠΙΛΑΧΟΝΤΩΝ", "Γ.3.3 ΔΙΟΡΙΣΜΟΣ" | CONFIRMED | https://diavgeia.gov.gr/opendata/types.json -> 200, application/json, 5,743 bytes: 43 types, the three labels exactly. Search -> 200, application/json, 2,006 bytes | - |
| 11 | One Γ.3.1 record carries `subject`, `protocolNumber`, `issueDate`, `organizationId`, `unitIds`, `signerIds`, `decisionTypeId`, `thematicCategoryIds`, `extraFieldValues.vacancyOpeningType`, `ada`, `publishTimestamp`, `status`, `url`, `documentUrl`; the employer is an identifier, not a name; no occupation code, place or deadline field | CORRECTED | The search answer: all the fields named, also `submissionTimestamp`, `versionId`, `privateData`, `attachments`, `correctedVersionId`; `organizationId` "50067"; `status` "PUBLISHED"; subject a call for one fixed-term post in a research project. Documentation: `GET /organizations/:uid` with `label`, `vatNumber`, `website` in its sample. 2026-12-12: https://diavgeia.gov.gr/opendata/organizations/50067.json -> 200, application/json, 414 bytes: label "ΕΘΝΙΚΟ ΑΣΤΕΡΟΣΚΟΠΕΙΟ ΑΘΗΝΩΝ", vatNumber "090050779", website "http://www.noa.gr/", category "NPDD" | The fields are as listed; the body's name, tax number and website come from a second documented call, `/opendata/organizations/<uid>.json` (seen 2026-12-12) |
| 12 | Diavgeia: licence or terms not read | CORRECTED | https://diavgeia.gov.gr/views/static/termsOfUse.html -> 200, text/html, 23,487 bytes, 14 clauses read whole: clauses 3 and 4 as quoted above | CC BY 4.0 for the site's content; public-sector documents reusable for any purpose with the source named |
| 13 | No key: both requests answered without one | CONFIRMED | Four data requests answered 200 without credentials. Documentation: Basic Authentication only "Για την αποστολή requests σε προστατευμένους πόρους" (for protected resources - posting acts); unregistered users get 500 results a page | - |
| 14 | 5,697 acts of type Γ.3.1 in the window the API applied by itself (2026-06-01 to 2026-11-28, status "Αναρτημένη") | CONFIRMED | The search answer: `"total": 5697`, `query` with both date ranges from 2026-06-01 and `status:"Αναρτημένη"`. The window is the documented default of 180 days | - |
| 15 | Continuous; the record seen was published on 2026-11-27 | CONFIRMED | `publishTimestamp` 1795797266869 = 2026-11-27 16:34 UTC; `issueDate` 2026-11-27 | - |
| 16 | Diavgeia usable: unclear | CORRECTED | Terms (claim 12), no key (claim 13), robots.txt leaves `/opendata/` open (claim 17) | Usable: yes - CC BY 4.0, no key; only the document addresses are closed to crawlers |
| 17 | Diavgeia robots.txt, whole file: "User-agent: * Disallow: /decision/view Disallow: /doc/* Disallow: /luminapi/api/decisions/* Disallow: /f/all/ada/*" | CONFIRMED | https://diavgeia.gov.gr/robots.txt -> 200, text/plain, 120 bytes: those five lines, Last-Modified 21 Oct 2026 | - |
| 18 | The page shell carries a notice that search is possible only by act number because of emergency maintenance | CONFIRMED | The shell of /api/help: "Λόγω έκτακτης τεχνικής συντήρησης αυτή την στιγμή η αναζήτηση πράξεων είναι δυνατή μόνο βάσει του ΑΔΑ και έχει ανασταλεί προσωρινά η εμφάνιση στατιστικών". It stands in the HTML beside other conditional notices; the API searches answered | - |
| 19 | ASEP robots.txt, whole file: "User-agent: * Disallow: / Disallow: /*.xls$ Disallow: /*.zip$ Disallow: /*.rar$ Disallow: /*.pdf$" | CONFIRMED | https://www.asep.gr/robots.txt -> 200, text/plain, 101 bytes: those six lines | - |
| 20 | ASEP: no feed, API or developer page | NOT DISPROVED | Nothing but robots.txt may be read on the host; its four catalogue records (claim 21) are links and old files | - |
| 21 | Three ASEP datasets on data.gov.gr: "Προκηρύξεις (για θέσεις εργασίας)" (`2ed4b0d6-...`) and two under machine-translated titles (`4a9bf918-...`, 2 files, JSPX; `4e7a492a-...`, 1 file) | CORRECTED | https://data.europa.eu/api/hub/search/search?q=θέσεις εργασίας (Greece, limit 40) -> 200, application/json, 1,143,643 bytes, count 898: the three records with their Greek titles, a fourth of ASEP (`5a31f77c-4f43-41d9-a555-e32cec894650`) and one of Δήμος Μυλοποτάμου (`b95e277d-...`, "Ανακοινώσεις για πλήρωση θέσεων εργασίας", a link to the municipality's site) | See the corrections |
| 22 | The notices dataset: 45 files (PDF and RAR), one notice each, numbered 2016 to 2019; description "Προκηρύξεις πλήρωσης θέσεων προσωπικού."; keywords "Από μετάπτωση", "repository.data.gov.gr"; update "not planned"; modified 2026-11-26 | CORRECTED | Same answer, record `2ed4b0d6-...`: 45 distributions - PDF 40, RAR 1, no format 4 (links to www.asep.gr); titles from "1Κ/2015 Πλήρωση 110 θέσεων εργασίας ΠΕ και ΤΕ στη ΔΕΗ" to "5ΕΑ/2019 ..."; description, keywords, "not planned" and modified 2026-11-26 as stated | 2015 to 2019; 40 PDF, 1 RAR, 4 links |
| 23 | Example file `.../resource/509d61ec-.../download/2019-4k.pdf`, 392,506 bytes by the record; no file fetched | CONFIRMED | Same record: that address, `byte_size` 392506, title "4Κ/2019 Πλήρωση με σειρά προτεραιότητας 62 θέσεων ... “Enterprise Greece”". No file fetched today either | - |
| 24 | Every file of the record: "Creative Commons Attribution 4.0 International" | CONFIRMED | Same record: licence `CC_BY_4_0` on 45 of 45 | - |
| 25 | data.gov.gr robots.txt: for every agent "Disallow: /api/", "/revision/", "/stats/", "/dataset/rate/", "*/dataset/*?*q=" and the other filtered listings, "Crawl-delay: 10", "Allow: /dataset/?page="; "Disallow: /" for named agents, among them "HTTrack, Wget, curl, libwww-perl, Nutch, Scrapy, Java, python-requests, Go-http-client", GPTBot, ClaudeBot and the like | CONFIRMED | https://data.gov.gr/robots.txt -> 200, text/plain, 3,373 bytes: all of it, also "Disallow: /dataset/*/history" and "Disallow: /_tracking" for every agent. No other request to the host | - |
| 26 | Jobfind.gr is run by ΒΑΔΑΣΗΣ Α. - ΠΑΤΟΥΧΑΣ Λ. Ο.Ε., Γληνού 32, Θεσσαλονίκη | CONFIRMED | https://www.jobfind.gr/content/GR/Oroi_Hrisis -> 200, text/html, 133,887 bytes: "ΒΑΔΑΣΗΣ Α. - ΠΑΤΟΥΧΑΣ Λ. Ο.Ε. / ΓΛΗΝΟΥ 32, ΤΚ 54249 ΘΕΣΣΑΛΟΝΙΚΗ"; "Ημερομηνία τελευταίας τροποποίησης όρων: 04.06.2026" | - |
| 27 | Jobfind terms 4.2: a limited licence "για αυστηρά προσωπική σας χρήση" that does not include the right to "(ε) χρησιμοποιείτε bots, spiders, crawlers ή οποιοδήποτε παρεμφερές εργαλείο πρόγραμμα ή εφαρμογή, ή προβείτε σε οποιαδήποτε ενέργεια που ενδέχεται να υποβάλει ασυνήθιστο ή δυσανάλογο βάρος στα πληροφοριακά μας συστήματα" | CONFIRMED | Same page, "4.2. Περιορισμένη άδεια χρήσης του Περιεχομένου της Ιστοσελίδας για αυστηρά προσωπική χρήση.": the sentence and item (ε), word for word | - |
| 28 | Jobfind terms 4.3: "η Jobfind, απαγορεύει την εξαγωγή ή/και επαναχρησιμοποίηση του συνόλου ή ουσιώδους μέρους του περιεχομένου της βάσης δεδομένων"; "δεν επιτρέπεται η επανειλημμένη και συστηματική εξαγωγή ή/και επαναχρησιμοποίηση ουσιωδών ή επουσιωδών μερών" | CONFIRMED | Same page, "4.3 Ειδικό πνευματικό δικαίωμα κατασκευαστή βάσης δεδομένων": both, word for word; the second goes on "εφόσον συνεπάγεται τη διενέργεια πράξεων που έρχονται σε σύγκρουση με την κανονική εκμετάλλευση της βάσης δεδομένων ή θίγουν αδικαιόλογητα τα νόμιμα συμφέροντα της Jobfind" | - |
| 29 | Jobfind's pages link an RSS feed, `http://www.jobfind.gr/rss/rssjobfind_recentads.ashx`, and a list by company, `/companies/list/all/gr/etaireies`; the feed's own terms were not found | CONFIRMED | https://www.jobfind.gr/ -> 200, text/html, 70,397 bytes, and the terms page: a link to that address around an image "RSS Feeds"; "Θέσεις Εργασίας ανά Εταιρεία". The terms do not mention RSS or feeds (no match). HEAD of the feed address -> 301 to https, not followed | The link is there; whether the feed answers was not established |
| 30 | Jobfind robots.txt, whole file: "User-agent: * Allow: /" | UNVERIFIED | Not requested: the host's three requests went to the terms, the home page and the feed's headers | - |
| 31 | Kariera.gr robots.txt: for every agent "Content-Signal: search=yes,ai-train=no,use=reference Allow: /" and "Allow: / ... Disallow: /admin/ Disallow: /api/ Disallow: /*.json Disallow: /*?*seniority= ... /*?*industry= ... /*?*company= ... /*?*salary= ... /*?*event= ... /*?*,"; "Disallow: /" for more than thirty named agents; a sitemap | CONFIRMED | https://www.kariera.gr/robots.txt -> 200, text/plain, 3,034 bytes: both groups, every rule named; 33 groups of named agents (ClaudeBot, anthropic-ai, Claude-Web, GPTBot, CCBot, Amazonbot, Bytespider and others, last `meta-webindexer`); curl is not named | - |
| 32 | Kariera.gr terms not read | UNVERIFIED | https://www.kariera.gr/documents/terms-and-conditions -> 403, text/html, 5,658 bytes: "Sorry, you have been blocked / You are unable to access kariera.gr" (Cloudflare) | - |
| 33 | Skywalker.gr robots.txt: for every agent "Allow: /" and a group closing `/manage/`, `/emails/`, storage folders, login and password pages, "/*/apply", "/*/contact", "/*/delete-account"; "Disallow: /" for about thirty named agents; "User-agent: ClaudeBot Crawl-delay: 10", "User-agent: Claude-SearchBot Crawl-delay: 5"; four sitemaps, one of archived adverts | CONFIRMED | https://www.skywalker.gr/robots.txt -> 200, text/plain, 3,785 bytes: all of it; the four sitemap lines end `sitemap-index.xml`, `sitemap-companies-index.xml`, `sitemap-big-ads-index.xml`, `sitemap-big-ads-archived-index.xml`; curl is not named | - |
| 34 | Skywalker.gr terms not read | UNVERIFIED | https://www.skywalker.gr/ -> 403, text/html, 5,332 bytes, "Just a moment...", `cf-mitigated: challenge` | - |
| 35 | xe.gr answers with a CAPTCHA page (405) | UNVERIFIED | No request: the host refused the researcher today | - |
| 36 | 208 EURES vacancies with a workplace in Greece | UNVERIFIED | EU-wide check; not recounted | - |
| 37 | data.europa.eu search for "θέσεις εργασίας ΔΥΠΑ": 902 hits, the ASEP records among the first twelve, the rest unrelated | CONFIRMED | The query "θέσεις εργασίας" -> 898 hits; of 40 read, 5 concern job notices (4 ASEP, 1 municipality), the rest parking places, work permits, archaeological sites and the like | - |
| 38 | GEMI open data: publisher Κεντρική Υπηρεσία Γ.Ε.ΜΗ. at ΚΕΕΕ; documentation at opendata.businessportal.gr, `/techdocs/`, the Swagger screen and `/api-docs` (Swagger 2.0, "ΓΕΜΗ Open Data", version 1.0.0) | CONFIRMED | https://opendata.businessportal.gr/ -> 200, 13,906 bytes: "Η Κεντρική Υπηρεσία ΓΕΜΗ (KEEE) διαθέτει για τους developers διεπαφή πρόσβασης σε δεδομένα ΓΕΜΗ"; https://opendata-api.businessportal.gr/api-docs -> 200, application/json, 39,966 bytes: swagger "2.0", title "ΓΕΜΗ Open Data", version "1.0.0"; https://opendata-api.businessportal.gr/opendata/docs/ -> 200, 4,008 bytes, header `Swagger-API-Docs-URL: /api-docs` | - |
| 39 | Endpoints `/api/opendata/v1`: `GET /companies`, `/companies/{arGemi}`, `/companies/{arGemi}/documents`, `/metadata/...` | CONFIRMED | The specification: basePath `/api/opendata/v1`; those paths, also `/metadata/activities`, `/prefectures`, `/municipalities`, `/companyStatuses`, `/legalTypes`, `/gemiOffices`, `/assemblySubjects`, `/downloadFile`, `/health`. No data endpoint called | - |
| 40 | The `Company` record: `arGemi`, `afm`, `coNameEl`, ..., **`url`**, **`email`**, ..., `activities`, `persons`, `capital`, `stocks`, `branch`; no telephone, no number of employees | CONFIRMED | The specification, definition `Company`: the 29 properties in that order; `url`: "Web site"; `email`: "Email Επιχείρησης"; activity with `kadVersion` "ΚΑΔ version 2008 ή 2026"; no property for a telephone or staff | - |
| 41 | API only; the search takes `arGemi`, `afm`, `name`, `legalTypes`, `gemiOffices`, `municipalities`, `prefectures`, `statuses`, `isActive`, `activities`, `resultsSortBy`, `resultsOffset`, `resultsSize`; no bulk file | CORRECTED | The specification: those 13 parameters; `resultsSize` default 10, maximum 200; the answer is `searchMetadata.totalCount` and `searchResults` (whole `Company` records). No bulk file on the four pages read; on data.europa.eu the register's record has no distribution, and a second one, "Αριθμός εταιρειών ΓΕΜΗ ανά νομό και νομική μορφή" (CSV, Υπουργείο Ανάπτυξης), is a count | Whole records, 200 a page, at least one criterion |
| 42 | A key in the header `api_key`, received after the central service accepts a registration form; the form at /register/ is drawn by script; a test key "api-docs-key" with limited calls per IP that does not replace the request | CORRECTED | Home page: "Θα πρέπει να συμπληρώσει την φόρμα εγγραφής ( register ) και αφού η ΚΥ ΓΕΜΗ αποδεχτεί το αίτημα πρόσβασης να παραλάβει ειδικό api_key"; `/techdocs/` -> 200, 15,617 bytes: "το δοκιμαστικό κλειδί api-docs-key", "υπόκειται σε περιορισμένο αριθμό κλήσεων ανά IP. Δεν υποκαθιστά επομένως τη διαδικασία αιτήματος πρόσβασης"; specification: `api_key` in the header; `/register/` -> 200, 9,597 bytes: an embedded Google Form; the form -> 200, 108,285 bytes (see the corrections) | The form is a Google Form asking for an e-mail, the purpose and the expected daily volume; the test key was not used |
| 43 | Licence: "Η χρήση των API και τα ανοικτά δεδομένα ΓΕΜΗ χορηγούνται με άδεια ODC-BY-1.0"; "οποιοσδήποτε ενδιαφερόμενος να μπορεί να αναπτύξει τρίτες υπηρεσίες"; "Η αίτηση πρόσβασης και η έναρξη χρήσης των API σημαίνουν την πλήρη αποδοχή του χρήστη" | CONFIRMED | https://opendata.businessportal.gr/license/ -> 200, 9,406 bytes: the first sentence is the whole text of the page; the other two on the home page, word for word. The specification names the licence too: "ODC-BY-1.0" | - |
| 44 | No price is named anywhere on the portal | CONFIRMED | The four pages, the form and the specification: no price, fee or tariff | - |
| 45 | publicity.businessportal.gr robots.txt: "User-agent: * Disallow: /*" (whole file) | CONFIRMED | https://publicity.businessportal.gr/robots.txt -> 200, text/plain, 29 bytes: those two lines | - |
| 46 | data.europa.eu lists "Γενικό Εμπορικό Μητρώο (ΓΕΜΗ)" (`02673dbf-...`, issued 2026-01-30) as high-value, category "Companies and company ownership", Regulation (EU) 2023/138, landing page opendata.businessportal.gr, no file attached | CONFIRMED | https://data.europa.eu/api/hub/search/search?q=ΓΕΜΗ ΔΥΠΑ ΟΑΕΔ (Greece, limit 40) -> 200, 1,511,014 bytes, count 58; first record: `is_hvd` true, category `c_a9135398`, `applicable_legislation` `.../eli/reg_impl/2023/138/oj`, landing page as stated, 0 distributions, issued 2026-01-30, modified 2026-05-11 | - |
| 47 | Archives: ASEP notices (45 files, 2016-2019, CC BY 4.0, employer in the title, no occupation field); Diavgeia - whether an older window can be asked for was not tested | CORRECTED | Claims 22-24; https://diavgeia.gov.gr/opendata/search.json?type=Γ.3.1&from_issue_date=2012-01-01&to_issue_date=2012-06-28&size=1 -> 200, 1,732 bytes: `"total": 3166`, a record of 2012-06-06 ("Πρόσκληση εκδήλωσης ενδιαφέροντος για μεταδιδακτορικό συνεργάτη ...") | ASEP: 2015-2019. Diavgeia: every 180-day window back to at least 2012 can be asked for |
| 48 | Applicant-tracking vendors: none listed | CONFIRMED | The table has no vendor row; nothing to check, and no vendor's page was opened | - |
| 49 | findbiz.gr (ICAP CRIF): a directory searchable by keyword over "κύριο NACE-2.1, Κλάδο ICAP, Περιγραφή Εταιρείας"; terms at `/el/terms-and-conditions/` not read | CORRECTED | https://findbiz.gr/ -> 200, 85,805 bytes: "Η αναζήτηση με keyword γίνεται στο κύριο NACE-2.1, Κλάδο ICAP, Περιγραφή Εταιρείας"; four countries (Greece, Bulgaria, Romania, Cyprus), ">1.5 εκ." companies, ">170.000" contacts. Terms -> 200, 77,045 bytes, read whole: use "μόνο προσωπική ή για εσωτερικές του ανάγκες"; "απαγορεύεται η δημοσίευση, μετάδοση, μεταβίβαση, αναπαραγωγή, [...] με οποιοδήποτε τρόπο ή μέσο για την εμπορική τους εκμετάλλευση ή για οποιονδήποτε άλλο ρητώς μη συμφωνημένο σκοπό"; no clause on robots. robots.txt not requested | Terms read: personal or internal use; no clause on robots |
| 50 | Elevate Greece: 403; its record on the open data portal is a decision and a table of datasets, not the list of startups | CONFIRMED | 2026-12-12, the record: https://data.europa.eu/api/hub/search/datasets/12412deb-6a6b-4135-be50-ce62db3ef8d4 -> 200, application/json, 42,468 bytes: "Απόφαση διάθεσης δεδομένων της εταιρείας «Εθνικό Μητρώο Νεοφυών Επιχειρήσεων Α.Ε.» (Elevate Greece) – Καταγραφή συνόλων δεδομένων ..."; two distributions, a PDF (the decision) and a CSV "Πίνακας Καταγραφής Δεδομένων" (table of datasets), both linked to a data.gov.gr page; issued 2026-10-21, modified 2026-11-25. No list of startups. The host's 403 was not re-tested (no request to elevategreece.gov.gr) | - |
| 51 | Paid: certificate or copy from GEMI - "Κόστος" "5 €"; registered businesses get the first certificate of the year free; page last changed 10 November 2026; who can buy not established | CORRECTED | https://mitos.gov.gr/index.php/ΔΔ:Διαδικασία_λήψης_πιστοποιητικού_ή_αντιγράφου_από_το_Γ.Ε.ΜΗ. -> 200, text/html, 76,675 bytes: "Κόστος / 5 €"; "Οι επιχειρήσεις που είναι εγγεγραμμένες στο ΓΕΜΗ δικαιούνται να λάβουν ατελώς το πρώτο πιστοποιητικό που αιτούνται κατ΄ έτος, μετά την εξόφληση του ετήσιου τέλους ΓΕΜΗ"; "Η σελίδα αυτή τροποποιήθηκε τελευταία φορά στις 10 Νοεμβρίου 2026, στις 18:47"; "Κάθε ενδιαφερόμενος μπορεί να λάβει ..."; "Κατατίθεται από: Νομικά πρόσωπα, Φορείς του Δημοσίου, Φυσικά πρόσωπα" | 5 € a certificate, one company each; anyone interested may order |
| 52 | Paid: Findbiz reports - "αγοράστε Κλαδικές Μελέτες και Business Reports με την πιστωτική σας κάρτα", "την μεγαλύτερη βάση δεδομένων στα Βαλκάνια"; price not published on the home page | CORRECTED | The home page: both phrases; no figure and no € sign on it; "ΔΩΡΕΑΝ ΔΟΚΙΜΗ" (free trial). The terms: an annual subscription for any businessman or professional, "Έναντι συμφέροντος τιμήματος", reports and studies bought singly; no figure | No price is published; the product is an annual subscription plus reports sold singly |
| 53 | Diavgeia's publisher: Υπουργείο Ψηφιακής Διακυβέρνησης, "ΠΡΟΓΡΑΜΜΑ ΔΙΑΥΓΕΙΑ" | UNVERIFIED | 2026-12-12: https://diavgeia.gov.gr/views/static/termsOfUse.html -> 200, text/html, 23,487 bytes, Last-Modified 21 Oct 2026: clause 1 "Ο διαδικτυακός τόπος http://diavgeia.gov.gr «Δι@υγεια» ανήκει στο Υπουργείο Διοικητικής Μεταρρύθμισης και Ηλεκτρονικής Διακυβέρνησης (εφεξής, ΥΠΟΥΡΓΕΙΟ)". The research's wording was not seen (the page footer was not requested) | The terms name the ministry under an earlier name |
| 54 | DYPA is the former OAED: its Diavgeia address is `diavgeia.gov.gr/f/oaed` | CONFIRMED | 2026-12-12: https://diavgeia.gov.gr/opendata/organizations/oaed.json -> 200, application/json, 472 bytes: uid "99219675", label "ΔΗΜΟΣΙΑ ΥΠΗΡΕΣΙΑ ΑΠΑΣΧΟΛΗΣΗΣ", abbreviation "Δ.ΥΠ.Α.", latinName "oaed", website "http://www.oaed.gr" (the old name's site) | - |
| 55 | DYPA: web only; no registration to open the search form; free | CONFIRMED | 2026-11-28, claim 5's request: the all-vacancies page answered 200 with the form, no login; no price anywhere on it or in the terms. Searching was not tried (the result list is filled by script) | - |
| 56 | A press release of June 2024 spoke of more than 3,000 postings on "Hot Jobs" (news site, third party) | UNVERIFIED | Third party; "Hot Jobs" not opened (the host's three requests are spent) | - |
| 57 | DYPA's pages link "Hot Jobs" (`/el/hotjobs`) and a EURES section (`/eures`) | UNVERIFIED | Not requested; the 2026-11-28 reading of two pages confirmed JOBmatch and the feeds only (claim 6) | - |
| 58 | ASEP's notices should also be on Diavgeia under type Γ.3.1 (not checked) | CONFIRMED | 2026-12-12: https://diavgeia.gov.gr/opendata/search.json?org=asep&type=Γ.3.1&size=1 -> 200, application/json, 1,585 bytes: `"total": 10` in the default window 2026-06-15 to 2026-12-12 (`organizationLatinName:"asep"`, status "Αναρτημένη"); newest subject "ΠΡΟΚΗΡΥΞΗ 4ΓΒ/2026", issued 2026-11-19, organizationId "7452" | ASEP's competition notices are readable through Diavgeia's open API, while www.asep.gr is closed to every agent |
| 59 | A news item on data.europa.eu (search result) says data.gov.gr was relaunched with more than 22,000 datasets | UNVERIFIED | Third party; not requested. data.gov.gr itself may not be read with this client (claim 25) | - |
| 60 | Jobfind: list at `/JobAdsSearch/GR/Theseis_Ergasias`; no registration to browse; free for job seekers | UNVERIFIED | The 2026-11-28 reading of the home page recorded the feed and company-list links (claim 29) only; the host's three requests are spent | - |
| 61 | Jobfind's help page offers employers an "External ATS / Career Site Redirect" (search summary) | UNVERIFIED | Third party; Jobfind's three requests are spent | - |
| 62 | Kariera.gr's publisher: "Kariera Group", with boards in other countries (search summary) | UNVERIFIED | Its terms answered 403 on 2026-11-28 (claim 32); its robots.txt shuts out Anthropic's agents by name, so nothing further was requested | - |
| 63 | Workable's help article "Integrating with Kariera.gr": an API key from the employer's Kariera account, for posting adverts | CONFIRMED | 2026-12-12: https://help.workable.com/robots.txt -> 200 (articles open to every agent); https://help.workable.com/hc/en-us/articles/11720966910103-Integrating-with-Kariera-gr -> 200, text/html, 28,956 bytes: "Connect your accounts and use your prepaid Kariera job credits to post jobs directly via Workable"; "In your Kariera account: Visit the Integrations page in Kariera [...] Click Activate in the Workable Application and copy your API key"; "The integration supports only Simple posts" | - |
| 64 | Scrapers of Kariera.gr are sold on apify.com (search result); not an offer of the board | UNVERIFIED | Third party; a search today lists "Kariera.gr Scraper" at apify.com again; not requested | - |
| 65 | A scraper's listing on apify.com says Skywalker.gr sits behind a Cloudflare challenge | CONFIRMED | Claim 34 (2026-11-28): https://www.skywalker.gr/ -> 403, "Just a moment...", header `cf-mitigated: challenge` | - |
| 66 | Indeed and LinkedIn forbid automated reading in their terms (EU-wide file) | UNVERIFIED | Not requested here; see check/00-EU-wide.md | - |
| 67 | Links: Diavgeia names the public body by identifier and links the notice document, not a careers page | CONFIRMED | Claim 11: `organizationId` and `documentUrl`; the organisation record gives the body's website (its home page, `http://www.noa.gr/` for the record seen), no careers page | - |
| 68 | Third parties on GEMI: "a free api_key"; only public bodies and financial institutions may sign up; 8 requests a minute | UNVERIFIED | Search summaries; none on the register's own pages. The access-request form (claim 42) names no class of applicant, no price and no rate; it asks for the expected requests a day | - |
| 69 | GEMI: how often `url` and `email` are filled; volume and update cycle not stated | UNVERIFIED | No key; no data endpoint was called. The four pages and the specification read on 2026-11-28 state no number of companies and no update cycle | - |
| 70 | findbiz.gr robots.txt: only "Sitemap: https://findbiz.gr/sitemap.xml" | CONFIRMED | 2026-12-12: https://findbiz.gr/robots.txt -> 200, text/plain, 43 bytes, Last-Modified 23 Feb 2022: that one line | - |
| 71 | Findbiz company pages at `/el/company/<name>/<number>` | UNVERIFIED | The host's three requests are spent (home page and terms on 2026-11-28, robots.txt today); whether a company page shows the website was not looked at | - |
| 72 | Jobfind's "Θέσεις Εργασίας ανά Εταιρεία" (vacancies by company) is under the board's terms | CONFIRMED | Claim 29: the link on the home page; the terms (claims 27-28) cover the whole site | - |
| 73 | No list of members of the IT employers' federation (ΣΕΠΕ) was found by search | CORRECTED | 2026-12-12: https://www.sepe.gr/robots.txt -> 200, 750 bytes: "User-agent: *" / "Disallow: /netvolution/" and sitemaps; https://www.sepe.gr/ -> 200: menu "Μέλη" > "Επιχειρήσεις - Μέλη"; https://www.sepe.gr/members/sepe-members/ -> 200, text/html, 150,423 bytes: "Οι Επιχειρήσεις - Μέλη του ΣΕΠΕ", entries such as "01 SOLUTIONS HELLAS ΕΠΕ / www.01solutions.gr / Ριζαρείου 18, 152 33 Χαλάνδρι Αττικής / Τ 2155500880 / Δραστηριότητες: Software, IT Services", 12 on the first load, a "load more" script, filters by letter and by category. Its terms (footer "Όροι χρήσης") were not read | ΣΕΠΕ publishes its member list with each company's website |
| 74 | Archives: Kaggle, Zenodo and Greek research repositories not searched; the employment service publishes no archive | NOT DISPROVED | One web search for Greek job-ad datasets (Kaggle, Zenodo, the Greek boards): no Kaggle or Zenodo dataset of Greek adverts. Leads: a scrape of xe.gr (5,093 adverts, January-February 2025) on stesiam-astro.pages.dev - the host name did not resolve (curl error 6); the Skillscapes observatory of the University of Thessaloniki (https://skillscapes.csd.auth.gr/observatory/dashboard/greek-labour-market/job-market-analysis -> 200) shows statistics drawn from online adverts, not the adverts. Zenodo's own search was not used: its robots.txt closes `/search` and `/api` to every agent (read by the Croatia check today). DYPA: claim 7 | - |
| 75 | A university library page lists Findbiz as a subscription with user id and password (search summary) | UNVERIFIED | Third party; not requested. Findbiz's terms describe an annual subscription (claim 52) | - |
| 76 | Nothing sold for reading: the register sells no data product (its API is free, the paid item is the certificate); DYPA offers no paid or partner feed; Kariera.gr has no data or API product for reading | NOT DISPROVED | Register: no price, fee or tariff on its four pages, the form or the specification (claim 44). DYPA: none in the terms or the vacancies page. Kariera: the only API key seen is the employers' key for posting adverts through vendors (claim 63); the board's own pages could not be read | - |

## For a personal job search and applications

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| Diavgeia - notices for the filling of public posts (API) | yes | Terms, clause 3: content under CC BY 4.0; no key. Public bodies only; the notice documents (`/doc/*`) are closed to crawlers by robots.txt |
| DYPA - vacancy search on dypa.gov.gr | unclear | A search form only; terms forbid copying and storing without consent but allow isolated copies "για αυστηρά προσωπική χρήση", and name no robots (listed in `prohibited/` by the letter) |
| ΑΣΕΠ (asep.gr) | no | robots.txt: "User-agent: *" "Disallow: /" |
| ASEP notices on data.gov.gr (archive 2015-2019) | yes | CC BY 4.0 on every file; an archive of 45 notices. The portal's robots.txt shuts out curl, Java, python-requests and others by their default names, and asks 10 seconds between requests |
| Jobfind.gr | no | Terms 4.2 (ε): the licence does not include the right to "χρησιμοποιείτε bots, spiders, crawlers ή οποιοδήποτε παρεμφερές εργαλείο πρόγραμμα ή εφαρμογή" |
| Kariera.gr | unclear | Terms not readable (403, blocked); robots.txt closes `/api/`, `*.json` and filtered lists |
| Skywalker.gr | unclear | Terms not readable (403, challenge); robots.txt leaves adverts open |
| xe.gr | unclear | Not requested (refused the researcher); no terms read |
| EURES (Greek vacancies) | yes | See the EU-wide file; few Greek vacancies |
| GEMI open data API (business register) | yes | ODC-BY-1.0, free; needs a key granted on request (a form asking for the purpose and volume) |
| publicity.businessportal.gr (register's search site) | no | robots.txt: "User-agent: *" "Disallow: /*" |
| findbiz.gr (ICAP CRIF directory) | unclear | Terms allow personal or internal use and name no robots; the data is a paid subscription |
| Elevate Greece | unclear | Not requested (refused the researcher); its open-data record is a decision and a table of datasets, not the list of startups |
| ΣΕΠΕ member list (sepe.gr) | unclear | Member companies with their websites; robots.txt closes only `/netvolution/`; the site's terms were not read |
| Indeed (gr.indeed.com) | no | Its terms (EU-wide file); not requested here |
| LinkedIn | no | Its user agreement (EU-wide file); not requested here |
| GEMI certificates (mitos.gov.gr) | no | Paid: "Κόστος" "5 €" a certificate, one company each |

## Found beyond the research

- Diavgeia's terms and API documentation as plain files: https://diavgeia.gov.gr/views/static/termsOfUse.html and
  https://diavgeia.gov.gr/views/static/apiHelp.html (both 200 today). The documentation also lists `GET
  /decisions/:ada` (one act), `/decisions/:ada/versionlog`, `/organizations`, `/organizations/:uid`, units,
  signers, positions and dictionaries, and an advanced search (`q=` with field expressions such as
  `subject:"..."` and `issueDate:[DT(...) TO DT(...)]`). A pilot system for trying calls is named:
  `https://test3.diavgeia.gov.gr/luminapi/opendata`.
- Diavgeia as an archive: type Γ.3.1 for 1 January - 28 June 2012 -> 3,166 notices. Years: at least 2012 to
  today; size: thousands of notices per half-year; licence CC BY 4.0; the employer is the public body
  (identifier, name by a second call); no occupation or skills field - the title is free text.
- data.gov.gr, in data.europa.eu's copy: a fourth ASEP record, "Υποδείγματα ανακοινώσεων (για θέσεις εργασίας)"
  (`5a31f77c-4f43-41d9-a555-e32cec894650`); a municipal record, "Ανακοινώσεις για πλήρωση θέσεων εργασίας" of
  Δήμος Μυλοποτάμου (`b95e277d-26ce-49c0-a973-4ef5514c05b6`, a link to the municipality's site, CC BY 4.0); a
  second high-value register record without files, "ΓΕΝΙΚΟ ΕΜΠΟΡΙΚΟ ΜΗΤΡΩΟ (ΓΕΜΗ) - ΑΝΑΚΟΙΝΩΣΕΙΣ ΚΑΤΑΧΩΡΗΣΗΣ"
  (`2fcd67a5-9b29-4221-a730-977f807521fa`); and "Αριθμός εταιρειών ΓΕΜΗ ανά νομό και νομική μορφή"
  (`6616e3b4-a398-47e2-b4d3-7aac9226e81a`, CSV, counts only).
- GEMI's portal has a feed of its own pages (`https://opendata.businessportal.gr/index.xml`, linked in the page
  head; not requested) and says it also offers "δεδομένα στατιστικής φύσεως" on the opening and closing of
  businesses by legal form.
- Findbiz covers four countries under one subscription: "Αναζητήστε πελάτες/προμηθευτές σε Ελλάδα, Βουλγαρία,
  Ρουμανία & Κύπρο" - a paid directory for Bulgaria, Romania and Cyprus as well (ICAP CRIF A.E., Καλλιθέα).
- Kariera.gr and Skywalker.gr answer a plain client's page requests with Cloudflare refusals (403) while
  serving robots.txt; the address of Kariera's terms is https://www.kariera.gr/documents/terms-and-conditions
  (from a web search).
- (2026-12-12) **ASEP's notices by program, through Diavgeia**: www.asep.gr is closed to every agent, but its
  acts are on Diavgeia - 10 notices of type Γ.3.1 in the last 180 days (`org=asep`), newest "ΠΡΟΚΗΡΥΞΗ
  4ΓΒ/2026" of 2026-11-19 - under Diavgeia's CC BY 4.0 terms (clauses 3 and 4 re-read today, word for word as
  quoted above; still no clause on robots or automated reading). The search takes an organisation's latin name
  (`org=asep`, `oaed`), so one body's notices can be followed.
- (2026-12-12) **Diavgeia's organisation record** (`/opendata/organizations/<uid or latinName>.json`) gives the
  body's name, tax number (`vatNumber`), category and `website` - the home page of the public employer, a step
  towards its careers page. DYPA's own record still points to "http://www.oaed.gr".
- (2026-12-12) **ΣΕΠΕ's member list** (https://www.sepe.gr/members/sepe-members/) is an employer directory for
  the ICT sector, each entry with a website - a list of companies whose own careers pages can be looked for.
  The site also has a section "Ευκαιρίες Καριέρας" (career opportunities; not opened).
- (2026-12-12) Workable connects to Kariera.gr with a key from the employer's Kariera account, to post adverts
  (help article read today): the employers' side, not a feed for job seekers.
- (2026-12-12) No free archive of Greek adverts was found: the one lead, a scrape of xe.gr of early 2025, sits on
  a host that no longer resolves (and xe.gr's own terms were never read); the Skillscapes observatory (AUTH)
  publishes statistics only. A web search also listed a paid archive of Greek postings on AWS Marketplace
  (Techmap; not opened - paid products are not looked for in this check).
