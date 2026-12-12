# Croatia (HR) - included sources

Date: 2026-12-12

| Hosts | Source | What it gives | How to read it | Key | Why it is allowed | Kind |
|---|---|---|---|---|---|---|
| sudreg-data.gov.hr | Sudski registar (court register) open data API - Ministarstvo pravosuđa, uprave i digitalne transformacije | basic data on every registered company: register and tax numbers, names, seat address, legal form, main activity code, status, dates, e-mail addresses (not validated); no website, telephone or staff | JSON API `https://sudreg-data.gov.hr/api/javni` (`/subjekti`, `/tvrtke`, `/sjedista`, `/email_adrese`, `/pretezite_djelatnosti`, ...), whole tables by page (`offset`, `limit`, `snapshot_id`) or one subject by `/detalji_subjekta`; OAuth2 client credentials from `https://sudreg-data.gov.hr/api/oauth/token`; refreshed every working day | free self-service | "license_title: Otvorena dozvola (OD)" on the catalogue record `sudski-registar` (https://data.gov.hr/ckan/api/3/action/package_show?id=sudski-registar); no price named | company-register |
