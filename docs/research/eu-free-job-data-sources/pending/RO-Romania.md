# Romania (RO) - sources for future investigation

Date: 2026-12-12

| Hosts | Source | What it would give | Why it is not included | What would settle it | Obstacle |
|---|---|---|---|---|---|
| posturi.gov.ro, oc.gov.ro | posturi.gov.ro - Guvernul României, Direcția pentru Tehnologia Informației | live vacant contractual posts of all public bodies (2,623 on 2026-12-12), each with institution, place, deadline, full text, employer's contact; JSON per advert (`/wp-json/wp/v2/pg_job/<id>`) and JobPosting markup | the terms the site points to, `http://oc.gov.ro/termeni-si-conditii-2/`, could not be read (oc.gov.ro answered 500 "Access denied!"); the JSON interface is not documented | read the terms at http://oc.gov.ro/termeni-si-conditii-2/ in a browser | terms-unclear |
| www.anofm.ro, mediere.anofm.ro | ANOFM - Agenția Națională pentru Ocuparea Forței de Muncă (National Agency for Employment) | live vacancies notified to the employment agency | both hosts timed out (30 s) on both passes; nothing read | request https://www.anofm.ro/robots.txt from a network address in Romania | unverified |
| arhivaposturi.gov.ro | Archive of public posts linked from posturi.gov.ro | past vacant posts of public bodies | answered 403 "Forbidden" on both passes; years, size and fields unknown | open https://arhivaposturi.gov.ro/cauta-in-arhiva/ in a browser and read its terms | refused |
| www.ejobs.ro | eJobs - sitemap of expired adverts | past adverts of a national job board, by `https://www.ejobs.ro/sitemap-expired-listings.xml` (listed in robots.txt) | the home page answered 403 (Cloudflare) on both passes; terms and publisher unread; the sitemap was not requested | read eJobs' terms in a browser | refused |
| www.onrc.ro | ONRC - free part of RECOM and the e-services portal | company look-ups with a free user account (per the e-Justice page) | the register's site showed a maintenance notice; the conditions of the free account were not read | open www.onrc.ro after the maintenance and read the conditions of the free user account | unverified |
