# Bulgaria (BG) - free online job data sources: research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`, no added headers, one
capped GET per URL, redirects not followed automatically; followed by hand where they stayed on the same site)
and web search for finding pages. Terms of use were fetched whole (cap 20 MB) and read in Bulgarian. No account,
key or login was used. Requests made, per host: iisda.government.bg 4 (robots.txt twice), portal.registryagency.bg
4 (one a 404), data.europa.eu 4 (ten in all for this pass of five countries), www.zaplata.bg 3, dev.bg 3,
www.apis.bg 3 (one a redirect), data.egov.bg 2 (both 403), www.karieri.bg 2 (the second 403), and 1 each to
www.az.government.bg (TLS handshake failed) and www.jobs.bg (403).

## Takeaway

Bulgaria's two official sources could not be reached by this client today: the Employment Agency's site fails
the TLS handshake ("dh key too small") and the national open data portal answers 403. The portal's catalogue,
as copied by data.europa.eu, does list a dataset of the agency - a web service "publishing all vacancies
advertised at the labour offices" - and one of the whole Commercial Register with history, but the EU copy
carries no address or licence for either. What could be read: the Administrative Register's list of
competitions for civil-service posts (103 open, plain pages), Zaplata.bg's terms (no word on robots; a ban on
reproducing its materials) and DEV.BG's terms (copying allowed only for the site's own purpose); Jobs.bg and
Karieri.bg answered with a challenge page. For the employer route nothing free and confirmed came out of today:
the register's look-up portal is one company at a time, and DEV.BG's company profiles (technologies, number of
employees, contacts) sit under the board's terms.

## Sources

### Агенция по заетостта (Employment Agency) - vacancies of the labour offices
- Publisher: Агенция по заетостта (АЗ; Employment Agency), with its labour offices ("Бюра по труда").
- Documentation: the catalogue record "Свободни работни места, обявени в Бюрата по труда" (vacancies advertised at
  the labour offices) of the national open data portal, read in data.europa.eu's copy (id `7703`, catalogue
  `open-data-bulgaria`).
- Data or endpoint: not obtained. The record: "Уеб услуга, публикуваща всички свободни работни места, обявени в
  териториалните поделения на Агенция по заетостта." (a web service publishing all vacancies advertised at the
  territorial units of the Employment Agency) - but the EU copy holds no distribution (no address, format or
  licence). The agency's site is https://www.az.government.bg ; an older news item gives its vacancy pages as
  `http://www.az.government.bg/prl/srm/` (search summary; third party).
- Holds: not seen. Keywords of the record: "СРМ" (free jobs), "ДБТ" (labour office directorates), "РМС 103/2015"
  (the Council of Ministers' decision listing datasets to be opened), "Агенция по заетостта".
- Access: a web service by the record; not confirmed.
- Registration or key: not known. Cost: not stated.
- Licence or terms (exact wording, with URL): not read - neither the agency's site nor the national portal
  answered this client.
- Usable for own job search: unclear - a web service for all vacancies is catalogued as open data, but its
  address, licence and terms could not be read today.
- Volume: not read. On EURES 10,685 vacancies had a workplace in Bulgaria on 2026-11-28 (EU-wide file).
- Update cycle: not stated in the EU copy.
- Seen on 2026-11-28: GET https://www.az.government.bg/robots.txt -> no HTTP answer: "TLS connect error:
  error:0A00018A:SSL routines::dh key too small" (curl exit 35); the host was dropped and no weaker TLS setting
  was tried. On data.europa.eu: a search for "свободни работни места" limited to Bulgaria -> 200, 304 hits, the
  agency's record first, the rest registers of places of accommodation and the like; GET of the record `7703` ->
  200, application/json, 14,532 bytes (contact: an address at az.government.bg).
- Caveats: the handshake failure is the server offering a key exchange this client's TLS library refuses as too
  weak; a browser may behave the same way or not. The record has no date in the EU copy.

### Административен регистър (Administrative Register) - competitions for civil-service posts
- Publisher: the Administrative Register of the state administration, iisda.government.bg (the body that runs
  it was not read).
- Documentation: the home page, https://iisda.government.bg/ : "В съответствие със Закона за държавния служител
  обявленията за конкурси за държавни служители се публикуват в Регистър" (under the Civil Servants Act the
  notices of competitions for civil servants are published in the Register).
- Data or endpoint: https://iisda.government.bg/competitions/competitions_list/all_competitions (list),
  `/competitions/competitions_list/competition/<number>` (one notice), `/competitions/search_competition`
  (search).
- Holds: per notice on the list - the post ("Системен администратор", "Младши експерт"), "Звено" (unit),
  "Административна структура" (the administration, for example "Министерство на вътрешните работи"), "Брой
  свободни места" (number of vacant posts), "Правоотношение" (kind of employment, "Служебно"), "Краен срок за
  подаване на документи" (deadline). The home page lists what a notice holds: the post, the administration and
  unit, the requirements, where lists will be announced and the forms to fill in.
- Access: web pages (server-rendered); no feed or export link was seen.
- Registration or key: none. Cost: free.
- Licence or terms (exact wording, with URL): no terms were read. robots.txt
  (https://iisda.government.bg/robots.txt, 5,254 bytes): "User-agent: * Disallow: /404", and "Disallow: /" for
  about 120 named download tools and harvesters, among them "Wget", "Python-urllib", "httplib", "WebCopier",
  "EmailCollector", "ia_archiver".
- Usable for own job search: unclear - the pages are open and robots.txt closes nothing to agents it does not
  name, but no terms were read.
- Volume: "Общо: 103" (103 competitions in all).
- Update cycle: continuous (deadlines of 30.11.2026 at the head of the list).
- Seen on 2026-11-28: GET /robots.txt -> 200 (twice: the first print was cut short); GET / -> 200, text/html,
  18,218 bytes; GET the list -> 200, 29,623 bytes.
- Caveats: civil-service posts only; the register's newer version also lets bodies publish posts under
  employment contracts (home page).

### Vacancy datasets on the national open data portal (data.egov.bg)
- The portal refused this client: GET https://data.egov.bg/robots.txt -> **403** "Forbidden" (an Apache page of
  199 bytes) and GET https://data.egov.bg/ -> **403** the same. The host was dropped. Its catalogue was read
  only as data.europa.eu copies it (catalogue `open-data-bulgaria`).
- Found there: the Employment Agency's record above; nothing else about vacancies among the fourteen results
  read. None of the 304 hits is flagged high-value.
- Usable for own job search: unclear - the portal could not be read.

### Zaplata.bg
- Publisher: „РЕЗОН” ООД, София, ул. „Карнеги” 11 А (ЕИК 121184622), "част от дружествата, обединени под
  търговската марка „Резон медиа”".
- Documentation: "Общи условия" (general terms), https://www.zaplata.bg/terms/
- Data or endpoint: https://www.zaplata.bg ; lists by town (`/sitemap/regions/`) and by tag (`/sitemap/tags/`).
  No feed or API link was seen on the home page.
- Holds: adverts of employers; the home page has a filter "Само IT Обяви" (IT adverts only). Fields not examined.
- Access: web only. Registration or key: none to browse. Cost: free for job seekers; employers pay for
  promoted adverts.
- Licence or terms (exact wording, with URL): "Авторско право. Всички съдържащи се материали поместени в сайта
  на Zaplata.bg са изключителна собственост на „Резон” ООД, забранява се по всякакъв начин възпроизвеждането,
  променянето, заличаването, публикуването, разпространяването и разгласяването, включително наподобяването на
  поместените материали или вида на сайта, без изрично писмено съгласие на носителя на правата" (all materials
  on the site are the exclusive property of Rezon OOD; reproducing, altering, deleting, publishing,
  distributing and disclosing them in any way is forbidden without the right holder's express written consent).
  The terms have no clause on robots, scripts or automated reading (searched for автомат, робот, бот, извлич,
  копир, база данни). robots.txt (https://www.zaplata.bg/robots.txt), whole file: "User-agent: * Disallow:
  /printadvert/ Disallow: /search/ Disallow: https://www.zaplata.bg/candidates/ Disallow:
  https://www.zaplata.bg/employers/register/ Disallow: https://www.zaplata.bg/candidates/forgotpassword/ Sitemap:
  https://www.zaplata.bg/sitemap.xml".
- Usable for own job search: unclear - nothing on automated reading; reproduction of the site's materials "по
  всякакъв начин" (in any way) is forbidden without written consent, and robots.txt closes `/search/`.
- Volume: not read. Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 259 bytes; GET / -> 200, text/html, 140,930 bytes; GET
  /terms/ -> 200, 33,993 bytes (read whole).
- Caveats: three of the five robots.txt rules are written as full addresses, which a strict reader of the file
  does not match.

### DEV.BG (IT job board)
- Publisher: „Дев България” ООД, София (ЕИК 204566446); sites www.dev.bg and www.h512.com (its English site).
- Documentation: "Общи Условия", https://dev.bg/terms/ ("Последна дата на актуализация: 17.08.2026 г.").
- Data or endpoint: https://dev.bg/jobs/ (adverts), `https://dev.bg/company/jobs/<category>/` (for example
  `java`, `python`, `back-end-development`), https://dev.bg/company/ (company profiles). No feed link in the
  page head.
- Holds: IT adverts by category; company profiles, which by the terms (3.1) present "данни на компанията, сектор,
  технологии, услуги и продукти, начин и място на работа, брой служители, придобивки, контакти" (company data,
  sector, technologies, services and products, way and place of work, number of employees, benefits, contacts).
- Access: web only. Registration or key: none to browse. Cost: free for job seekers.
- Licence or terms (exact wording, with URL): 2.6: "DEV.BG притежава собствеността и/или правото на ползване на
  Сайта и на поместеното в него съдържание. Никой няма право да използва по какъвто и да е начин, да копира,
  модифицира или разпространявате съдържание от Сайта за цели, различни от или несъвместими с ползването на
  Услугите и с предназначението на Сайта, без изричното предварително писмено съгласие на DEV.BG." (nobody may
  use, copy, modify or distribute content of the site for purposes other than or incompatible with the use of
  the services and the site's purpose, without prior written consent). 4.20: "Потребителят на Услугата Job Board
  се съгласява DEV.BG да разпространява всички или част от Обявите на Сайта чрез други интернет сайтове,
  включително и чрез т.нар. „job aggregators”" (employers agree that the board spreads adverts through other
  sites, job aggregators included). No clause on robots or automated reading (searched for автомат, робот,
  бот, извлич, копир, база данни). robots.txt (https://dev.bg/robots.txt): for every agent only an
  events-calendar address is closed; "User-agent: JoobleBot Disallow: /".
- Usable for own job search: unclear - copying is tied to the site's purpose, which a job search is, and
  nothing forbids robots, but automated reading is not mentioned.
- Volume: the home page counts adverts by category, for example Backend Development 298, Java 82.
- Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 124 bytes; GET / -> 200, text/html, 158,091 bytes; GET
  /terms/ -> 200, 151,420 bytes (read whole).
- Caveats: none.

### Jobs.bg, Karieri.bg and the boards that are the same everywhere
- Jobs.bg: GET https://www.jobs.bg/robots.txt -> **403**, a Cloudflare page "Just a moment..." (a challenge). The
  host was dropped. Usable for own job search: unclear - refused; no terms read.
- Karieri.bg: robots.txt (https://www.karieri.bg/robots.txt) -> 200: for every agent "Allow: /" with user,
  company-account and candidate-account addresses and "/viewadv", "/show", "/selection", "/uploads" closed;
  "Disallow: /" for CCBot, GPTBot, ChatGPT-User, Google-Extended, FacebookBot, Omgilibot; sitemaps of companies
  and of job positions. GET / -> **403**, the same challenge page. The host was dropped. Usable for own job
  search: unclear - refused; no terms read.
- Indeed and LinkedIn: see the EU-wide file.

### EURES
- 10,685 vacancies with a workplace in Bulgaria were on the EURES portal on 2026-11-28 (EU-wide file) - the
  largest count of the five countries of this pass, and the only route to the agency's vacancies that worked
  today.

### Official vacancy statistics
- Skipped by the brief.

## Through the employers

### Business register
- Publisher: Агенция по вписванията (Registry Agency), for the Търговски регистър и регистър на ЮЛНЦ (Commercial
  Register and register of non-profit legal entities).
- Documentation: the portal https://portal.registryagency.bg/ ("ЕПЗЕУ"), its terms
  https://portal.registryagency.bg/terms-of-use ; the catalogue record "Търговски регистър" of the national open
  data portal, read in data.europa.eu's copy (id `5334`).
- Data or endpoint: look-ups at https://portal.registryagency.bg/CR/reports (not opened; one company page has
  the form `/CR/Reports/ActiveConditionTabResult?uic=<number>`, seen in a link on another site). The open data
  record: "Базата данни на Търговския регистър, с включена история и заличени лични данни. Вместо ЕГН/ЛНЧ се
  използва генериран на тяхна база низ (хеш+salt)." (the database of the Commercial Register, with history and
  with personal data removed; instead of personal numbers a string generated from them is used) - with no
  distribution in the EU copy.
- Holds: not seen (no file or look-up was opened). The record's wording points to the whole register in bulk.
- Access: look-up on the portal; bulk data on the open data portal by the record - **not confirmed**, since that
  portal answered 403.
- Registration or key: not established.
- Cost: not established (the portal has a fee calculator for the property register only among the links seen).
- Licence or terms (exact wording, with URL): the portal's terms: "Съдържание на този портал е предмет на
  авторското право на Агенцията по вписванията с всички запазени права и законни последици. Вие може да зареждате
  или да отпечатвате отделни страници и/или раздели при условие, че не нарушавате изискванията и допустимото от
  Закона за авторското право и сродните му права." (the portal's content is under the agency's copyright; you
  may load or print single pages or sections within what the Copyright Act allows). No clause on robots. No
  robots.txt (404). The licence of the open data record is not in the EU copy.
- Usable for own job search: unclear - the bulk dataset could not be reached or its licence read; the portal's
  terms allow loading single pages and say nothing on programs.
- High-value dataset: not flagged - the record's `is_hvd` is false, and data.europa.eu lists no Bulgarian dataset
  in the category "Companies and company ownership". Which of the eight minimum attributes the open data
  carries, and whether a website or e-mail address is among them, could not be established.
- Volume: not read. Update cycle: not read (the EU copy's record: issued 2022-01-14, modified 2026-08-13).
- Seen on 2026-11-28: GET https://portal.registryagency.bg/robots.txt -> 404; GET / -> 200, text/html, 32,324
  bytes; GET /terms-of-use -> 200, 24,126 bytes (read whole); GET /CR/services -> 200, 20,323 bytes (the list of
  services is filled by script; nothing readable). On data.europa.eu: a search for "Търговски регистър Агенция по
  вписванията" -> 200, the record first; GET of the record `5334` -> 200, 5,955 bytes.
- Caveats: a newspaper reported in 2016 that the whole register could be downloaded freely as XML from the open
  data portal, and in 2015 that the data protection commission had blocked such a release (search summaries;
  third party, old). Today's state of the files could not be checked.

### Applicant-tracking vendors seen in the country

| Vendor | Local or international | Public feed for an employer's board (format, key?) | Documentation URL | Basis for "used here" |
|---|---|---|---|---|
| (none listed) | - | - | - | No vendor's own documentation or customer page for Bulgaria was opened today |

### Links to employers' own pages
- None found in a free source a program may read.
- DEV.BG's company profiles hold contacts and links to social profiles (terms, 3.1 and 3.2.1), under the board's
  terms.
- EURES: the vacancy record carries the employer's name and website (EU-wide file); 10,685 Bulgarian vacancies.

### Employer directories
- DEV.BG "Компании" (https://dev.bg/company/): IT employers with sector, technologies, number of employees and
  contacts by the terms - the one directory seen that sorts employers by technology. Not opened; under the
  terms quoted above.
- Karieri.bg lists a sitemap of companies in its robots.txt (`sitemap_company.xml`); the site refused this
  client.
- The software companies' association and the chamber of commerce were not checked.

### Archives of past adverts
None found. The open data portal could not be read; the EU copy of its catalogue shows the agency's vacancy web
service only, with no sign of history. The Commercial Register record is "с включена история" (with history),
but that is company data. Kaggle, Zenodo and Bulgarian research repositories were not searched.

## Paid products

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| "Фирмена информация" (АПИС Европа АД, apis.bg) | "Информация от публичните регистри за търговците, юридически лица с нестопанска цел и субектите по Регистър Булстат, данни за фирмени и маркетингови анализи" (information from the public registers on traders, non-profit entities and Bulstat subjects, data for company and marketing analyses) | Not read: the price page (`/bg/ceni`, "Цени") was not opened within the three requests kept for a vendor (2026-11-28) | Not read | https://www.apis.bg/bg/ceni (price page, not opened); https://www.apis.bg/bg/registrovi-produkti (product page, not opened); read: https://www.apis.bg/bg/ |

Checked and nothing found sold: the Registry Agency - no paid data product was seen on the pages read (its
services list is filled by script); the Employment Agency - not reachable; Jobs.bg - refused, so no data or API
product could be looked for. A paid feed of Bulgarian job postings on a cloud marketplace appeared in a search
result; it belongs to a cross-border vendor and is left to the EU-wide pass.

## Not free or not allowed

- Zaplata.bg: reproduction of the site's materials in any way forbidden without written consent; `/search/` and
  `/printadvert/` closed to every agent by robots.txt.
- DEV.BG: copying of content for purposes other than the site's own needs written consent.
- data.egov.bg (403 twice), www.jobs.bg and www.karieri.bg (challenge pages): technical refusals.
  www.az.government.bg: TLS handshake failure.

## Gaps

- **Employment Agency**: nothing read - the site's vacancy pages, the web service's address and format, its
  licence, and whether adverts name the employer are all unknown. A client whose TLS library accepts the
  server's key exchange, or the open data portal read from another client, would settle it.
- **Open data portal**: not read at all (403); the catalogue was seen only through data.europa.eu, 14 results
  per search.
- **Administrative Register**: terms not read; no export looked for; one notice page not opened.
- **Boards**: Jobs.bg and Karieri.bg refused; Zaplata.bg's adverts and volume not examined; DEV.BG's advert and
  company pages not opened. Rabota.bg, JobTiger and OLX not checked.
- **Commercial Register**: the open data files, their fields, licence and update cycle; the look-up's fields;
  fees for certificates.
- **Vendors**: none examined. **Directories**: none opened. **Archives**: none found.
- **Paid**: APIS's prices not read (address known); other sellers not looked at.
