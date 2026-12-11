# Bulgaria (BG) - explicitly prohibited sources

Status: first pass - not yet independently checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| zaplata.bg, www.zaplata.bg | Zaplata.bg („РЕЗОН” ООД) | reproducing, altering, deleting, publishing, distributing or disclosing the materials on the site in any way without the right holder's express written consent | "Всички съдържащи се материали поместени в сайта на Zaplata.bg са изключителна собственост на „Резон” ООД, забранява се по всякакъв начин възпроизвеждането, променянето, заличаването, публикуването, разпространяването и разгласяването, включително наподобяването на поместените материали или вида на сайта, без изрично писмено съгласие на носителя на правата" | https://www.zaplata.bg/terms/ | terms |

Notes for the reader of this file (not rows):
- Zaplata.bg's terms were read whole, in Bulgarian; they have no clause on robots, scripts or automated
  queries. The row rests on the ban on reproduction ("възпроизвеждането"). Its robots.txt also closes to every
  agent "/search/" and "/printadvert/" ("User-agent: *" / "Disallow: /printadvert/" / "Disallow: /search/"), and
  leaves advert and list pages open.
- Rules that name particular agents only, not rows: iisda.government.bg (Administrative Register) sets
  "Disallow: /" for about 120 named tools, among them "Wget", "Python-urllib", "httplib" and "ia_archiver",
  while every other agent is closed out of "/404" only - a program that announces itself under one of those
  names is shut out. Karieri.bg sets "Disallow: /" for CCBot, GPTBot, ChatGPT-User, Google-Extended, FacebookBot
  and Omgilibot. DEV.BG sets "Disallow: /" for JoobleBot.
- Left out on purpose: DEV.BG - its terms (2.6) forbid copying content "за цели, различни от или несъвместими с
  ползването на Услугите и с предназначението на Сайта" (for purposes other than or incompatible with the use of
  the services and the site's purpose) without written consent: a limit by purpose, with nothing on robots.
  The Registry Agency's portal - copyright notice that allows loading and printing single pages; no clause on
  robots; no robots.txt. Karieri.bg - its robots.txt closes "/viewadv", "/show" and account addresses to every
  agent, but what those addresses hold was not seen (the site answered 403 to a page request), so no row.
  data.egov.bg (403 twice), www.jobs.bg (challenge page), www.az.government.bg (TLS handshake failure):
  technical refusals, no clause read.
- Indeed and LinkedIn are the same in every country and go in the EU-wide file.
