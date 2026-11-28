# Slovenia (SI) - explicitly prohibited sources

Status: first pass - not yet independently checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| ess.gov.si, www.ess.gov.si, poiscidelo.si, www.poiscidelo.si | Zavod RS za zaposlovanje (Employment Service of Slovenia) - website, applications and portals, PoiščiDelo.si included | automated browsing, searching or other robots that automatically obtain data from, browse or communicate with the service's website, applications, portals or programmes; meta-search except through general web browsers; copying of published information without written permission | Section 3: "It is prohibited to use automated browsing, searching or other robots that automatically obtain data from the ESS's website, from web applications, portals or programmes of the ESS or in some other way automatically browse the website, applications, portals or programmes or communicate with them. Meta searching on the website, applications, portals and programmes of the ESS is prohibited, except for searching through the use of general web browsers." | https://www.ess.gov.si/en/general-terms-and-conditions | terms |

Notes for the reader of this file (not rows):
- The clause was read in the English version of the terms ("Last update: December 2025"); the Slovenian
  original was not opened. The terms name the portal PoiščiDelo.si as one of the service's portals; the hosts
  poiscidelo.si and www.poiscidelo.si are listed on that ground and were not requested. robots.txt of
  www.ess.gov.si admits every agent ("User-agent: * Allow: /") and closes only technical paths - the terms are
  the stricter text.
- Left out on purpose: GOV.SI's vacancy collection (terms not read; robots.txt closes `/admin`, `/resources`,
  `/pomoc` only); MojeDelo.com (terms unreadable - a script page; robots.txt closes advert previews only);
  Optius.com (terms not read; robots.txt closes `/admin` only); Deloglasnik.si (HTTP 403 - a technical refusal,
  no clause read); the open data portal podatki.gov.si (HTTP 407 on its catalogue API - a technical refusal);
  AJPES's business register (paid beyond a basic list: unavailable, not prohibited).
- Indeed and LinkedIn are the same in every country and go in the EU-wide file.
