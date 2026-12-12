# Bulgaria (BG) - explicitly prohibited sources

Status: checked - the Zaplata.bg row confirmed by the Southeast Europe check (check/BG-Bulgaria.md, claims 31-33); the Karieri.bg row added by it (claim 46)
Date: 2026-12-12

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| zaplata.bg, www.zaplata.bg | Zaplata.bg („РЕЗОН” ООД) | reproducing, altering, deleting, publishing, distributing or disclosing the materials on the site in any way without the right holder's express written consent | "Авторско право": "Всички съдържащи се материали поместени в сайта на Zaplata.bg са изключителна собственост на „Резон” ООД, забранява се по всякакъв начин възпроизвеждането, променянето, заличаването, публикуването, разпространяването и разгласяването, включително наподобяването на поместените материали или вида на сайта, без изрично писмено съгласие на носителя на правата на probook - „Резон” ООД." | https://www.zaplata.bg/terms/ | terms |
| www.karieri.bg | Karieri.bg (Капитал Кариери) | for every agent: the advert pages under /viewadv, and /show, /selection, /uploads, /404, /user/* and the company- and candidate-account addresses (/company/edit-info, /company/jobs, /company/plan, /candidate/resume and the like); the rest of the site stays open ("Allow: /") and sitemaps of companies and job positions are offered | "User-agent: *" / "Allow: /" / "Disallow: /viewadv" / "Disallow: /show" / "Disallow: /selection" / "Disallow: /uploads" / "Disallow: /user/*" / "Disallow: /company/jobs" | https://www.karieri.bg/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- Zaplata.bg: the row stays because the clause forbids reproduction ("възпроизвеждането") in any way, not only
  publishing or distribution - a ban on copying as such, which PROHIBITED-BRIEF admits. The terms (read whole on
  2026-12-12, no date of last change on the page) have no clause on robots, scripts or automated reading. Its
  robots.txt also closes "/search/" and "/printadvert/" to every agent ("User-agent: *" / "Disallow:
  /printadvert/" / "Disallow: /search/"; three more rules are written as full addresses) and leaves advert and
  list pages open. Both hosts are named because the terms speak of "сайта на Zaplata.bg"; the pages were read on
  www.zaplata.bg.
- Karieri.bg: the row rests on robots.txt alone (read 2026-12-12, Last-Modified 26 Nov 2026); the terms could not
  be read (the site answered the researcher's page request with a challenge, 403). That `/viewadv` holds the
  advert pages is known from the addresses search engines list for the site (for example
  `https://www.karieri.bg/viewadv/rabota/39817_dnevnik_tursi_pomoshtnik-redaktor/`); no such page was requested.
  Rules that name particular agents only: "Disallow: /" for CCBot, GPTBot, ChatGPT-User, Google-Extended,
  FacebookBot, Omgilibot, Omgili and "__usage_ai-training".
- Rules that name particular agents only, not rows: iisda.government.bg (Administrative Register) sets
  "Disallow: /" for 124 named tools, among them "Wget", "Python-urllib", "httplib", "WebCopier", "EmailCollector"
  and "ia_archiver", while every other agent is closed out of "/404" only - curl and Anthropic's agents are not
  named. DEV.BG sets "Disallow: /" for JoobleBot.
- Left out on purpose: the Administrative Register - its legal page (https://iisda.government.bg/legal_information)
  forbids reproducing or using "обектите на закрила" without consent, but the protected information is only that
  which is not public information ("доколкото не съставляват обществена информация"); the competition notices
  are public information, and there is no clause on robots. DEV.BG - its terms (2.6, "Последна дата на
  актуализация: 17.08.2026 г.") forbid copying content only "за цели, различни от или несъвместими с ползването на
  Услугите и с предназначението на Сайта": a limit by purpose, with nothing on robots; its robots.txt closes to
  every agent only an events-calendar address (`/ит-събития/action~*`). The Registry Agency's portal - its terms
  allow loading and printing single pages ("Вие може да зареждате или да отпечатвате отделни страници и/или
  раздели"), say nothing on robots, and there is no robots.txt (404). data.egov.bg (403 again), www.jobs.bg
  (Cloudflare challenge again) and www.az.government.bg (TLS handshake failure again): technical refusals, no
  clause read. APIS (apis.bg): a paid product, not prohibited.
- Indeed and LinkedIn are the same in every country and go in the EU-wide file.
