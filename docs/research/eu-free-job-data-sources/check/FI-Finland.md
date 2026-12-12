# Finland (FI) - check of the research

The research file's sections on the employer route and paid products were added later; they are checked in "Check of the added sections, 2026-12-12" at the end of this file.

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent, one capped GET per URL, one at a time;
the Claude Code WebFetch tool for one page (Duunitori's terms: the site's robots.txt shuts out unnamed agents
such as curl and lets in "Claude-User", the fetch tool's agent; that tool relays text in fragments of at most
125 characters); web search for leads; the Internet Archive for one robots.txt. No account, key or login; no
call to `api.ahtp.fi`. At most three requests per host. Statistics Finland was not requested: out of purpose.

## Corrections and unverified claims (apply these first)

- CORRECTED: Kuntarekry's and Valtiolle.fi's pages both name the same operator: `<meta name="author"
  content="Grade Solutions Oy" />` (Kuntarekry also shows its logo). "FCG" and "Palkeet" appear on the pages only
  as employers in the lists. The "one platform" guess is thereby confirmed.
- CORRECTED: Duunitori's contracting party depends on the country: "Duunitori Oy Suomessa, JobbSafari AB Ruotsissa
  ja Jobbland AS Norjassa" - the same terms govern JobbSafari (Sweden) and Jobbland (Norway).
- ADDITION (claim 34, confirmed): Duunitori's ban is fuller than the shortened quotation: "Käyttäjä ei saa tallentaa, arkistoida,
  skrapata tai muutoin järjestelmällisesti kopioida Palvelun sisältöä tai olennaista osaa siitä, paitsi siltä osin
  kuin se on teknisesti välttämätöntä Palvelun valtuutettua käyttöä varten." It binds all users, job seekers
  included.
- CORRECTED: Jobly's terms were found and read: Alma Media's "Markkinapaikkaehdot"
  (https://www.almamedia.fi/markkinapaikkaehdot/#jobly). They forbid robots, spiders and scrapers without written
  consent, and allow one copy for personal, non-commercial use.
- UNVERIFIED: everything taken from the technical page of the Job Market Finland interface - the endpoints
  `https://api.ahtp.fi/kipa/p67/v2/jobpostings` and `api-qa`, the header `KIPA-Subscription-Key`, NDJSON output,
  the code sets, and "the IP addresses openings are provided by the KEHA Center". Not requested: the three
  requests to tyomarkkinatori.fi went to the two terms pages and the description page, and the Internet Archive
  has no copy. A search summary today is consistent (key header, service P67, NDJSON) but is not the page.
- UNVERIFIED: the withdrawal of the old interfaces in May 2027 - not on the English pages read.
- UNVERIFIED: Valtiolle.fi's publisher (Palkeet for the Ministry of Finance) - not on the page read.
- UNVERIFIED: the redirects of `www.valtiolle.fi`, `valtiolle.fi/fi/`, `www.kuntarekry.fi`, `kuntarekry.fi/fi/` -
  not re-requested (request budget).
- UNVERIFIED: Oikotie Työpaikat's publisher and status - the host only redirects; a web search found no notice.
- UNVERIFIED: the Statistics Finland block (PxWeb, atp and tyonv tables, CC BY 4.0) - not requested: statistics.
- UNVERIFIED: third-party scrapers of duunitori.fi on apify.com - not searched today (one for Työmarkkinatori
  did appear in a search result).

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | Job Market Finland has a documented retrieval interface for job postings, a REST API; guide for version 2.0, page updated 25.5.2026 | CONFIRMED | GET `https://tyomarkkinatori.fi/en/instructions-and-support/interfaces/interfaces-for-job-postings/retrieval-interface-description-and-instructions` -> 200, text/html, 122 327 bytes: "The guide applies to version 2.0 of the interface."; "The retrieval interface is a REST interface and its use requires separate authentication credentials."; "Updated: 25.5.2026" | - |
| 2 | Not self-service: terms must be accepted and KEHA contacted for credentials (implementation notification, a webropol form) | CONFIRMED | Same page: "Using the job posting retrieval interface requires accepting the terms of use and contacting the KEHA Centre to obtain the credentials required to use the interface (implementation notification)."; link to `link.webropolsurveys.com/Participation/Public/...`. Terms: "Once an activation notification has been received and checked, the Service Provider will send user credentials" | - |
| 3 | Endpoints `api.ahtp.fi/kipa/p67/v2/jobpostings` (and `api-qa`), POST with filters, header `KIPA-Subscription-Key`, NDJSON stream | UNVERIFIED | Technical page not requested (request limit); `web.archive.org` has no copy (404 "has not archived that URL") | - |
| 4 | "The credentials for using the integration platform and the IP addresses openings are provided by the KEHA Center" - access tied to fixed IP addresses | UNVERIFIED | Same reason. Not on the description or terms pages | - |
| 5 | Holds whole postings with code sets (country, municipality, region, industry, ESCO occupation and skills, contract, working time, wage ...) | UNVERIFIED | Same reason. The description page links the yaml (`.../jobpostingProvider/swagger/api-docs/P67-tmt-provider-haku-V2`) and "FINESCO Skills and occupations (zip)"; neither requested | - |
| 6 | An OpenAPI (yaml) description is linked | CONFIRMED | Link "Job Posting Retrieval Interface (yaml)" on the description page | - |
| 7 | Terms page, updated 12.3.2026 | CONFIRMED | GET `https://tyomarkkinatori.fi/en/instructions-and-support/interfaces/interfaces-for-job-postings/terms-of-use-for-job-market-finlands-job-posting-apis` -> 200, text/html, 132 098 bytes; "Updated: 12.3.2026" | - |
| 8 | "The user of the retrieval interface can be any organisation that wants to display job postings shown in Job Market Finland in their E-services." | CONFIRMED | Word for word; also "API user = Each organisation that technically activates an API." | The user is defined as an organisation |
| 9 | Source credit: "(Source: Job Market Finland's customer information system)" | CONFIRMED | "Job postings displayed in other services through the retrieval interface must always indicate the original source (Source: Job Market Finland’s customer information system)." | - |
| 10 | Right to present and merge the postings | CONFIRMED | "The API User has the right to present job postings received through the retrieval interface in its own services and use them as part of the data content of its services. As a result, the API User can merge information obtained through the interface with information it has obtained from other sources or produced by itself." It goes on: "Any information obtained through the API cannot be presented in an inappropriate or damaging manner ... the API User cannot use the information in a manner based on which the service provided by the API User can be interpreted as an official service." | - |
| 11 | No forwarding to third parties | CONFIRMED | "Job postings displayed through the retrieval interface cannot be forwarded to third parties without separate permission." | - |
| 12 | Removed postings may not be kept | CONFIRMED | "The user of the retrieval interface undertakes to ensure that job postings are up to date in its service. Job postings must be removed immediately when necessary and removed job postings cannot be stored so that they can still be retrieved." | - |
| 13 | No marketing of a product built on the data without permission | CONFIRMED | "Any data used through the API cannot be used to advertise or market any software or service based on the dataset without the KEHA Centre’s permission." | - |
| 14 | No fee stated; "The API User is responsible for all costs it accumulates from the use of the API." | CONFIRMED | Word for word. The site's general terms: "Use of the Service shall be free of charge for the User and other parties." | - |
| 15 | The Service Provider may refuse activation, giving reasons | CONFIRMED | "Refusing the activation of the API. The Service Provider must provide reasons for its decision for the issuer of the API activation notification." | - |
| 16 | Version 1.0 still exists, description on request by e-mail | CONFIRMED | "If you need the technical description of version 1.0 of the interface, you can request it by email" | - |
| 17 | The old interfaces are withdrawn in May 2027 (from a search summary) | UNVERIFIED | Not on the pages read | - |
| 18 | EURES: "All job postings published on Job Market Finland are automatically added to the European job search portal EURES. This is based on the EURES Regulation binding on EU countries" | CONFIRMED | In the API terms and in the site's general Terms of Use (GET `https://tyomarkkinatori.fi/en/about-the-service/privacy-statements-and-terms-of-use/terms-of-use` -> 200, 181 179 bytes, "Updated: 5.11.2026"), whose change list says "24.6.2025 – Added information about the automatic publication of job vacancies in the EURES portal" | - |
| 19 | Valtiolle.fi: "Valtiolle.fi kokoaa yhteen kaikki avoimet valtion työpaikat" | CONFIRMED | GET `https://valtiolle.fi/` -> 200, text/html, 231 685 bytes, title "Avoimet työpaikat valtiolla \| Valtiolle.fi"; the sentence is on the page | - |
| 20 | Valtiolle.fi's publisher is Palkeet for the Ministry of Finance | UNVERIFIED | The page's author tag is "Grade Solutions Oy"; "Palkeet" occurs only as an employer in the employer list | - |
| 21 | Valtiolle.fi: web only; the home page links no RSS, feed, JSON or API address; e-mail alerts (hakuvahti) | NOT DISPROVED | No link with rss, feed, api or json in the home page; "Hanki hakuvahti ... ilmoituksen suoraan sähköpostiisi" seen. Links: `/fi/tietosuojaselosteet/`, `/fi/saavutettavuusseloste/`; no terms-of-use link | - |
| 22 | Valtiolle.fi robots.txt: "User-agent: * Allow: /" with two sitemaps on tuotanto.valtiolle.fi | CONFIRMED | GET `https://valtiolle.fi/robots.txt` -> 200, text/plain, 129 bytes: "User-agent: *", "Allow: /", "Sitemap: https://tuotanto.valtiolle.fi/fi/sivukartta/", "Sitemap: https://tuotanto.valtiolle.fi/se/sitemap/" | - |
| 23 | Kuntarekry: publisher FCG, not confirmed | CORRECTED | GET `https://kuntarekry.fi/` -> 200, text/html, 216 620 bytes: `<meta name="author" content="Grade Solutions Oy" />` and a "Grade Solutions Oy -logo"; "FCG ..." occurs only in the embedded list of employers | The page names Grade Solutions Oy |
| 24 | Kuntarekry: web only; no feed or API link on the home page | NOT DISPROVED | No such link; links `/fi/tietosuojalauseke/`, `/fi/tietosuojaseloste/`, accessibility statement, `/fi/tietoa-sivustosta/`; no terms-of-use link. One advert page read (200, 202 536 bytes) carries `"@type":"JobPosting"` structured data | - |
| 25 | Kuntarekry robots.txt: "User-agent: * Allow: /" with sitemaps /fi/sivukartta/ and /se/sitemap/ | CONFIRMED | GET `https://kuntarekry.fi/robots.txt` -> 200, text/plain, 113 bytes, those lines | - |
| 26 | Kuntarekry and Valtiolle.fi look like one platform; not confirmed | CONFIRMED | Same author tag on both home pages; same robots.txt pattern | One platform, by Grade Solutions Oy |
| 27 | City of Vantaa API: documentation at https://gis.vantaa.fi/rajapinnat/tyopaikat; endpoints `/rest/tyopaikat/v1`, `/v1/kaikki`, `/v1/<field>`, `/v1/<field>/<id>`; radius and bounding-box filters; no key | CONFIRMED | GET documentation -> 200, text/html, 6 702 bytes ("Vantaan avoimet työpaikat REST"), examples `.../v1/Opetusala`, `.../v1/Opetusala/19537`, `?x=..&y=..&radius=2000`, `/v1/kaikki?xmin=..`; no key mentioned and none needed | - |
| 28 | Vantaa fields: id, organisation, field, task title, job key, address, application end date, WGS84 coordinates, link to the advert; no description or salary | CONFIRMED | Example record: `id`, `organisaatio`, `ammattiala`, `tyotehtava`, `tyoavain`, `osoite`, `haku_paattyy_pvm`, `x`, `y`, `linkki` (to `www.tyonhaku.vantaa.fi/JobsDescription.asp?AD_ID=...`) | - |
| 29 | Vantaa volume: 65 vacancies (`"ammattiala": "kaikki", "lukumäärä": "65"`) | CONFIRMED | GET `https://gis.vantaa.fi/rest/tyopaikat/v1` -> 200, application/json, 907 bytes, that pair first | - |
| 30 | Vantaa licence CC BY 4.0; publisher Vantaan konsernijohdon ja elinvoiman toimiala; catalogue record 32237f05-... | CONFIRMED | GET `https://avoindata.suomi.fi/data/api/3/action/package_show?id=32237f05-0d0e-4eb4-9638-001cd32cfaa5` -> 200: `license_id: cc-by-4.0`, "Creative Commons Attribution 4.0", organisation as stated; data.europa.eu lists the same id as "Job API for City of Vantaa vacancies" | - |
| 31 | No comparable dataset for other cities | NOT DISPROVED | avoindata.suomi.fi `package_search`: "työpaikkailmoitukset OR "avoimet työpaikat" OR rekrytointi" count 1 (Vantaa); "avoimet työpaikat työpaikkailmoitus" count 2 (Vantaa; unemployment statistics). data.europa.eu, country fi, two queries: only Vantaa among the first results | - |
| 32 | Duunitori terms at https://duunitori.fi/compliance/kayttoehdot, "Päivitetty 13. marraskuuta 2026" | CONFIRMED | Read through WebFetch: "Päivitetty 13. marraskuuta 2026" | - |
| 33 | Duunitori robots.txt: "User-agent: * Disallow: /"; only named agents let in, each with "Disallow: /api/" | CONFIRMED | GET `https://duunitori.fi/robots.txt` -> 200, text/plain, 11 424 bytes: first line "Sitemap: https://duunitori.fi/sitemap.xml", then "User-agent: *", "Disallow: /"; named: AhrefsBot, Baiduspider, Bingbot, Browsershots, DuckDuckBot, Googlebot, Slurp, Twitterbot, YandexBot, ChatGPT-User, GPTBot, OAI-SearchBot, Mediapartners-Google, facebookexternalhit, Claude-User, Claude-SearchBot, PerplexityBot, Perplexity-User, DuckAssistBot, MistralAI-User | - |
| 34 | Duunitori terms forbid storing, archiving, scraping and systematic copying; commercial reuse and embedding; ordinary links allowed | CONFIRMED | Full sentences as relayed: "Käyttäjä ei saa tallentaa, arkistoida, skrapata tai muutoin järjestelmällisesti kopioida Palvelun sisältöä tai olennaista osaa siitä, paitsi siltä osin kuin se on teknisesti välttämätöntä Palvelun valtuutettua käyttöä varten."; "Käyttäjä ei saa käyttää Palvelua tai sen sisältöä luodakseen tai tarjotakseen kilpailevaa tai olennaisesti samankaltaista palvelua tai muutoin hyödyntää Palvelua tai sen sisältöä kaupallisesti, mukaan lukien järjestelmällisesti linkittämällä sisältöön tai upottamalla sisältöä osaksi toista palvelua tai tuotetta, joka saatetaan kolmansien osapuolten saataville ilman Toimittajan nimenomaista kirjallista ennakkosuostumusta."; "Käyttäjä saa luoda tavallisia linkkejä Palvelun julkisesti saatavilla oleville sivuille" | - |
| 35 | Duunitori's publisher: Duunitori Group | CORRECTED | "Se, mikä Duunitori Groupin yhtiö on sopimusosapuoli (”Toimittaja”), riippuu Käyttäjän sijainnista: Duunitori Oy Suomessa, JobbSafari AB Ruotsissa ja Jobbland AS Norjassa." | In Finland the party is Duunitori Oy; the terms also cover JobbSafari AB and Jobbland AS |
| 36 | "Duunitori has an API" was not confirmed | NOT DISPROVED | `/api/` is disallowed to every named agent; the fetch tool found no "API" or "rajapinta" in the terms | - |
| 37 | Jobly: publisher Alma Career (not confirmed); robots.txt "User-agent: * Crawl-delay: 10" then Drupal lists | CONFIRMED | GET `https://www.jobly.fi/robots.txt` -> 200, text/plain, 2 281 bytes, "User-agent: *", "Crawl-delay: 10". Home page (200, 50 485 bytes) says "Alma Careeria" and links Alma Media's terms and privacy pages | - |
| 38 | Jobly's terms: not read | CORRECTED | GET `https://www.almamedia.fi/markkinapaikkaehdot/` -> 200, text/html, 272 058 bytes, with a "Jobly.fi" section. See the second table for the clauses | Read: Alma Media's marketplace terms |
| 39 | `tyopaikat.oikotie.fi/robots.txt` -> 301 to https://asunnot.oikotie.fi/; status of Oikotie's job section not established | CONFIRMED | GET robots.txt -> 301, Location `https://asunnot.oikotie.fi/`; GET `https://tyopaikat.oikotie.fi/` -> 301 to the same. A web search found no closure notice; search indexes still list pages under that host | The whole host redirects to the housing section; the reason is not established |
| 40 | Statistics Finland: PxWeb API, atp and tyonv tables, CC BY 4.0 with an exclusion for other producers' data | UNVERIFIED | Not requested: statistics | - |
| 41 | Job Market Finland's adverts: free but only under KEHA's terms after approval | CONFIRMED | Claims 2 and 8-15 | - |
| 42 | Third-party scrapers of duunitori.fi are sold on apify.com | UNVERIFIED | Not searched today | - |

## For a personal job search and applications

| Source | Job-seeker use | Automated reading | Private copy | How to apply | Basis (quoted clause, URL) |
|---|---|---|---|---|---|
| Job Market Finland - retrieval interface (API) | not stated for a private person - the terms name organisations only: "API user = Each organisation that technically activates an API"; "any organisation that wants to display job postings ... in their E-services" | allowed only with credentials issued by KEHA after an activation notification ("requires accepting the terms of use and contacting the KEHA Centre to obtain the credentials"); KEHA may refuse, with reasons | limited - "removed job postings cannot be stored so that they can still be retrieved"; "cannot be forwarded to third parties without separate permission"; source credit required when displayed | not stated on the pages read (the record's fields were not seen) | https://tyomarkkinatori.fi/en/instructions-and-support/interfaces/interfaces-for-job-postings/terms-of-use-for-job-market-finlands-job-posting-apis ("Updated: 12.3.2026") |
| Job Market Finland - website | allowed - "a web service that combines information content and a digital meeting place for job seekers and employees"; "Use of the Service shall be free of charge for the User and other parties"; job alerts by e-mail need no login | not stated in the terms: no clause on bots, scripts or scraping; the only technical wording is "The Service ... can be used with a computer that has an Internet browser and Internet connection". robots.txt, archive copy of 2026-03-04: limited - "User-agent: *", "Disallow: /api/", "Disallow: /*/api/" and the logged-in sections; the public vacancy pages are not disallowed. A path rule for all bots, whatever the purpose | not stated - "the User does not own the Service and shall not be granted any proprietary rights, copyright or other intellectual property rights to the Service" | not stated on the pages read | https://tyomarkkinatori.fi/en/about-the-service/privacy-statements-and-terms-of-use/terms-of-use ("Updated: 5.11.2026"); https://web.archive.org/web/20260304082704id_/https://tyomarkkinatori.fi/robots.txt |
| Valtiolle.fi | not stated - no terms of use found (privacy and accessibility statements only); the site addresses job seekers ("Hanki hakuvahti") | allowed by robots.txt: "User-agent: *", "Allow: /". No terms on it | not stated | not stated on the page read | https://valtiolle.fi/robots.txt ; https://valtiolle.fi/ |
| Kuntarekry | not stated - no terms of use found (privacy pages only) | allowed by robots.txt: "User-agent: *", "Allow: /". No terms on it | not stated | not stated - the one advert page read (an open-application page) shows JobPosting structured data, no apply address | https://kuntarekry.fi/robots.txt ; https://kuntarekry.fi/ |
| City of Vantaa vacancy API | allowed - open data | allowed - a documented REST interface without a key | allowed - "Creative Commons Attribution 4.0" (attribution) | apply link in the record: `linkki` to the advert in the city's recruitment system | https://gis.vantaa.fi/rajapinnat/tyopaikat ; https://avoindata.suomi.fi/data/api/3/action/package_show?id=32237f05-0d0e-4eb4-9638-001cd32cfaa5 |
| Duunitori | allowed - "Palvelu on tarkoitettu yrityksille, organisaatioille ja yksityishenkilöille, jotka etsivät työntekijöitä, sekä työnhakijoille."; the terms bind "kaikkia Palvelun käyttäjiä, mukaan lukien työnantajia (”Työnantaja”), työnhakijoita (”Hakija”) ja muita käyttäjiä" | forbidden - a ban on scraping whatever the purpose: "Käyttäjä ei saa tallentaa, arkistoida, skrapata tai muutoin järjestelmällisesti kopioida Palvelun sisältöä ...". robots.txt: "User-agent: *", "Disallow: /" for every unnamed agent; named search and assistant agents are let in, each with "Disallow: /api/" | forbidden - the same sentence ("tallentaa, arkistoida"), "paitsi siltä osin kuin se on teknisesti välttämätöntä Palvelun valtuutettua käyttöä varten" | not stated in the terms beyond "hakea työpaikkoja" through the service; "Osa Palvelun toiminnoista edellyttää käyttäjätiliä" | https://duunitori.fi/compliance/kayttoehdot ("Päivitetty 13. marraskuuta 2026", read through the fetch tool); https://duunitori.fi/robots.txt |
| Jobly.fi | allowed - "Käyttäjä voi käyttää Palvelua joko rekisteröitymättä tai rekisteröityneenä"; candidates may "etsiä ja arvioida avoimia työpaikkoja"; use only "omiin henkilökohtaisiin, ei-kaupallisiin tarkoituksiinsa yksityiskäytössä" | forbidden without written consent - a ban on bots whatever the purpose: "Käyttäjällä ei ole oikeutta ilman Palveluntarjoajan etukäteen antamaa nimenomaista kirjallista suostumusta käyttää manuaalisia tai automatisoituja ohjelmistoja, koneita, algoritmejä, hakurobotteja tai muunlaisia teknisiä apuvälineitä (mm. ”robot-”, ”spider”, ”scraper-” ja ”offline reader-” ohjelmistot) tiedonhakuun tai kappaleiden valmistamiseksi Palvelusta". robots.txt: "User-agent: *", "Crawl-delay: 10" | limited - "Käyttäjällä on oikeus tehdä yksi kopio Aineistosta Palvelun käyttöä varten"; "oikeuden katsella ja ladata Palvelun sisältämiä Aineistoja sekä tulostaa niitä vain Käyttäjän omaa käyttöä varten"; otherwise "tallentaminen ... jäljentäminen ... on kielletty, lukuun ottamatta ... omaan käyttöön tapahtuvaa säilyttämistä tietokoneella tai tulostamista" | not stated in the clauses read | https://www.almamedia.fi/markkinapaikkaehdot/#jobly ; https://www.jobly.fi/robots.txt |
| Oikotie Työpaikat | not stated - host redirects to the housing section | not stated | not stated | not stated | https://tyopaikat.oikotie.fi/ (301) |
| Statistics Finland's vacancy tables | not stated - counts only, no adverts: of no use for this purpose | not stated - not read | not stated - not read | not applicable | not requested |

## Found beyond the research

- Job Market Finland's site-wide Terms of Use (updated 5.11.2026) were read: no clause on automated reading or
  copying; the EURES sentence was added to them on 24.6.2025.
- Job Market Finland's robots.txt (archive copy of 2026-03-04) disallows `/api/` and `/*/api/` - the site's own
  interface behind the vacancy search - and leaves the vacancy pages open.
- Valtiolle.fi and Kuntarekry are run on one platform whose author tag is "Grade Solutions Oy"; adverts on it
  carry schema.org JobPosting data (seen on one Kuntarekry page).
- Duunitori's terms are group terms: they also bind users of JobbSafari (Sweden) and Jobbland (Norway).
- Jobly's terms are Alma Media's marketplace terms; they explicitly permit a personal copy and explicitly forbid
  robots and scrapers without written consent.
- The description page of the retrieval interface links a "FINESCO Skills and occupations" zip of code lists
  (`https://tyomarkkinatori.fi/dam/jcr:e9f1db95-5aad-4db4-bd7e-2d010479979a/definitions.zip`, not requested).
- Still unchecked, as in the research: LinkedIn, Indeed, Monster and sector boards in Finland; whether the State
  Treasury's RSS feed is a feed of valtiolle.fi.

## Check of the added sections, 2026-12-12

The research file's sections "Through the employers" and "Paid products" (added 2026-11-28 in a later pass)
checked claim by claim. Client: curl 8.14.1 with its default User-Agent, one capped GET or HEAD per URL, one at a
time, no account, key or login; web search for leads and for trying to disprove the negative claims. At most three
requests to any vendor host; none to an employer's board or a vendor's data endpoint. The bulk file was not
downloaded (one HEAD). Every request is in `evidence/request-logs/nordics-baltics-addon-check.tsv`.

### Corrections and unverified claims of the added sections (apply these first)

- CORRECTED: the sentence "Sähköisen kaupparekisteriotteen voi ladata maksutta Virre-tietopalvelusta" is not on PRH's
  price page (216 014 bytes, the same size as on 2026-11-28). The page says: "Saat maksutta yrityksen perustietoja ja
  kaupparekisteriotteen Virre-tietopalvelusta."
- UNVERIFIED: the sister datasets of FSD3894 for 2006, 2008, 2009, 2014, 2016, 2019 and 2022 - not opened; a search
  result today shows a 2006 record on b2find.eudat.eu, nothing more.

### Claims of the added sections

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| A1 | Publisher PRH; the data come from the Business Information System YTJ | CONFIRMED | `https://avoindata.prh.fi/fi/info/swagger-ui` -> 200, 16 451 bytes: "Rajapinta sisältää perustiedot yritys- ja yhteisötietojärjestelmään (YTJ) tallennetuista tiedoista". That PRH keeps YTJ with the Tax Administration is not on the pages read | - |
| A2 | Documentation: `https://avoindata.prh.fi/fi`, `/fi/info/swagger-ui`, the interface description (OpenAPI 3.0.1, "Opendata YTJ-Api", version 2.0) | CONFIRMED | GET of the three -> 200 (11 361, 16 451 and 24 436 bytes); the description opens "openapi: 3.0.1", "title: Opendata YTJ-Api", "version: 2.0" | - |
| A3 | Endpoints: `/v3/companies` (name, place, business ID, company form, main line of business, registration dates, postcode; 100 results a page), `/v3/all_companies` ("Hae kaikki kaupparekisterissä olevat ja vireillä olevat yritykset JSON tiedostona (päivitetään kerran päivässä)"), `/v3/description`, `/v3/post_codes` | CONFIRMED | All four paths and parameters in the description; "Jos haku palauttaa yli 100 tulosta, tulokset palautetaan sivutettuina" | - |
| A4 | Fields per company: `businessId`, `euId`, `names`, `mainBusinessLine`, `website` ("Yrityksen verkkosivut": url, registration date, source), `companyForms`, `companySituations`, `registeredEntries`, `addresses`, `tradeRegisterStatus`, `status`, `registrationDate`, `endDate`, `lastModified` | CONFIRMED | All in the schema; `website` "Yrityksen verkkosivut" with `url`, `registrationDate`, `source`; `euId` "EUID-tunnus, esim FIFPRO.0116297-6" | - |
| A5 | All eight minimum attributes are there (Member State in `euId`); beyond them, the website where registered | CONFIRMED | A4; sample `euId` "FIFPRO.0112038-9" | - |
| A6 | Not in it: "Et saa tietoja yksityisistä elinkeinonharjoittajista (toiminimiyrittäjistä) etkä yritysten sähköpostiosoitteita ja puhelinnumeroja"; no number of employees | CONFIRMED | Info page: "Huomaa: Et saa tietoja yksityisistä elinkeinonharjoittajista (toiminimiyrittäjistä) etkä yritysten sähköpostiosoitteita ja puhelinnumeroja."; no employee field in the schema | - |
| A7 | Access: API and bulk file; no key | CONFIRMED | The sample and the HEAD below answered without a key | - |
| A8 | Cost: "PRH:n avoin data -palvelusta saatavat tiedot ovat digitaalisessa muodossa ja maksuttomia." | CONFIRMED | Word for word on the info page | - |
| A9 | Licence: "Mainitse alkuperäinen lähde. Tietojen pohjalta tarjottavissa palveluissa ei saa käyttää PRH:n tai YTJ:n logoa ... Tiedot ovat vapaasti käytettävissä Creative Commonsin Nimeä 4.0 Kansainvälinen -lisenssin ehtojen mukaisesti."; schema licence CC BY 4.0 | CONFIRMED | Word for word on the info page; schema `license: name: Creative Commons Nimeä 4.0, url: https://creativecommons.org/licenses/by/4.0/` | - |
| A10 | High-value dataset: no Finnish record in data.europa.eu's category "Companies and company ownership" | CONFIRMED | Hub search for the six countries in that category: country facet lt 28, dk 2, lv 2, se 1, no fi | - |
| A11 | Bulk file 98 520 946 bytes zipped (`all_companies_20261127.zip`); company count not read; only companies in the Trade Register or pending | CONFIRMED | HEAD `https://avoindata.prh.fi/opendata-ytj-api/v3/all_companies` -> 200, application/zip, `content-disposition: attachment; filename="all_companies_20261211.zip"`, `content-length: 98645081` (today's file); "Saat tiedot vain kaupparekisteriin merkityistä ja vireillä olevista yrityksistä" | - |
| A12 | Updated once a day | CONFIRMED | "Tiedot päivitetään kerran vuorokaudessa"; the file was last modified Fri, 11 Dec 2026 05:41:47 GMT | - |
| A13 | Sample: Nokia Oyj with `"website": {"url": "www.nokia.com", "registrationDate": "2019-07-01", "source": "0"}`, main line 70100, "Public limited company", two addresses | CONFIRMED | GET `.../v3/companies?businessId=0112038-9` -> 200, application/json, 5 156 bytes: exactly that | - |
| A14 | The schema lists an HTTP 429 answer for every operation; the limit is not stated | CONFIRMED | 429 "Liian monta pyyntöä" under each of the four paths; no figure | - |
| A15 | Two more open interfaces: registered notices (from 7.11.2014) and digital financial statements (iXBRL only, "noin 5 prosenttia") | CONFIRMED | "Rajapinta sisältää tietoja kaupparekisteriin 7.11.2014 alkaen rekisteröidyistä ilmoituksista"; "Näitä on kaikista tilinpäätöksistä noin 5 prosenttia" | - |
| A16 | TalentAdore: RSS and JSON feeds built by the employer ("RSS feed" button on the Positions page; filters for external or internal positions, language, tags; content from heading to the complete advert); "To get the same information from a JSON-feed, simply replace the "/rss" with "/json" in the URL link of the RSS feed."; no key mentioned; article of October 28, 2026 | CONFIRMED | GET `https://help.talentadore.com/en/articles/272352-how-does-rss-and-json-feed-builder-work` -> 200, 102 729 bytes: all as described; no key named. Terms not read | - |
| A17 | TalentAdore's help centre is offered in English, Finnish and Swedish; the example has "English and Finnish versions of career pages" | CONFIRMED | Locales en, fi, sv; "if your company has English and Finnish versions of career pages" | - |
| A18 | Teamtailor's support centre is offered in Finnish | CONFIRMED | The RSS article's locales: de, en, es, fi, fr, it, nl, sv | - |
| A19 | One web search for documentation of Laura and Sympa found nothing | NOT DISPROVED | Today's search: a search summary says Laura's product page mentions an RSS job feed and a REST API; that address (`https://laura.fi/rekrytointi/en/solutions/recruitment-software/`) now answers 301 to `https://laura.fi/yrityksille/` (200), which names no feed or interface. No documentation found | - |
| A20 | The YTJ open data carry each company's registered website: a free bulk list of employers' websites | CONFIRMED | A4, A13 | - |
| A21 | The City of Vantaa's API gives a link to each advert in the city's own recruitment system | CONFIRMED | This file's claim 28 (`linkki` to `www.tyonhaku.vantaa.fi`) | - |
| A22 | No open vacancy dataset with an external-link field was found for Finland | NOT DISPROVED | No new search; this file's checks of the portals found none | - |
| A23 | Teknologiateollisuus member list: PDF of 84 pages, columns "Yritys" and "Kotipaikka", branch offices too, no websites, no business IDs, dated 16.9.2024, no terms | CONFIRMED | GET of the PDF -> 200, application/pdf, 1 684 264 bytes, 84 pages, "Teknologiateollisuuden jäsenyritykset (16.9.2024)", "Yritys  Kotipaikka"; the only web address and business ID in it are the association's own (footer) | - |
| A24 | TIVIA: member texts with links to members' websites, 222 outside hosts; no terms on the page | CONFIRMED | GET `https://tivia.fi/yritysjasenet` -> 200, 102 647 bytes: 222 distinct outside hosts. The page's only "ehdot" link is `/it-sopimusehdot`, TIVIA's IT contract terms (a product), not terms for the list | - |
| A25 | FSD3894: "Julkiseen työnvälitykseen ilmoitettujen avointen työpaikkojen rekisteriaineisto 2023"; author the Ministry of Economic Affairs and Employment; unit the job advert; 487 587 records, 41 variables; fields as listed; no employer name or business ID; "Aineisto on käytettävissä (B) tutkimukseen, opetukseen ja opiskeluun" | CONFIRMED | GET `https://services.fsd.tuni.fi/catalogue/FSD3894/DDI/FSD3894_fin.xml` -> 200, 53 943 bytes: AuthEnty "Työ- ja elinkeinoministeriö. Työllisyys ja toimivat markkinat -osasto"; anlyUnit "Työpaikkailmoitus"; caseQnty 487587; varQnty 41 (3 FSD variables + q1-q38: office, municipality, "Työpaikan ammatti", "Työnantajan toimiala", education, working time, duration, "Henkilökunnan koko", "Työnantajan sektori", dates, filled ...); no employer name or business ID | - |
| A26 | Sister datasets exist for 2006, 2008, 2009, 2014, 2016, 2019 and 2022 | UNVERIFIED | Not opened; a search result today shows a 2006 record on b2find.eudat.eu | - |
| A27 | Job Market Finland's interface terms forbid keeping removed postings | CONFIRMED | This file's claim 12 | - |
| A28 | No free archive of past Finnish adverts that names the employer was found | NOT DISPROVED | No new search; A25 has no employer field | - |
| A29 | "YTJ-tietoaineiston massaluovutus": "1 500,00 /liittymismaksu", "5 200,00/ vuosimaksu"; with VAT 25,5 % "1 882,50/ liittymismaksu", "6 256,00/vuosimaksu" as printed (net and VAT columns 5 200,00 + 1 326,00); "Viimeksi päivitetty 04.09.2026"; descriptions by e-mail to tietopalvelut@prh.fi | CONFIRMED | GET `https://www.prh.fi/fi/hinnastot/kaupparekisterin-hinnastot/p_18.html` -> 200, 216 014 bytes: all figures as printed, the misprint included; "Palveluiden kuvaukset, sopimusehdot ja hinnastot voi pyytää sähköpostitse tietopalvelut@prh.fi osoitteesta." | - |
| A30 | "YTJ-rajapintahaut": "1 500,00/ liittymismaksu", with VAT "1 882,50"; no per-search price | CONFIRMED | Same page | - |
| A31 | "Kaupparekisterin rajapintapalvelu": "1 500,00 /liittymismaksu", "0,00 - 10,00/ kysely"; with VAT "1 882,50", "0,00 - 12,55/kysely" | CONFIRMED | Same page | - |
| A32 | "Kaupparekisterin muutostietopalvelu": "1 500,00 /liittymismaksu", "15 000,00/3 kk"; with VAT "1 882,50", "18 825,00/3 kk" | CONFIRMED | Same page | - |
| A33 | Vainu: "Reach from 250 € per month", "Data Sync from 417 € per month", "Discover from 583 € per month", "Billed annually"; "Enterprise Custom"; "Premium +83 € per month", "Full +167 € per month"; "Monthly prices on an annual licence, excluding VAT."; Basic package includes "basic company data, characteristics, website and technologies, and contacts"; "We confirm your price on the call"; delivery "over API, MCP and CLI"; offices in Helsinki and Stockholm | CONFIRMED | GET `https://www.vainu.com/pricing` -> 200, 138 317 bytes: all quoted ("Data and agents over API, MCP and CLI"; "Siltasaarenkatu 8–10, 00530 Helsinki", "Drottninggatan 55, 111 21 Stockholm") | - |
| A34 | PRH's page prices a Trade Register extract as a document "15,00" and a translated extract "40,00" | CONFIRMED | "Kaupparekisteriote 15,00", "Kaupparekisteritietojen käännösote 40,00" | - |
| A35 | The page says "Sähköisen kaupparekisteriotteen voi ladata maksutta Virre-tietopalvelusta" | CORRECTED | Not on the page. It says "Saat maksutta yrityksen perustietoja ja kaupparekisteriotteen Virre-tietopalvelusta." | Same meaning, other words |
| A36 | The page says "Voit hakea maksutta PRH:n avoin data -palvelun rajapinnasta perustietoja ..." | CONFIRMED | Word for word | - |
| A37 | KEHA sells no feed: the retrieval interface is free under its terms | CONFIRMED | This file's claim 14 | - |
| A38 | Duunitori sells no official data, feed or API product for reading adverts | NOT DISPROVED | No new search; its site not requested (robots.txt shuts out unnamed agents) | - |
| A39 | Third-party scrapers of duunitori.fi are sold on apify.com | CONFIRMED | Today's search results: `apify.com/blackfalcondata/duunitori-scraper` (not opened). This settles this file's claim 42 | - |

Counts of this section: 33 confirmed, 1 corrected, 0 wrong, 1 unverified, 4 not disproved.

### For a personal job search and applications (sources of the added sections)

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| PRH / YTJ open data (API and daily bulk file) | yes | CC BY 4.0, free, no key; carries the registered website, no e-mail or telephone |
| TalentAdore employers' RSS and JSON feeds | unclear | Feed addresses are made by each employer and not predictable; vendor terms not read |
| Teknologiateollisuus member list (PDF) | unclear | No terms in the file; names and towns only |
| TIVIA member page | unclear | No terms for the list; links to members' websites |
| FSD3894 (vacancy register 2023) | no | For research, teaching and study only: "Aineisto on käytettävissä (B) tutkimukseen, opetukseen ja opiskeluun"; no employer name anyway |
| PRH's paid YTJ and Trade Register services | no | Paid, contract customers: "1 500,00 /liittymismaksu" and yearly or per-query fees |
| Vainu | no | Paid: "Reach from 250 € per month", annual licence |

### Found beyond the research (added sections)

- The daily YTJ bulk file of 2026-12-11 is `all_companies_20261211.zip`, 98 645 081 bytes.
- PRH's price page also lists change-data services for financial statements ("6 000,00/3 kk") and beneficial owners
  ("2 100,00/ 3kk"), and a beneficial-owner register interface ("0,00 - 2,00/kysely"), each with "1 500,00
  /liittymismaksu".
- A third-party scraper of duunitori.fi is sold on apify.com (`blackfalcondata/duunitori-scraper`), which settles this
  file's claim 42.
