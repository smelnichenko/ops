# EU-wide (00) - check of the research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`), no `-L` (a redirect was
followed by hand only where it stayed with the same publisher and led to no login), every transfer capped
(`--max-filesize 2000000 -m 30`), one request at a time; `Accept` / `Content-Type` headers only where the
protocol needs them (the Publications Office's content negotiation, the one EURES request). Web search (run by
the search service, not from this address) only to find page addresses and to try to disprove negative claims;
nothing below rests on a search result unless it says so. No account, key, login, trial, quote request or
accepted terms. Every request made is in `evidence/request-logs/eu-wide-check.tsv` (one line per request,
redirect hops included); the saved bodies were deleted after reading.

Limits kept: three requests to a job-board, aggregator or vendor host; ten to an EU institution's host; ONE to
a host or vendor named in the production system's two files (`docs/sources.md`,
`docs/remote-sources-investigation.md`), to a documentation, pricing or terms page; no data endpoint of such a
host, no employer's board, no paid product's data endpoint, sample or demo. Hosts that refused the research
today were not requested at all: `jooble.org`, `www.themuse.com`, `weworkremotely.com`,
`www.cedefop.europa.eu`, `eur-lex.europa.eu`, `www.linkup.com`, `gb.kompass.com`, Crunchbase's support site.
What depends on them is UNVERIFIED (blocked). EURES: one request to the portal's search back end, for one
record; the per-country counts are as the first pass counted them and were not collected again.

Official vacancy statistics are of no use for the purpose; no request was spent on them, and their claims are
marked UNVERIFIED (not requested) without that being a finding against the research.

The research file has no section "Through the employers" as such; what that route needs at EU level is in its
topic 5 (applicant-tracking vendors) and topic 12 (paid company data), both checked below. Topics 1-10 carry no
verdict lines; the table "For a personal job search and applications" gives the verdict for every source.
Claim numbers are `<topic>.<n>`.

Topics checked so far: Topic 1 - EURES; Topic 2 - EU legal framework; Topic 3 - Official statistics.

## Corrections and unverified claims (apply these first)

**Topic 1 - EURES**

- UNVERIFIED (1.11): the 77,527 vacancies with the EURES flag, the per-country counts and the 34 connection
  points - not counted again (the limit set on this check: one request, one record). They stand as the first
  pass counted them; their arithmetic holds (the 32 cells add up to 1,914,727; DE, FR, NL and BE are 84.2 % of
  1,914,393).
- UNVERIFIED (1.14): the EURES portal statistics page and its eight dashboards - not requested (statistics, of
  no use for the purpose).
- Note on 1.4 (no correction): the one record seen today had `employer.legalID` and `employer.website` empty
  (null); the fields exist, but an advert does not always name the employer's number or website.

**Topic 2 - EU legal framework**

- UNVERIFIED (2.11): the numbers of the two implementing decisions on the ESCO lists and mapping (2018/1020,
  2018/1021) and (2.14) that Regulation (EU) 2019/1149 moved the European Coordination Office to ELA - neither
  text was read (EUR-Lex refused the research today and was not requested; no weight for the purpose).
- Gap of the research closed (2.15, no correction): the Digital Omnibus is NOT adopted. The European Parliament's
  legislative-train page, "Information updated as of 25/10/2026": draft report of the co-rapporteurs 22 June 2026,
  over 1,750 amendments, Council negotiating mandate adopted 21 October 2026. Directive (EU) 2019/1024 is in force.

**Topic 3 - Official statistics**

- CORRECTED (3.4): the access sentence on Eurostat's page reads "OJA data in the WIH is available to the European
  Statistical System (ESS) members, National Statistical Institutes and other national statistical authorities of
  the EU and EFTA Member-States." The research's "Access to OJA data in the WIH is open to ESS members ..." is the
  fetch tool's paraphrase, not the page's words. "research entities only" is not on the page.
- CORRECTED (3.5): the Web Intelligence Hub was "set up in 2020" (the page's words); 2021 is the year of the Web
  Intelligence Network and of the second landscaping, not "since 2021".
- UNVERIFIED (3.1, 3.2): Eurostat's job vacancy statistics and its online-job-advertisement tables - not
  requested (statistics, of no use for the purpose).
- UNVERIFIED (3.8), blocked: Cedefop's Skills-OVATE (32 countries, last four quarters, exports, copyright notice)
  - `www.cedefop.europa.eu` refused the research today (403) and was not requested.
- UNVERIFIED (3.12): ESCO's concept counts (about 3,000 occupations, 13,900 skills) and the release dates of v1.1
  and v1.2.0 - not on the pages read (the research gives them from memory).

## Claims

### Topic 1 - EURES

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1.1 | The portal is run by the European Labour Authority; response header `X-Owner-Dg: ELA` | CONFIRMED | https://eures.europa.eu/eures-legal-notice_en -> 200, text/html, 87 kB: "This site is managed by: European Labour Authority". The search back end's answer carried `X-Owner-Dg: ELA` and `X-Owner-Application-Name: EURES` | |
| 1.2 | No documented public API, no open-data dump, no RSS/XML feed on the publisher's pages | NOT DISPROVED | Legal notice, privacy page and https://eures.europa.eu/eures-services/help-and-support_en (200, 136 kB) searched for API, open data, feed, RSS, XML, web service, download, developer: 0 matches on the help page, none in the other two. data.europa.eu `q=EURES` (200, count 93,522 by fuzzy match; first 25 read): Romanian jobseeker statistics, one Italian test file "Job offers Eures - test #ODHB2019" (ODS, CC0), nothing published by ELA or the Commission. One web search: third-party scrapers (Apify) and an unofficial description of the back end on GitHub; no page of ELA's | |
| 1.3 | The web search's own back end, `POST https://europa.eu/eures/api/jv-searchengine/public/jv-search/search`, answers JSON without a key; it is not documented or offered as an API by ELA | CONFIRMED | One request (JSON body, `resultsPerPage` 1, no filters, no cookie, no key) -> 200, application/json, 30,656 bytes: `numberRecords`, `jvs` (one record), `facets`. No second request was made. "Not documented": see 1.2 | |
| 1.4 | One record holds `id`, `title`, `description` (HTML, full text), `creationDate`, `lastModificationDate`, `numberOfPosts`, `locationMap`, `euresFlag`, `jobCategoriesCodes` (ESCO occupation URIs), `positionScheduleCodes`, `positionOfferingCode`, `employer` (`name`, `legalID`, `website`, size, ownership, `sectorCodes`), `availableLanguages`, `translations`; no salary field | CONFIRMED | The record seen (a hairdresser post in Norway, Norwegian text, 2,403 characters of HTML): exactly those keys, plus `score` and `translationType`; `employer` keys `name`, `legalID`, `organisationSizeCode`, `organisationOwnershipTypeCode`, `website`, `sectorCodes`, `description`; `jobCategoriesCodes` held one ESCO occupation URI and one ISCO URI; `positionScheduleCodes` ["fulltime"], `positionOfferingCode` "directhire". No salary key. In this record `legalID` and `website` were null | |
| 1.5 | No registration or key for the web search or its back end; free | CONFIRMED | As 1.3: answered a client that sent no key and no cookie | |
| 1.6 | Site copyright notice: "Copyright © for the entire content of this website unless otherwise stated: European Labour Authority (ELA). Re-use is authorised, provided that ELA is acknowledged as the source of the material. For individual documents, the general principle of re-use outlined above may be subject to specific conditions as indicated in individual copyright notices contained therein." | CONFIRMED | https://eures.europa.eu/eures-legal-notice_en, section "Copyright notice": the same words. The page has no sentence on vacancies, databases, robots or automated access | |
| 1.7 | The vacancies are not ELA's: Decision (EU) 2017/1257 Art. 3(1)-(2) ("shall not affect the rights to the data held by the originators", "solely for search and matching purposes") | CONFIRMED | See 2.9 (the Decision's text, read today) | |
| 1.8 | Privacy statement: "User actions can also be logged for data protection and security auditing, to detect web crawlers (for example, number of pages viewed within a time period). In case of misuse/abuse of the information provided by the EURES portal, ELA may initiate an investigation"; the page holds the two privacy statements and no separate reuse clause | CONFIRMED | https://eures.europa.eu/data-protection-statements/data-protection-statement-and-specific-terms-and-conditions-use-eures-portal-services_en -> 200, 125 kB: the sentence stands twice (under "Jobseekers" and under "Employers"), and goes on "and with the support of the NCOs, adopt the appropriate technical and organisational measures to avoid any potential damage". Headings: two statements of ten sections each; no clause on reuse, copying or automated reading | |
| 1.9 | https://europa.eu/robots.txt: no rule names `/eures/`; `Crawl-delay: 10` for all agents | CONFIRMED | 200, text/plain, 4,930 bytes, last modified 2 May 2023: the string "eures" does not occur; "Crawl-delay: 10" stands in the `User-agent: *` group | |
| 1.10 | 1,914,393 vacancies on 28 November 2026 (`numberRecords`) | CONFIRMED | `numberRecords` 1,914,380 at 18:42 UTC (13 fewer than the first pass's reading earlier in the day) | |
| 1.11 | 77,527 with the EURES flag; the per-country table (AT 57,261 ... SK 11,797); the facet sums to 1,914,727; DE, FR, NL, BE hold 84 %; a `CONNECTION_POINT_ID` facet with 34 values | UNVERIFIED | Not counted again, by the limit set on this check. Seen: the answer has ten facets, among them `POSITION_LOCATION`, `EURES_FLAG` and `CONNECTION_POINT_ID`; their values were not read. The first pass's cells add up to 1,914,727 and the four countries to 84.2 % | As the first pass counted them |
| 1.12 | Update cycle: continuous | CONFIRMED | Sorted newest first, the record's `creationDate` was 1795886478817 = 2026-11-28 17:21:18 UTC, 81 minutes before the request; header `X-Generated-At: 2026-11-28T18:32:14.718Z` | |
| 1.13 | Third parties sell scrapers built on the back end (Apify); one claims "Open data under CC BY 4.0", another "personal / link-back use"; nothing ELA publishes backs either | CONFIRMED | See 11.31 for the actor page read today. ELA's legal notice licenses "the entire content of this website" with acknowledgement and names no CC licence; the web search listed eight EURES actors on apify.com | |
| 1.14 | EURES portal statistics: eight embedded dashboards, table download by button, no file URL or API | UNVERIFIED | Not requested: statistics, of no use for the purpose | |
| 1.15 | Single Market Scoreboard: labour market share = "job vacancies on the EURES portal as a proportion of all job vacancies in the participating countries"; indicator 4c "the number of job vacancies made available through the single coordinated channel to the EURES portal"; Eurostat `jvs_q_nace2` as denominator; data year 2024; figures only in charts | CONFIRMED | https://single-market-scoreboard.ec.europa.eu/node/270_en -> 200, 47.5 kB: all three wordings; "Sources: PMS data collection (2024) and Eurostat jvs_q_nace2"; no per-country figure in the text. The page itself states no licence (the Commission's notice: 3.9) | |

### Topic 2 - EU legal framework

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 2.1 | Annex I of Directive (EU) 2019/1024 lists six thematic categories: "1. Geospatial 2. Earth observation and environment 3. Meteorological 4. Statistics 5. Companies and company ownership 6. Mobility" | CONFIRMED | https://publications.europa.eu/resource/celex/32019L1024 (Accept: application/xhtml+xml, en) -> 303 -> `.../cellar/a6ef4c41-97eb-11e9-9369-01aa75ed71a1.0006.03/DOC_1` 200, 255 kB, OJ L 172/56 of 26.6.2019: "ANNEX I List of thematic categories of high-value datasets, as referred to in Article 13(1)" with exactly those six | |
| 2.2 | The word "vacancy" occurs neither in the Directive nor in Regulation (EU) 2023/138 | CONFIRMED | Both texts read today from the Publications Office and searched for "vacanc": 0 matches in the Directive (98,529 characters of text) and 0 in the Regulation (`.../cellar/a278a3e0-9864-11ed-b508-01aa75ed71a1.0006.03/DOC_1`, 200, 453,319 bytes, OJ L 19/43 of 20.1.2023). In the Directive "job" occurs only in recitals on job creation | |
| 2.3 | The Statistics category of 2023/138 includes "Employment", "Unemployment" and "Potential labour force" (Labour Force Survey, Regulation (EU) 2019/1700), not job vacancy statistics and not vacancy listings | CONFIRMED | Annex: "Employment (see Tables 15-16 below for variables in scope) Regulation (EU) 2019/1700 Commission Implementing Regulation (EU) 2019/2240", "Unemployment (see Table 17 ...)", "Potential labour force (see Table 18 ...)"; no vacancy wording anywhere (2.2) | |
| 2.4 | For the datasets it lists, 2023/138 requires an API, bulk download where indicated, and CC0 / CC BY 4.0 or an equivalent open licence; it applies from 9 June 2024 | CONFIRMED | "High-value datasets shall be made available for re-use under the conditions of the Creative Commons Public Domain Dedication (CC0) or, alternatively, the Creative Commons BY 4.0 licence, or any equivalent or less restrictive open licence, as set out in the Annex"; definitions of "application programming interface (API)" and "bulk download"; "It shall apply from 16 months after entry into force" (published 20.1.2023, so 9 June 2024). Company data: `evidence/regulation-2023-138-companies.md` | |
| 2.5 | Directive Art. 3(1): "Member States shall ensure that documents to which this Directive applies ... shall be re-usable for commercial or non-commercial purposes"; Art. 1(2)(c) excludes "documents for which third parties hold intellectual property rights" | CONFIRMED | Art. 3(1): "Subject to paragraph 2 of this Article, Member States shall ensure that documents to which this Directive applies in accordance with Article 1 shall be re-usable for commercial or non-commercial purposes in accordance with Chapters III and IV."; Art. 1(2): "(c) documents for which third parties hold intellectual property rights;". The research's conclusion that national law and each employment service's terms decide is its own reading, marked so | |
| 2.6 | Regulation (EU) 2016/589 Art. 17(1): "each Member State shall make available to the EURES portal: (a) all job vacancies made publicly available through PES as well as those provided by the EURES Members and, where relevant, the EURES Partners in accordance with Article 12(3)" | CONFIRMED | https://publications.europa.eu/resource/celex/32016R0589 -> 303 -> `.../cellar/a311abfd-0857-11e6-b713-01aa75ed71a1.0006.03/DOC_1` 200, 235,814 bytes, OJ L 107/1 of 22.4.2016: Article 17 "Organisation of the common IT platform", the same words. The duty is to the portal; Art. 12(3) is the reference it gives for Members and Partners (its own text was not printed) | |
| 2.7 | Exceptions: employers' opt-out "if the request is duly justified on the basis of the skills and competence requirements relating to the job"; states "may exclude" vacancies open only to citizens of a specific country, apprenticeships and traineeships, and "other job vacancies as part of a Member State's active labour market policies" | CONFIRMED | Art. 17(1) second subparagraph and Art. 17(2)(a)-(c), the same words | |
| 2.8 | Transfer "through a single coordinated channel" (Art. 9(2)(a), 18(4)); the National Coordination Office reports "discrepancies between the number of job vacancies notified and the total number of job vacancies at national level" (Art. 9(2)(c)) | CONFIRMED | Art. 18(4): "Member States shall ensure that the transfer of information on job vacancies, job applications and CVs referred to under Article 9(2)(a) is made through a single coordinated channel."; the Art. 9(2)(c) sentence as quoted | |
| 2.9 | Decision (EU) 2017/1257 Art. 2(4): the data is made available "not only by end-users directly on the EURES portal but also through application interfaces allowing the EURES Members and, where relevant, EURES Partners ..."; Art. 3(1): "indexed, stored and made available there solely for search and matching purposes ... Data that has been anonymised may be stored and released, also to third parties, for research and statistical purposes"; Art. 3(2): transmission "shall not affect the rights to the data held by the originators" | CONFIRMED | https://publications.europa.eu/resource/celex/32017D1257 -> 303 -> `.../cellar/5d223c26-66c3-11e7-b2f2-01aa75ed71a1.0006.03/DOC_1` 200, 59,043 bytes, OJ L 179/32 of 12.7.2017: all three passages word for word. Art. 3(3) adds that personal data "may only be released to EURES Members and Partners or to end users, who have registered on the EURES portal" | |
| 2.10 | Art. 19 of the Regulation obliges states to map national occupation and skill classifications to the European classification | CONFIRMED | Art. 19(3): "each Member State shall ... establish an initial inventory to map its national, regional and sectoral classifications to and from that list" | |
| 2.11 | The lists and the mapping were adopted as Implementing Decisions (EU) 2018/1020 and 2018/1021 | UNVERIFIED | Neither decision was read | |
| 2.12 | The Regulation creates a public search and a machine interface for network members; it gives the general public no right to a bulk copy or an API, and neither act mentions open data | CONFIRMED | Both texts searched whole for "open data", "re-use", "application programming", "API", "general public": no match in either (the Regulation's only "third parties" concern the EURES logo; the Decision's only one is the anonymised-data sentence of Art. 3(1)). "application interfaces" occurs once, for Members and Partners (2.9) | |
| 2.13 | The "EURES Single Coordinated Channel Specifications" are published on the EURES portal Extranet (Decision Art. 10(2)) | CONFIRMED | Art. 10(2): "The European Coordination Office shall publish the first version of the 'EURES Single Coordinated Channel Specifications' and all other relevant lists and guidance documents on the EURES portal Extranet no later than 1 December 2017."; Art. 2(5) likewise. That the Extranet is closed to the public was not tested (no login was tried) | |
| 2.14 | Regulation (EU) 2019/1149 moved the European Coordination Office from the Commission to ELA; the 2016 text read is the original | UNVERIFIED | The 2019 Regulation was not read. Seen: the 2016 text is the Official Journal's original; the portal's legal notice names ELA as the site's manager (1.1) | |
| 2.15 | Digital Omnibus proposal COM(2025) 837 of 19 November 2025, 2025/0360(COD), would repeal the Open Data Directive and move its rules into the Data Act; a Council compromise text dated June 2026 (third party); adoption not confirmed | CONFIRMED | https://www.europarl.europa.eu/legislative-train/theme-a-new-plan-for-europe-s-sustainable-prosperity-and-competitiveness/file-digital-package -> 200, 105 kB, "Information updated as of 25/10/2026": procedure 2025/0360(COD); "Merges the provisions of the Data Governance Act, the Open Data Directive and the Free Flow of Non-Personal Data Regulation, into a single, restructured, Data Act"; "European commission, Digital Omnibus Regulation Proposal, COM(2025) 837 final, 19 November 2025". A Council text of June 2026 is not named there (the page dates the Parliament's draft report 22 June 2026 and a Council presidency compromise text 19 October 2026) | Not adopted: "On 21 October 2026, the Council adopted its negotiating mandate"; the Parliament's committees had "over 1750 amendments" to their draft report. Nothing on the page adds vacancy data to the high-value list |
| 2.16 | Admission to the EURES network is not self-service: an organisation is admitted under national rules (Art. 11) | CONFIRMED | Art. 11(1): "Each Member State shall ... have in place a system to admit organisations to become EURES Members and Partners, to monitor their activities"; Art. 11(2): "Member States shall establish the requirements and criteria for admitting EURES Members and Partners" | |

### Topic 3 - Official statistics

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 3.1 | Eurostat job vacancy statistics: API address, tables `jvs_q_r21`, `jvs_q_isco_r21`, `jvs_a_r21` and the NACE Rev. 2 tables now "historical", no key, reuse notice, observation counts, quarterly cycle | UNVERIFIED | Not requested: statistics, of no use for the purpose | |
| 3.2 | Eurostat OJA statistics "under development" (`jvs_a_isco3_r1`, `isoc_sk_oja1-3`): aggregates only | UNVERIFIED | Not requested: statistics. Seen in passing on the WIH page: "Eurostat is using WIH OJA data to produce experimental statistics on on Demand on ICT specialists in OJA and Online Job Advertisement Rate (OJAR)" | |
| 3.3 | Web Intelligence Hub: no public endpoint for the adverts; the microdata is not public and not downloadable | CONFIRMED | https://cros.ec.europa.eu/wih/oja -> 200, text/html, 74 kB: "WIH OJA microdata cannot be downloaded." The page links no file, feed or API of adverts | |
| 3.4 | "Access to OJA data in the WIH is open to ESS members, National Statistical Institutes, and other national statistical authorities"; scientific use datasets "are accessible for scientific research purposes via the Datalab"; researchers apply through the microdata access portal (research entities only) | CORRECTED | Same page, section "Use of OJA data": the first sentence is worded differently; the second and "The Datalab includes R and Python environments where researchers can query the data via SQL queries." are as quoted; "Researchers can request access to WIH OJA scientific use datasets for scientific research purposes via the microdata access portal." The words "research entities" are not on the page | "OJA data in the WIH is available to the European Statistical System (ESS) members, National Statistical Institutes and other national statistical authorities of the EU and EFTA Member-States." |
| 3.5 | WIH collects the adverts since 2021 (Cedefop built the system from 2017): "millions of OJAs collected from diverse sources" - private job portals, public employment service portals, recruitment agencies; landscaping 2017 by Cedefop (EU 27 and the UK), 2021 by Eurostat, extended to EFTA | CORRECTED | Same page: "Eurostat, in close collaboration with ... (Cedefop), set up in 2020 the Web Intelligence Hub (WIH) and launched a dedicated ESSnet for the setting up of the Web Intelligence Network (WIN) in 2021."; "data from millions of OJAs collected from diverse sources, including private job portals, public employment service portals, and recruitment agencies"; "The first landscaping was conducted in 2017 by Cedefop, covering 27 EU Members-States plus the UK ... In 2021, a second landscaping was conducted by Eurostat ... expanded coverage to include also the EFTA Member-States." | The hub was set up in 2020; the rest stands |
| 3.6 | Quarterly: "released to statisticians on the WIH's DataLab, on a quarterly basis"; reading portals through their APIs "requires formal agreements with website operators" | CONFIRMED | Both sentences on the page; the second describes one of three collection methods (scraping, crawling, "Direct API Access") | |
| 3.7 | The WIH page states no licence | NOT DISPROVED | The page text was searched for licence, copyright, re-use: no statement about the data | |
| 3.8 | Cedefop Skills-OVATE: "covers online job advertisements in 32 European countries", last 4 quarters, updated four times a year, per-chart export; Cedefop's copyright notice | UNVERIFIED | Blocked: the host refused the research (403); not requested. Seen on Eurostat's page only: "Cedefop's uses WIH OJA data to source Skills-OVATE that offers detailed information on the jobs and skills employers demand" | |
| 3.9 | Commission legal notice: "Unless otherwise indicated (e.g. in individual copyright notices), content owned by the EU on this website is licensed under the Creative Commons Attribution 4.0 International (CC BY 4.0) licence"; "To use or reproduce content that is not owned by the EU, you may need to seek permission directly from the rightholders" | CONFIRMED | https://commission.europa.eu/legal-notice_en -> 200, 154 kB: both sentences; before them "The Commission's reuse policy is implemented by the Commission Decision of 12 December 2011 on the reuse of Commission documents." | |
| 3.10 | ESCO download page: versions v1.0.3 to v1.2.1; formats "RDF, TTL, ODS, CSV, XML, JSON-LD"; "all 28 ESCO languages"; the download link is sent to an e-mail address; "free of charge"; a direct link to the v1.2.0 RDF file; the local API "is provided for reference only and will be replaced shortly" | CONFIRMED | https://esco.ec.europa.eu/en/use-esco/download -> 200, 76 kB: all of it as quoted; version list v1.2.1, v1.2.0, v1.1.2, v1.1.1, v1.1.0, v1.0.9 ... v1.0.3; footer "Current version: ESCO v1.2.1 (Last update 10/12/2025)". No download was started | |
| 3.11 | ESCO web-service API needs no key; `GET https://ec.europa.eu/esco/api/search?text=software%20developer&type=occupation&language=en&limit=1` returns `total` 490; "The ESCO API is licensed under the EUPL 1.2" | CONFIRMED | The same request -> 200, application/json, 2,471 bytes, `total` 490, one occupation ("software developer", `http://data.europa.eu/esco/occupation/f2b15a0e-...`), header `X-Owner-Dg: EMPL`; no key sent. https://esco.ec.europa.eu/en/use-esco/use-esco-services-api -> 200, 55 kB: "The ESCO API is licensed under the EUPL 1.2"; no word of a key or registration on that page | |
| 3.12 | ESCO holds about 3,000 occupations and 13,900 skills; v1.1 January 2022, v1.2.0 May 2024 | UNVERIFIED | Not on the two pages read | |

## For a personal job search and applications

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| EURES portal - vacancy search and the back end behind it | unclear | No clause forbids or allows a program: the legal notice licenses ELA's own content, the vacancies stay the originators' (Decision 2017/1257 Art. 3), the back end is undocumented, and the portal says it logs use "to detect web crawlers" and may investigate "misuse/abuse". robots.txt closes nothing under `/eures/` and asks "Crawl-delay: 10". One record per advert with full text, employer name, ESCO occupation |
| EURES Member/Partner interfaces (the lawful machine route) | no | Members and partners only: "through application interfaces allowing the EURES Members and, where relevant, EURES Partners" (Decision 2017/1257 Art. 2(4)) |
| EURES portal statistics; Single Market Scoreboard | no | Counts only, no adverts |
| EU law: Open Data Directive (EU) 2019/1024, Regulation (EU) 2023/138, Regulation (EU) 2016/589, Decision (EU) 2017/1257 | no | Not a source: no act gives the public vacancy data. 2016/589 obliges states to hand vacancies "to the EURES portal"; the machine interfaces are for "the EURES Members and, where relevant, EURES Partners". Company registers are covered by 2023/138 (name, number, address, activity code - no website) |
| Eurostat job vacancy statistics; Eurostat OJA statistics "under development" | no | Counts only, no adverts (not requested) |
| Web Intelligence Hub OJA data (adverts collected from job portals across the EU; an archive) | no | Closed to private persons: "available to the European Statistical System (ESS) members, National Statistical Institutes and other national statistical authorities"; scientific use datasets only "for scientific research purposes via the Datalab"; "WIH OJA microdata cannot be downloaded." |
| Cedefop Skills-OVATE | unclear | Not read (the host refused the research; not requested); by Eurostat's page it shows what "employers demand", not adverts |
| ESCO classification (download and API) | yes | No adverts - the occupation and skills vocabulary EURES records use. Keyless API, "free of charge", CC BY 4.0 under the Commission's notice |

## Found beyond the research

- EURES: data.europa.eu lists an Italian record "Job offers Eures - test #ODHB2019" (catalogue dati.gov.it, ODS,
  CC0) - by its title a test file of a 2019 hackathon, not a feed; not opened.
- EURES: a web search shows eight different EURES scrapers on apify.com and an unofficial OpenAPI
  description of the portal's back end on GitHub (`rorar/EURES-API-Documentation`); neither is ELA's.
- Legal framework: the Digital Omnibus (2025/0360(COD)) was still in negotiation on 25 October 2026 (Council
  mandate of 21 October 2026; no agreement between Parliament and Council reported), so the Open Data Directive
  and Regulation (EU) 2023/138 apply unchanged today.
- ESCO: the site's footer gives "Current version: ESCO v1.2.1 (Last update 10/12/2025)".
