# Bulgaria (BG) - check of the research

Checked on 2026-12-12 (11:34-11:42 EET, 09:34-09:42 UTC). Client: curl 8.14.1 with its default User-Agent
(`curl/8.14.1`), no added headers, no `-L`, one request at a time, transfers capped at 20 MB. Three web searches,
for finding addresses (Karieri.bg's advert pages, the Employment Agency's vacancy service, the Commercial
Register's open data). No account, key or login; no form was submitted. Requests per host: iisda.government.bg
6, www.zaplata.bg 3, dev.bg 3, portal.registryagency.bg 3, data.europa.eu 3, www.apis.bg 2, and 1 each to
www.karieri.bg (robots.txt), www.jobs.bg (403, challenge), www.az.government.bg (TLS failure), data.egov.bg (403),
e-justice.europa.eu and kik-info.com (the news item the research cites). Hosts that refused the researcher got
one fresh try and no more. No employer's board and no vendor's data endpoint was requested. Terms were read whole,
in Bulgarian, and searched with автомат, робот, бот, извлич, копир, възпроизв, база данни, софтуер, програм,
масов, scrap, crawl, spider. Request log: `evidence/request-logs/southeast-europe-check.tsv`.

The research file has the section "Through the employers"; it is checked below (claims 49-71).

## Corrections and unverified claims (apply these first)

- CORRECTED (claim 5): the Employment Agency's record does carry dates in the EU copy: `catalog_record` issued
  2022-01-14T09:59:29Z, modified 2026-04-29T01:01:29Z. Its `publisher` field names a person (the same as the
  contact), not the agency.
- CORRECTED (claim 8): the news item (kik-info.com, "Последна редакция: 19.09.2014") gives
  `http://www.az.government.bg/prl/srm/` as the address where **employers announce** vacancies, not as the
  vacancy pages: "Работодателите могат да обявяват свободни работни места на сайта на Агенцията по заетостта тук:
  http://www.az.government.bg/prl/srm/". The address itself was not requested (the host fails the TLS handshake).
- CORRECTED (claim 11): the body behind the Administrative Register is named on its home page: "За поддържане на
  Регистъра отговаря Администрацията на Министерския съвет" (the Administration of the Council of Ministers).
- CORRECTED (claim 12): the home page's sentence goes on: "обявленията за конкурси за държавни служители се
  публикуват в Регистъра едновременно с публикуването им в специализиран сайт или портал за търсене на работа"
  (published in the Register at the same time as on a specialised job site or portal).
- CORRECTED (claim 18): **the Administrative Register has terms**: https://iisda.government.bg/legal_information
  ("Правна информация"): "Софтуерът, осигуряващ функционирането на тази интернет страница, нейният дизайн,
  включително цялата информация, доколкото не съставляват обществена информация, са обект на авторско право.
  Никаква част от обектите на закрила не може да се възпроизвежда, да се превежда, променя или използва по
  какъвто и да е начин без предварителното писмено съгласие на администрацията на Министерския съвет." The
  protection covers information only "insofar as it is not public information" - competition notices published
  by law are public information. No clause on robots or automated reading. The verdict becomes **yes**.
- CORRECTED (claim 20): the competitions count is a live figure: "Общо: 71" today (103 on 2026-11-28 by the
  research).
- CORRECTED (claim 43): DEV.BG's category counts are live: today "Backend Development обяви 292", "Java 75",
  "Python 72".
- CORRECTED (claim 54): the Commercial Register's look-ups are free: the e-Justice page for Bulgaria says "Access
  to the registers' database is open to everyone free of charge"; certificates cost "BGN 5.00 for the first page
  and BGN 2.00 for each additional page of a hard-copy certificate, and BGN 2.50 for the first page and BGN 1.50
  for each additional page" of an electronic one. The portal's only fee link is the property register's
  calculator (`/PR/TaxesCalculator`), as the research said.
- CORRECTED (claim 69): **APIS's price page was read**: https://www.apis.bg/bg/ceni - "АПИС Регистър+ WEB -
  Интернет версия /за един лиценз - Ежедневна актуализация" 880,00 лв. / 449,94 € without VAT, 1056,00 лв. /
  539,93 € with VAT; "Регистър API - Стартов пакет (макс. брой субекти, за които могат да се правят справки -
  6000)" 600,00 лв. / 306,78 € without VAT (720,00 лв. / 368,14 € with VAT), a yearly subscription; "Извадки с
  фирмена информация за маркетингови цели" - "по договаряне" (by negotiation).
- UNVERIFIED: the Employment Agency's vacancy service, its address, licence and terms (claim 9) - www.az.government.bg
  fails the TLS handshake again ("dh key too small", curl exit 35); no weaker TLS setting was tried; the record
  carries no distribution; data.egov.bg answers 403 again.
- UNVERIFIED: the EURES count of 10,685 (claim 10; EU-wide check, not recounted); Indeed's and LinkedIn's terms
  (claim 48; EU-wide file).
- UNVERIFIED: Karieri.bg's home page 403 (claim 47) - not requested again; the one fresh try went to robots.txt.
- UNVERIFIED: the company-page address `/CR/Reports/ActiveConditionTabResult?uic=` (claim 51, from another site);
  the script-filled list `/CR/services` (claim 61, not requested again); the open data register's fields and
  whether it carries a website or e-mail (claim 59; the portal answers 403).
- UNVERIFIED: the newspaper reports of 2016 (whole register as XML on the open data portal) and 2015 (blocked by
  the data protection commission) (claim 62) - a web search lists both articles on capital.bg (2016-04-19 "Държавата
  отвори данните от Търговския регистър", 2015-08-14 "Тъмен регистър"); they were not opened, and today's files
  cannot be reached.
- UNVERIFIED: the paid feed of Bulgarian postings on a cloud marketplace (claim 71; a search result, left to the
  EU-wide pass).

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | Employment Agency: catalogue record "Свободни работни места, обявени в Бюрата по труда", id `7703`, catalogue `open-data-bulgaria`: "Уеб услуга, публикуваща всички свободни работни места, обявени в териториалните поделения на Агенция по заетостта." | CONFIRMED | https://data.europa.eu/api/hub/search/search?q=свободни работни места (Bulgaria, limit 40) -> 200, application/json, 392,444 bytes: first record, id "7703", catalogue "open-data-bulgaria", that title and that description word for word | - |
| 2 | The EU copy holds no distribution - no address, format or licence; registration and cost not stated | CONFIRMED | Same record: no `distributions`, no `licence`, no `landing_page` | - |
| 3 | Keywords "СРМ", "ДБТ", "РМС 103/2015", "Агенция по заетостта" | CONFIRMED | Same record: those four, also "ДРСЗ", "Заетост", "Работа", "работни", "места", "свободни", "АЗ" | - |
| 4 | Contact: an address at az.government.bg | CONFIRMED | Same record: `contact_point` one person's e-mail at az.government.bg; `publisher` the same person's name, not the agency | - |
| 5 | The record has no date in the EU copy | CORRECTED | Same record: `catalog_record` issued 2022-01-14T09:59:29Z, modified 2026-04-29T01:01:29Z | Issued 2022-01-14, modified 2026-04-29 |
| 6 | data.europa.eu search "свободни работни места", Bulgaria: 304 hits, the agency's record first, the rest registers of places of accommodation and the like | CONFIRMED | Same answer: `count` 304; of 40 read, 1 is about vacancies (7703); the rest registers of accommodation and eating places, free municipal land and premises, irregular working hours, plans, waste points | - |
| 7 | https://www.az.government.bg : no HTTP answer, "TLS connect error: error:0A00018A:SSL routines::dh key too small" (curl exit 35) | CONFIRMED | GET https://www.az.government.bg/robots.txt -> no answer, curl exit 35, the same message. One fresh try; no weaker TLS setting | - |
| 8 | An older news item gives the agency's vacancy pages as `http://www.az.government.bg/prl/srm/` (third party) | CORRECTED | https://kik-info.com/novini/novini-i-akcenti/Nova-elektronna-usluga-na-Agentsiyata-po-zaetostta.73183.php -> 200, 88,242 bytes: "Работодателите могат да обявяват свободни работни места на сайта на Агенцията по заетостта тук: http://www.az.government.bg/prl/srm/", "Последна редакция: 19.09.2014" | The address is where employers announce vacancies (2014); not requested |
| 9 | The agency's licence and terms not read - neither the agency's site nor the national portal answered | UNVERIFIED | The agency's host fails TLS (claim 7); data.egov.bg 403 (claim 23); the EU copy carries no licence (claim 2) | - |
| 10 | 10,685 EURES vacancies with a workplace in Bulgaria on 2026-11-28 | UNVERIFIED | EU-wide check, claim 1.11: not recounted | - |
| 11 | Administrative Register: the body that runs it was not read | CORRECTED | https://iisda.government.bg/ -> 200, text/html, 18,218 bytes: "За поддържане на Регистъра отговаря Администрацията на Министерския съвет. Новата версия на Административния регистър се поддържа чрез Интегрираната информационна система на държавната администрация (ИИСДА)"; footer "Администрация на Министерски съвет" | Run by the Administration of the Council of Ministers |
| 12 | Home page: "В съответствие със Закона за държавния служител обявленията за конкурси за държавни служители се публикуват в Регистър" | CORRECTED | Same page: "... се публикуват в Регистъра едновременно с публикуването им в специализиран сайт или портал за търсене на работа" | The notices appear in the Register and, at the same time, on a specialised job site or portal |
| 13 | List https://iisda.government.bg/competitions/competitions_list/all_competitions ; one notice `/competitions/competitions_list/competition/<number>`; search `/competitions/search_competition` | CONFIRMED | The list -> 200, text/html, 31,038 bytes: ten links `/competitions/competitions_list/competition/<number>`; the home page links `/competitions/search_competition` | - |
| 14 | Per notice: the post, "Звено", "Административна структура", "Брой свободни места", "Правоотношение" ("Служебно"), "Краен срок за подаване на документи" | CONFIRMED | Same list, for example "Главен експерт / Звено: Обща администрация / Дирекция "Планиране и управление на бюджета" / Административна структура: Министерство на вътрешните работи / Брой свободни места: 2 / Правоотношение: Служебно / Краен срок за подаване на документи: 14.12.2026 г. 16:00"; some carry "Конкурсът е за заемане на длъжност с висок корупционен риск (ВКР)" | - |
| 15 | The home page lists what a notice holds: post, administration and unit, requirements, where lists are announced, forms | CONFIRMED | Home page: "Обявленията за конкурси за държавни служители съдържат информация за: длъжността, ...; администрацията и звеното, ...; общодостъпно място, на което ще се обявяват списъците ...; образци на документи ..." | - |
| 16 | Web pages, server-rendered; no feed or export link on the list | CONFIRMED | The list's entries are in the HTML; no RSS, CSV, Excel or export link on the list or the home page. A "Справки" (reports) section exists - see "Found beyond the research" | - |
| 17 | No registration; free | CONFIRMED | Home, list, reports and legal pages answered 200 without a login; no fee named | - |
| 18 | No terms were read | CORRECTED | https://iisda.government.bg/legal_information -> 200, 14,672 bytes, "Правна информация": the clause quoted in the corrections; no clause on robots, scripts or automated reading | Terms exist; copyright covers the site's information only "доколкото не съставляват обществена информация" |
| 19 | robots.txt (5,254 bytes): "User-agent: * Disallow: /404"; "Disallow: /" for about 120 named download tools, among them "Wget", "Python-urllib", "httplib", "WebCopier", "EmailCollector", "ia_archiver" | CONFIRMED | https://iisda.government.bg/robots.txt -> 200, text/plain, 5,254 bytes (Last-Modified 7 Dec 2026): first group "User-agent: *" / "Disallow: /404"; then 124 groups with "Disallow: /", those six among them; curl and Anthropic's agents are not named | - |
| 20 | Volume: "Общо: 103" | CORRECTED | The list today: "Общо: 71" | A live count: 71 on 2026-12-12 |
| 21 | Continuous (deadlines of 30.11.2026 at the head of the list) | CONFIRMED | Today the list opens with deadlines of 12.12.2026 | - |
| 22 | The newer version also lets bodies publish posts under employment contracts | CONFIRMED | Home page: "Новата версия на Административния регистър позволява да се публикуват конкурси или обяви за назначаване по трудово правоотношение" | - |
| 23 | data.egov.bg: robots.txt -> 403 "Forbidden" (Apache, 199 bytes); home -> 403 | CONFIRMED | GET https://data.egov.bg/robots.txt -> 403, text/html, 199 bytes, "Forbidden / You don't have permission to access this resource.", `Server: Apache`. The home page was not requested again (one fresh try) | - |
| 24 | Nothing else about vacancies among the fourteen results read on data.europa.eu | NOT DISPROVED | 40 results read today (claim 6): only the agency's record | - |
| 25 | None of the 304 hits is flagged high-value | CONFIRMED | Same answer: facet `is_hvd` "false" 304 | - |
| 26 | Zaplata.bg: „РЕЗОН” ООД, София, ул. „Карнеги” 11 А (ЕИК 121184622), "част от дружествата, обединени под търговската марка „Резон медиа”" | CONFIRMED | https://www.zaplata.bg/terms/ -> 200, text/html, 33,993 bytes: "Zaplata.bg е сайт собственост на „РЕЗОН” ООД, ... ЕИК: 121184622, ... с адрес гр. София, ул. „Карнеги” 11 А"; "„Резон” ООД е част от дружествата, обединени под търговската марка „Резон медиа”" | - |
| 27 | Terms "Общи условия" at https://www.zaplata.bg/terms/ | CONFIRMED | Same page, title "Общи условия — Zaplata.bg"; no date of last change on it | - |
| 28 | Lists by town (`/sitemap/regions/`) and by tag (`/sitemap/tags/`); no feed or API link on the home page | CONFIRMED | https://www.zaplata.bg/ -> 200, text/html, 141,707 bytes: links "Обяви по градове" `/sitemap/regions/`, "Обяви по тагове" `/sitemap/tags/`; the strings "rss", "feed" and "/api/" do not occur in the page | - |
| 29 | A filter "Само IT Обяви" | CONFIRMED | Same page: "Всички обяви Само IT Обяви" | - |
| 30 | Free for job seekers; employers pay for promoted adverts | CONFIRMED | Home title "Безплатни обяви за работа в България и Чужбина"; terms: "Платените услуги са както следва: Top обяви, Vip обяви, Статус на обявата „Спешно”, Поверителни обяви, Обяви за работа извън България, Промотиране на обява" | - |
| 31 | Terms, "Авторско право": "Всички съдържащи се материали поместени в сайта на Zaplata.bg са изключителна собственост на „Резон” ООД, забранява се по всякакъв начин възпроизвеждането, променянето, заличаването, публикуването, разпространяването и разгласяването, включително наподобяването на поместените материали или вида на сайта, без изрично писмено съгласие на носителя на правата" | CONFIRMED | Same terms page, word for word; the sentence ends "... на носителя на правата на probook - „Резон” ООД." | - |
| 32 | The terms have no clause on robots, scripts or automated reading | CONFIRMED | Same page, read whole (9,564 characters of text): no robot, bot, scrap, crawl, извлич, копир; "автомат" only in "това автоматично ги прави Администратори на лични данни" (employers as data controllers) | - |
| 33 | robots.txt, whole file: "User-agent: * Disallow: /printadvert/ Disallow: /search/ Disallow: https://www.zaplata.bg/candidates/ Disallow: https://www.zaplata.bg/employers/register/ Disallow: https://www.zaplata.bg/candidates/forgotpassword/ Sitemap: https://www.zaplata.bg/sitemap.xml" | CONFIRMED | https://www.zaplata.bg/robots.txt -> 200, text/plain, 259 bytes, Last-Modified 10 Oct 2025: exactly those lines | - |
| 34 | Three of the five rules are written as full addresses | CONFIRMED | Same file | - |
| 35 | DEV.BG: „Дев България” ООД, София (ЕИК 204566446); sites www.dev.bg and www.h512.com | CONFIRMED | https://dev.bg/terms/ -> 200, text/html, 150,762 bytes: "„Дев България” ООД, ... ЕИК 204566446, със седалище и адрес на управление в град София"; 1.4: "www.dev.bg („BG Сайт”) и www.h512.com („ENG Сайт“)" | - |
| 36 | Terms "Общи Условия" at https://dev.bg/terms/ , "Последна дата на актуализация: 17.08.2026 г." | CONFIRMED | Same page, that line | - |
| 37 | Adverts at https://dev.bg/jobs/ , `https://dev.bg/company/jobs/<category>/` (`java`, `python`, `back-end-development`), company profiles at https://dev.bg/company/ ; no feed link in the page head | CONFIRMED | https://dev.bg/ -> 200, text/html, 165,417 bytes: links `/jobs/` "Обяви", `/company/jobs/java/`, `/company/jobs/python/`, `/company/jobs/back-end-development/`, 71 links under `/company/`; no `rss` or `atom` link and no "feed" in the page | - |
| 38 | 3.1: profiles present "данни на компанията, сектор, технологии, услуги и продукти, начин и място на работа, брой служители, придобивки, контакти" | CONFIRMED | Terms, 3.1, word for word ("... контакти и др.") | - |
| 39 | 2.6: "DEV.BG притежава собствеността и/или правото на ползване на Сайта и на поместеното в него съдържание. Никой няма право да използва по какъвто и да е начин, да копира, модифицира или разпространявате съдържание от Сайта за цели, различни от или несъвместими с ползването на Услугите и с предназначението на Сайта, без изричното предварително писмено съгласие на DEV.BG." | CONFIRMED | Terms, 2.6, word for word | - |
| 40 | 4.20: employers agree that DEV.BG spreads adverts through other sites, "job aggregators" included | CONFIRMED | Terms, 4.20: "Потребителят на Услугата Job Board се съгласява DEV.BG да разпространява всички или част от Обявите на Сайта чрез други интернет сайтове, включително и чрез т.нар. „job aggregators”" | - |
| 41 | No clause on robots or automated reading | CONFIRMED | Terms read whole (39,359 characters of text): "автомат" only in automatic renewal, forwarding of applications and re-publishing; "копир" only in 2.6 and 4.6.2; no robot, bot, scrap, crawl | - |
| 42 | robots.txt: for every agent only an events-calendar address closed; "User-agent: JoobleBot Disallow: /" | CONFIRMED | https://dev.bg/robots.txt -> 200, text/plain, 124 bytes (Last-Modified 11 Dec 2026): "User-agent: *" / "Disallow: /%D0%B8%D1%82-%D1%81%D1%8A%D0%B1%D0%B8%D1%82%D0%B8%D1%8F/action~*" (`/ит-събития/action~*`); "User-agent: JoobleBot" / "Disallow: /" | - |
| 43 | Volume: Backend Development 298, Java 82 | CORRECTED | Home page today: "Backend Development обяви 292 Java 75 Python 72 C/C++/Embedded 35 .NET 32 Go 26" | Live counts: 292 and 75 on 2026-12-12 |
| 44 | Profiles hold links to social profiles (3.2.1) | CONFIRMED | Terms, 3.2.1: "... линкове към профили в социалните мрежи" (premium profiles) | - |
| 45 | Jobs.bg: robots.txt -> 403, a Cloudflare page "Just a moment..." | CONFIRMED | GET https://www.jobs.bg/robots.txt -> 403, text/html, 4,965 bytes, "Just a moment...", `cf-mitigated: challenge`. One fresh try; host dropped | - |
| 46 | Karieri.bg robots.txt: for every agent "Allow: /" with user, company-account and candidate-account addresses and "/viewadv", "/show", "/selection", "/uploads" closed; "Disallow: /" for CCBot, GPTBot, ChatGPT-User, Google-Extended, FacebookBot, Omgilibot; sitemaps of companies and job positions | CONFIRMED | https://www.karieri.bg/robots.txt -> 200, text/plain, 1,316 bytes (Last-Modified 26 Nov 2026): all of it, also "Disallow: /404", "/company/jobs", "/company/plan"; named groups also "Omgili" and "__usage_ai-training"; five sitemaps (`sitemap.xml`, `sitemap_company.xml`, `sitemap_jobpositions.xml`, two of news). Curl and Anthropic's agents are not named | - |
| 47 | Karieri.bg: GET / -> 403, a challenge page | UNVERIFIED | Not requested again: the one fresh try went to robots.txt | - |
| 48 | Indeed and LinkedIn forbid automated reading (EU-wide file) | UNVERIFIED | Not requested here; see the EU-wide file and its prohibited rows | - |
| 49 | Register: Агенция по вписванията, for the Търговски регистър и регистър на ЮЛНЦ; portal https://portal.registryagency.bg/ ("ЕПЗЕУ"); terms https://portal.registryagency.bg/terms-of-use | CONFIRMED | https://portal.registryagency.bg/ -> 200, text/html, 32,330 bytes: "ЕПЗЕУ Единен портал за заявяване на електронни административни услуги", "Търговски регистър и регистър на ЮЛНЦ"; the terms page -> 200, 24,126 bytes, "Условия за ползване - ЕПЗЕУ" | - |
| 50 | Look-ups at https://portal.registryagency.bg/CR/reports (not opened) | CONFIRMED | Home page: link `/CR/reports` "Справки" under the Commercial Register; not opened today either | - |
| 51 | One company page has the form `/CR/Reports/ActiveConditionTabResult?uic=<number>` (seen on another site) | UNVERIFIED | Not looked for: a third party's link | - |
| 52 | Open data record "Търговски регистър" (`5334`): "Базата данни на Търговския регистър, с включена история и заличени лични данни. Вместо ЕГН/ЛНЧ се използва генериран на тяхна база низ (хеш+salt)."; no distribution in the EU copy | CONFIRMED | https://data.europa.eu/api/hub/search/search?q=Търговски регистър Агенция по вписванията (Bulgaria, limit 20) -> 200, application/json, 161,439 bytes: first record "5334", that description word for word, no distribution | - |
| 53 | The search "Търговски регистър Агенция по вписванията" returns the record first | CONFIRMED | Same answer: `count` 9,121; record 5334 first; the next 19 are municipal registers of shops, privatisation and municipal companies | - |
| 54 | Bulk access not confirmed; registration not established; cost not established (the portal has a fee calculator for the property register only among the links seen) | CORRECTED | Portal home: the only fee link is `/PR/TaxesCalculator` "Калкулатор на държавни такси"; https://e-justice.europa.eu/topics/registers-business-insolvency-land/business-registers-eu-countries/bg_en -> 200, 85,858 bytes: "Access to the registers' database is open to everyone free of charge"; certificate fees in BGN as in the corrections. No mention of bulk data, open data or an API on that page | Look-ups are free; certificates are paid; bulk and registration still unknown |
| 55 | Portal terms: "Съдържание на този портал е предмет на авторското право на Агенцията по вписванията с всички запазени права и законни последици. Вие може да зареждате или да отпечатвате отделни страници и/или раздели при условие, че не нарушавате изискванията и допустимото от Закона за авторското право и сродните му права."; no clause on robots | CONFIRMED | The terms page, under "Авторско право", word for word; no robot, bot, автомат, извлич or копир in its 3,827 characters of text | - |
| 56 | No robots.txt (404) | CONFIRMED | GET https://portal.registryagency.bg/robots.txt -> 404, text/html, 18,641 bytes ("Страницата не е намерена - ЕПЗЕУ") | - |
| 57 | The licence of the open data record is not in the EU copy | CONFIRMED | Record 5334: no licence, no distribution, no contact point, no publisher | - |
| 58 | High-value: `is_hvd` false; data.europa.eu lists no Bulgarian dataset in "Companies and company ownership" | CONFIRMED | Record 5334: `is_hvd` false. https://data.europa.eu/api/hub/search/search?q=&facets={"country":["bg"],"is_hvd":["true"]} -> 200, 1,416 bytes: `count` 0 - no Bulgarian high-value dataset in any category | - |
| 59 | Which of the eight minimum attributes the open data carries, and whether a website or e-mail is among them, could not be established | UNVERIFIED | Still so: no file in the EU copy; data.egov.bg 403 | - |
| 60 | The record: issued 2022-01-14, modified 2026-08-13 | CONFIRMED | Record 5334: `catalog_record` issued 2022-01-14T09:59:24Z, modified 2026-08-13T22:11:47Z | - |
| 61 | `/CR/services` (20,323 bytes): the list of services is filled by script | UNVERIFIED | Not requested again | - |
| 62 | A newspaper reported in 2016 that the whole register could be downloaded as XML from the open data portal, and in 2015 that the data protection commission had blocked such a release (third party) | UNVERIFIED | A web search lists both: capital.bg, 2016-04-19 "Държавата отвори данните от Търговския регистър" (summary: "Пълната информация от Търговския регистър вече може да бъде изтеглена свободно в .xml формат от портала opendata.government.bg"), and 2015-08-14 "Тъмен регистър". Not opened; today's files unreachable | - |
| 63 | Applicant-tracking vendors: none listed | CONFIRMED | The table has no vendor row; nothing to check | - |
| 64 | Links to employers' own pages: none in a free source a program may read | NOT DISPROVED | Nothing found today either. EURES (EU-wide file) carries the employer's website | - |
| 65 | DEV.BG "Компании" (https://dev.bg/company/): IT employers by technology | CONFIRMED | Home page: "Компании", "Компании с отворени позиции", "Всички компании" and 71 links under `/company/`. No profile was opened | - |
| 66 | Karieri.bg lists a sitemap of companies (`sitemap_company.xml`) | CONFIRMED | Its robots.txt (claim 46); not requested | - |
| 67 | Archives of past adverts: none found | NOT DISPROVED | data.europa.eu (claim 6): nothing. The Administrative Register's reports cover notices of competitions from 2012 (see "Found beyond the research") - public posts only, and only the report forms were seen | - |
| 68 | Paid: APIS "Фирмена информация": "Информация от публичните регистри за търговците, юридически лица с нестопанска цел и субектите по Регистър Булстат, данни за фирмени и маркетингови анализи" | CONFIRMED | https://www.apis.bg/bg/registrovi-produkti -> 200, text/html, 24,640 bytes: that sentence, then "АПИС Регистър+", "Фирмен анализ", "Регистър API" | - |
| 69 | Paid: APIS's prices not read (`/bg/ceni`) | CORRECTED | https://www.apis.bg/bg/ceni -> 200, text/html, 126,554 bytes: the prices quoted in the corrections; "Посочените цени са за крайни клиенти ... за вътрешни нужди на даден потребител. В случай, че данните от пакетите влизат в системи, които купувачът ще предоставя на други свои клиенти, цените се удвояват!"; "В рамките на едногодишния абонамент за пакетите „Основен“ и „Корпоративен“, могат да се извлекат данни за максимум 100 000 субекта" | From 880,00 лв. / 449,94 € a year without VAT (Регистър+ WEB, one licence); API from 600,00 лв. / 306,78 € |
| 70 | The Registry Agency sells no paid data product that was seen | NOT DISPROVED | Portal home and e-Justice page: certificates and copies only (fees per page) | - |
| 71 | A paid feed of Bulgarian job postings on a cloud marketplace (search result; left to the EU-wide pass) | UNVERIFIED | Not looked for | - |

## For a personal job search and applications

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| Административен регистър - competitions for civil-service posts (iisda.government.bg) | yes | Terms protect the site's information only "доколкото не съставляват обществена информация"; no clause on robots; robots.txt closes nothing to agents it does not name (curl is not named). Civil-service posts only |
| Employment Agency - vacancy web service / www.az.government.bg | unclear | The record names no address or licence; the host fails the TLS handshake; nothing read |
| data.egov.bg (national open data portal) | unclear | 403 to this client; nothing read |
| Zaplata.bg | unclear | No clause on robots; but "забранява се по всякакъв начин възпроизвеждането ... без изрично писмено съгласие" (reproduction in any way forbidden without written consent); robots.txt closes `/search/` |
| DEV.BG (adverts and company directory) | yes | 2.6 forbids copying only "за цели, различни от или несъвместими с ползването на Услугите и с предназначението на Сайта" - a job search is the site's purpose; no clause on robots; robots.txt closes only an events address |
| Jobs.bg | unclear | Cloudflare challenge (403); nothing read |
| Karieri.bg | no | robots.txt: "User-agent: *" / "Disallow: /viewadv" - the advert pages (`/viewadv/rabota/<id>_<slug>/`, by the addresses search engines list); terms not read |
| Indeed | no | Its terms (EU-wide file) |
| LinkedIn | no | Its user agreement (EU-wide file) |
| EURES (Bulgarian vacancies) | yes | See the EU-wide file |
| Commercial Register - look-ups on portal.registryagency.bg | unclear | Free, one company at a time; terms allow loading or printing single pages; nothing on programs |
| Commercial Register - open data record (data.egov.bg) | unclear | No file or licence in the EU copy; the portal answers 403 |
| Commercial Register certificates | no | Paid: "BGN 5.00 for the first page" (e-Justice) |
| APIS Регистър+ / Регистър API | no | Paid: "Регистър API - Стартов пакет ... 600,00 лв." (306,78 €) a year without VAT |

## Found beyond the research

- **The Administrative Register's legal page** (https://iisda.government.bg/legal_information): copyright only on
  what is not public information; no word on robots. See the corrections.
- **The Administrative Register keeps reports of notices back to 2012**: https://iisda.government.bg/competitions/reports_competitions
  lists "Обяви за конкурси за период", "... по години, месеци, администрации и статуси", "... по години,
  длъжности и статуси" and others; the form "по години и статуси" offers the years 2012 to 2026. Only the forms
  were seen (no report was run): a possible archive of civil-service notices with the administration and the
  post named.
- **data.europa.eu lists no Bulgarian high-value dataset at all** (`count` 0 for Bulgaria with `is_hvd` true),
  so the Commercial Register is not published there as a high-value dataset.
- **The Commercial Register's look-ups are free to everyone** (e-Justice page), and the certificate fees are
  published there in BGN.
- **APIS sells a register API** ("Регистър API - Приложно-програмен интерфейс за интеграция на данните от
  продукта АПИС Регистър+ със системи на потребителите"), priced per year from 600,00 лв. / 306,78 € without VAT,
  doubled when the data goes into systems sold on to others.
- **Zaplata.bg's advert addresses** have the form `/<category>/<town>/<number>/<slug>/` (for example
  `/proizvodstvo/sofia/706032/opakovchik-kozmetika/`), each with a time of publication on the home page; they are
  not closed by robots.txt.
- **Karieri.bg's advert pages are under `/viewadv/`** (search results list addresses such as
  `https://www.karieri.bg/viewadv/rabota/39817_dnevnik_tursi_pomoshtnik-redaktor/`), which its robots.txt closes to
  every agent; Karieri.bg is part of "Капитал Кариери" by the same results.
- **The 2014 address `/prl/srm/`** is the employers' form for announcing vacancies, not a list for job seekers.
