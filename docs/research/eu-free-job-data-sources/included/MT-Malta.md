# Malta (MT) - included sources

Date: 2026-11-28

| Hosts | Source | What it gives | How to read it | Key | Why it is allowed | Kind |
|---|---|---|---|---|---|---|
| openapi.baros.mbr.mt | MBR Open Data API (Malta Business Registry) | basic data on every registered company: name, registration number and date, legal form, status and its date, address, country, area of activity in words; no website, e-mail or telephone | JSON API, `https://openapi.baros.mbr.mt/api/v1/companies?limit=N&after=<cursor>` and `/api/v1/companies/{registration_number}`; a download operation for the complete CSV whose file name is not published | none | licence "https://creativecommons.org/licenses/by/4.0/" on the catalogue record; the specification declares no security scheme (`"security": []`) | company-register |
