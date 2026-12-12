# Finland (FI) - included sources

Date: 2026-11-28 (Vantaa); 2026-12-12 (company register)

| Hosts | Source | What it gives | How to read it | Key | Why it is allowed | Kind |
|---|---|---|---|---|---|---|
| gis.vantaa.fi | City of Vantaa open vacancies REST API (Vantaan konsernijohdon ja elinvoiman toimiala) | live vacancies of the City of Vantaa, 65 on 2026-11-28: organisation, occupational field, task title, address, application end date, coordinates, link to the advert; no description or salary | JSON REST API, `https://gis.vantaa.fi/rest/tyopaikat/v1` (counts), `/v1/kaikki` (all), `/v1/<field>/<id>`; radius and bounding-box filters; documented at `https://gis.vantaa.fi/rajapinnat/tyopaikat` | none | "Creative Commons Attribution 4.0" (`license_id: cc-by-4.0` on catalogue record 32237f05-0d0e-4eb4-9638-001cd32cfaa5) | vacancies |
| avoindata.prh.fi | YTJ open data - Patentti- ja rekisterihallitus, PRH (Finnish Patent and Registration Office) | basic data on every company in the Trade Register or pending: business ID, EUID, names, main line of business code, registered website, form, status, addresses, dates; no e-mail, telephone or sole traders | JSON API `https://avoindata.prh.fi/opendata-ytj-api/v3/companies` (100 a page) and one daily bulk file `https://avoindata.prh.fi/opendata-ytj-api/v3/all_companies` (zip, about 98 MB) | none | "Tiedot ovat vapaasti käytettävissä Creative Commonsin Nimeä 4.0 Kansainvälinen -lisenssin ehtojen mukaisesti."; "maksuttomia" | company-register |
