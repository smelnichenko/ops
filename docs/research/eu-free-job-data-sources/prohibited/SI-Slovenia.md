# Slovenia (SI) - explicitly prohibited sources

Status: checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| ess.gov.si, www.ess.gov.si, poiscidelo.si, www.poiscidelo.si, zadelodajalce.si, www.zadelodajalce.si, trgdela.si, esvetovanje.ess.gov.si, kaminkako.si, www.kaminkako.si, sdg.ess.gov.si | Zavod RS za zaposlovanje (Employment Service of Slovenia) - its websites, applications, portals and programmes, PoiščiDelo.si included | automated interventions, queries or other robots that automatically obtain data from, intervene in or communicate with the service's websites, applications, portals or programmes; meta-search except with general web search engines | "Prepovedana je uporaba avtomatskih posegov, poizvedb ali drugih robotov, ki avtomatsko pridobivajo podatke s spletnih strani Zavoda, iz spletnih aplikacij, portalov ali programov Zavoda ali na drugačen način avtomatsko posegajo v spletne strani, aplikacije, portale ali programe ali komunicirajo z njimi. Prepovedano je meta iskanje po spletnih straneh, aplikacijah, portalih in programih Zavoda, razen iskanja z uporabo splošnih spletnih iskalnikov." | https://www.ess.gov.si/splosni-pogoji/ | terms |

Notes for the reader of this file (not rows):
- The clause was read in the Slovenian original and in the English version
  (https://www.ess.gov.si/en/general-terms-and-conditions , "Last update: December 2025": "It is prohibited to
  use automated browsing, searching or other robots that automatically obtain data from the ESS’s website, from
  web applications, portals or programmes of the ESS [...]"). The English version ends the second sentence with
  "general web browsers"; the original says search engines.
- Hosts: the terms name the sites the service "je oblikoval in ureja" - "www.ess.gov.si, www.PoisciDelo.si,
  www.ZaDelodajalce.si, https://trgdela.si/, https://esvetovanje.ess.gov.si/, www.KamInKako.si in
  https://sdg.ess.gov.si" (the English version lacks trgdela.si). They are listed here in lower case, the four
  given with "www" also without it. Only www.ess.gov.si was requested.
- robots.txt of www.ess.gov.si admits every agent ("User-agent: *", "Allow: /") and closes only technical
  paths and parameter addresses - the terms are the stricter text and the row rests on them.
- Left out on purpose: GOV.SI's vacancy collection (legal notice not read; robots.txt closes `/admin`,
  `/resources`, `/pomoc` only); MojeDelo.com (terms unreadable - a script page; robots.txt closes advert
  previews only); Optius.com (its terms, read today, have no clause on robots; point 14 forbids copying the
  portal's content without written permission but allows "tiskanje in nalaganje vsebin z namenom branja in
  uporabe za nekomercialne namene", so reading for one's own use is not forbidden; robots.txt closes `/admin`
  only); Deloglasnik.si (HTTP 403 for the researcher - a technical refusal, no clause read); the open data
  portal podatki.gov.si (HTTP 407 - a technical refusal); AJPES's business register (paid beyond a basic list:
  unavailable, not prohibited); Bizi (a paid product).
- Indeed and LinkedIn are the same in every country and go in the EU-wide file.
