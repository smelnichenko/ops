# Bulgaria (BG) - included sources

Date: 2026-12-12

| Hosts | Source | What it gives | How to read it | Key | Why it is allowed | Kind |
|---|---|---|---|---|---|---|
| iisda.government.bg | Административен регистър (Administrative Register) - notices of competitions for civil-service posts (Administration of the Council of Ministers) | live notices of civil-service competitions, 71 on 2026-12-12: post, unit, administration, number of places, kind of employment, deadline; civil service only | HTML pages, server-rendered, no feed: list `https://iisda.government.bg/competitions/competitions_list/all_competitions`, one notice `/competitions/competitions_list/competition/<number>`; robots.txt shuts out 124 named tools, among them "Wget", "Python-urllib", "httplib" | none | copyright covers the site's information only "доколкото не съставляват обществена информация"; no clause on robots (https://iisda.government.bg/legal_information) | vacancies |
| dev.bg | DEV.BG („Дев България” ООД) - IT job board and company directory | live IT vacancies by category (Backend Development 292 on 2026-12-12) and a directory of IT employers | HTML pages, no feed: `https://dev.bg/jobs/`, `https://dev.bg/company/jobs/<category>/`, `https://dev.bg/company/` | none | 2.6 forbids copying only "за цели, различни от или несъвместими с ползването на Услугите и с предназначението на Сайта"; no clause on robots (https://dev.bg/terms/, 17.08.2026) | vacancies |
