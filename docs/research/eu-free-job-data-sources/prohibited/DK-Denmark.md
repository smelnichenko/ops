# Denmark (DK) - explicitly prohibited sources

Status: checked
Date: 2026-11-28 (Ofir row); 2026-12-12 (CVR row)

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| ofir.dk, www.ofir.dk | Ofir (site closed, per the Internet Archive copy of 2026-10-10) | all crawling (robots.txt Disallow: / for every agent; only /.well-known/ is allowed) | "User-agent: * Allow: /.well-known/ Disallow: /" | https://www.ofir.dk/robots.txt | robots.txt |
| datacvr.virk.dk, cvr.dk, www.cvr.dk | Det Centrale Virksomhedsregister, CVR - the register's free look-ups on cvr.dk (Erhvervsstyrelsen) | crawling the register's digital publications, and any other method of automatic indexing and look-up; look-ups one unit at a time | § 17, stk. 1: "I Det Centrale Virksomhedsregister er der adgang til gratis at foretage enkeltopslag. Opslag kan alene ske for én enhed ad gangen. Det er ikke tilladt at crawle digitale offentliggørelser i Det Centrale Virksomhedsregister eller anvende andre metoder til automatisk indeksering og opslag." (BEK nr. 1243 af 29. august 2022 om Det Centrale Virksomhedsregister og data.virk.dk, issued by Erhvervsstyrelsen) | https://www.retsinformation.dk/eli/lta/2022/1243/pdf | terms |

Notes for the reader of this file (not rows):
- Ofir is both closed and prohibited: the robots.txt was read live (200, the whole file is the three lines
  quoted); the archived front page answers 410, "Ofir.dk er lukket, besøg Jobindex i stedet". The row rests on
  the robots.txt.
- The CVR row confirms the candidate reported by the first pass of the employer route. The clause is not a page of
  terms but the register's own rule: § 17 of the executive order on the register, issued by Erhvervsstyrelsen (the
  register's owner) and read on retsinformation.dk, the state's official law site. The first pass read the same
  words in BEK nr. 2086 of 10 December 2020, which BEK nr. 1243/2022 repealed (§ 19, stk. 2); the amendments of
  2023 (BEK nr. 1287) and 2025 (BEK nr. 988) leave § 17 unchanged.
- Hosts of the CVR row: the clause names the register, not a host. Erhvervsstyrelsen says the register's data are
  published "bl.a. via CVR.dk"; `cvr.dk` and `www.cvr.dk` answer 301 to `https://datacvr.virk.dk/`, where the
  look-ups are. Not in the row: the credentialed system-to-system access (`distribution.virk.dk`), which § 15 opens
  to "samtlige enheder" for users the authority gives a personal password, and Datafordeleren - access by
  credentials, not prohibited by § 17.
- `datacvr.virk.dk/robots.txt` (read 2026-12-12) gives every agent "Crawl-delay: 10" and disallows `/visninger/`,
  `/offentliggorelse/`, `/produkter/`, `/search/` and other paths, but not the company pages; the row rests on § 17,
  not on robots.txt. Pages of `datacvr.virk.dk` other than robots.txt answered 403 with a challenge page.
- Left out on purpose: Jobindex and it-jobbank.dk (no clause on automated reading in the terms; robots.txt
  closes `/api/` and paged or filtered search addresses, not the site; Jobindex's also shuts out three named
  agents);
  jobbank.dk (pages answered 500, terms unread; robots.txt closes some paths only); Jobnet (no terms for
  readers, no robots.txt); STAR's JobannonceService (by signed agreement only: unavailable, not prohibited);
  Workindenmark (no robots.txt, no terms of use); DanskCVR API and HR-ON Recruit's feeds (paid or by key:
  unavailable, not prohibited).
