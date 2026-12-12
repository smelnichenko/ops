# Hungary (HU) - sources for future investigation

Date: 2026-11-28

| Hosts | Source | What it would give | Why it is not included | What would settle it | Obstacle |
|---|---|---|---|---|---|
| vmp.munka.hu, nfsz.munka.hu | Virtuális Munkaerőpiac Portál (VMP) - Nemzeti Foglalkoztatási Szolgálat (National Employment Service) | live vacancies registered with the employment service | both hosts end every request with curl error 60, "SSL certificate problem: unable to get local issuer certificate"; terms, robots.txt, feeds and fields are unknown | open https://vmp.munka.hu/ in a browser and read its terms, robots.txt and any feed or export | unverified |
| kozszolgallas.ksz.gov.hu, kozigallas.gov.hu | Közszolgálati Állásportál (public-service job portal) | live vacancies in the public service | kozigallas.gov.hu redirects to kozszolgallas.ksz.gov.hu, which ends every request with curl error 60 (certificate chain not verifiable); nothing read | open https://kozszolgallas.ksz.gov.hu in a browser and read its terms, robots.txt and any feed | unverified |
| www.cvonline.hu | CVonline.hu (CVO Digital Kft.) | live vacancies of a job board | the job seekers' terms were not read; robots.txt is Drupal's default with "Crawl-delay: 10"; the employers' terms (2.3) forbid automated software on the CV database only; no feed found | read the job seekers' terms of www.cvonline.hu in a browser | terms-unclear |
| jobline.hu | Jobline.hu | live vacancies of a job board | terms not read; robots.txt holds only comments on content signals and no rule line; no feed found | read Jobline.hu's terms of use in a browser | terms-unclear |
| www.e-cegjegyzek.hu | Company register free look-up (Céginformációs Szolgálat, Ministry of Justice) | basic data on one company per look-up: number, name, seat, sites, branches, activities, capital, tax number, proceedings | the page is a script shell with no text for a plain client; the look-up was not operated; nothing is offered to programs | operate the look-up at https://www.e-cegjegyzek.hu/?ceginformacio in a browser and read its terms of use | unverified |
| ivsz.hu | IVSZ member list | the ICT association's member companies, some with a link to their own site (`https://ivsz.hu/tagok/`) | no terms of use or robots.txt read | read ivsz.hu's terms of use and robots.txt in a browser | terms-unclear |
