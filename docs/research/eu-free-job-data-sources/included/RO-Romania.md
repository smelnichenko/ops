# Romania (RO) - included sources

Date: 2026-12-12

| Hosts | Source | What it gives | How to read it | Key | Why it is allowed | Kind |
|---|---|---|---|---|---|---|
| data.gov.ro | "Firme înregistrate la Registrul Comerțului" - Oficiul Național al Registrului Comerțului (ONRC) on the national open data portal | basic data on every registered firm: registered office, status (`od_stare_firma.csv`), authorised CAEN activities (`od_caen_autorizat.csv`), legal representatives, branches of foreign companies; no contact field named | bulk CSV, monthly, one dataset per edition (newest `https://data.gov.ro/dataset/firme-03-12-2026`, `od_firme.csv` 698,962,892 bytes); robots.txt closes the catalogue API and asks "Crawl-Delay: 10" | none | `"schema:license": "https://creativecommons.org/licenses/by/4.0/"` in the dataset page's markup | company-register |
