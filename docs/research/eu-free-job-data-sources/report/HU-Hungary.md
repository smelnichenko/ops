## Hungary (HU)

| Readable by a program for own job search | Best source | How to read it | Terms in short | Live vacancies | Full text | Update cycle |
|---|---|---|---|---|---|---|
| Partly | Profession.hu RSS feed: 15 newest adverts only, terms unread | RSS, no key | feed allowed in robots.txt; terms closed to robots | 16,734 on Profession.hu, the publisher's figure | not established | continuous; 15 items span about two hours |

**In short.** No official Hungarian vacancy source could be read by a program: the employment service's portal and the public-service job portal both fail certificate verification, and the EU data portal holds no Hungarian vacancy or company dataset. The one machine-readable vacancy source found is Profession.hu's RSS feed of its 15 newest adverts, which robots.txt admits by name while closing the board's terms pages to robots; with the terms unread it is not on the include list, and Hungary's include list is empty. The company register is free only as one look-up at a time on a script-built page; lists of companies are sold. What most likely trips a developer: a client that verifies certificates gets no answer at all from the state portals (curl error 60, "unable to get local issuer certificate").

[[LISTS]]

### Through the employers

| Company register free | Register and how to get it | Licence | Website or e-mail in the data | Activity codes |
|---|---|---|---|---|
| Partly | e-cegjegyzek.hu free look-up, one company at a time | none read | not established | activities listed; coding not established |

- **Company register:** the free look-up of the Company Information Service (Céginformációs Szolgálat) of the Ministry of Justice, https://www.e-cegjegyzek.hu/?ceginformacio . Per Hungary's text on the European e-Justice Portal (https://e-justice.europa.eu/topics/registers-business-insolvency-land/business-registers-eu-countries/hu_en , last update 19/09/2016), each company's "corporate registration number; company name; head office (székhely); business facility(ies) (telephelyek); branch(es) (fióktelepek); activity(ies); issued share capital; tax number; whether bankruptcy, liquidation or final settlement proceedings have been initiated" is free, searchable "by company name; corporate registration number; tax number", and the stored company extract is updated "on the first day of each week". "Accessing all further content is subject to a charge." The site's front page is a script shell with no text for a plain client; the look-up was not operated, and no bulk file or free API was found. On the investigation list. Lists of companies grouped by chosen criteria ("csoportosított céginformáció") are sold at a tariff published on the service's site (Decree 1/2006. (VI. 26.) IRM § 12), not read; see the paid list.
- **Where links to employers' own pages come from:** none found among free readable sources. Profession.hu's advert addresses carry the employer's name (`https://www.profession.hu/allas/<post>-<employer>-<town>-<number>`), not its site. IVSZ (the ICT association of Hungary), https://ivsz.hu/tagok/ ("Az IVSZ tagvállalatai"), lists member companies, some with a link to their own site (22 distinct outside hosts linked); no terms read, so it is on the investigation list. EURES records name the employer; their website field is often empty (EU-wide section).
- **Past adverts (which employers hire for which skills):** none found. The EU data portal has no Hungarian dataset of adverts, the state portals could not be read, and no search of Kaggle, Zenodo or Hungarian research repositories was made.

| Applicant-tracking vendor | Public feed for an employer's board | Documentation | Check |
|---|---|---|---|
| none examined for Hungary | none found: no vendor documentation for Hungary was read | none | none found |

The vendors documented in the EU-wide section are not tied to a country and apply here too.

### Caveats and recent changes

- The state portals: the Virtual Labour Market Portal (Virtuális Munkaerőpiac Portál, VMP) of the National Employment Service (Nemzeti Foglalkoztatási Szolgálat, NFSZ), https://vmp.munka.hu/ , with https://nfsz.munka.hu/ , and the public-service job portal (Közszolgálati Állásportál), whose old address https://kozigallas.gov.hu redirects to https://kozszolgallas.ksz.gov.hu , all end a request with curl error 60, "SSL certificate problem: unable to get local issuer certificate". Their terms, robots.txt, feeds, fields and volume are unknown. A client with certificate verification switched off was not used.
- No open-data dump, API or feed of the employment service's vacancies was found, on the EU data portal or by two web searches. The EU data portal's 15 Hungarian records for the search are all tables of the Central Statistical Office; no Hungarian dataset there is flagged high-value.
- EURES lists 1,154 vacancies with a workplace in Hungary (a first-pass count of 28 November 2026, not recounted).
- Profession.hu: the feed `https://www.profession.hu/allasok?rss` is RSS 2.0 with `title`, `link`, `guid`, `pubDate` and `description` per item and no employer, place or salary field; every other RSS address, the English edition, the terms pages and their PDF copies, and the imprint (`/impresszum`) are closed to every agent, so neither the terms nor the publisher's name can be read by a robot. The board's robots.txt rule is on the exclude list for the addresses it closes; the Hungarian list and advert pages and the feed are not closed, but with the terms unread the feed is not on the include list.
- CVonline.hu is run by CVO Digital Kft. (its employers' terms, in force from 1 February 2022). Point 2.3 of those terms, "Az önéletrajz adatbázis adatainak kinyerése, illetve lementése automata szoftverekkel nem engedélyezett", binds employer clients and concerns the CV database, not the adverts. The job seekers' terms are unread; robots.txt asks "Crawl-delay: 10".
- No Fluff Jobs' Hungarian edition: robots.txt closes `/hu/posting/` and `/api/` to every agent (row in the Poland exclude list); the advert pages (`/hu/job/...`) are not closed; terms unread.
- Paid: official documents on one company are charged under Decree 1/2006. (VI. 26.) IRM § 9, for example "cégenként 3400 Ft-ot" for an extract and "cégenként 5700 Ft-ot" for a copy; OPTEN sells company databases, contact data and an API on quotation.
- Could not be verified: that the free company look-up sits behind a CAPTCHA, that Hungarian law bars requests yielding all or a large part of the register, and that machine access is sold "by agreement or through a reseller" (all third-party statements); a scraper listing on apify.com describing the VMP portal; press reports of an outage of the public-service portal in July 2023.
- Not looked at: other Hungarian boards, Jooble's Hungarian pages, and the company lists of the tax authority (NAV) and the statistical office (KSH). Indeed and LinkedIn are in the EU-wide section.
