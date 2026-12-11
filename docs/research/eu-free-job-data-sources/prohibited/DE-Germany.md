# Germany (DE) - explicitly prohibited sources

Status: checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| arbeitsagentur.de, www.arbeitsagentur.de, rest.arbeitsagentur.de, jobcenter.digital, familienkasse.de, you-connect.de, mein-now.de, studiencheck.de | Bundesagentur für Arbeit - Jobsuche and the agency's other web offers | robots, web spiders or similar technologies; unauthorised setting up or use of communication or programming interfaces to read out the content of the portal or the apps for collecting and analysing data | 2a(3) "Aktivitäten, die nicht dem vorgesehenen Nutzen des Portals und der Apps dienen und zu einer hohen Belastung der Infrastruktur führen können, sind zu unterlassen. Es ist insbesondere nicht zulässig: Robots, Webspider oder ähnliche Technologien einzusetzen" and "unautorisiert Kommunikations- bzw. Programmierschnittstellen einzurichten oder zu nutzen und so Inhalte des Portals oder der Apps zum Zweck der Datensammlung und -auswertung auszulesen" (terms as of "Stand 10.11.2026") | https://www.arbeitsagentur.de/nutzungsbedingungen | terms |
| kleinanzeigen.de, www.kleinanzeigen.de | Kleinanzeigen (jobs section) | crawlers, spiders, scrapers or other automated mechanisms to access the services and collect content, without Kleinanzeigen's express written consent | § 5 "ohne die ausdrückliche schriftliche Zustimmung von Kleinanzeigen Crawler, Spider, Scraper oder andere automatisierte Mechanismen zu nutzen, um auf die Kleinanzeigen-Dienste zuzugreifen und Inhalte zu sammeln" | https://themen.kleinanzeigen.de/nutzungsbedingungen/ | terms |
| xing.com, www.xing.com | XING (jobs) | for every agent: crawling the job search (`/jobs/search/`, `/jobs/search?`), the external-application addresses (`*/external-application`) and the site's own interfaces (`/graphql/`, `/xing-one/api`); the single job advert pages are not closed | "User-agent: *", "Disallow: /jobs/search/", "Disallow: /jobs/search?*", "Disallow: */external-application", "Disallow: /graphql/", "Disallow: /xing-one/api" | https://www.xing.com/robots.txt | robots.txt-partial |
| service.bund.de, www.service.bund.de | service.bund.de (vacancies of the federal, Länder and municipal administrations) | for every agent: crawling the search pages - vacancies (`/Content/DE/Stellen/Suche/`), authorities and tenders - and `/SiteGlobals/`; the RSS feed of vacancies (`/Content/Globals/Functions/RSSFeed/RSSGenerator_Stellen.xml`) and the advert pages (`/IMPORTE/Stellenangebote/`) are not closed; a delay of 30 seconds between requests is asked | "User-agent: *", "Disallow: /Content/DE/Behoerden/Suche/", "Disallow: /Content/DE/Stellen/Suche/", "Disallow: /Content/DE/Ausschreibungen/Suche/", "Disallow: /SiteGlobals/", "Crawl-delay: 30" | https://www.service.bund.de/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- Every clause above was read by the independent check on 2026-11-28 (check/DE-Germany.md, claims 1, 13, 29,
  35).
- Bundesagentur: the terms were read on www.arbeitsagentur.de; their introduction extends them to "alle
  Angebote, die durch die BA im Rahmen des Webauftritts betrieben (z. B. arbeitsagentur.de, jobcenter.digital,
  familienkasse.de, you-connect.de, mein-now.de) oder integriert (z. B. studiencheck.de) werden", which is where
  the other host names come from; only the first two carry vacancies. `rest.arbeitsagentur.de` is not named in
  the terms: it is a host under arbeitsagentur.de that a community project's documentation (a third party,
  read today) gives as the job search's own data interface - the kind of interface the clause is about. It was
  never requested. The agency's robots.txt closes nothing; the row rests on the terms alone.
- service.bund.de is usable through its feed (the check's verdict is "yes"); the row closes its search pages
  only. Its imprint reserves copyright in protected content and has no clause on automated reading.
- Kleinanzeigen: the terms sit on themen.kleinanzeigen.de and speak of "die Kleinanzeigen-Dienste" of
  kleinanzeigen.de GmbH; the row lists the site itself. Its robots.txt, for every agent, also closes
  `/s-feed.rss`, `/s-suchanfrage.html` and result pages from page 6 on (`/*/seite:6*` and higher).
- XING: the row rests on robots.txt alone; its terms could not be read (https://www.xing.com/terms returns a
  script page without the text).
- Rules that name only particular crawlers, not rows: XING's robots.txt has a group for GPTBot, GPTUser,
  ClaudeBot, Claude-User, Claude-SearchBot, PerplexityBot and Perplexity-User that opens the job search to
  them ("Allow: /jobs/search/") and shuts out CrazyWebCrawler-Spider and the pimeyes.com crawler; Kleinanzeigen's
  gives OAI-SearchBot, GPTBot, ChatGPT-User and PerplexityBot "Allow: /" with lists of their own and shuts out
  zoomRank/2.0; Interamt's shuts YandexBot, Jooblebot, AhrefsBot and MJ12bot out of `/koop/*` and two Meta
  agents out of everything. They do not bind the operator's own program.
- StepStone.de is not a row. Its terms (the PDF of 6 November 2025, pages 1-11 of 22 read) forbid scraping only
  for other ends - 4.3.4 "Scraping- oder vergleichbare Techniken zu benutzen, um Inhalte zu erfassen und für
  einen anderen Zweck zu verwenden, wieder zu veröffentlichen oder auf andere Art als den vorgesehenen Zweck der
  Dienstleistungen zu nutzen" - and say the services are "nur für die individuelle Arbeitssuche" (1.2). Its
  robots.txt was not read by the check (the three requests went to the terms); the research says it closes
  result lists and query addresses to every agent, which is unconfirmed.
- Interamt is not a row: its robots.txt closes `/cms/` (static pages, the terms among them) to every agent, not
  the application that holds the vacancies; its terms are unread for that reason.
- Left out on purpose: the commercial register (usage rules known from third parties only; not a job source);
  softgarden, d.vinci and JOIN (a key or token issued to the employer: unavailable, not prohibited);
  www.personio.de, support.dvinci.de, www.startbase.de and openregister.de (429 or 403: technical refusals, no
  clause read); stellenmarkt.de (feeds offered; terms silent).
- Indeed and LinkedIn are the same in every country and go in the EU-wide file. The check read both today:
  Indeed's German terms at https://de.indeed.com/legal ("Letzte Aktualisierung: 29. Juni 2026") and LinkedIn's
  User Agreement ("Effective on November 3, 2025", 8.2), word for word as that file quotes them.
