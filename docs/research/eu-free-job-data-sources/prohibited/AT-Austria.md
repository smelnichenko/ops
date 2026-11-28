# Austria (AT) - explicitly prohibited sources

Status: checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| jobs.ams.at | AMS - "alle jobs" | automated mechanisms of any kind; only one's own manual search is allowed | "Sie dürfen "alle jobs" ausschließlich zur eigenen, manuellen Suche nach Stellenangeboten verwenden. Keinesfalls dürfen automatisierte Mechanismen verwendet werden, beispielsweise um Daten der gelisteten Stellenangebote für Ihre eigenen Zwecke zu verwenden." | https://www.ams.at/arbeitsuchende/arbeitslos-was-tun/jobsuche-online-und-mobil/ams-jobsuche-hilfe | terms |
| karriere.at, www.karriere.at | karriere.at | every form of automated evaluation ("automatisierte Auswertung") of the platform; its information only for the personal job search and private use | "Du darfst die Informationen auf unserer Website bloß für deine persönliche Jobsuche und den privaten Gebrauch verwenden. Sämtliche Formen der automatisierten Auswertung unserer Plattform sind verboten." | https://www.karriere.at/nutzungsbedingungen | terms |
| willhaben.at, www.willhaben.at | willhaben (jobs section) | copying, editing, distributing, publishing or otherwise using the displayed content without the rights holders' prior consent, copying by robot or crawler technology or other automatic mechanisms included; in robots.txt: spiders, search robots or other automatic methods to access the site, unless willhaben has given access | "Die auf willhaben angezeigten Inhalte dürfen ohne vorherige Zustimmung der Rechteinhaber weder kopiert, bearbeitet, verbreitet, veröffentlicht oder öffentlich zur Verfügung gestellt werden (Online-Veröffentlichung) noch in sonstiger Weise genutzt werden. Dies gilt auch für ein Kopieren durch "Robot/Crawler" Suchmaschinentechnologien oder durch sonstige automatische Mechanismen (siehe auch Punkt 8 Urheberrecht der AGB)."; robots.txt (https://www.willhaben.at/robots.txt), opening comment: "# It is expressively forbidden to use spiders, search robots or other automatic methods to access willhaben.at. Only if willhaben.at has given such access is allowed." | https://www.willhaben.at/iad/nutzungsbedingungen | terms |
| stepstone.at, www.stepstone.at | StepStone.at | for every agent: crawling the result lists (`/5/ergebnisliste.html`, `/5/resultlistpage`), the search pages (`/5/job-search-simple.html`, `/5/advanced-job-search.html`), the apply address (`/5/jobapply`), the lists `/jobs/vollzeit/*`, `/jobs/teilzeit/*` and `/jobs/home-office/*`, the job agent and `/public-api/`, and every address with a query string (`/?*`, `/*?*`, `/jobs/*?*`) except a job search with the one parameter `q` (`/jobs/*?q=*`); single advert pages without a query string are not closed | "User-agent: *", "Disallow: /?*", "Disallow: /5/advanced-job-search.html", "Disallow: /5/ergebnisliste.html", "Disallow: /5/job-search-simple.html", "Disallow: /5/jobapply", "Disallow: /5/resultlistpage", "Disallow: /jobagent/", "Disallow: /*?*", "Disallow: /jobs/vollzeit/*", "Disallow: /jobs/teilzeit/*", "Disallow: /jobs/home-office/*", "Disallow: /jobs/*?*", "Allow: /jobs/*?q=*", "Disallow: /jobs/*?q*&*", "Disallow: /public-api/" | https://www.stepstone.at/robots.txt | robots.txt-partial |
| jobboerse.gv.at, www.jobboerse.gv.at | Jobbörse der Republik Österreich (federal public service) | for every agent: crawling `/statische-jobsuche` (by its name a static job search; not opened) and `/bundensinterne-ausschreibungen` (by its name the postings internal to the federal service; not opened); the rest of the site is not closed, and the vacancy search application on bund.jobboerse.gv.at is not closed by that host's own robots.txt | "User-agent: *", "Disallow: /bundensinterne-ausschreibungen", "Disallow: /statische-jobsuche" | https://www.jobboerse.gv.at/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- Every clause above was read by the independent check on 2026-11-28 (check/AT-Austria.md, claims 1, 8, 21,
  25, 27, 29).
- AMS: the clause is in the help page of "alle jobs" on www.ams.at and covers that service, which runs on
  jobs.ams.at; the row lists that host only. Its robots.txt (https://jobs.ams.at/robots.txt) says the same for
  unnamed agents - "user-agent: *", "Allow: /public/emps/$", "Disallow: /public/emps/" - and admits one named
  agent, LinkedInBot.
- karriere.at: the terms and robots.txt disagree (robots.txt, "User-agent: *" with an empty "Disallow:", closes
  nothing to unnamed agents); the terms are the stricter text and the row rests on them.
- willhaben: Kind is "terms"; the robots.txt sentence is a written ban in a comment, while its Disallow lines
  for every agent close some addresses only, among them "/jobs/suche?*", "/jobs/suche*?similarAdvert*",
  "/jobs/webapi/", "/webapi/", "/restapi/" and "/rest/".
- StepStone.at: the row rests on robots.txt, whose one group is "User-agent: *" and which opens with the
  comment "Any other use of robots or failure to obey the robots exclusion standards [...] is strictly
  prohibited." Its terms are not a row on their own: 4.3.4 forbids "Scraping- oder vergleichbare Techniken zu
  benutzen, um Inhalte zu erfassen und für einen anderen Zweck zu verwenden, wieder zu veröffentlichen oder auf
  andere Art als den vorgesehenen Zweck der Dienstleistungen zu nutzen", and 1.2 says the services are meant
  "nur für die individuelle Arbeitssuche".
- Jobbörse der Republik Österreich: a narrow row. What the two closed addresses hold is taken from their names
  only. The imprint (https://www.jobboerse.gv.at/impressum/, media owner Bundeskanzleramt) restricts public
  re-use ("nur mit unserer Zustimmung und unter Nennung [...] der Quelle") and has no clause on automated
  reading. The vacancy search itself is the application at https://bund.jobboerse.gv.at/sap/bc/jobs/ ; that
  host's robots.txt reads "User-agent: *", "Disallow: /siteminderagent".
- Rules that name only particular crawlers, not rows: karriere.at shuts out BLEXBot and AhrefsBot;
  firmen.wko.at shuts out 24 named robots (Yandex, Teleport, HTTrack Website Copier and others); willhaben has
  groups for Mediapartners-Google, yahoo-slurp, msnbot and grapeshot. They do not bind the operator's own
  program.
- Left out on purpose: the Firmenbuch's free interface (a token by approved application: unavailable until
  granted, not prohibited) and its paid extracts (paid, not prohibited); WKO Firmen A-Z (its own terms were not
  found - the terms page reached belongs to another service of the chambers; robots.txt closes filter and
  search parameters only; not a job source); the open-data feeds of Stadt Linz and Bundesrechenzentrum (CC BY
  4.0, usable); GISA (free, single lookups).
- Indeed and LinkedIn are the same in every country and go in the EU-wide file; both were read today by the
  Germany check.
