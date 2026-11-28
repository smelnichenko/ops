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

Topics checked so far: Topic 1 - EURES.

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

## For a personal job search and applications

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| EURES portal - vacancy search and the back end behind it | unclear | No clause forbids or allows a program: the legal notice licenses ELA's own content, the vacancies stay the originators' (Decision 2017/1257 Art. 3), the back end is undocumented, and the portal says it logs use "to detect web crawlers" and may investigate "misuse/abuse". robots.txt closes nothing under `/eures/` and asks "Crawl-delay: 10". One record per advert with full text, employer name, ESCO occupation |
| EURES Member/Partner interfaces (the lawful machine route) | no | Members and partners only: "through application interfaces allowing the EURES Members and, where relevant, EURES Partners" (Decision 2017/1257 Art. 2(4)) |
| EURES portal statistics; Single Market Scoreboard | no | Counts only, no adverts |

## Found beyond the research

- EURES: data.europa.eu lists an Italian record "Job offers Eures - test #ODHB2019" (catalogue dati.gov.it, ODS,
  CC0) - by its title a test file of a 2019 hackathon, not a feed; not opened.
- EURES: a web search shows eight different EURES scrapers on apify.com and an unofficial OpenAPI
  description of the portal's back end on GitHub (`rorar/EURES-API-Documentation`); neither is ELA's.
