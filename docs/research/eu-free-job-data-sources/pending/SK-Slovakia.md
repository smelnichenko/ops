# Slovakia (SK) - sources for future investigation

Date: 2026-11-28

| Hosts | Source | What it would give | Why it is not included | What would settle it | Obstacle |
|---|---|---|---|---|---|
| www.sluzbyzamestnanosti.gov.sk | Služby zamestnanosti - the employment-services portal (Ministry of Labour, Social Affairs and Family) | live vacancies reported to the employment services and offers taken over from other boards, with a link out to those boards (`urlExternyPortal`) | no terms of use found (the footer links privacy, cookies and accessibility only); robots.txt closes only `/pracovne-ponuky/*/reagovat`; the open-data file on the include list is the documented way to the vacancies reported there | ask the Ministry of Labour, Social Affairs and Family whether a program may read the portal's search pages for one person's own job search | terms-unclear |
| open.slovensko.sk | Register výberových konaní - civil-service selection procedures (central government portal) | civil-service vacancies and, by a search summary, an archive of results (`https://open.slovensko.sk/VK`) | the host timed out (30 s) for both passes; nothing read | open https://open.slovensko.sk/VK in a browser and look for a feed, an export and terms of use | unverified |
| itas.sk | ITAS (IT Asociácia Slovenska) member list | 100 member companies of the IT association, one page each (`https://itas.sk/clenovia/`, `https://itas.sk/clen/<name>/`) | no terms of use or robots.txt read; the member pages were not opened | read itas.sk's terms of use and robots.txt in a browser | terms-unclear |
