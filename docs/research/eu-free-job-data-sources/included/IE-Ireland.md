# Ireland (IE) - included sources

Date: 2026-11-28

| Hosts | Source | What it gives | How to read it | Key | Why it is allowed | Kind |
|---|---|---|---|---|---|---|
| opendata.cro.ie | Company Records - Companies Registration Office (CRO) | basic data on every registered company, 829,416 records with dissolved ones: number, name, status (code and date), type, registration date, address lines, Eircode, NACE v2 code (often empty) and the older principal-object code, annual-return and accounts dates; no website, e-mail, telephone or head count | bulk CSV (zip) `https://opendata.cro.ie/dataset/bf6f837d-0946-4c14-9a99-82cd6980c121/resource/3fef41bc-b8f4-4b10-8434-ce51c29b1bba/download/companies.csv.zip`, "a daily snapshot"; CKAN datastore API `https://opendata.cro.ie/api/3/action/datastore_search?resource_id=3fef41bc-b8f4-4b10-8434-ce51c29b1bba` | none | "license_id": "CC-BY-4.0", "Creative Commons Attribution 4.0"; labelled a high-value dataset | company-register |
| opendata.cro.ie | Financial Statements - Companies Registration Office (CRO) | companies' financial statements, three CSV files (2022, 2023, 2024); files not opened | bulk CSV, listed in the CRO open data portal (`https://opendata.cro.ie/api/3/action/package_search`) | none | CC-BY-4.0 on the dataset record; labelled a high-value dataset | company-register |
