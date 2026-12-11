# EU-wide layer - free online job data sources: research

Checked on 28 November 2026. Client: curl 8.14.1 with its own default User-Agent (`curl/8.14.1`; no browser-like
headers; `Accept` / `Content-Type` only where the protocol needs them), and Claude Code's WebFetch and WebSearch tools
(their own client identity). No account, key or login was used anywhere. Hosts that masi already reads (named in
masi's `docs/sources.md` and `docs/remote-sources-investigation.md`) got at most one request, to a documentation or
terms page, and none to a data endpoint; what is said about their data comes from those two files and from the
vendor's public documentation, and is marked so. (masi's GitHub source reads `api.github.com`, which was not
requested; documentation that vendors keep on GitHub was read from `raw.githubusercontent.com` and `github.com`,
eight requests in all.) No job-board or vendor host got more than three requests; a host that answered 403 was
not asked again.

Conventions: "Seen on" lines give the request made on 28 November 2026 and what came back. "Third party" marks a
statement taken from someone other than the publisher. Anything not confirmed is in "Gaps" at the end.

## 1. EURES

### EURES portal - job vacancy search
- Publisher: European Labour Authority (ELA), European Coordination Office of the EURES network; the portal is run on
  the Commission's europa.eu infrastructure (response header `X-Owner-Dg: ELA`).
- Documentation: https://eures.europa.eu/ (content site); legal basis Regulation (EU) 2016/589 and Commission
  Implementing Decision (EU) 2017/1257 (see topic 2). The technical specification ("EURES Single Coordinated Channel
  Specifications", HR Open Standards `PositionOpening` based) is published on the EURES portal Extranet, which is not
  public (Decision 2017/1257 Art. 10(2)).
- Data or endpoint: web search at https://europa.eu/eures/portal/jv-se/home. No documented public API, no open-data
  dump, no RSS/XML feed was found on the publisher's pages. The web search's own back end is an unauthenticated JSON
  endpoint, `POST https://europa.eu/eures/api/jv-searchengine/public/jv-search/search`; it is **not documented and
  not offered as an API** by ELA.
- Holds: every vacancy the member states' public employment services (and other EURES Members/Partners) publish and
  pass on. One record as returned by the search back end: `id`, `title`, `description` (HTML, full text),
  `creationDate`, `lastModificationDate`, `numberOfPosts`, `locationMap` (country -> NUTS codes), `euresFlag`,
  `jobCategoriesCodes` (ESCO occupation URIs), `positionScheduleCodes` (full/part time), `positionOfferingCode`
  (contract form), `employer` (`name`, `legalID`, `website`, size, ownership, `sectorCodes`), `availableLanguages`,
  `translations`. No salary field in the list record (not checked on the detail record).
- Access: web search; the undocumented JSON back end behind it. Application interfaces exist by law, but only for
  EURES Members and Partners (Decision 2017/1257 Art. 2(4), quoted in topic 2).
- Registration or key: none for the web search or its back end. The Member/Partner interfaces need admission to the
  EURES network through a National Coordination Office (not self-service; an organisation is admitted under national
  rules, Regulation 2016/589 Art. 11).
- Cost: free.
- Licence or terms (exact wording, with URL):
  - Site content: "Copyright © for the entire content of this website unless otherwise stated: European Labour
    Authority (ELA). Re-use is authorised, provided that ELA is acknowledged as the source of the material. For
    individual documents, the general principle of re-use outlined above may be subject to specific conditions as
    indicated in individual copyright notices contained therein." - https://eures.europa.eu/eures-legal-notice_en
  - The vacancies themselves are not ELA's: "The transmission of data to the EURES portal shall not affect the rights
    to the data held by the originators of the data or the EURES data holders" and the data "is indexed, stored and
    made available there solely for search and matching purposes ... Data that has been anonymised may be stored and
    released, also to third parties, for research and statistical purposes" (Decision (EU) 2017/1257 Art. 3(1)-(2)).
    So the site's "re-use is authorised" line cannot be read as an open licence on the vacancy texts.
  - Crawling is watched: "User actions can also be logged for data protection and security auditing, to detect web
    crawlers (for example, number of pages viewed within a time period). In case of misuse/abuse of the information
    provided by the EURES portal, ELA may initiate an investigation" -
    https://eures.europa.eu/data-protection-statements/data-protection-statement-and-specific-terms-and-conditions-use-eures-portal-services_en
    (that page, despite its title, holds the two privacy statements and no separate reuse clause).
  - https://europa.eu/robots.txt: no rule names `/eures/`; `Crawl-delay: 10` for all agents.
- Volume: **1,914,393** vacancies on 28 November 2026 (`numberRecords`); 77,527 carry the EURES flag (employer
  explicitly wants workers from other countries). Per country of the workplace, from the same answer's
  `POSITION_LOCATION` facet (a vacancy with places in two countries counts in both; the facet sums to 1,914,727):

  | | | | | | |
  |---|---|---|---|---|---|
  | AT 57,261 | BE 237,924 | BG 10,685 | CY 3,713 | CZ 41,094 | DE 660,831 |
  | DK 1,465 | EE 2,107 | EL 208 | ES 26,927 | FI 14,528 | FR 427,029 |
  | HR 6,345 | HU 1,154 | IE 999 | IT 4,266 | LT 6 | LU 3,223 |
  | LV 3,748 | MT 5,331 | NL 285,437 | PL 15,122 | PT 934 | RO 4,524 |
  | SE 44,823 | SI 3,085 | SK 11,797 | (CH 26,813) | (NO 12,555) | (IS 22, LI 34, not stated 737) |

  All 27 EU states are present, but very unevenly: DE, FR, NL and BE hold 84% of the total, while LT (6), EL (208),
  PT (934), IE (999) and HU (1,154) are far below what their employment services list at home. The answer also has a
  `CONNECTION_POINT_ID` facet with 34 numbered connection points (the national single coordinated channels and a few
  others); the numbers are not labelled with country names in the answer.
- Update cycle: continuous (the newest record seen was modified on 2026-11-28 15:15 UTC; national channels push
  through the day).
- Seen on 2026-11-28:
  - `GET https://eures.europa.eu/eures-legal-notice_en` -> 200, text/html, 17.5 kB: the copyright notice quoted above.
  - `GET https://eures.europa.eu/data-protection-statements/...-use-eures-portal-services_en` -> 200, text/html,
    22 kB: two privacy statements (jobseekers, employers), the crawler sentence quoted above.
  - `GET https://europa.eu/robots.txt` -> 200, text/plain.
  - `POST https://europa.eu/eures/api/jv-searchengine/public/jv-search/search` with a JSON body asking for one result
    (`resultsPerPage: 1`, empty filters) -> 200, application/json, 5.7 kB: `numberRecords`, one vacancy (a Belgian
    bus-driver post, Dutch text, employer and its website named) and ten facets. One request only; no paging.
- Caveats: the back end is undocumented, can change without notice, and reading it in bulk is exactly the "web
  crawler" behaviour the portal says it logs; there is no published rate limit or permission. Third parties sell
  scrapers built on it (several Apify "EURES jobs scraper" actors; one claims "Open data under CC BY 4.0", another
  "personal / link-back use" - both third party, contradictory, and neither is backed by anything ELA publishes).
  National coverage depends on what each state passes on (Art. 17(2) lets states leave out some categories, and
  employers may opt out). Texts stay in the original language; machine translations are optional per record.

### EURES portal statistics - job vacancy statistics
- Publisher: ELA (dashboards hosted on the Commission's Qlik platform, `dashboard.tech.ec.europa.eu`).
- Documentation: https://eures.europa.eu/eures-services/eures-portal-statistics/job-vacancy-statistics_en
- Data or endpoint: eight embedded dashboards (by occupation, working location, education level, language,
  experience, skills, contract type, work schedule); iframe sources such as
  `https://dashboard.tech.ec.europa.eu/qs_digit_dashboard_mt/public/extensions/EMPL_STATIS_JV_LOCATION/EMPL_STATIS_JV_LOCATION.html`.
- Holds: counts of vacancies currently on the portal, by country and NUTS region, ESCO occupation, ISCED level etc.
- Access: interactive dashboards; "You can download the table by using the download button on the top right of the
  specific statistic view." No file URL or API is documented.
- Registration or key: none.
- Cost: free.
- Licence or terms: the EURES legal notice above (re-use authorised with acknowledgement of ELA).
- Volume: aggregate tables only.
- Update cycle: not stated on the page.
- Seen on 2026-11-28: `GET` of the page -> 200, text/html, 17.6 kB; the text and the eight iframe addresses; the
  dashboards themselves were not opened (they need a browser session).
- Caveats: stock figures only; no time series was seen. A second set, "Job vacancies insights"
  (https://eures.europa.eu/living-and-working/job-vacancies-insights_en), shows shares by occupation per country
  (not opened; from a search result).

### Single Market Scoreboard - EURES
- Publisher: European Commission.
- Documentation: https://single-market-scoreboard.ec.europa.eu/node/270_en
- Holds: per-country indicators from the EURES Performance Measurement System, among them the "labour market share":
  "job vacancies on the EURES portal as a proportion of all job vacancies in the participating countries" (Eurostat
  `jvs_q_nace2` as the denominator), and PMS indicator 4c, "the number of job vacancies made available through the
  single coordinated channel to the EURES portal". Data year: 2024 (PMS collection).
- Access: web page with charts; the per-country figures are in the charts, not in the page text.
- Registration or key: none. Cost: free.
- Licence or terms: Commission reuse policy (Decision 2011/833/EU, CC BY 4.0 for Commission content unless stated).
- Seen on 2026-11-28: one WebFetch of the page: the indicator definitions quoted above; no figures in text.
- Caveats: this is the one maintained, official per-country comparison of how much of each state's vacancy stock
  reaches EURES; the figures were not read (chart-only).

## 2. EU legal framework

### Open Data Directive (EU) 2019/1024 and the high-value datasets Regulation (EU) 2023/138
- Publisher: European Union (Official Journal).
- Documentation: Directive (EU) 2019/1024, http://data.europa.eu/eli/dir/2019/1024/oj; Commission Implementing
  Regulation (EU) 2023/138, http://data.europa.eu/eli/reg_impl/2023/138/oj (applies from 9 June 2024).
- Holds (what the law says):
  - **Vacancy data is not a high-value dataset.** Annex I of the Directive lists six thematic categories:
    "1. Geospatial 2. Earth observation and environment 3. Meteorological 4. Statistics 5. Companies and company
    ownership 6. Mobility". The word "vacancy" does not occur in the Directive or in Regulation 2023/138 (full text
    of both searched). The Statistics category of 2023/138 does include labour-market statistics - "Employment",
    "Unemployment" and "Potential labour force" (Labour Force Survey indicators under Regulation (EU) 2019/1700) -
    but not job vacancy statistics and not vacancy listings. For the datasets it does list, 2023/138 requires an API,
    bulk download where indicated, and CC0 / CC BY 4.0 or an equivalent open licence.
  - Outside the high-value list the Directive's general rule applies to a public employment service as a public
    sector body: "Member States shall ensure that documents to which this Directive applies ... shall be re-usable
    for commercial or non-commercial purposes" (Art. 3(1)). But it builds on national access regimes and excludes
    "documents for which third parties hold intellectual property rights" (Art. 1(2)(c)) and protects personal data.
    A vacancy text is written by the employer, so whether a PES vacancy database is re-usable is settled by each
    state's own law and by the PES's terms - which is why some states publish their PES vacancies as open data
    (covered in the country files) and others do not. This paragraph's last sentence is my reading, not a quotation.
- Access: n/a (law).
- Seen on 2026-11-28: both texts fetched from the Publications Office (`publications.europa.eu/resource/celex/...`,
  200, XHTML); searched for "vacanc": 0 matches in each. EUR-Lex itself answered a plain client with
  `202` and `x-amzn-waf-action: challenge` (an empty page), so the Publications Office address was used instead.
- Caveats: the Commission's Digital Omnibus proposal (COM(2025) 837, 19 November 2025, procedure 2025/0360(COD))
  would repeal the Open Data Directive and move its rules into the Data Act as a "re-use of public sector
  information" chapter; a Council presidency compromise text was dated June 2026 (third party: law-firm notes and
  Council document listings from a web search). Whether it has been adopted, and whether it changes the high-value
  list, was not confirmed today (see Gaps). Nothing found suggests vacancy data is being added.

### EURES Regulation (EU) 2016/589 and Implementing Decision (EU) 2017/1257
- Publisher: European Union (Official Journal).
- Documentation: http://data.europa.eu/eli/reg/2016/589/oj; http://data.europa.eu/eli/dec_impl/2017/1257/oj. (The
  ELA Regulation (EU) 2019/1149 later moved the European Coordination Office from the Commission to ELA; the 2016
  text read here is the original, not a consolidated version.)
- Holds (what the law says):
  - **Yes, member states must hand their public vacancies over - to the EURES portal, not to the public as data.**
    Art. 17(1): "each Member State shall make available to the EURES portal: (a) all job vacancies made publicly
    available through PES as well as those provided by the EURES Members and, where relevant, the EURES Partners in
    accordance with Article 12(3)". Art. 12(3) puts the same duty on every EURES Member.
  - Exceptions, Art. 17(1) second subparagraph and 17(2): employers may be allowed to opt out "if the request is duly
    justified on the basis of the skills and competence requirements relating to the job"; states "may exclude: (a)
    job vacancies which due to their nature or to national rules are open only to citizens of a specific country;
    (b) job vacancies relating to categories of apprenticeships and traineeships ... (c) other job vacancies as part
    of a Member State's active labour market policies."
  - How: "through a single coordinated channel" (Art. 9(2)(a), 18(4)); each National Coordination Office must also
    tell the Coordination Office about "discrepancies between the number of job vacancies notified and the total
    number of job vacancies at national level" (Art. 9(2)(c)).
  - To whom the data goes back out, Decision 2017/1257 Art. 2(4): "The European Coordination Office shall make the
    data available for searches and matching not only by end-users directly on the EURES portal but also through
    application interfaces allowing the EURES Members and, where relevant, EURES Partners to make the information
    available in their respective systems to their staff and to users of their job-search portals and services."
    Art. 3(1): the data "is indexed, stored and made available there solely for search and matching purposes during
    the period of validity set by the originator ... Data that has been anonymised may be stored and released, also
    to third parties, for research and statistical purposes even after the expiry of the period of validity."
    Art. 3(2): transmission "shall not affect the rights to the data held by the originators".
  - Classification: Art. 19 obliges states to map national occupation and skill classifications to the European
    classification (ESCO; Implementing Decisions (EU) 2018/1020 and 2018/1021).
- Access: n/a (law).
- Consequence: the Regulation creates a public *search* (the portal) and a machine interface for *network members*.
  It gives the general public no right to a bulk copy or an API, and neither act mentions open data. A member
  state's own open-data release of PES vacancies comes from national policy, not from this Regulation.
- Seen on 2026-11-28: both texts fetched from the Publications Office (200, XHTML, 236 kB and 59 kB); the passages
  above are copied from them.
- Caveats: the 2017 "EURES Single Coordinated Channel Specifications" sit on the EURES Extranet and were not read.

## 3. Official statistics

### Eurostat - job vacancy statistics (JVS)
- Publisher: Eurostat (European Commission).
- Documentation: https://ec.europa.eu/eurostat/cache/metadata/en/jvs_esms.htm (metadata);
  https://ec.europa.eu/eurostat/web/user-guides/data-browser/api-data-access (API guide; address from memory, not
  opened today).
- Data or endpoint: API `https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/<table>?format=JSON&...`
  (JSON-stat; SDMX 2.1 and 3.0 and TSV/CSV bulk files of each table are served by the same service); table list in
  `https://ec.europa.eu/eurostat/api/dissemination/catalogue/toc/txt?lang=en`. Tables as listed today:
  - `jvs_q_r21` - by NACE Rev. 2.1 activity, quarterly, 2001-Q1 to 2026-Q3, updated 19.11.2026 (the current table);
  - `jvs_q_isco_r21` - by NACE Rev. 2.1 activity, occupation and NUTS 2 region, quarterly, to 2026-Q3;
  - `jvs_a_r21` - job vacancy rate by NACE Rev. 2.1, annual, 2008-2025;
  - `jvs_q_nace2`, `jvs_q_isco_r2`, `jvs_a_rate_r2` - the NACE Rev. 2 versions, now filed under "historical data",
    ending 2025-Q4 / 2025 (last updated 20.03.2026);
  - headline tables `ei_lmjv_q_r2`, `teilm310`, `tps00172`; older `jvs_q_nace1`, `jvs_a_nace1`, `jvs_a_nace2`.
- Holds: numbers of job vacancies and occupied posts, job vacancy rate, by economic activity, size class
  (total / 10+ employees), seasonal adjustment, country; an occupation and region breakdown for the countries that
  supply it. Survey-based statistics from national statistical institutes (Regulation (EC) No 453/2008); **no
  individual vacancies**.
- Access: API and bulk download.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): "Reuse of statistical data, metadata, publications, and other
  dissemination tools published on this website for commercial or non-commercial purposes is authorised provided the
  source is acknowledged. ... There is no special procedure or requirement for a written licence. Just download the
  material and use it, unless the material is listed in the exceptions above." (editorial content: CC BY 4.0) -
  https://ec.europa.eu/eurostat/help/copyright-notice
- Volume: `jvs_q_r21` 749,892 observations; `jvs_q_isco_r21` 2,055,710.
- Update cycle: quarterly (about 45 days for a flash figure and 70-80 days for full data after the quarter; the
  latter from memory of the metadata, not re-read today).
- Seen on 2026-11-28: `GET .../catalogue/toc/txt?lang=en` -> 200, text/plain, 1.99 MB (the table list above);
  `GET .../data/jvs_q_r21?format=JSON&lang=EN&geo=EE&lastTimePeriod=1` -> 200, application/json, 6.5 kB: dimensions
  `freq, nace_r2_1, sizeclas, s_adj, indic_em, geo, time`, time 2026-Q3, updated 2026-11-19, DOI 10.2908/JVS_Q_R21;
  the Estonian cells for 2026-Q3 were empty (0 values) in that answer.
- Caveats: the move from NACE Rev. 2 to Rev. 2.1 happened during 2026 - a reader of `jvs_q_nace2` now gets a table
  that stops at 2025-Q4. Country coverage of each breakdown differs (some states report only 10+ employee firms or
  leave out sections); not every state has a value for every quarter.

### Eurostat - online job advertisement (OJA) statistics "under development"
- Publisher: Eurostat, from the Web Intelligence Hub's OJA data.
- Documentation: https://ec.europa.eu/eurostat/web/experimental-statistics/online-job-advertisement-rate ;
  https://cros.ec.europa.eu/wih/oja
- Data or endpoint: Eurostat tables `jvs_a_isco3_r1` ("Job vacancy statistics by occupation and NUTS 1 region (OJA
  breakdowns) - annual data - statistics under development", 2019-2024, updated 17.02.2026) and `isoc_sk_oja1`,
  `isoc_sk_oja2`, `isoc_sk_oja3` (demand for ICT specialists in online job advertisements, by NUTS 2 region and
  ISCO-08, 2019-Q4 to 2026-Q3, updated 16.11.2026), through the same API as above.
- Holds: aggregates only (shares, rates, changes).
- Access: API and bulk download. Registration or key: none. Cost: free.
- Licence or terms: Eurostat's notice quoted above.
- Seen on 2026-11-28: listed in the table of contents fetched above; the tables themselves were not requested.
- Caveats: Eurostat labels them experimental: "The coverage of the web portals is not exhaustive" (from a search
  result of the Eurostat page).

### Web Intelligence Hub OJA data (Eurostat) and Cedefop Skills-OVATE
- Publisher: Eurostat's Web Intelligence Hub (WIH) collects and classifies the adverts (since 2021; Cedefop built
  the system from 2017); Cedefop publishes the Skills-OVATE dashboards from it.
- Documentation: https://cros.ec.europa.eu/wih/oja ; https://www.cedefop.europa.eu/en/tools/skills-online-vacancies
- Data or endpoint: none public for the adverts. Public outputs are dashboards (Skills-OVATE; the WIH "Top &
  Trending skills" app) and the Eurostat tables in the block above.
- Holds: "millions of OJAs collected from diverse sources" - private job portals, public employment service portals,
  recruitment agencies - found by a "landscaping" per country (2017 by Cedefop for the EU 27 and the UK; 2021 by
  Eurostat, extended to EFTA), each advert classified by occupation (ISCO/ESCO), skills (ESCO), region (NUTS),
  activity (NACE), etc. Skills-OVATE (third-hand: search-result text of Cedefop's page) "covers online job
  advertisements in 32 European countries", "presents data for the last 4 available quarters and is updated four
  times a year".
- Access:
  - the adverts (microdata): **not public and not downloadable**. "Access to OJA data in the WIH is open to ESS
    members, National Statistical Institutes, and other national statistical authorities"; scientific use datasets
    "are accessible for scientific research purposes via the Datalab" where researchers query with SQL in R/Python;
    "WIH OJA microdata cannot be downloaded"; researchers apply through Eurostat's microdata access portal
    (research entities only) - wording from https://cros.ec.europa.eu/wih/oja as summarised by the fetch tool;
  - aggregates: Skills-OVATE dashboards (web; the dashboards have per-chart export - not verified today, see Gaps).
- Registration or key: none for the dashboards; a recognised research entity and an approved proposal for microdata.
- Cost: free.
- Licence or terms: the WIH page states no licence. Cedefop's site-wide copyright notice was not read (403).
- Volume: not stated on the page read.
- Update cycle: quarterly ("released to statisticians on the WIH's DataLab, on a quarterly basis").
- Seen on 2026-11-28: WebFetch of https://cros.ec.europa.eu/wih/oja -> content returned (summarised above);
  WebFetch of https://www.cedefop.europa.eu/en/tools/skills-online-vacancies -> **HTTP 403 Forbidden**; the host was
  not asked again.
- Caveats: the page notes that reading portals through their APIs "requires formal agreements with website
  operators" - the WIH's sources are scraped or contracted, so its adverts cannot be passed on. Skills-OVATE leaves
  out portals without a stable feed ("job ads from these portals are excluded", search-result text). The list of
  portals per country is in the landscaping reports, not on the page read.

### ESCO - European Skills, Competences, Qualifications and Occupations
- Publisher: European Commission (DG Employment, Social Affairs and Inclusion).
- Documentation: https://esco.ec.europa.eu/en/use-esco/download ;
  https://esco.ec.europa.eu/en/use-esco/use-esco-services-api
- Data or endpoint: download page (versions v1.0.3 to **v1.2.1**; formats "RDF, TTL, ODS, CSV, XML, JSON-LD"; "all
  28 ESCO languages"; delta files between versions); web-service API at `https://ec.europa.eu/esco/api/` (e.g.
  `/search`, `/resource/occupation`, `/resource/skill`); a downloadable "Local API" (the page says the current local
  API version "is provided for reference only and will be replaced shortly").
- Holds: about 3,000 occupations mapped to ISCO-08, and about 13,900 skills, with labels in 28 languages and
  occupation-skill relations (counts for v1.2 from memory, not re-read today). It is the classification EURES uses
  (`jobCategoriesCodes` in a EURES vacancy are ESCO occupation URIs).
- Access: bulk file and API.
- Registration or key: the API needs none. The download form asks for an e-mail address: "Read and accept the
  [privacy] statement, then enter your email address. You will receive a link to download your chosen dataset." (not
  done here); the page also gives a direct link to the v1.2.0 RDF file.
- Cost: "free of charge".
- Licence or terms (exact wording, with URL): the ESCO site's legal link is the Commission's notice: "Unless
  otherwise indicated (e.g. in individual copyright notices), content owned by the EU on this website is licensed
  under the Creative Commons Attribution 4.0 International (CC BY 4.0) licence" -
  https://commission.europa.eu/legal-notice_en . The API software: "The ESCO API is licensed under the EUPL 1.2".
- Volume: small (tens of MB per language package).
- Update cycle: major versions every few years (v1.1 January 2022, v1.2.0 May 2024), minor ones between (v1.2.1).
- Seen on 2026-11-28: download page -> 200, 12.9 kB (wording above);
  `GET https://ec.europa.eu/esco/api/search?text=software%20developer&type=occupation&language=en&limit=1` -> 200,
  application/json, 1.1 kB: `total` 490, one occupation with its URI and labels in all languages; API page -> 200.
- Caveats: no vacancy data; it is what makes vacancies from different countries comparable.

## 4. Job aggregators with an API or feed

Summary: **every general aggregator needs a key except Arbeitnow and Jobicy** (and Himalayas, topic 6). The keyed ones
are built to show their listings on a partner's site and send clicks back; none of them permits building a standing
copy of the listings, and none returns the full advert text.

### Adzuna API
- Publisher: Adzuna Ltd (UK).
- Documentation: https://developer.adzuna.com/overview ; https://developer.adzuna.com/docs/search
- Data or endpoint: `https://api.adzuna.com/v1/api/jobs/{country}/search/{page}?app_id=...&app_key=...` (also
  histogram, top-companies, geodata, history endpoints).
- Holds: title, company, location (with area hierarchy), category, `salary_min`/`salary_max` (flag
  `salary_is_predicted`), contract type/time, `created`, `redirect_url` (back to Adzuna), and a **snippet** of the
  description: "Please note we currently only provide a snipped of the job description in the response."
- Countries: 19 country codes, of which eight are EU: **AT, BE, DE, ES, FR, IT, NL, PL** (list from third-party
  pages; Adzuna's own list sits in its interactive docs, not read).
- Access: REST API (JSON/XML).
- Registration or key: **key needed** (`app_id` + `app_key`). "Every registered API user receives a free API key
  immediately, with no payment details required. The free tier is intended for evaluating the API." Self-service
  registration; not requested here.
- Cost: free tier for evaluation; "Paid plans are available for personal and academic use at higher volumes"; a
  licence agreement for commercial use.
- Licence or terms (exact wording, https://developer.adzuna.com/docs/terms_of_service): permitted use is "Personal job
  search; Publishing Adzuna ad listings; Publishing Jobsworth salary estimates; Personal and academic research. Any
  other use, including commercial analysis, resale of data, and sales prospecting or lead generation, requires our
  written agreement." "Any use of the Adzuna API by a commercial, government or academic organisation ... is permitted
  subject to a 14 day trial period ... It may not be used in its original format or in aggregation (including but not
  limited to vacancy counts, average salaries etc) to deliver any ongoing work or research ... without written
  consent." Attribution: "label each displayed advert with the phrase "Adzuna" at least 116 X 23 pixels in size ...
  hyperlinked". On termination the user "shall immediately remove all ... data acquired from Adzuna".
- Volume: not stated on the pages read. Update cycle: continuous.
- Seen on 2026-11-28: three documentation pages -> 200 (overview 3.5 kB, search 3.3 kB, terms 3.8 kB). No API call
  (key needed).
- Caveats: the free-tier call limits are shown only inside an account ("The plans available to you, and their
  limits, are shown in your account").

### Jooble REST API
- Publisher: Jooble (Ukraine-founded aggregator; per-country domains).
- Documentation: https://jooble.org/api/about ;
  https://jooblehelpcenter.freshdesk.com/en/support/solutions/articles/60001448238-rest-api-documentation
- Data or endpoint: `POST https://jooble.org/api/{api_Key}` (JSON body: `keywords`, `location`, `radius`, `salary`,
  `page`, `ResultOnPage`); other countries on their own domains.
- Holds: `id`, `title`, `location`, `snippet`, `salary`, `source`, `type`, `link`, `company`, `updated`,
  `totalCount`. Snippet only, no full text.
- Countries: "a key generated on jooble.org provides access exclusively to US job listings"; each country domain
  needs its own key. Which EU countries have an API domain was not confirmed (third parties say 60-70 countries).
- Access: REST API.
- Registration or key: **key needed**; "Register on the Jooble API portal for your target country. Once registered,
  your API key will be sent to you via email." The form is aimed at owners of a website (third-hand: search-result
  text of the API page). Not requested here.
- Cost: free; "The free REST API plan includes a limit of 100 requests per day per key for a specific country";
  more on request.
- Licence or terms: the help-centre article states none; the terms are said to be on `jooble.org/api/about`, which
  could not be read.
- Seen on 2026-11-28: `GET https://jooble.org/api/about` -> **HTTP 403** (3 kB HTML) for curl; the host was not asked
  again. The help-centre article was read through WebFetch.
- Caveats: 100 requests a day at 20-odd results a request is a search widget, not a data source.

### Careerjet Job Search API
- Publisher: Careerjet Ltd (UK).
- Documentation: https://www.careerjet.com/partners/api/ ; terms
  https://www.careerjet.com/partners/api/terms-and-conditions
- Data or endpoint: `https://search.api.careerjet.net/v4/query` (HTTP Basic auth with the API key; parameters
  `locale_code`, `keywords`, `location`, `sort`, `page`, `page_size` up to 100, and - required - `user_ip` and
  `user_agent` "of the user whose action(s) triggered the API call").
- Holds: title, company, locations, date, salary (with currency code, min/max, type), an excerpt of the description
  (120 characters by default), tracking `url` on `jobviewtrack.com`. No full text.
- Countries: by locale (`[language_code]_[COUNTRY_CODE]`, default `en_GB`); the list of supported locales was not
  read (Careerjet advertises some 90 countries; not confirmed per EU state).
- Access: REST API.
- Registration or key: **key needed**: "Each publisher website requires a unique API key, which you can obtain from
  your Publisher account"; "you will need to declare your IP address(es) / range ... Dynamic IP addresses or
  serverless environments without fixed outbound IP addresses are not supported." Not requested here.
- Cost: free for publishers (revenue share on clicks). A separate **paid** "Jobs Data API" exists for data use
  ("Commercial, high-volume access to our jobs database for data-driven applications", with full descriptions):
  https://www.careerjet.com/recruiter/jobs-data-api
- Licence or terms (exact wording): "Careerjet's free Job Search API is intended for partners who integrate Careerjet
  job search into their websites ... The API must not be used to: Extract or collect job listings in bulk for
  purposes unrelated to displaying them to jobseekers and referring traffic to Careerjet. Build or maintain an
  independent job database, search index, or competing job search service using Careerjet data. Sell, license,
  redistribute, or otherwise make Careerjet job data available to third parties as a standalone data product. Train,
  fine-tune, or evaluate artificial intelligence or machine learning models using Careerjet data. Develop independent
  commercial data, analytics, research, or market intelligence products using Careerjet data."
- Seen on 2026-11-28: three pages -> 200 (API 9.3 kB, terms 7.9 kB, data API 19 kB). No API call (key needed).
- Caveats: the terms rule out exactly the "collect and keep" use.

### Talent.com (formerly Neuvoo) publisher programme
- Publisher: Talent.com Inc. (Canada).
- Documentation: https://employers.talent.com/publishers
- Data or endpoint: publisher XML feeds, a "self-serve job API", affiliate URLs; no public technical documentation.
- Holds: "30M+ jobs in 79 countries" (their figure); fields not documented publicly.
- Access: partner feed/API. Registration or key: **partnership needed** - "Get in touch with our team of experts to
  learn more"; no self-service key was found. Cost: free to publishers (paid per click to them).
- Licence or terms: none on the page beyond the site's general terms (not read).
- Seen on 2026-11-28: one WebFetch of the publishers page.
- Caveats: a traffic-monetisation product for job sites, not a data service.

### Arbeitnow job board API  (host read by masi's investigation; documentation only)
- Publisher: Arbeitnow (one developer, Berlin).
- Documentation: https://www.arbeitnow.com/blog/job-board-api (and a Postman collection linked from it).
- Data or endpoint: `https://www.arbeitnow.com/api/job-board-api` (JSON; parameters such as
  `visa_sponsorship=true`); "In 2026, I have now launched the same API for the United Kingdom" at
  `https://www.arbeitnow.co.uk/api/job-board-api`. Neither was requested.
- Holds: jobs "mostly from Applicant Tracking Systems (ATS)", in one format, with a `remote` flag; title, company,
  location, description, tags, URL, created date (field list from the documentation).
- Countries: "some of the latest jobs in Europe" - in practice Germany: masi's investigation of 2026-11-10 found
  300 jobs a page, every remote one at a German or Swiss city.
- Access: REST API. Registration or key: "requires no API key". Cost: free; "For commercial use of the API, please
  get in touch and propose a monthly fee in EUR. In general, donations are welcome."; a "custom, private, tailored
  API endpoint ... for a monthly fee".
- Licence or terms: no formal terms on the page read; the commercial-use sentence above is the only condition.
- Seen on 2026-11-28: the documentation page -> 200, 10 kB.
- Caveats: DE-centred; re-lists employer ATS boards (the same adverts as topic 5).

### The Muse API
- Publisher: The Muse (US).
- Documentation: https://www.themuse.com/developers/api/v2
- Data or endpoint: `https://www.themuse.com/api/public/jobs?page=N` (from memory and third-party directories).
- Holds: jobs of The Muse's employer partners, mostly US; some European locations.
- Access: REST API. Registration or key: third-party directories say a key is optional and lifts the limit from 500
  to 3,600 requests an hour; one third party says the public API has been replaced. **Not confirmed.**
- Seen on 2026-11-28: `GET https://www.themuse.com/developers/api/v2` -> **HTTP 403** (3 kB HTML) for curl; the host
  was not asked again.
- Caveats: nothing here is from the publisher today; of little weight for EU coverage in any case.

### Jobicy  (host read by masi's investigation; documentation only) - see topic 6

### Others found
- **JobData API** (jobdataapi.com, https://jobdataapi.com/docs/): "All API endpoints are publicly accessible, except
  for parameters and queries that require a certain subscription"; "Without a valid API key there is a maximum of
  ~10 requests per hour"; anonymous lists return at most 20 items; paid plans for more (weekly CSV/Parquet dumps on
  the top plan). Example feeds for about 45 countries. Source of the jobs and reuse terms not stated on the page.
  One WebFetch of the docs; no data request.
- **Findwork.dev**: its developers page is a sign-in form ("If you have not created an account yet, then please sign
  up first") - an account and token are needed. Developer jobs only.
- **Indeed**: no reading API - "the Indeed API is no longer maintained and it requires a published account which we
  cannot obtain anymore" (third party: Arbeitnow's blog); masi's sources list also records no usable Indeed route.
- **Paid only** (named for completeness, not examined): Careerjet Jobs Data API, TheirStack, Coresignal, Techmap,
  LinkUp, Fantastic.jobs, JSearch on RapidAPI. See "Gaps".

## 5. Applicant-tracking vendors with publicly readable job boards

What these have in common: the vendor hosts each employer's careers board and serves it as JSON, XML or RSS at a
predictable address, without a key, because the employer's own careers page reads it. Country is not a property of
the vendor: a board is found only by knowing the employer's board name, and each posting carries its own location.
There is no directory of boards. No vendor publishes a reuse licence for the postings - they are the employer's
content, published by the employer; the vendor's documentation speaks only of the technical access. All of the
vendors below except Pinpoint, Breezy HR, HireHive and Manatal are hosts masi reads today, so **only documentation
was requested**, one page per vendor; field details marked "masi" come from masi's `docs/sources.md`.

### Greenhouse - Job Board API
- Publisher: Greenhouse Software (US).
- Documentation: https://developers.greenhouse.io/job-board.html (redirects to `docs.greenhouse.io`).
- Data or endpoint: `GET https://boards-api.greenhouse.io/v1/boards/{board_token}/jobs` (`?content=true` adds the
  full description, departments and offices); `/jobs/{job_id}` (`?pay_transparency=true` adds `pay_input_ranges`);
  `/offices`, `/departments`. JSON, JSONP.
- Holds: `id`, `title`, `location.name` (free text), `absolute_url`, `updated_at`, `first_published`, `content`
  (HTML), departments, offices, metadata, pay ranges where set.
- Access: API. Registration or key: none for reading - "Only the application submission endpoint (POST ...) requires
  Basic Auth." Cost: free.
- Licence or terms: none stated; "Requests may be rate limited for security and traffic reasons."
- Volume: one employer per board. Update cycle: live.
- Seen on 2026-11-28: the documentation page -> 200, 16 kB. No board was requested.
- Caveats: board names are not case-sensitive (masi, measured 2026-11-07); a board with content can exceed 2 MB
  (masi); a gone board answers 404.

### Lever - Postings API
- Publisher: Lever (Employ Inc., US).
- Documentation: https://github.com/lever/postings-api
- Data or endpoint: `GET https://api.lever.co/v0/postings/{site}?mode=json` (`skip`, `limit`; filters `location`,
  `commitment`, `team`, `department`); **EU instance: `https://api.eu.lever.co/v0/postings/{site}`** for customers
  hosted in the EU. JSON, HTML or XML by `mode`.
- Holds: `id`, `text` (title), `categories` (location, commitment, team, department), `country`, `workplaceType`
  (`on-site`/`remote`/`hybrid`), `description`/`descriptionPlain`, `lists`, `additional`, `salaryRange`
  (`currency`, `interval`, `min`, `max`), `hostedUrl`, `applyUrl` (the documented field table names no date field).
- Access: API. Registration or key: none for reading. Cost: free.
- Licence or terms (exact wording): "Note that all job postings in the `published` state are publicly viewable.
  These jobs may be scraped by third parties. All other jobs are completely hidden from the jobs API." Rate limits
  are stated only for application POSTs.
- Seen on 2026-11-28: the README from `raw.githubusercontent.com` -> 200, 7.9 kB. No board was requested.
- Caveats: board names are case-sensitive (masi). A customer on the EU instance does not answer on `api.lever.co`
  (my reading of the two base URLs; not tested).

### Ashby - public job posting API
- Publisher: Ashby (US).
- Documentation: https://developers.ashbyhq.com/docs/public-job-posting-api
- Data or endpoint: `GET https://api.ashbyhq.com/posting-api/job-board/{JOB_BOARD_NAME}?includeCompensation=true`.
- Holds: `title`, `location`, `secondaryLocations`, `department`, `team`, `isListed`, `isRemote`, `workplaceType`,
  `descriptionHtml`/`descriptionPlain`, `publishedAt`, `employmentType` ("FullTime", "PartTime", "Intern",
  "Contract", "Temporary"), `address.postalAddress` (with country), `jobUrl`, `applyUrl`, `compensation`.
- Access: API. Registration or key: none. Cost: free.
- Licence or terms: none stated: "This API allows you to get data for all currently published Job Postings for your
  organization. If you host your own careers page, you can use this data to populate it."
- Seen on 2026-11-28: the documentation page -> 200, 36 kB. No board was requested.
- Caveats: `isListed: false` postings are meant to be reachable by direct link only.

### Workable - public account endpoints
- Publisher: Workable (Greece/US).
- Documentation: https://workable.readme.io/reference/jobs-1 ("Public Endpoints").
- Data or endpoint: `GET https://www.workable.com/api/accounts/{subdomain}?details=true` ("Returns a collection of the
  public jobs for an account"), `/locations`, `/departments`. (masi reads the careers widget instead,
  `apply.workable.com/api/v1/widget/accounts/{id}`, which is not in the vendor's documentation.)
- Holds: `title`, `shortcode`, `country`, `state`, `city`, `department`, `telecommuting`, `workplace_type`
  (`on_site`/`hybrid`/`remote`), `published_on`, `created_at`, `url`, `application_url`, `description` (with
  `details=true`), `employment_type`, `industry`, `function`, `experience`, `education`.
- Access: API. Registration or key: none for the public endpoints (the rest of the API needs a token). Cost: free.
- Licence or terms: none stated on the page.
- Seen on 2026-11-28: the documentation page -> 200, 45 kB ("Updated over 1 year ago"). No account was requested.

### SmartRecruiters - Posting API
- Publisher: SmartRecruiters (US; bought by SAP in 2025 - third party, from memory).
- Documentation: https://developers.smartrecruiters.com/docs/posting-api
- Data or endpoint: `GET https://api.smartrecruiters.com/v1/companies/{companyIdentifier}/postings` (paged) and
  `/postings/{postingId}` for the full text.
- Holds: `name`, `location` (city, region, `country`), `typeOfEmployment`, `releasedDate`, department, function,
  experience level, `jobAd` sections, `applyUrl` (field names from masi and from memory of the endpoint reference).
- Access: API. Registration or key: none for public postings (masi reads it so); the overview read today says "Posting
  API allows for access to a job posting that was previously made public using SmartRecruiters application" and
  speaks of an API key or OAuth only for *internal* postings. Cost: free.
- Licence or terms: none stated on the page read.
- Seen on 2026-11-28: the overview page -> 200, 40 kB ("Updated 3 months ago"). No company was requested.
- Caveats: the landing page answers 200 for any company name, so a wrong name cannot be told from an empty board (masi).

### Teamtailor - RSS feed (and `jobs.json`)
- Publisher: Teamtailor (Sweden); many Nordic and Baltic employers.
- Documentation: https://support.teamtailor.com/en/articles/11171756-rss-feed-how-to-guide
- Data or endpoint: "Go to the main jobs page of your careers site and add ".rss"", e.g.
  `https://career.teamtailor.com/jobs.rss` (`offset`, `per_page`; "the RSS feed will show the first 100 jobs").
  masi reads the same boards' `jobs.json` (a JSON Feed with a schema.org `_jobposting` object per item), which the
  support article does not mention.
- Holds: title, description, publication date, job URL, remote status, global ID, locations, department, role,
  division.
- Access: feed. Registration or key: none. Cost: free.
- Licence or terms (exact wording): "all of the data is publicly available"; the feed is meant for "other promotion
  channels where an XML feed or API integration is not possible".
- Seen on 2026-11-28: the support article through WebFetch ("Updated over 3 weeks ago"). No board was requested.
- Caveats: boards live on `{company}.teamtailor.com` or on the employer's own domain.

### Recruitee - Careers Site API
- Publisher: Recruitee (Netherlands; part of Tellent).
- Documentation: https://docs.recruitee.com/reference/offers
- Data or endpoint: `GET https://{yourcompany}.recruitee.com/api/offers/` - "Returns a collection of published company
  jobs. Offers can be filtered by department or tag."
- Holds: title, slug, description and requirements (HTML), location, city, `country_code`, remote flag, employment
  type, department, salary object, dates, careers URL (field names from memory of the reference, not re-read).
- Access: API. Registration or key: none for the Careers Site API. Cost: free.
- Licence or terms: none stated on the page read.
- Seen on 2026-11-28: the reference page -> 200, 40 kB. No company was requested.
- Caveats: masi's two Recruitee boards were empty on capture, so it has no collector.

### Personio - XML positions feed
- Publisher: Personio (Germany); widespread among German-speaking and other EU SMEs.
- Documentation: https://developer.personio.de/docs/retrieving-open-job-positions
- Data or endpoint: "Current open job postings can be retrieved in XML format under `myaccount.jobs.personio.de/xml`"
  (`?language=en`).
- Holds: `id`, `subcompany`, `office`, `department`, `recruitingCategory`, `name`, `jobDescriptions` (name + HTML
  value blocks), `employmentType` ("permanent", "intern", "trainee", "freelance"), `seniority`, `schedule`,
  `yearsOfExperience`, `keywords`, `occupation`, `createdAt`; masi also reads `salaryInformation`.
- Access: feed (XML). Registration or key: none. Cost: free.
- Licence or terms: none stated.
- Seen on 2026-11-28: the documentation page -> 200, 40 kB. No account was requested.
- Caveats: offices are city names; no country field (masi).

### BambooHR, Workday, Phenom, Eightfold, iCIMS, TeamDash - readable, but not documented as public APIs
- BambooHR (`{company}.bamboohr.com/careers/list` JSON + a detail call per opening), Workday
  (`{tenant}.wd{N}.myworkdayjobs.com`, the careers site's own `POST .../wday/cxs/{tenant}/{site}/jobs` search and a
  record per job), Phenom (the site's search widget), Eightfold (`/api/pcsx` search; answers 429 without the careers
  page's session), an employer's own iCIMS listing, TeamDash (HTML pages): all described in masi's `docs/sources.md`
  as the careers page's own back end. No vendor documentation presents them as a public API (BambooHR's and
  Workday's documented APIs need the customer's credentials), and no terms were found that grant reading. They work
  per employer and can change without notice. No request was made to any of them today.

### Others found (not masi hosts; from third parties, not verified against vendor documentation)
- Pinpoint: `https://{company}.pinpointhq.com/postings.json` (JSON; no posted date). Breezy HR:
  `https://{company}.breezy.hr/json`. HireHive: `https://{company}.hirehive.com/api/v1/jobs`. Manatal:
  `https://api.careers-page.com/open/v1/career-pages/{client_slug}/job-posts`. Sources: TheirStack's and Cavuno's
  blog lists, read through WebFetch/WebSearch. A third-party list of this kind is the nearest thing to a maintained
  comparison of ATS endpoints (topic 10).

## 6. Remote-job feeds and APIs

Every host in this topic is one masi's investigation of 2026-11-10 (`docs/remote-sources-investigation.md`) read, so
today each got at most one request, to a documentation or terms page. Volumes and place fields below are that
investigation's measurements ("masi, 11-10"), not today's. Country coverage is by the job's "open to" field, not by
board: a remote job is open to an EU country when its restriction field says so.

### Himalayas
- Publisher: Himalayas (himalayas.app).
- Documentation: https://himalayas.app/api (page says "Current as of Jul 15, 2026" in a search listing); OpenAPI
  spec and examples on GitHub (`Himalayas-App`).
- Data or endpoint: `GET https://himalayas.app/jobs/api` (whole feed, cursor), `GET /jobs/api/search` (keyword,
  `country` as ISO alpha-2, `exclude_worldwide`, seniority, type, timezone; 20 a page), a per-job status endpoint
  (410 when closed, masi), an RSS feed of the 100 newest, an MCP server.
- Holds: title, company, `locationRestrictions` (country names; empty = worldwide), `timezoneRestrictions`,
  seniority, employment type, salary range, description, `pubDate`, `expiryDate`, `applicationLink`, `guid`.
- Access: API, RSS. Registration or key: "No API key is required. Every endpoint works without one"; a free key
  (account) gives "60 requests per minute and 10,000 per day". Cost: free.
- Licence or terms (exact wording, https://himalayas.app/api): "You can show Himalayas jobs on your own job board,
  website or app without asking us first. Follow our API terms: Use the applicationLink for every Apply button,
  unchanged. Show a visible link to the job on Himalayas or to himalayas.app as the source. Show the jobs only on
  sites and apps you operate. Do not pass them on to other job boards, aggregators, Google Jobs or LinkedIn Jobs,
  including through feeds or JobPosting structured data. Remove jobs once they expire."
- Volume: 119,569 jobs in the whole feed; 3,904 open to Estonia (masi, 11-10).
- Update cycle: "Responses are cached for an hour or more".
- Seen on 2026-11-28: the documentation page -> 200, 41 kB. No data request.
- Caveats: `totalCount` "is an estimate that can be up to a day old"; no redistribution.

### Jobicy
- Publisher: Jobicy (jobicy.com).
- Documentation: https://jobicy.com/jobs-rss-feed (`jobi.cy/apidocs` redirects there).
- Data or endpoint: the page read today documents `GET https://jobicy.com/api/jobs?count=100&geo=...&industry=...&tag=...`
  with `nextCursor` pages, and `/api/jobs/status?ids=...` to check stored jobs; plus RSS and an MCP server.
  (masi's investigation of 11-10 used `/api/v2/remote-jobs` - **the documented path has changed or been renamed
  since**; not tested.)
- Holds: title, company, `jobGeo` (regions or country lists), industry, type, level, excerpt and description,
  salary where given, `pubDate`, `url` (the Jobicy page; the original ATS link only with a paid key).
- Access: API, RSS. Registration or key: "No API key" for the public API; an optional paid key ("each job with an
  available direct application URL costs $0.01"). Cost: free.
- Licence or terms (exact wording): "You may use Jobicy listings in your own products and user experiences without
  requesting individual permission. Clearly credit Jobicy as the original source when displaying listings." "You may
  store, cache, process, and retain Jobicy API data without a fixed retention period." "You may use AI models to
  analyze job data". FAQ: "You can store, cache, process, and redistribute job data as needed, keeping Jobicy
  credited as the source"; "keep apply links from the free API pointing to the original job pages on Jobicy"; "Start
  a new automated pass no more than once per hour"; limit "30 requests per second per IP address".
- Volume: about 100 Estonia-eligible jobs in four days (masi, 11-10); "listings published in the last 7 days" only,
  with "a three-hour publication delay".
- Seen on 2026-11-28: the documentation page -> 200, 88 kB. No data request.
- Caveats: **the most permissive terms of any source in this file** (store, redistribute, analyse), but a 7-day
  window and remote jobs only.

### We Work Remotely
- Publisher: We Work Remotely (weworkremotely.com).
- Documentation: https://weworkremotely.com/remote-job-rss-feed ; terms
  https://weworkremotely.com/terms-and-conditions
- Data or endpoint: RSS `https://weworkremotely.com/remote-jobs.rss` and one feed per category (masi).
- Holds: title, company, `<region>`, `<country>`, category, type, HTML description, `pubDate`, `expires_at` (masi).
- Access: RSS. Registration or key: none. Cost: free.
- Licence or terms: "Anyone can use the feed, all we ask is that you attribute the links back to We Work Remotely"
  (search-result text of the RSS page; the page itself was refused today). masi, 11-10: the terms ("Updated October
  23, 2026") contain no scraping or automation clause.
- Volume: 100 items in the all-jobs feed, 27 IT jobs open to Estonia (masi, 11-10).
- Seen on 2026-11-28: `GET https://weworkremotely.com/remote-job-rss-feed` -> **HTTP 403**, `cf-mitigated: challenge`
  (Cloudflare "Just a moment..." page) for curl; the host was not asked again.
- Caveats: **contradiction** - masi's investigation read this site on 11-10 with a browser-like User-Agent; a client
  that names itself is challenged today. Whether the RSS feeds themselves are challenged too was not tested.

### Remotive
- Publisher: Remotive (remotive.com).
- Documentation: https://github.com/remotive-com/remote-jobs-api
- Data or endpoint: `https://remotive.com/api/remote-jobs` (`category`, `company_name`, `search`, `limit`).
- Holds: title, company, category, job type, `publication_date`, `candidate_required_location`, salary text,
  description, URL.
- Access: API. Registration or key: none. Cost: free; "We offer a private, paid-for API".
- Licence or terms (exact wording, the README): "Please do not submit Remotive jobs to third Party websites,
  including but not limited to: Jooble, Neuvoo, Google Jobs, LinkedIn Jobs. Please link back to the URL found on
  Remotive AND mention Remotive as a source ... If you don't do that, we'll terminate your API access"; "Jobs
  displayed are delayed by 24 hours"; "we advise max. 4 times a day ... excessive requests (more than 2x per minute)
  will be blocked."
- Volume: the free API served 13 jobs in total (masi, 11-10); robots.txt `Disallow: /api/*` (masi).
- Seen on 2026-11-28: the README from GitHub -> 200, 2 kB. No request to remotive.com.
- Caveats: too small to matter; no passing on.

### Remote OK
- Publisher: Remote OK (remoteok.com).
- Documentation: none beyond the API's own first element (a "legal" notice).
- Data or endpoint: `https://remoteok.com/api` (JSON).
- Holds: position, company, tags, location (often blank), salary range, description, date, `apply_url` back to the
  site (masi).
- Access: API. Registration or key: none. Cost: free.
- Licence or terms (as recorded by masi, 11-10): "Please link back ... and mention Remote OK as a source ... If you
  do not we'll have to suspend API access."; robots `Content-Signal: search=yes,ai-train=no`.
- Volume: 99 jobs (masi, 11-10).
- Seen on 2026-11-28: no request (its only documentation is the data endpoint itself).

### Working Nomads
- Publisher: Working Nomads (workingnomads.com).
- Documentation: an "API" link in the site footer; terms https://www.workingnomads.com/terms-and-conditions
- Data or endpoint: `https://www.workingnomads.com/api/exposed_jobs/` (one JSON, masi).
- Holds: title, company, category, tags, `location` (free text), description, date, URL (masi).
- Access: API. Registration or key: none. Cost: free.
- Licence or terms: the terms read today contain no clause on scraping, automated access, feeds or reuse of
  listings (searched for scrap, robot, automat, crawl, harvest, republish); no API terms page was found.
- Volume: 36 jobs (masi, 11-10).
- Seen on 2026-11-28: the terms page -> 200, 19 kB.

### Hacker News "Ask HN: Who is hiring?"
- Publisher: Y Combinator (Hacker News); search API run by Algolia.
- Documentation: https://github.com/HackerNews/API (official Firebase API); https://hn.algolia.com/api (search API).
- Data or endpoint: official: `https://hacker-news.firebaseio.com/v0/item/<id>.json`; Algolia:
  `https://hn.algolia.com/api/v1/search_by_date?tags=story,author_whoishiring` then `/api/v1/items/{id}` (masi).
- Holds: one free-text comment per employer, monthly thread; by convention a header line "Company | Role | Location
  | REMOTE ...". No structured fields.
- Access: API. Registration or key: none. Cost: free.
- Licence or terms: the official README: "There is currently no rate limit." No reuse licence is stated there.
- Volume: 220 postings in November 2026, about 44 remote and open to Europe; 136 links to ATS boards (masi, 11-10).
- Seen on 2026-11-28: the official README from GitHub -> 200, 5.7 kB; `GET https://hn.algolia.com/api` -> 200, 2.4 kB
  (a JavaScript page with no readable text for a plain client).
- Caveats: mostly US employers; the value is the ATS links (topic 5).

### Others (from masi's investigation of 2026-11-10; not requested today)
- EU Remote Jobs (euremotejobs.com): feed and WordPress REST answer 401 "Not available". Landing.jobs, Welcome to
  the Jungle / Otta, Wellfound, Arc.dev: terms forbid automated reading. No Fluff Jobs and JustJoin.it (Polish
  market): robots.txt disallows `/api/`. 4dayweek.io: RSS of 50 jobs without a place field. Remote.co: no
  connection. europeremotely.com: parked. No further remote-job feed with usable terms turned up in today's search.

## 7. Sector portals with EU-wide reach

### EURAXESS - research jobs
- Publisher: European Commission (DG Research and Innovation).
- Documentation: https://euraxess.ec.europa.eu/jobs
- Data or endpoint: web search https://euraxess.ec.europa.eu/jobs/search. No RSS, API or export link is on the search
  page (its HTML was searched for rss, feed, xml, api, export, json).
- Holds: research and academic vacancies posted by institutions or imported from partner boards
  (seen today: "Talentech", "myScience", "Delft University of Technology via AcademicTransfer"). Per offer: title,
  organisation, country, posting date, department, work location (address), research field, researcher profile
  (R1-R4), funding programme, application deadline, description.
- Access: web pages only. Registration or key: none to read. Cost: free.
- Licence or terms: the site footer links the Commission's legal notice (CC BY 4.0 for content owned by the EU, "To use
  or reproduce content that is not owned by the EU, you may need to seek permission directly from the rightholders" -
  https://commission.europa.eu/legal-notice_en); the offers are the institutions' own. The EURAXESS-specific
  notice was not read.
- Volume: **6,947** offers on 28 November 2026 (all countries, the counter on the search page).
- Update cycle: daily (offers "Posted on: 28 November 2026" were on the first page).
- Seen on 2026-11-28: `GET https://euraxess.ec.europa.eu/jobs/search` -> 200, text/html, 21 kB: ten offers, the count,
  two `application/ld+json` blocks (not examined).
- Caveats: third-party scrapers exist (Apify); no official machine route was found. Country filter is a search
  facet, not a feed.

### EU Careers (EPSO) - EU institutions' and agencies' vacancies
- Publisher: European Personnel Selection Office, for the institutions, bodies and agencies ("the job vacancies
  published on this webpage are the sole responsibility of the EU institutions, bodies and agencies concerned" -
  search-result text of the site).
- Documentation: https://eu-careers.europa.eu/jobs_en
- Data or endpoint: **RSS feed** `https://eu-careers.europa.eu/node/244/rss_en` (linked from the jobs page as "RSS").
- Holds: per item: reference as title (e.g. "TRADE/COM/2026/2405"), link to the vacancy page, a short description,
  `pubDate`, and categories: institution (with the Publications Office corporate-body authority as domain), job
  field, city, contract type. The web list also shows grade and deadline.
- Access: RSS feed and web pages. Registration or key: none. Cost: free.
- Licence or terms: the feed says "(c) European Union, 1995-2026"; the site falls under the europa.eu legal notice
  (reuse allowed with credit, CC BY 4.0, for EU-owned content).
- Volume: 132 open vacancies on the jobs page; 30 items in the feed.
- Update cycle: continuous (newest item 27 November 2026 19:00).
- Seen on 2026-11-28: jobs page (`/en/job-opportunities/open-vacancies` redirects to `/jobs_en`) -> 200, 20 kB;
  the feed -> 200, application/rss+xml, 6.7 kB, 30 items.
- Caveats: the feed is the newest 30, not the whole list; workplaces are mostly Brussels, Luxembourg and the agency
  seats. Each agency also lists vacancies on its own site.

### Europass - "Find jobs"
- Publisher: European Commission.
- Documentation: https://europass.europa.eu/en/find-jobs
- Holds: nothing of its own: "Search results are provided by EURES - the European Job Mobility Portal."
- Access: web search only; the page offers no API, feed or download of jobs (its developer pages concern CV and
  profile interoperability, not vacancies - from the page's link titles, not read).
- Seen on 2026-11-28: one WebFetch of the page.
- Caveats: adds no vacancies beyond EURES (topic 1).

### Academic job feeds
- jobs.ac.uk (UK, with European posts): RSS feeds per subject area and per location, listed at
  https://www.jobs.ac.uk/feeds ("RSS links provide the raw RSS (XML) files, useful for feed syndication" -
  search-result text). The feeds page answered **404** to the fetch tool today, and its terms were not read.
- EURAXESS already carries the offers of several national academic boards (AcademicTransfer for the Netherlands was
  seen in today's results).
- AcademicTransfer, Academic Positions, Times Higher Education Unijobs, Nature Careers: no public feed or API was
  found in one search; not examined further (see Gaps).

## 8. Open datasets of job postings

### Web Data Commons - schema.org JobPosting subset (from Common Crawl)
- Publisher: Web Data Commons project, University of Mannheim (Data and Web Science Group); extracted from the
  Common Crawl.
- Documentation: https://webdatacommons.org/structureddata/schemaorg/ ; release statistics
  https://webdatacommons.org/structureddata/2024-12/stats/schema_org_subsets.html
- Data or endpoint:
  `https://data.dws.informatik.uni-mannheim.de/structureddata/2024-12/quads/classspecific/JobPosting/` (14 N-Quads
  part files, a sample file, `JobPosting_lookup.csv`, `JobPosting_domain_stats.csv`).
- Holds: every schema.org `JobPosting` entity found in that year's crawl, as N-Quads (subject, property, value, page
  URL): title, description, datePosted, validThrough, hiringOrganization, jobLocation (PostalAddress), employmentType,
  baseSalary, identifier - whatever each site marked up. The domain statistics file gives, per site, the number of
  entities and how often each property is filled.
- Access: bulk files over HTTPS. Registration or key: none. Cost: free.
- Licence or terms (exact wording): "We publish the corpora for research purposes only."
- Volume (latest release, **2024-12**): 175,205,867 quads, 3,606,092 URLs, 63,320 hosts, 4,068,348 JobPosting
  entities, 4.86 GB. Whole series: yearly releases 2013-11 to 2024-12.
- Vintage / update cycle: yearly; the newest release listed today is December 2024 (the statistics file is dated
  22 October 2025), so the postings are about two years old. No 2025 release is listed.
- Seen on 2026-11-28: series page -> 200, 7 kB; subset statistics -> 200, 11 kB; HEAD of
  `JobPosting_domain_stats.csv` -> 200, 13,199,327 bytes; the first 400 kB of it (HTTP 206) -> 1,888 site rows.
- Caveats: "The CommonCrawl covers only a" part of the web (their wording, cut) - a sample of each site's pages, not
  a complete copy of any board; a snapshot, not live vacancies; research use only. Useful for finding which sites in
  a country carry the markup (topic 9), not as a vacancy source.

### Common Crawl (raw crawl)
- Publisher: Common Crawl Foundation. Documentation: https://commoncrawl.org/ (not requested today).
- Holds: monthly web crawls (WARC) in a public bucket, free to download; JobPosting markup can be extracted from
  newer crawls than WDC's with one's own tooling. From memory, not checked today (see Gaps).

### data.europa.eu - datasets about job vacancies
- Publisher: Publications Office of the EU (portal); each dataset belongs to its national or EU publisher.
- Documentation: https://data.europa.eu/ ; search API `https://data.europa.eu/api/hub/search/search?q=...&filter=dataset`.
- Holds: metadata of the national portals' datasets. The English phrase "job vacancies" matches **64 datasets**:
  FR 13, DK 6, ES 5, (UK 5), NL 4, PT 4, SK 4, LU 3, SI 3, BE 2, CZ 2, HR 2, IE 2, EU-level 2 (Eurostat), BG 1,
  EE 1, FI 1, IT 1, SE 1, (MD 1, NO 1). Most are statistics tables (e.g. Slovakia "Job vacancies", Ireland "EHQ59 -
  Job Vacancies", Denmark "Job vacancies by region and unit", Croatia "Job vacancies by occupation"); a few are
  actual listings of one employer (Belgium "Open job vacancies by Infrabel", Czechia "Job vacancies at UMC Praha 8")
  or derived data (Luxembourg "Skills required in ADEM job vacancies").
- Access: API (search), then each dataset's own distribution. Registration or key: none. Cost: free.
- Licence or terms: per dataset; in this result set CC BY 4.0 (the largest group), Licence Ouverte (FR), INE's notice
  (ES), CC0, national open licences.
- Seen on 2026-11-28: one search request -> 200, application/json, 422 kB, `count` 64, with country, catalogue,
  format and licence facets.
- Caveats: a phrase search in English finds only records whose (possibly machine-translated) metadata uses those
  words - national PES vacancy feeds published under native-language titles are in the country files, not counted
  here. No EU-wide vacancy listing dataset exists on the portal; no EURES dataset was among the first ten results.

### Indeed Hiring Lab - Job Postings Index
- Publisher: Indeed Hiring Lab.
- Documentation and data: https://github.com/hiring-lab/job_postings_tracker
- Holds: daily index of job postings on Indeed (percentage change since 1 February 2020, seasonally adjusted and
  not), total and new postings, by country, by occupational sector, and by region for some countries. **Aggregates
  only**, no adverts.
- Countries: folders AU, CA, DE, EA (euro-area aggregate, by its name), ES, FR, GB, IE, IT, NL, US - six EU states;
  regional files for Germany, France and Ireland.
- Access: CSV files in the repository. Registration or key: none. Cost: free.
- Licence or terms: the repository is marked "Creative Commons Attribution 4.0 International" (CC-BY-4.0).
- Update cycle: "The frequency of the data is daily and it is refreshed each week."
- Seen on 2026-11-28: README -> 200, 3.2 kB; repository page -> 200 (country folders and licence label).

### Research corpora
- Eurostat's web-intelligence competition datasets (European Statistics Awards): about 112,000 online job
  advertisements in some 24 languages for a de-duplication challenge, and a set for occupation classification
  (third party: arXiv papers 2406.13695 and 2411.03779, from search-result text). Whether they are openly
  downloadable and under what licence was not confirmed.
- No openly licensed, current, EU-wide corpus of full adverts was found. Commercial sets (Techmap, Lightcast,
  Coresignal, Techsalerator) are sold, some with free samples. Kaggle and Hugging Face were not searched
  individually (see Gaps).

## 9. The schema.org JobPosting route

### What the search engines require
- Publisher: Google (Search Central).
- Documentation: https://developers.google.com/search/docs/appearance/structured-data/job-posting
- Holds (the programme's rules): a job page must carry `JobPosting` structured data with the required properties
  `datePosted`, `description`, `hiringOrganization`, `jobLocation`, `title`; recommended:
  `applicantLocationRequirements`, `baseSalary`, `directApply`, `employmentType`, `identifier`, `jobLocationType`,
  `validThrough`. Sites are told to "Use the Indexing API to notify Google of a new URL to crawl or that content at
  a URL has been updated" and to remove expired postings. Third-party job sites may take part; content policies
  forbid "Job postings on behalf of an organization or company without authorization".
- Countries: the job experience "is currently available in the following regions"; under Europe the page lists 14
  countries, **ten of them EU: Austria, Belgium, Denmark, France, Germany, Greece, Italy, Netherlands, Portugal,
  Spain** (plus Belarus, Russia, Switzerland, United Kingdom). The other 17 EU states are not listed.
- Access for a reader: **none**. The page describes how to get postings *into* Google; it mentions no API or other
  way to read the indexed postings (the Search Console API returns only a site's own performance figures).
- Seen on 2026-11-28: two WebFetch reads of the page (the second for the exact country list).
- Caveats: Bing's own documentation was not read (bing.com is not to be requested, and a search found no official
  page), so nothing is stated about Bing's programme. Whether Google's job box has changed in the EU under the
  Digital Markets Act measures of 2025-2026 was not confirmed (a search found the general Search changes only).

### How widely EU job pages carry the markup
- Web Data Commons 2024-12: JobPosting markup on 63,320 hosts (3.6 million URLs); the whole release holds
  schema.org data from 12.3 million domains. In the first 1,888 rows of the per-domain statistics file (3% of it, in file
  order, so only an indication): 498 hosts (26%) are on an EU country-code domain or `.eu`, carrying 10% of the
  entities - `.de` 256 hosts, `.nl` 65, `.fr` 40, `.se` 29, `.at` 17, `.be` 16, `.eu` 13, `.it` 10, `.pl` 9, and
  0-5 each for the others (`.ee` 1, `.lv` 1, `.lt` 1; `.cy`, `.mt`, `.si` none in the sample). EU employers on
  `.com` domains are not counted.
- From masi's sources file: Estonian boards cvpro.ee and cvkeskus.ee, Teamtailor boards, and the Phenom and
  Eightfold career sites all embed a `JobPosting` JSON-LD block per advert, which is what masi reads for text,
  salary, employment type and country.
- The EURAXESS search page carried two `application/ld+json` blocks today (not examined).

### Does it give a free way to read vacancies?
- Only indirectly. The markup makes a page easy to parse once you have fetched it, but it grants no right to fetch
  or reuse: each site's robots.txt and terms still decide (masi's file records sites whose terms forbid automated
  reading while their pages carry the markup). The search engines' indexes built from it are not readable through
  any free API. The free bulk form is Common Crawl / Web Data Commons - partial, a year or two old, and for
  research only. Some feed owners even forbid passing their jobs on "through feeds or JobPosting structured data"
  (Himalayas) or to "Google Jobs" (Remotive, Himalayas), precisely because the markup is how jobs travel.

## 10. Maintained public comparisons

### WIH-OJA landscaping report (Eurostat / Cedefop)
- Publisher: Eurostat's Web Intelligence Hub (written under contract by Universita degli Studi di Milano-Bicocca,
  Burning Glass Europe and GOPA; author Francesco Trentini).
- Documentation / data:
  https://cros.ec.europa.eu/system/files/2025-02/WIH%20Report%20-%20OJA%20Landscaping%20Implementation.pdf
  ("Deliverable D3.2 - Final overall OJA landscaping report", version 2, 2022-06-21; file dated February 2025).
- Holds: a per-country survey of where online job adverts are published, in the 27 EU states, the UK and the four
  EFTA states: "During the 2021 landscaping 505 new potential sources have been identified ... Overall, the sum of
  potential and new sources amounts to 1027 sources." Table 8 counts job portals per country, private and public
  (in "Coverage by country" below); "all European and EFTA countries have one national public employment service
  online job-portal"; text on which PES have agreements with private portals.
- Access: PDF. Registration or key: none. Cost: free.
- Licence or terms: "Reproduction is authorised provided the source is acknowledged."
- Seen on 2026-11-28: the PDF through WebFetch (1.2 MB, 39 pages), read as text.
- Caveats: the nearest thing to an official per-country comparison of job data sources, but it is a 2021 survey,
  it counts portals rather than naming their APIs or terms, and the register of sources itself (names, URLs) is not
  in the report. Not maintained as a living list.

### Single Market Scoreboard - EURES (see topic 1)
- The maintained official per-country figures on how much of each state's vacancy stock reaches EURES; yearly;
  chart-only.

### public-apis list, "Jobs" section (community)
- Publisher: the `public-apis` GitHub project (community-maintained).
- Documentation / data: https://github.com/public-apis/public-apis#jobs
- Holds: 48 job-related APIs today with an "Auth" column (key / OAuth / none): among them Adzuna (`apiKey`),
  Arbeitnow (No), Arbeitsamt = Germany's Bundesagentur job search (`OAuth`), Careerjet (`apiKey`), DevITjobs UK
  (No), Findwork (`apiKey`), Jooble (`apiKey`), Reed (`apiKey`), RemoteOK (No), Techmap (`apiKey`), The Muse
  (`apiKey`), WhatJobs (`apiKey`), Working Student Jobs (Germany, No), and a number of small new aggregators of ATS
  boards (freehire, YubHub, JobsPipe, Jobven and others - not examined).
- Access: a Markdown file. Licence: the project's (MIT, from memory). Last commit: 2026-11-27.
- Seen on 2026-11-28: README -> 200, 122 kB; commit feed.
- Caveats: maintained, but global, self-submitted, not per country, and without terms of reuse. Note it marks The
  Muse as needing a key.

### Nothing else found
- No maintained public table of "public employment service X: API yes/no, licence" for the 27 states was found -
  not from the PES Network, ELA, data.europa.eu or a community project (one search). The country files of this
  study would be that table. Third-party blog lists of ATS endpoints (TheirStack, Cavuno, Fantastic.jobs) exist for
  topic 5.

## 11. Paid job-posting data: products sold across EU countries

Paid pass, made on 28 November 2026 after topics 1-10. Client: curl 8.14.1 with its default User-Agent, no other
headers; each page requested once; at most three requests to a host, redirect hops counted (Textkernel's price
address redirected twice, which used that host's three) - with one breach: `www.jobspikr.com` got four (a redirect
hop, the page, two price pictures). No account, key, trial, quote request or accepted terms; no
data endpoint, sample file or demo API was requested. Hosts that topics 1-10 had already asked three times today
(`developer.adzuna.com`, `www.careerjet.com`) or that had refused a plain client (`jooble.org`, `themuse.com`,
`weworkremotely.com`) were not requested again. Hosts named in masi's two files got at most one request in this
pass, to a documentation page: `jobicy.com`, `remotive.com` and `www.arbeitnow.com` (topic 13) - for the first and
the last that is a second request on this day, after the one made for topics 4 and 6; no other masi host was
asked. Prices are copied from the page as a plain client received it;
a figure a page draws by script was not seen. WebSearch was used only to find page addresses; nothing below rests
on a search result unless it says "third party".

Summary: **every product here is a third party's collection of adverts from other sites** (employers' career
pages and applicant-tracking boards, job boards, public employment services, Google's job search). No EU-wide
product sold by the owners of the adverts was found. Three groups:
- **self-service, priced per record or per month, card or marketplace account** - TheirStack, Techmap,
  Fantastic.jobs, Coresignal, JobsPikr, Jobdata API, JSearch, SerpApi, PredictLeads, Bright Data, Apify actors;
- **for professionals, by subscription contract** - Mantiks;
- **price on request** - Textkernel Market IQ, Lightcast, index Salesdriver.
For reaching employers directly, the fields that matter (employer website or domain, the advert's own URL, full
text) are documented for TheirStack, Techmap, Fantastic.jobs and Jobdata API. Jobdata API reads applicant-tracking
boards only, as does the ATS part of Fantastic.jobs, so those adverts are the employers' own.

### TheirStack - job postings API, datasets, "hiring signals"
- Seller: THEIRSTACK SL (Spain; "tax identification number ESB56963697").
- Official or third party: third party's collection - "aggregates jobs collected from publicly available sources";
  "Every posting from career sites, ATSs and job boards, deduplicated."
- What it gives: "Explore all 60 job dataset fields": `job_title`, `company_name`, `description` ("Full description
  of the job", fill rate 100.00%), `url` ("If we have a URL where the job board redirects to, where the job is
  originally posted, this URL will be returned here. Otherwise ... the same as ... `source_url`"), `date_posted`,
  `discovered_at`, `closed_at`, `location`, `country_codes`, `remote`, `hybrid`, salary fields, `seniority`,
  `employment_statuses`, `keyword_slugs` ("technology slugs of technologies mentioned in the job title,
  description, or URL"), and per employer `company.domain` (73.08%), `company.linkedin_url` (59.15%),
  `company.employee_count` (67.55%), `company.industry_id`, `company.iso2`, `company.num_jobs`,
  `company.num_jobs_last_30_days`. No register number. Also a company search and "technographics".
- EU countries, in the seller's words: "History back to 2021 across 195 countries and 376k sources"; "Jobs dataset -
  278M records + 472k new per day". A per-country page exists ("Job Postings Data by Country", not opened).
- Delivery: web app, REST API, webhooks ("new jobs, closed jobs and new companies pushed to you"), MCP server;
  datasets as "JSON, CSV or Parquet" to "S3, GCS, Azure Blob, Snowflake or an HTTPS endpoint".
- Price as published (2026-11-28): "1,500 credits - $19 per month", "5,000 credits - $45 per month", "10,000
  credits - $69 per month", "20,000 credits - $85 per month", "50,000 credits - $155 per month", "100,000 credits -
  $225 per month", up to "5,000,000 credits - $5,500 per month"; "A job costs 1, and the company behind it comes
  free with the job"; a company found in a search costs 3. "Unused credits roll over for 12 months." One-off: "You
  have the option to purchase a credits package (one-time payment) or subscribe for just one month and cancel".
  Datasets (whole archive or updates): "Talk to sales".
- Free tier or trial: "The Free plan includes 350 credits per month."
- Who can buy: self-service ("Sign up and start for free", "Subscribe", "Cancel anytime, no commitment"); the terms
  are written for an organisation: ""User" means the legal entity that subscribes to or accesses the Services".
- Terms on use (https://theirstack.com/en/docs/legal/terms-and-conditions): a "perpetual, worldwide, royalty-free,
  non-exclusive, non-sublicensable license to keep and use all TheirStack data lawfully obtained through the
  Services ... for the Purpose for which it was obtained"; "No deletion when the relationship ends"; prohibited:
  "Distributing, sublicensing, reselling, or otherwise making available TheirStack data in a way that competes with
  TheirStack's primary business". Data got on the free plan "may be used only internally to evaluate the Services".
- Pricing page: https://theirstack.com/en/pricing
- Seen on 2026-11-28: pricing page -> 200, 26 kB; terms -> 200, 66 kB; field list
  (https://theirstack.com/en/docs/datasets/options/job) -> 200, 48 kB.

### Techmap - job postings API, per-country data feeds, historical datasets
- Seller: Techmap GmbH (Germany; "Made in Germany"); sold through RapidAPI and AWS Data Exchange - "Techmap does
  not invoice directly."
- Official or third party: third party's collection - "collects job postings from 270+ sources - ATS career pages,
  job boards, aggregators, and employment offices"; "Collected from crawlers, ATS pages, employment offices,
  LinkedIn & more". `isDirect` marks a posting "found on the employer's own career page or an applicant tracking
  system (about 33 %)".
- What it gives (data dictionary, with the share of postings that carry each field): `name` (title, 100%),
  `company.name` (100%), `company.url` ("Website of the employer", 77%), `company.urls.*` ("homepage, careerpage,
  the social networks", 68%), `text` and `html` (full text, 100%), `url` ("The link where we found the job
  posting", 100%), `json.externalApplyUrl` ("The link to apply at the employer, where the portal gives one", 22%),
  `skills` (86%), `newTags.skills` ("ESCO linked", 79%), `location.orgAddress.*` and geocoded
  `location.geoAddress.*`, `dateCreated` (100%), `dateExpired` (2.4%), `dateScraped`, `portal`, `source`,
  `isRecruiter`, `contact.email` (16%), `company.info.industryClassification.nace21` (68%),
  `company.info.companySize` (14%). No register number.
- EU countries, in the seller's words: "250 Countries & Territories Covered per Month"; an "EU" bundle. Its country
  table for 2026-10 lists all 27 member states, from Germany (1,833,631 new jobs, 147 sources) and France
  (1,373,929; 115) down to Estonia (6,722; 44), Lithuania (5,776; 43), Malta (4,350; 44) and Cyprus (4,157; 38).
- Delivery: API (JSON, CSV, RSS, Atom, XML, Parquet; "Global job postings (last 3 months)"); data feeds as "daily
  gzip-compressed JSON Lines files on AWS S3, refreshed hourly", last 3 months; historical datasets "from January
  2020 onwards".
- Price as published (2026-11-28): Jobs API and RSS API "$1 per 1000 job postings"; "The Pro plan costs $29/month
  for 3,000 requests (30,000 job postings)"; on AWS Data Exchange "$0.010 per successful request (10 job postings
  per search request ...), no monthly fee". Data feeds "$9 - $699* per country & month" ("3mo: -8% · 12mo: -17%");
  historic datasets "$49 - $5,999* per country, one-time" ("e.g. Germany $699/month or $4,999 ... France
  $649/month or $1,999"). Bundles: "Global (all countries): $4,999/mo", "EU: $2,499/mo", "DACH (DE, AT, CH):
  $799/mo". "Every country page under /data/countries shows its prices" (no country page was opened).
- Free tier or trial: "the BASIC plan of the Jobs API on RapidAPI (100 requests = 1,000 job postings per month)",
  the same for the RSS API, "and on AWS Data Exchange the free Luxembourg data feed and Luxembourg historical
  dataset".
- Who can buy: anyone with a RapidAPI account and card ("API plans are paid via RapidAPI by credit card") or an AWS
  account ("billed by AWS through your AWS account").
- Terms on use (the pricing page's own answer; the terms page was not opened): "Public display on job portals is
  allowed, as is storing the postings in your own database for matching, enrichment and analytics. Reselling the
  raw job postings to third parties is not."
- Pricing page: https://jobdatafeeds.com/pricing
- Seen on 2026-11-28: pricing page -> 200, 26 kB; https://jobdatafeeds.com/data/countries -> 200, 122 kB;
  https://jobdatafeeds.com/job-data-overview -> 200, 24 kB (data dictionary).

### Fantastic.jobs - job posting API (and the same data as Apify actors)
- Seller: Fantastic.jobs.
- Official or third party: third party's collection, but of employers' own boards: "275k+ career sites across 60
  ATS platforms, plus 9M+ LinkedIn, Wellfound, and Y Combinator jobs every month". The ATS list names Workday,
  Greenhouse, Lever, SmartRecruiters, Personio, Teamtailor, Recruitee, Softgarden, JOIN.com, SuccessFactors and
  others.
- What it gives (output fields of its Apify actor, the only field list read): `title`, `organization`,
  `organization_url`, `date_posted`, `date_created`, `date_valid_through` ("Null in most cases"), locations, `url`
  ("The URL of the job, can be used to direct traffic to apply for the job"), `source_domain`, `domain_derived`
  ("the domain of the employer's main website. The accuracy of this field is ~98%"), `description_text` /
  `description_html`, `ai_key_skills`, and matched LinkedIn company data ("the number of employees, industry, and
  more"). Expired-jobs and modified-jobs endpoints.
- EU countries, in the seller's words: "Our APIs are purposely very global. The selection of ATS that we index jobs
  from typically cover companies with a large international presence. For our Job Board API we target jobs from
  every country in the world." Monthly estimates per country exist ("browse our monthly job estimates by country",
  not opened). History: "a backfill API with jobs from the last 6 months".
- Delivery: REST API, hourly refresh; Apify actors (JSON, CSV, XML).
- Price as published (2026-11-28), own API: "Free for 14 days" (500 jobs, 100 API requests); "$45 /month" (5,000
  jobs and 2,500 API requests a month); "$95 /month" (20,000); "$175 /month" (50,000); "$250 /month" (100,000);
  "$500 /month" (250,000); "$900 /month" (500,000); "$1,600 /month" (1,000,000); "$2,800 /month" (2,000,000);
  above that "Custom pricing". Overages from "$0.0025 / job" down to "$0.0014 / job" on the larger plans. "Prices
  exclude tax; taxes may be added at checkout if applicable." On Apify: Career Site Job Listing API "from $4.00 /
  1,000 jobs"; its companion actor for expired jobs "$20 per month".
- Free tier or trial: "Free for 14 days. No credit card required."
- Who can buy: self-service ("Get API Key"); who may subscribe is not stated on the page.
- Terms on use: not read (no terms page was opened).
- Pricing page: https://fantastic.jobs/api ; https://apify.com/fantastic-jobs/career-site-job-listing-api
- Seen on 2026-11-28: both pages -> 200 (35 kB, 97 kB).

### Coresignal - Jobs API and job postings dataset
- Seller: Coresignal (coresignal.com).
- Official or third party: third party's collection - "Jobs data from company websites, professional networks, ATS
  platforms, and major jobs data aggregators"; "we do not scrape behind login-secured areas".
- What it gives: "job titles, descriptions, locations, required qualifications, and more"; filters "by job title,
  company, location, skills, and other attributes"; each posting matched "to the right company". Active and
  historical: "job postings scraped since August 2020". The field dictionary (docs.coresignal.com) was not opened.
- EU countries, in the seller's words: "195+ countries covered"; "52M+ active jobs"; "28M active jobs in the US".
  No list of EU states on the pages read.
- Delivery: REST API, MCP server, webhooks; "Snowflake, Databricks, or S3"; datasets "in JSON, JSONL, Parquet".
- Price as published (2026-11-28), API plans by monthly credits: "Mini $49/month" (2,500 credits), "Starter
  $199/month" (12,000), "Pro $499/month" (35,000), "Growth $1,000/month" (150,000), "Premium $1,500/month"
  (1,000,000), "Scale $3,000/month" (4,000,000), "Elite $5,000/month" (10,000,000); yearly "10% off". "Job posting:
  One price, full data record - 1 credit"; a company record 20 credits in full, 10 for "Core". Datasets: "Starting
  from $1,000", "Monthly payments with a yearly contract", "The final price is determined by agreement duration,
  record count, and other factors."
- Free tier or trial: "7-day free trial that includes 2,000 credits ... no credit card is required".
- Who can buy: self-service for the API ("no sales call required"); datasets by contract.
- Terms on use: not established - the terms page read (https://coresignal.com/terms-and-conditions/, "Last updated:
  February 21, 2022") covers the website only; the data licence was not found in three requests.
- Pricing page: https://coresignal.com/pricing/
- Seen on 2026-11-28: pricing -> 200, 54 kB; https://coresignal.com/solutions/jobs-data-api/ -> 200, 40 kB; terms
  -> 200, 32 kB.

### JobsPikr - job data feeds and Job Search API
- Seller: JobsPikr ("From the makers of PromptCloud").
- Official or third party: third party's collection - "70K+ Global Data Sources"; a customer quotation on the page:
  "JobsPikr scrapes data from multiple job boards and company websites every day"; its sample-request form names
  Indeed, LinkedIn, Glassdoor, Monster, Reed, Eurojobs, "Career jet" and others as platforms.
- What it gives (the plan comparison's feature names): "Job Title", "Hiring Company Name", "Job Post Date", "Job
  URL", "Location", "Category", "Job Description" (also "HTML style format"), "Name of JobBoard", "Extracted
  Salary", "Contact Details", "Post Valid Through Date"; enriched: "Standardized Location", "Apply Button URL",
  "Skills Requirement", "Standardized Hiring Company Name", "Company Type", "Industry", "Seniority Requirement".
  Which plan carries which feature is shown by icons that a plain client does not get. "Historical data from
  2019". No employer website or identifier is named.
- EU countries, in the seller's words: "Structured job posting data feed from across the globe"; no country list
  on the page.
- Delivery: "Live XML Feeds", "Manual File Downloads" (CSV, JSON, XML), "Scheduled Export to Remote Storage" (S3,
  FTP), "Access to API".
- Price as published (2026-11-28; the figures are pictures on the page, two were fetched and read): Kick-off Plan,
  1000 credits ("jobs that can be downloaded in a month"): "$79 /pm billed monthly"; Starter Plan, 5000 credits:
  "$240 /pm billed monthly"; Growth Plan, 25000 credits: figure not read; yearly billing "Pay for 10 and get 12
  months" (figures not read); Enterprise "TALK TO US"; "Single Use Data Download ... REQUEST DETAILED PRICING".
- Free tier or trial: "7 Days Free Trial" on the three priced plans.
- Who can buy: self-service trial sign-up; the forms ask for a company name and industry.
- Terms on use: not read.
- Pricing page: https://www.jobspikr.com/jobspikr-data-pricing/ (`/pricing/` redirects to it)
- Seen on 2026-11-28: the page -> 301 then 200, 148 kB; two price images (`.../2023/07/1.png`,
  `.../JP-Data-Starter-Plan-Monthly.png`) -> 200 each. **Four requests to this host** - the redirect hop was not
  counted when the second image was fetched; one over the limit of three, all answered 200.

### Jobdata API (jobdataapi.com) - flat-rate API over applicant-tracking boards
- Seller: foorilla LLC (Zurich, Switzerland).
- Official or third party: third party's collection of employers' own boards - "We aggregate job listings from
  100+ different ATS and HR software providers"; "No sourcing of 3rd party job sites"; it "functions as an
  aggregator and provider of the data but does not assert ownership over it".
- What it gives (the home page's example answer): `company` (`name`, `logo`, `website_url`, `linkedin_url`),
  `title`, `location`, `types`, `regions`, `countries`, `cities`, `has_remote`, `published`, `description_md` ("All
  job descriptions in HTML and Markdown format"), `experience_level`, `language`, `salary_min` / `salary_max` /
  `salary_currency`, `application_url` ("Apply links go directly to ATS or career site"). From "access pro":
  expired-jobs information, company search, full-text search. Role taxonomy tags at "pro+".
- EU countries, in the seller's words: "Listings from over 84,000 companies globally"; "Structured geo data to
  filter jobs globally by geographical region, country or even down to state and city level"; "Tech & knowledge
  worker jobs". "55,686,283 Total Jobs in Database", "jobs published since January 2023". No EU list on the pages
  read.
- Delivery: REST API (JSON); weekly "CSV and Parquet dumps" on the top plan.
- Price as published (2026-11-28), "Subscribe monthly, cancel any time": "jobdata API access lite $345/mo -
  Monthly local pricing @ €295 / £255 / SFr275 (+VAT in CH)" (jobs of the past 90 days only); "access $495/mo"
  (€425); "access pro $765/mo" (€660); "access pro+ $985/mo" (€850); "access ultra $1750/mo" (€1510). "No credit
  system", "Unlimited monthly usage".
- Free tier or trial: none - "We DO NOT give discounts, hand out trial API keys"; instead "All our endpoints are
  public, so you can test them before subscribing" (topic 4: about 10 requests an hour without a key) and a "free
  sample dataset (5,000 recent jobs as CSV + SQLite demo)" (not downloaded).
- Who can buy: anyone with a card - "We accept all major credit cards. Payments are processed securely by Stripe";
  "We do not offer any refunds after subscribing and creating an API or download key".
- Terms on use (on the pricing page): "You agree not to use the data to create or operate a competing API
  service"; "No need to backlink to anther job site or mention publicly where the data came from."
- Pricing page: https://jobdataapi.com/accounts/pricing/
- Seen on 2026-11-28: home page -> 200, 18 kB; pricing page -> 200, 19 kB (with the docs page read for topic 4,
  three requests to this host today).

### Mantiks - "hiring signals", job API and job dataset
- Seller: LinkLight SASU, Marseille ("registered in the Marseille Trade and Companies Register under the number
  889 163 457"), under the name Mantiks.
- Official or third party: third party's collection from job boards - "Indeed job dataset", "LinkedIn job dataset",
  "Glassdoor job dataset", "Welcome To The Jungle job dataset".
- What it gives: "Data points: Job title, Job description, Company name, Location, Publication date, Salary,
  Seniority"; "20+ Data points on Jobs"; company information ("industry of number of employees", as printed) and
  contacts ("Emails, phones, and LinkedIn profiles" of decision-makers). Built for sales prospecting ("Turn hiring
  signals into sales opportunities"). No employer website or identifier is named on the pages read.
- EU countries, in the seller's words: "Get jobs dataset across all countries, refreshed daily"; "Worldwide".
- Delivery: web platform, exports, "API and webhooks" (Growth plan and above), dataset as "JSON Lines, CSV, Webhook
  or API".
- Price as published (2026-11-28; shown under "Best price with a 12-month commitment", with a banner "Black Friday
  · 40% off annual plans · Today only"): Starter "99 € excl. tax / month" (1 seat, 500 credits a month); Growth
  "190 € excl. tax / month" (1,000 credits; adds "API and webhooks"); Ultimate "350 € excl. tax / month" (1,500
  credits). "Annual commitment · 3-month Discovery available". Job & Contact Dataset: "Starting at $500 / month",
  "Pricing doesn't vary with volume".
- Free tier or trial: none stated; a sample of the dataset on request.
- Who can buy: professionals, by contract - "The Site and the Services are intended exclusively for professionals
  in the context of their activity"; acceptance "is evidenced by the signing of a contract provided by Linklight".
- Terms on use (https://mantiks.io/terms-of-use): "It is strictly forbidden to monetize, sell or license all or
  part of the access to the Services or the Site, as well as the information hosted and/or shared therein."
- Pricing page: https://mantiks.io/pricing ; dataset price on https://mantiks.io/job-postings-dataset
- Seen on 2026-11-28: three pages -> 200 (39 kB, 53 kB, 43 kB).

### JSearch (OpenWeb Ninja) - job search API over Google's job search
- Seller: OpenWeb Ninja (also sold on RapidAPI).
- Official or third party: third party reading a search engine - "Real-Time Job Postings and Salary Data from
  LinkedIn, Indeed, Glassdoor, ZipRecruiter, and All Public Job Sites via Google for Jobs".
- What it gives (the page's sample answer): `employer_website`, `job_publisher`, `job_apply_link`,
  `job_apply_is_direct`, a list of apply links with `publisher`, `job_description` (full text), `job_country`,
  salary fields; "job posting expirations, employer details".
- EU countries: not stated on the page. Google's job search covers ten EU states (topic 9).
- Delivery: REST API, one search per request.
- Price as published (2026-11-28, "Prices in USD"): "Free $0/mo - 200 Requests / Month - Hard limit"; "Pro $25/mo -
  10,000 Requests / Month + $0.003 per additional"; "Ultra $75/mo - 50,000 Requests / Month + $0.002 per
  additional"; "Mega $150/mo - 200,000 Requests / Month + $0.001 per additional"; "Pay As You Go ... $0.005 / use
  ... No monthly fee".
- Free tier or trial: the free plan above, "no credit card required".
- Who can buy: self-service ("Subscribe on the OpenWeb Ninja portal, or on RapidAPI. Cancel anytime.").
- Terms on use: not read.
- Pricing page: https://www.openwebninja.com/api/jsearch
- Seen on 2026-11-28: the page -> 200, 42 kB.

### SerpApi - Google Jobs API
- Seller: SerpApi.
- Official or third party: third party reading a search engine's result pages; "Google Jobs API" is one of the
  search APIs listed on its pricing page. Fields and countries were not read (one page only).
- Delivery: REST API, one search per request.
- Price as published (2026-11-28), "Month-to-month. Cancel anytime.": "Free $0 / month - 250 searches per month";
  "Starter $25 / month - 1,000 searches per month"; "Developer $75 / month - 5,000 searches per month";
  "Production $150 / month - 15,000 searches per month"; "Big Data $275 / month - 30,000 searches per month";
  "Enterprise - Contact sales for pricing".
- Free tier or trial: the free plan above.
- Who can buy: self-service ("Register", "Get started").
- Terms on use: not read.
- Pricing page: https://serpapi.com/pricing
- Seen on 2026-11-28: the page -> 200, 22 kB.

### PredictLeads - job openings per company ("who is hiring")
- Seller: PredictLeads.
- Official or third party: third party's collection. Company-level data: job openings, news events, technologies,
  website changes per company. Field list and country coverage were not read (one page only).
- What it gives: "Up to 1,000 latest job openings per company" for one credit; a search for companies "by job
  openings, news events, technologies and more" at one credit per company found.
- Delivery: API, MCP, webhooks, "Full Flat files".
- Price as published (2026-11-28): prepaid credits, "No subscription and no monthly minimum"; "Top up any amount
  from $10. A credit starts at $0.04 and gets cheaper with every tier, down to $0.0025": top-up "$10-$149 $0.04",
  "$150-$499 $0.03", "$500-$999 $0.01667", "$1,000-$1,999 $0.0125", "$2,000-$4,999 $0.00625", "$5,000-$9,999
  $0.003125", "$10,000+ $0.0025" a credit. "Credits stay valid for 12 months". Flat files: no price on the page.
- Free tier or trial: "A new account gets $20 in free credits".
- Who can buy: self-service sign-up; who may buy is not stated on the page.
- Terms on use: not read.
- Pricing page: https://predictleads.com/pricing
- Seen on 2026-11-28: the page -> 200, 32 kB.

### Bright Data - ready-made job datasets (LinkedIn, Indeed, Glassdoor)
- Seller: Bright Data.
- Official or third party: third party's collection from three job sites, none of which is the seller.
- What it gives: four datasets - "Linkedin job listings information" (21.7M records: "URL, Job posting id, Job
  title, Company name, Company id, Job location, Job summary, Job seniority level, and more"), "Indeed job
  listings information" (50.5M: "Jobid, Company name, Date posted parsed, Job title, Description text, Benefits,
  Qualifications, Job type, and more"), "Glassdoor job listings information" (2.7M), "LinkedIn profiles Jobs
  Listings" (55M); "direct application links".
- EU countries: not stated on the page.
- Delivery: files ("JSON, NDJSON, JSON Lines, CSV, Parquet") to "Snowflake, Amazon S3 bucket, Google Cloud, Azure,
  and SFTP"; one-time or refreshed.
- Price as published (2026-11-28): "Starts at - Up to $0.0025 per record"; "Min Order $250"; the site menu:
  Datasets "Starts from $250/100K rec". Refresh plans: "Biannual Save 25%", "Quarterly Save 50%", "Monthly Save
  80%". The price table by volume (100K to 20M records) is drawn by script and was not seen.
- Free tier or trial: "you can request sample data".
- Who can buy: not stated on the page (the datasets are tagged "Business"; "Contact sales").
- Terms on use: not read.
- Pricing page: https://brightdata.com/products/datasets/jobs
- Seen on 2026-11-28: the page -> 200, 54 kB.

### Apify - marketplace of ready-made collectors ("actors")
- Seller: Apify (platform); each actor is priced and maintained by its own developer ("Maintained by Community").
- Official or third party: third parties' collectors, run on the buyer's account against other sites. "Browse
  138,584 Actors". Two were opened as examples:
  - **Career Site Job Listing API** (developer Fantastic.jobs): "from $4.00 / 1,000 jobs" - see Fantastic.jobs above.
  - **EURES Jobs Scraper** (developer Bence Kadi): "$0.60 per 1,000 jobs on the base Apify plan (down to $0.48 on
    higher plans)"; reads the EURES portal's search back end ("through the portal's own open API (no login, no
    key, no browser)"), "Returns per job: title, employer, country, city, occupation, salary, posted date, URL";
    "Last updated: 24 November 2026". Its statement "Open data under CC BY 4.0" is the developer's; nothing ELA
    publishes says so (topic 1). The free route to the same data is topic 1.
- EU countries: by actor.
- Delivery: run on Apify; results as JSON, CSV, Excel, XML, or through Apify's API.
- Price as published (2026-11-28), platform plans: "Free $0 - $5 to spend in Apify Store or on your own Actors" ("No
  credit card required"); "Starter $19 / month + pay as you go"; "Scale $199 / month + pay as you go"; "Business
  $999 / month + pay as you go"; plus each actor's own price.
- Who can buy: anyone (self-service).
- Terms on use: not read (Apify's and each actor's).
- Pricing page: https://apify.com/pricing
- Seen on 2026-11-28: pricing -> 200, 66 kB; the two actor pages -> 200 (97 kB, 106 kB).

### Textkernel Market IQ (formerly Jobfeed) - price on request
- Seller: Textkernel. The lead "Jobfeed" was not found under that name: the labour-market price address redirects
  to the Market IQ page (that Market IQ is the renamed Jobfeed is from search-result text, third party).
- Official or third party: third party's collection - "over 3 billion current and historical job postings from more
  than 33 million websites"; "We crawl millions of websites across 15 key North American, European and APAC
  markets"; deduplicated; "We analyze each job using 50+ data points, including skills, professions, and
  industries"; it can "distinguish between direct employers and agencies".
- EU countries, in the seller's words: "across 15 countries"; "We cover all major European countries, and we're
  continuously expanding our coverage. If there's a specific country you're interested in, let us know." The 15 are
  not listed on the page.
- Delivery: "Market IQ Portal" (web, "2 years historical data", "Excel download - 500 jobs per download") and
  "Market IQ Data Feed / API" ("3+ years historical data", "Data Feed with public jobs").
- Price as published (2026-11-28): none - both plans end in "Contact us". **On request.**
- Free tier or trial: none stated ("Schedule a Demo").
- Who can buy: by contract; the page addresses staffing agencies, job boards, investors, governments, employers.
- Terms on use: not read.
- Product page: https://www.textkernel.com/products-solutions/labour-market-insights/market-iq/
- Seen on 2026-11-28: `.../labour-market-insights/pricing` -> 301 -> 301 -> 200, 45 kB (three requests).

### Lightcast - Global Job Postings API and data shares - price on request
- Seller: Lightcast.
- Official or third party: third party's collection (job postings classified with "our proprietary ...
  taxonomies"; the pages read do not name its sources).
- What it gives: "The Global Job Postings API provides access to Lightcast's comprehensive dataset of job postings
  from around the world. It allows you to retrieve, filter, sort, and rank postings based on multiple properties
  such as company, occupation, skills, geography, and more." Region-specific sets: "Global Postings", UK, Canada;
  a company-specific set. Whether full text and employer links are returned was not read.
- EU countries: not stated on the pages read (the European page speaks of "local, regional and national markets").
- Delivery: "Software, APIs and Data Shares"; API with an OAuth 2.0 token; "a maximum of 5 requests per second".
- Price as published (2026-11-28): none ("Speak with a Data Pro", "get in touch"). **On request.**
- Who can buy: by contract; addressed to "Educators", "Government", "HR Leaders".
- Product pages: https://lightcast.io/our-data/api/menu ; https://lightcast.io/euro ;
  https://docs.lightcast.io/lightcast-api/reference/overview-global-job-postings
- Seen on 2026-11-28: the three pages -> 200 (39 kB, 44 kB, 148 kB).

### index Salesdriver (formerly index Advertsdata) - price on request
- Seller: index Internet und Mediaforschung GmbH ("part of the index Group", "headquarters in Berlin"). Not among
  the leads given; found through Mantiks' comparison link.
- Official or third party: third party's collection - "Every day, we collect job postings from job portals,
  company websites, newspapers and magazines. With around 38 million job advertisements a year, we are the market
  leader in Europe."
- What it gives: adverts with full-text search, position, job locations, and per company: registered office,
  sector, "Number of employees", "Company turnover"; a web tool for sales to employers, with "API & Data delivery"
  in its menu.
- EU countries, in the seller's words: "We currently evaluate the following job markets for you: Germany, Austria,
  Switzerland, Denmark, Sweden, Norway, France, Belgium, the Netherlands, Luxembourg" - eight EU states.
- Price as published (2026-11-28): none - "every customer will only pay for what they really need. We would be very
  pleased to talk to you and to give you an individual quotation." **On request.**
- Free tier or trial: "you can get a non-binding and free trial" (a demo account after a training session).
- Who can buy: companies, by contract (HR service firms, publishers, job boards are named as the target groups).
- Product page: https://www.advertsdata.com/faq/
- Seen on 2026-11-28: the page -> 200, 44 kB.

### Leads that could not be opened or priced
- **LinkUp** (job listings taken from employers' own sites): `https://www.linkup.com/products/raw` -> **HTTP 403**,
  `cf-mitigated: challenge`; host dropped. Third party (Datarade's listing, from a search result): pricing "varies
  by use case, scope, client, and contract length".
- **Adzuna's paid tiers**, **Careerjet Jobs Data API**, **Jooble**, **Talent.com**: see topic 13.

## 12. Paid company data that helps find employers

Same pass, same method as topic 11. Nine products, those with a published price first. What official registers
usually lack (website, e-mail, number of employees, industry, hiring signals) is carried, as far as the pages read
say, by Coresignal, TheirStack, People Data Labs, The Companies API and Dealroom; OpenCorporates and North Data are
register data made uniform across countries. Three job-data products of topic 11 also return the employer's website
or domain with every advert (TheirStack `company.domain`, Techmap `company.url`, Fantastic.jobs `domain_derived`),
and PredictLeads sells job openings per company - for finding employers those may serve better than a company list.

### OpenCorporates - API and bulk data of company registers
- Seller: OpenCorporates.
- Official or third party: third party's collection of official registers ("the world's largest open legal-entity
  database"); not a register's own product.
- What it gives: "structured data on the OpenCorporates dataset", "results as JSON or XML"; bulk data by
  jurisdiction over SFTP. The pricing page names no website, e-mail or employee fields. Which EU registers are
  held was not read.
- Price as published (2026-11-28), "Commercial pricing", "API only": Essentials "£2,250/year - £225 per month - Up
  to 500 API calls/mth - Up to 200 API calls/day"; Starter "£6,600/year - £660 per month - Up to 2,500 API
  calls/mth"; Basic "£12,000/year - £1,200 per month - Up to 5,000 API calls/mth"; Enterprise ("Bulk delivery,
  bespoke API"): "Contact us". Each plan: "Internal & external use".
- What stays free: "We support investigative journalists, NGOs, universities and anti-crime-and-corruption research
  groups around the world by providing free at-scale access to our data" (on application). Whether a keyless or
  free API tier and the free website search remain for everyone else was not read.
- Who can buy: anyone ("Buy now" on the three priced plans).
- Pricing page: https://opencorporates.com/pricing/
- Seen on 2026-11-28: the page -> 200, 149 kB.

### North Data - Premium Services, Data API, quarterly exports
- Seller: North Data GmbH (Hamburg) - seller name from a search-result title, the rest from its pages.
- Official or third party: third party's collection: "Company information from national registers is enhanced and
  extended with additional data from official national and international sources".
- What it gives: company base data, history, "Segment codes" (industry), insolvencies, legal representatives,
  financial indicators, publications; a CSV export "includes company and register details, addresses, contact
  information, industry data, up to five legal representatives with their roles, and financial and other
  performance indicators". Whether "contact information" means a website or e-mail address was not read.
- EU countries, in the seller's words: "more than 100 million companies across 27 countries in and around Europe:
  United Kingdom, Austria, Belgium, Croatia, Cyprus, Czech Republic, Denmark, Estonia, Finland, France, Germany,
  Greece, Ireland, Israel, Lithuania, Luxembourg, Malta, Netherlands, Norway, Poland, Portugal, Romania, Slovakia,
  Spain, Sweden, Switzerland, Ukraine" - 22 EU states; Bulgaria, Hungary, Italy, Latvia and Slovenia are not listed.
- Price as published (2026-11-28, "All prices excl. VAT"):
  - Premium Services (web search, watch lists, CSV export): Basic "€49 per month excluding VAT" or "€490 per year"
    (1 user, 100 watchlist entries, 10 CSV exports per day, 500 results per export); Plus "€1,250" a year; Pro
    "€2,250"; Max "€3,950"; Enterprise "Custom".
  - Data API: monthly fee "€500.00" (M: company base), "€750.00" (L: + persons), "€1,000.00" (XL: + financials),
    "€1,500.00" (XXL: + ownership); "The monthly basic fee covers the first 5,000 requests", then "€0.10", "€0.07",
    "€0.05" a request by volume; "Minimum contract duration of 12 months". "Start-Up Package: Data + Widget API
    complete €500 per month (excl. VAT), limited to 1,000 requests per month ... only available to start-ups."
  - Quarterly Export Subscription: M "€2,250.00 per quarter and country", L "€3,750.00", XL "€4,950.00".
- Free tier or trial: the site's company pages are public (they appear in search-result listings; none was
  opened); what they withhold from non-subscribers was not established ("Enjoy Ad-Free Research" is listed as a
  Premium feature).
  "Free of charge Investigative Accounts for journalists"; test data "one selected city per country".
- Who can buy: Premium by self-service ("Select plan"); invoice or more users "please contact us"; Data API by
  12-month contract.
- Pricing pages: https://www.northdata.com/_premium ; https://www.northdata.com/_data
- Seen on 2026-11-28: both pages -> 200 (29 kB, 22 kB).

### Coresignal - Company API and companies dataset
- Seller, method, free trial and terms: as in topic 11.
- What it gives: "Companies dataset - 70M+ records from all over the world"; firmographic, technographic and
  funding data are named in the site menu. Fields were not read.
- Price as published (2026-11-28): the credit plans of topic 11 ("Mini $49/month" for 2,500 credits ...); "Company
  record: Full data record 20 credits; Core 10 credits; First bundle +4 credits". Dataset "Starting from $1,000".
- Who can buy: self-service (API); datasets by yearly contract.
- Pricing page: https://coresignal.com/pricing/

### TheirStack - company search by hiring and technology
- Seller, method, free plan and terms: as in topic 11.
- What it gives: companies found by what they advertise ("Search, reveal and export companies and jobs"), with
  `company.domain`, `company.linkedin_url`, `company.employee_count`, `company.industry_id`, `company.iso2`,
  number of jobs in the last 30 days.
- Price as published (2026-11-28): the credit plans of topic 11 ("1,500 credits - $19 per month" ...); "Finding a
  company in a search costs 3"; "A job costs 1, and the company behind it comes free with the job".
- Pricing page: https://theirstack.com/en/pricing

### People Data Labs - company data API
- Seller: People Data Labs.
- Official or third party: third party's collection. Fields and EU coverage were not read (pricing pages only);
  its menu also lists "Job Posting Data" (not opened).
- Price as published (2026-11-28), Company Data: Free "$0/mo - Always free - Up to 100 monthly records"; Pro
  "$100/mo - Starts at 1,000 monthly records - Access to premium fields"; Enterprise "Custom pricing" ("API or Data
  License feeds"). The comparison table lower on the same page reads "Starting at 350 records / mo" and "Starting
  at $98 / mo" - the page contradicts itself. "Save 20% ... with annual commitments."
- Free tier: as above; "Free plan: emails, phone, & address data is obfuscated."
- Who can buy: self-service ("Get API credits").
- Pricing page: https://www.peopledatalabs.com/pricing/company
- Seen on 2026-11-28: `/pricing` -> 308 -> `/pricing/person` 200; `/pricing/company` -> 200, 14 kB (three requests).

### The Companies API - company enrichment by domain
- Seller: The Companies API.
- Official or third party: third party's collection from the open web ("all data on The Companies API is public
  ... and visible on the Internet by anyone"). Fields and EU coverage were not read.
- Price as published (2026-11-28), "Billed every month": Startup "$95 / month - 50000 credits per month - 2.5$ for
  1,000 additional credits"; Scaleup "$295 / month - 250000 credits per month"; Enterprise "$595 / month - 500000
  credits per month"; "Access all 50M companies"; paying annually "Two months free".
- Terms on use (the page's own answer): "You can utilize our data for any purpose you choose."
- Who can buy: self-service ("Choose Startup").
- Pricing page: https://www.thecompaniesapi.com/pricing
- Seen on 2026-11-28: the page -> 200, 77 kB.

### Dealroom - startup and investor database
- Seller: Dealroom.co.
- Official or third party: third party's database of companies, investors and funding rounds. Fields and EU
  coverage were not read.
- Price as published (2026-11-28, "Prices in EUR", shown for 10 seats): Premium "€250 per seat / month - 10 seats ·
  €30,000 / year, billed annually" (10,000 export credits per seat); Premium Plus "€325 per seat / month - 10
  seats · €39,000 / year" (adds "3,000 business email credits"); Enterprise "Custom". "Minimum 3 seats. The
  per-seat rate drops as your team grows" (the 3-seat rate was not shown to a plain client). API: "an add-on to
  any plan, priced on the volume of calls" - on request.
- Free tier or trial: "A 3-day free trial with full Premium access, 50 export credits ... No credit card required."
- Who can buy: teams of three seats or more, billed annually "by card, bank transfer or invoice".
- Pricing page: https://dealroom.co/pricing/
- Seen on 2026-11-28: the page -> 308 then 200, 13 kB.

### Creditsafe Connect API - price on request
- Seller: Creditsafe.
- Official or third party: third party's collection - "company information and financial data collected from
  official registries globally then enhanced with a trusted company credit score"; "Over 430 million global
  company records". A credit-risk product; no website, e-mail or hiring fields are named on the page.
- Price as published (2026-11-28): none ("Contact Us"). **On request.** "Get completely free access to the
  Creditsafe API for testing and development" (a free key; limits not stated).
- Who can buy: companies, by contract.
- Product page: https://www.creditsafe.com/gb/en/enterprise/integrations/company-data-api.html
- Seen on 2026-11-28: the page -> 200, 13 kB.

### Dun & Bradstreet - D&B Hoovers - price on request
- Seller: Dun & Bradstreet.
- Official or third party: third party's database - "company intelligence, contact data, news, trigger events, and
  buying signals" for sales teams. Coverage was not read.
- Price as published (2026-11-28): none ("Request a Free Trial", "Contact Us"). **On request.**
- Who can buy: companies, by contract.
- Product page: https://www.dnb.com/en-us/products/dnb-hoovers.html
- Seen on 2026-11-28: `.../products/marketing-sales/dnb-hoovers.html` -> 301 -> 200, 27 kB.

### Leads that could not be opened or priced
- **Crunchbase**: `about.crunchbase.com/buy/select-product/` -> 301 -> 301 -> `www.crunchbase.com/buy/select-product`
  200, 16 kB: a page titled "Product Pricing" whose prices are drawn by script (a plain client gets only "Start
  Free Trial", "Talk With Sales"). Its support article -> **HTTP 403**, `cf-mitigated: challenge`. Third party
  (search-result text of Crunchbase's own page): Pro "$49 per month billed annually or $99 per month billed
  monthly"; the API under "customized plans". Not confirmed.
- **Kompass**: `gb.kompass.com/contactus/b2bprospectingsolutions/` -> **HTTP 403**, `x-datadome: protected`; host
  dropped.
- **Apollo.io** (not a lead; tried as a tenth): pricing page -> 200, 82 kB, plan prices drawn by script; not listed.

## 13. Paid tiers of sources already in this file

One line per source of topics 1-10 that sells something. "Opened in this pass" means the page was requested again
on 28 November 2026 for this topic; "first pass" means the statement is the one topics 1-10 recorded today and the
host was not asked again (its three requests were used, or it had refused).

- **Jobicy** (topic 6) - "Optional Commercial Jobs API: direct application links": with a key, `url` carries "the
  original ATS application URL when one is available"; "A wallet is required: each job with an available direct
  application URL costs $0.01 once per API key. Repeated requests for the same job and key are free." The public
  API stays free. Opened in this pass: https://jobicy.com/jobs-rss-feed -> 200, 88 kB (the one request to this host).
- **Remotive** (topic 6) - "We offer a private, paid-for API, please email us at hello(at)remotive(dot)com for more
  information": price on request (masi's note of 2026-11-10 says "from $5k/month"; that figure is not on the page
  today). The free API is "delayed by 24 hours". Opened in this pass: https://remotive.com/remote-jobs/api -> 200,
  8 kB (the one request to this host).
- **Arbeitnow** (topic 4) - commercial use and a private endpoint, price by proposal: "For commercial use of the
  API, please get in touch and propose a monthly fee in €"; "I offer a custom, private, tailored API endpoint for
  you for a monthly fee." No figure published. Opened in this pass:
  https://www.arbeitnow.com/blog/job-board-api -> 200, 10 kB (the one request to this host).
- **JobData API** (topic 4) - everything beyond about 10 keyless requests an hour is paid: "$345/mo" to "$1750/mo"
  (topic 11). Opened in this pass.
- **Adzuna API** (topic 4) - first pass: "Paid plans are available for personal and academic use at higher
  volumes"; "The plans available to you, and their limits, are shown in your account"; any other use "requires our
  written agreement". **Price not published** on the pages the first pass read; no pricing page was opened in this
  pass. Third party (a competitor's comparison page, from a search result): higher volumes "sales-led and not
  publicly priced".
- **Careerjet** (topic 4) - first pass: a paid "Jobs Data API" ("Commercial, high-volume access to our jobs database
  for data-driven applications", with full descriptions), https://www.careerjet.com/recruiter/jobs-data-api. The
  first pass did not record a price and the page was not opened again. Third party (an API directory, from a
  search result, dated 2026-05-28): tiered prices by query volume - not confirmed, not repeated here.
- **Jooble** (topic 4) - first pass: free plan "100 requests per day per key for a specific country", more on
  request; `jooble.org` had answered 403. No published fee found.
- **Talent.com** (topic 4) - first pass: the publisher programme costs the publisher nothing (it is paid per
  click); no data product for sale was found on the page read. Not opened again.
- **Himalayas, Remote OK, Working Nomads, Hacker News** (topic 6) - no paid data tier is stated on the pages the
  first pass read. **We Work Remotely**, **The Muse**: not known (403 to the first pass).
- **Applicant-tracking vendors** (topic 5) - what they sell is recruiting software to employers, which is not job
  data; reading an employer's board is free. No paid reading tier was looked for.
- **EURES, Eurostat, ESCO, EURAXESS, EU Careers, Web Data Commons, Indeed Hiring Lab** (topics 1, 3, 7, 8) - free;
  nothing sold. Third parties sell collectors over EURES (Apify, topic 11) and over Google's job search (JSearch,
  SerpApi, topic 11).

## Coverage by country

Columns are the cross-border sources that do not cover every state alike. "yes / no" as the source itself lists
countries; "n.s." = not stated by the source or not confirmed today.

- EURES: vacancies with a workplace in the country on the EURES portal, 28 November 2026 (all 27 states feed it).
- Adzuna: country has an Adzuna API endpoint (third-party lists of Adzuna's 19 countries).
- Google jobs: country is in Google's list of regions where the job search experience is available.
- Indeed index: country has a folder in Indeed Hiring Lab's open Job Postings Index.
- data.europa.eu: datasets matching the English phrase "job vacancies" on the EU portal, by publishing country.
- WIH 2021: job portals found by the 2021 landscaping, private + public (Table 8).
- Jooble API and Careerjet API: per-country availability was not confirmed for any state (n.s. throughout), so
  they have no column. Arbeitnow: Germany (and the UK) only in practice. Eurostat JVS, ESCO, EURAXESS, EU Careers,
  the ATS vendors and the remote-job feeds are not tied to a country.

| Country | EURES vacancies | Adzuna API | Google jobs | Indeed index | data.europa.eu | WIH 2021 portals |
|---|---|---|---|---|---|---|
| AT | 57,261 | yes | yes | no | 0 | 13 + 1 |
| BE | 237,924 | yes | yes | no | 2 | 60 + 4 |
| BG | 10,685 | no | no | no | 1 | 29 + 1 |
| CY | 3,713 | no | no | no | 0 | 8 + 1 |
| CZ | 41,094 | no | no | no | 2 | 27 + 1 |
| DE | 660,831 | yes | yes | yes | 0 | 67 + 1 |
| DK | 1,465 | no | yes | no | 6 | 17 + 2 |
| EE | 2,107 | no | no | no | 1 | 15 + 1 |
| ES | 26,927 | yes | yes | yes | 5 | 39 + 8 |
| FI | 14,528 | no | no | no | 1 | 24 + 1 |
| FR | 427,029 | yes | yes | yes | 13 | 47 + 4 |
| GR | 208 | no | yes | no | 0 | 25 + 3 |
| HR | 6,345 | no | no | no | 2 | 15 + 1 |
| HU | 1,154 | no | no | no | 0 | 52 + 3 |
| IE | 999 | no | no | yes | 2 | 34 + 2 |
| IT | 4,266 | yes | yes | yes | 1 | 34 + 1 |
| LT | 6 | no | no | no | 0 | 27 + 2 |
| LU | 3,223 | no | no | no | 3 | 24 + 4 |
| LV | 3,748 | no | no | no | 0 | 27 + 1 |
| MT | 5,331 | no | no | no | 0 | 12 + 1 |
| NL | 285,437 | yes | yes | yes | 4 | 57 + 4 |
| PL | 15,122 | yes | no | no | 0 | 37 + 2 |
| PT | 934 | no | yes | no | 4 | 27 + 2 |
| RO | 4,524 | no | no | no | 0 | 39 + 2 |
| SE | 44,823 | no | no | no | 1 | 34 + 1 |
| SI | 3,085 | no | no | no | 3 | 20 + 2 |
| SK | 11,797 | no | no | no | 4 | 23 + 1 |

A "0" under data.europa.eu means no dataset under that English phrase, not that the country publishes none.

## Paid products

One row per product of topics 11-13 whose own page was opened in the paid pass of 28 November 2026. Prices are the
page's own words and units; nothing is converted or rounded. Products whose page could not be opened or whose price
could not be read have no row: they are under "Gaps".

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| TheirStack job postings API, app, webhooks - THEIRSTACK SL | third party's collection of adverts from career sites, ATSs and job boards, "195 countries"; title, employer, employer domain, full text, original URL, dates; company search | "1,500 credits - $19 per month", "5,000 credits - $45 per month", "10,000 credits - $69 per month" ... "5,000,000 credits - $5,500 per month"; 1 credit a job, 3 a company; "The Free plan includes 350 credits per month" (2026-11-28) | self-service; terms define the user as "the legal entity that subscribes" | https://theirstack.com/en/pricing |
| TheirStack datasets - THEIRSTACK SL | whole jobs archive ("278M records + 472k new per day") as files, history or updates | on request ("Talk to sales") (2026-11-28) | by contract | https://theirstack.com/en/pricing |
| Techmap Jobs API and RSS API - Techmap GmbH (via RapidAPI, AWS Data Exchange) | third party's collection from "270+ sources", all 27 EU states, last 3 months; title, employer, employer website, full text, source URL, skills, dates | "$1 per 1000 job postings"; "The Pro plan costs $29/month for 3,000 requests (30,000 job postings)"; on AWS "$0.010 per successful request (10 job postings per search request ...)"; free: "100 requests = 1,000 job postings per month" (2026-11-28) | anyone with a RapidAPI or AWS account | https://jobdatafeeds.com/pricing |
| Techmap data feeds - Techmap GmbH (via AWS Data Exchange) | the same adverts as daily files per country, last 3 months | "$9 - $699* per country & month"; "EU: $2,499/mo"; "DACH (DE, AT, CH): $799/mo"; "Global (all countries): $4,999/mo"; "3mo: -8% · 12mo: -17%"; free feed for Luxembourg (2026-11-28) | anyone with an AWS account | https://jobdatafeeds.com/pricing |
| Techmap historic datasets - Techmap GmbH (via AWS Data Exchange) | past adverts per country "from January 2020 onwards" | "$49 - $5,999* per country, one-time" ("e.g. Germany ... $4,999 ... France ... $1,999"); free dataset for Luxembourg (2026-11-28) | anyone with an AWS account | https://jobdatafeeds.com/pricing |
| Fantastic.jobs job posting API - Fantastic.jobs | third party's collection of employers' own boards ("275k+ career sites across 60 ATS platforms") plus LinkedIn, Wellfound, Y Combinator; title, employer, employer domain, full text, job URL, skills; 6-month backfill | "Free for 14 days" (500 jobs); "$45 /month" (5,000 jobs a month); "$95 /month" (20,000); "$175 /month" (50,000); "$250 /month" (100,000) ... "$2,800 /month" (2,000,000); "Prices exclude tax" (2026-11-28) | self-service | https://fantastic.jobs/api |
| Career Site Job Listing API (Apify actor) - Fantastic.jobs on Apify | the same ATS adverts, run on Apify, up to 5,000 jobs a run | "from $4.00 / 1,000 jobs"; companion actor for expired jobs "$20 per month" (2026-11-28) | anyone with an Apify account | https://apify.com/fantastic-jobs/career-site-job-listing-api |
| Coresignal Jobs API and Company API - Coresignal | third party's collection ("company websites, professional networks, ATS platforms, and major jobs data aggregators"), "195+ countries"; jobs since August 2020; company records | "Mini $49/month" (2,500 credits), "Starter $199/month" (12,000), "Pro $499/month" (35,000), "Growth $1,000/month" (150,000) ... "Elite $5,000/month"; a job posting 1 credit, a full company record 20; "7-day free trial that includes 2,000 credits" (2026-11-28) | self-service | https://coresignal.com/pricing/ |
| Coresignal datasets - Coresignal | job postings, companies, employees as bulk files | "Starting from $1,000", "Monthly payments with a yearly contract" (2026-11-28) | by contract | https://coresignal.com/pricing/ |
| JobsPikr job data feeds and Job Search API - JobsPikr | third party's collection ("70K+ Global Data Sources"); title, employer, text, job URL, dates; skills and apply URL as enriched fields; history from 2019 | Kick-off Plan (1000 credits): "$79 /pm billed monthly"; Starter Plan (5000 credits): "$240 /pm billed monthly"; Growth Plan (25000 credits): not read; Enterprise: on request; "7 Days Free Trial" (2026-11-28) | self-service trial; forms ask for a company | https://www.jobspikr.com/jobspikr-data-pricing/ |
| Jobdata API - foorilla LLC | third party's collection of "100+ ATS platforms and over 84,000 companies"; title, employer, employer website, full text, direct apply link, dates; jobs since January 2023 | "access lite $345/mo" (€295), "access $495/mo" (€425), "access pro $765/mo" (€660), "access pro+ $985/mo" (€850), "access ultra $1750/mo" (€1510); unlimited usage; no trial keys (2026-11-28) | anyone with a card (Stripe) | https://jobdataapi.com/accounts/pricing/ |
| Mantiks platform - LinkLight SASU | third party's collection from job boards (Indeed, LinkedIn, Glassdoor, Welcome To The Jungle); hiring companies with contacts, for sales prospecting | Starter "99 € excl. tax / month" (500 credits a month), Growth "190 € excl. tax / month" (API and webhooks), Ultimate "350 € excl. tax / month"; "Annual commitment · 3-month Discovery available" (2026-11-28) | professionals only, by contract | https://mantiks.io/pricing |
| Mantiks Job & Contact Dataset - LinkLight SASU | job dataset "across all countries, refreshed daily", with contacts | "Starting at $500 / month" (2026-11-28) | professionals only, by contract | https://mantiks.io/job-postings-dataset |
| JSearch - OpenWeb Ninja | third party reading Google's job search; employer website, apply links, full text | "Free $0/mo" (200 requests a month); "Pro $25/mo" (10,000 requests, "+ $0.003 per additional"); "Ultra $75/mo" (50,000); "Mega $150/mo" (200,000); "Pay As You Go ... $0.005 / use" (2026-11-28) | self-service | https://www.openwebninja.com/api/jsearch |
| SerpApi (Google Jobs API) - SerpApi | third party reading Google's job search result pages | "Free $0 / month" (250 searches); "Starter $25 / month" (1,000 searches); "Developer $75 / month" (5,000); "Production $150 / month" (15,000); "Big Data $275 / month" (30,000) (2026-11-28) | self-service | https://serpapi.com/pricing |
| PredictLeads - PredictLeads | job openings and other signals per company ("Up to 1,000 latest job openings per company" a credit) | prepaid credits: "Top up any amount from $10. A credit starts at $0.04 and gets cheaper with every tier, down to $0.0025"; "$20 in free credits" (2026-11-28) | self-service | https://predictleads.com/pricing |
| Bright Data jobs datasets - Bright Data | third party's collection from LinkedIn, Indeed and Glassdoor as files | "Up to $0.0025 per record", "Min Order $250" (2026-11-28) | not stated | https://brightdata.com/products/datasets/jobs |
| Apify platform - Apify | marketplace where third parties' collectors run on the buyer's account | "Free $0" with "$5 to spend"; "Starter $19 / month + pay as you go"; "Scale $199 / month + pay as you go"; "Business $999 / month + pay as you go"; plus each actor's price (2026-11-28) | anyone | https://apify.com/pricing |
| EURES Jobs Scraper (Apify actor) - Bence Kadi on Apify | third party's collector over the EURES portal's search back end, 27 EU states + 4 | "$0.60 per 1,000 jobs on the base Apify plan (down to $0.48 on higher plans)" (2026-11-28) | anyone with an Apify account | https://apify.com/kadi_bence/eures-jobs-scraper |
| Textkernel Market IQ (formerly Jobfeed) - Textkernel | third party's collection, "15 countries", "all major European countries"; portal, data feed, API; 3+ years of history | on request ("Contact us") (2026-11-28) | by contract | https://www.textkernel.com/products-solutions/labour-market-insights/market-iq/ |
| Lightcast Global Job Postings API and data shares - Lightcast | third party's collection of job postings "from around the world", classified by occupation and skills | on request (2026-11-28) | by contract | https://lightcast.io/our-data/api/menu |
| index Salesdriver (formerly index Advertsdata) - index Internet und Mediaforschung GmbH | third party's collection from job portals, company websites, newspapers; DE, AT, CH, DK, SE, NO, FR, BE, NL, LU | on request ("an individual quotation") (2026-11-28) | companies, by contract | https://www.advertsdata.com/faq/ |
| OpenCorporates API - OpenCorporates | third party's collection of company registers; legal-entity records | Essentials "£2,250/year" ("£225 per month", "Up to 500 API calls/mth"); Starter "£6,600/year"; Basic "£12,000/year"; Enterprise and bulk: on request; free "at-scale access" for journalists, NGOs, universities on application (2026-11-28) | anyone | https://opencorporates.com/pricing/ |
| North Data Premium Services - North Data | register-based company data for 22 EU states; search, watch lists, CSV export | Basic "€49 per month excluding VAT" or "€490" a year; Plus "€1,250"; Pro "€2,250"; Max "€3,950" a year; Enterprise "Custom" (2026-11-28) | self-service | https://www.northdata.com/_premium |
| North Data Data API - North Data | the same data by API (JSON, XML) | "€500.00" to "€1,500.00" a month by level, 5,000 requests included, then "€0.10" to "€0.05" a request; "Minimum contract duration of 12 months"; start-ups: "€500 per month (excl. VAT), limited to 1,000 requests per month" (2026-11-28) | by 12-month contract | https://www.northdata.com/_data |
| North Data Quarterly Export Subscription - North Data | the whole database of a country every three months | "€2,250.00 per quarter and country" (M); "€3,750.00" (L); "€4,950.00" (XL) (2026-11-28) | by contract | https://www.northdata.com/_data |
| People Data Labs company data - People Data Labs | third party's company records by API | Free "$0/mo - Up to 100 monthly records"; Pro "$100/mo - Starts at 1,000 monthly records" (the same page also says "Starting at $98 / mo"); Enterprise "Custom pricing" (2026-11-28) | self-service | https://www.peopledatalabs.com/pricing/company |
| The Companies API - The Companies API | third party's company enrichment, "50M companies" | Startup "$95 / month" (50000 credits); Scaleup "$295 / month" (250000); Enterprise "$595 / month" (500000) (2026-11-28) | self-service | https://www.thecompaniesapi.com/pricing |
| Dealroom - Dealroom.co | third party's database of startups, investors, funding rounds | Premium "€250 per seat / month" and Premium Plus "€325 per seat / month" at 10 seats, "billed annually"; "Minimum 3 seats"; API add-on: on request (2026-11-28) | teams of 3 seats or more | https://dealroom.co/pricing/ |
| Creditsafe Connect API - Creditsafe | third party's register-based company and credit data, "Over 430 million global company records" | on request; free API key "for testing and development" (2026-11-28) | companies, by contract | https://www.creditsafe.com/gb/en/enterprise/integrations/company-data-api.html |
| D&B Hoovers - Dun & Bradstreet | third party's company and contact database for sales teams | on request ("Request a Free Trial") (2026-11-28) | companies, by contract | https://www.dnb.com/en-us/products/dnb-hoovers.html |
| Jobicy Commercial Jobs API - Jobicy | the free remote-jobs API plus the original ATS application link | "each job with an available direct application URL costs $0.01 once per API key" (2026-11-28) | self-service (wallet) | https://jobicy.com/jobs-rss-feed |
| Remotive private API - Remotive | a "private, paid-for API" for its remote jobs; what it adds to the free API is not described on the page | on request ("please email us") (2026-11-28) | not stated | https://remotive.com/remote-jobs/api |
| Arbeitnow commercial use and private endpoint - Arbeitnow | commercial use of the free job board API (Germany-centred); a "custom, private, tailored API endpoint" | on request ("propose a monthly fee in €") (2026-11-28) | not stated | https://www.arbeitnow.com/blog/job-board-api |

## Gaps

- **EURES per-country figures from the official dashboard** were not read (Qlik dashboards need a browser session);
  the counts here come from the facets of one answer of the search back end. The 34 `CONNECTION_POINT_ID` values
  were not mapped to countries. Whether the low counts for LT, EL, PT, IE, HU reflect a broken national channel, an
  opt-out practice or the day's state is not known. The EURES Extranet specifications were not accessible.
- **EURES reuse terms for vacancy data**: no page states a licence for the vacancies themselves or a policy on
  automated reading of the search back end; the reading given (not an open licence; members-only interfaces) rests
  on Decision (EU) 2017/1257 and the privacy statement. A written answer from ELA (eures@ela.europa.eu) would
  settle it; none was sought.
- **Digital Omnibus**: adoption status on 28 November 2026 and its effect on the high-value dataset list were not
  confirmed (only a June 2026 Council compromise text was found, third party).
- **EUR-Lex** answered `202` with `x-amzn-waf-action: challenge` to a plain client; legal texts were read from the
  Publications Office instead. Only original (unconsolidated) texts were read.
- **Cedefop** (`www.cedefop.europa.eu`) answered **403** to the fetch tool; Skills-OVATE's own page, its export
  functions, country list and copyright notice were not read (statements about it come from search-result text and
  from Eurostat's WIH page).
- **Jooble** (`jooble.org/api/about`) answered **403** to curl: its API terms and the list of country domains with
  an API were not read. **The Muse** (`themuse.com/developers/api/v2`) answered **403** to curl: nothing about it
  is confirmed from the publisher; third parties disagree on whether a key is needed and whether the API still exists.
- **We Work Remotely** answered **403** with a Cloudflare challenge to curl; its RSS page and feeds were not read
  today. masi's investigation of 2026-11-10 reached it with a browser-like User-Agent.
- **Adzuna**: the country list (8 EU states) and any free-tier call limit come from third parties; Adzuna's
  interactive docs and account pages were not read. **Careerjet**: supported locales not read. **Talent.com**: no
  public technical documentation or terms for the publisher feeds.
- **Jobicy endpoint**: today's documentation gives `/api/jobs`; masi's note of 11-10 gives `/api/v2/remote-jobs`.
  Not tested which one answers (no data request allowed).
- **ATS vendors**: no data endpoint was requested (masi hosts). Field lists for SmartRecruiters and Recruitee are
  partly from memory. Pinpoint, Breezy HR, HireHive and Manatal endpoints are third-party statements. No vendor
  states terms of reuse for postings; none was asked. Other EU-centred vendors (Softgarden, d.vinci, Join, Factorial,
  Traffit, Jobylon, ReachMee, Talentsoft/Cegid, SAP SuccessFactors, Oracle) were not examined.
- **Remote OK, Working Nomads, Remotive, Himalayas, HN**: volumes and place fields are masi's of 2026-11-10, not
  re-measured. `hn.algolia.com/api` returned a script-only page; Algolia's rate limit was not re-read.
- **EURAXESS**: no feed or API found on the search page; its own terms page and any partner import interface were
  not read. **Academic boards** (AcademicTransfer, Academic Positions, THE Unijobs, Nature Careers) not examined;
  `jobs.ac.uk/feeds` answered 404 to the fetch tool.
- **Open datasets**: Kaggle, Hugging Face and Zenodo were not searched one by one; the Eurostat competition
  datasets' availability and licence are unconfirmed; Common Crawl's own terms were not re-read.
- **Bing**: its job-posting programme was not researched (no direct requests allowed; no official page found by
  search). **Google**: any EU-specific change to the job search box in 2025-2026 is unconfirmed.
- **Paid data vendors** (TheirStack, Coresignal, Techmap, LinkUp, Lightcast, Fantastic.jobs, Careerjet Jobs Data
  API, JSearch) and the small new ATS aggregators in the public-apis list were named but not examined; some
  advertise free tiers.
- Statements marked "from memory" (Eurostat JVS release delays, ESCO concept counts, Common Crawl, public-apis'
  licence, SmartRecruiters' owner) were not re-checked today.

Added by the paid pass (topics 11-13, 28 November 2026). The "Paid data vendors" item above is superseded for
TheirStack, Coresignal, Techmap, Lightcast, Fantastic.jobs and JSearch, which were opened; what remains open:

- **LinkUp**: `www.linkup.com/products/raw` answered **403** with a Cloudflare challenge to curl; host dropped.
  Nothing about it is from the seller. No row in "Paid products".
- **Adzuna's paid plans**: no pricing page opened (`developer.adzuna.com` had its three requests for the day in
  topic 4). The first pass's reading - plans and limits "are shown in your account" - means no public price was
  seen; whether a public price list exists elsewhere is not known. No row.
- **Careerjet Jobs Data API**: the product page was opened by the first pass, which recorded no price; it was not
  opened again (`www.careerjet.com` had its three requests). Price not established. A third-party directory quotes
  figures; they were not taken over. No row.
- **Jooble**: `jooble.org` refused the first pass (403); nothing sold was found on the help-centre article it read.
  **The Muse**, **We Work Remotely**: refused the first pass; any paid tier is unknown.
- **Crunchbase**: its "Product Pricing" page is drawn by script (a plain client gets no figures) and its support
  site answered **403** (Cloudflare challenge). The Pro and API prices are unconfirmed; the figures in topic 12 are
  search-result text. No row. **Kompass**: **403** (`x-datadome: protected`); nothing read. No row.
  **Apollo.io**: plan prices drawn by script; not listed.
- **Prices seen only in part**: JobsPikr's figures are pictures - the Growth plan's and all yearly figures were not
  fetched (the host had already had four requests, one more than the limit). Bright Data's price table by volume and Dealroom's 3-seat and 5-seat rates are
  drawn by script. Techmap's per-country prices sit on its country pages (none opened; the range "$9 - $699" and
  three examples are from the pricing page). Mantiks' prices were read on a day with a "Black Friday · 40% off
  annual plans" banner; whether the listed figures already include it is not stated. People Data Labs' company
  page gives two different Pro entry prices ("$100/mo", "Starting at $98 / mo").
- **EU country coverage in the seller's words** was found only for Techmap (all 27, with monthly volumes), North
  Data (22 states), index Salesdriver (8 states) and Textkernel ("15 countries", not listed). TheirStack,
  Coresignal, Fantastic.jobs, Jobdata API, JobsPikr, Mantiks and Lightcast say "global" or give a country count;
  their per-country pages were not opened. Bright Data, SerpApi, JSearch, PredictLeads, People Data Labs, The
  Companies API, Dealroom and D&B Hoovers: not read.
- **Terms of use** were read for TheirStack, Mantiks and Jobdata API only, and for Techmap from its pricing FAQ.
  Coresignal's terms page covers its website, not the data. For the others nothing is known about what a buyer -
  in particular a private person rather than a company - may do with the data, or whether a private person may
  subscribe at all (TheirStack's terms define the user as a legal entity; Mantiks is for professionals only).
- **Field lists** were read for TheirStack, Techmap, Fantastic.jobs (its Apify actor) and Jobdata API (one example
  answer). For the rest the fields are the seller's marketing wording. No product was found that returns an
  employer's register number.
- **Not examined**: AWS Data Exchange and RapidAPI listings (Techmap's actual points of sale), Datarade, Oxylabs,
  Revelio Labs, Techsalerator, People Data Labs' job-posting data, Coresignal's data dictionary, other Apify actors
  (138,584 listed; only two opened), and the sellers' free samples (none downloaded).
- **Owner-sold data**: no EU-wide product sold by the owners of the adverts (a job board's or an employment
  service's own paid feed) was found or searched for country by country; that belongs to the country files.
