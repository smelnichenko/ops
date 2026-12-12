## Ireland (IE)

| Readable by a program for own job search | Best source | How to read it | Terms in short | Live vacancies | Full text | Update cycle |
|---|---|---|---|---|---|---|
| No | IrishJobs.ie, by hand | web pages only; no feed or API found | personal non-commercial download allowed; silent on programs | not read; EURES first-pass count 999 | not established | continuous |

**In short.** No open feed, API or dataset of Irish vacancies was found, and no vacancy source is on the include list: JobsIreland, the State's job site, returns the same script shell for every address, its terms included; publicjobs.ie and the Stepstone group's IrishJobs.ie and Jobs.ie publish terms that allow personal, non-commercial use and say nothing on programs. publicjobs.ie is on the investigation list; IrishJobs.ie and Jobs.ie are on the exclude list for the addresses their robots.txt closes, and their other pages, though open, are not on the include list. The employer route is strong: the Companies Registration Office publishes every company's basic record as a daily CSV and a keyless API under CC BY 4.0, on the include list, but without websites or e-mail addresses. What most likely trips a developer: Ireland's presence on EURES is small (999 adverts on 28 November 2026, a first-pass count), and Rezoomo, which hosts the job pages of the health service and other public employers, forbids automated collection.

[[LISTS]]

### Through the employers

| Company register free | Register and how to get it | Licence | Website or e-mail in the data | Activity codes |
|---|---|---|---|---|
| Yes | CRO Company Records; daily CSV and keyless API | CC BY 4.0 | neither | NACE v2, yes, often empty |

- **Company register:** Companies Registration Office (CRO), one national register, open data portal https://opendata.cro.ie/dataset/companies . On the include list.
  - "Company Records": "a daily snapshot of the main details of all registered companies"; bulk CSV (zip) at https://opendata.cro.ie/dataset/bf6f837d-0946-4c14-9a99-82cd6980c121/resource/3fef41bc-b8f4-4b10-8434-ce51c29b1bba/download/companies.csv.zip and the CKAN datastore API `https://opendata.cro.ie/api/3/action/datastore_search?resource_id=3fef41bc-b8f4-4b10-8434-ce51c29b1bba&limit=1`, no key. `license_id` "CC-BY-4.0"; `high_value_dataset` "true" under Regulation (EU) 2023/138.
  - 829,416 records, dissolved companies included. Fields: `company_num`, `company_name`, `company_status` (with code and date), `company_type` (with code), `company_reg_date`, `company_address_1` to `_4`, `eircode`, `comp_dissolved_date`, `last_ar_date`, `nard`, `last_accounts_date`, `nace_v2_code`, `princ_object_code`, and name and type effective dates. No website, e-mail, telephone or number of employees. The record carries no data dictionary.
  - Activity coding is uneven: of four rows seen, one had a `nace_v2_code` (4120); the others were empty, one with the older `princ_object_code` ("74.84") filled. Status values are not uniform: the filter `company_status` "Normal" matched only 894 rows, so a program must look at the status codes before selecting live companies.
  - Frequency "Daily", but the file was last changed on 2026-11-17, eleven days before it was read.
  - The portal's second dataset, "Financial Statements" (CSV files for 2022, 2023 and 2024, CC BY 4.0, high-value), is also on the include list; its files were not opened.
  - Paid: the CRO's own fees for documents and bulk data (fee page behind a bot check); CRIFVision-Net sells company searches at "€2.10".
- **Where links to employers' own pages come from:** none found in a free source a program may read: the CRO data holds no website, and no open vacancy dataset exists. Employer directories (IDA Ireland, Enterprise Ireland, TechIreland) were named without being read; none verified.
- **Past adverts (which employers hire for which skills):** none found. data.gov.ie holds only statistics tables of the Central Statistics Office under "vacancies"; Zenodo's own search found no Irish advert set; one web search for Kaggle, Hugging Face and Zenodo found none. JobsIreland and publicjobs.ie keep no public archive. Techmap sells historical datasets per country, Ireland among them, at "$49 - $5,999* per country, one-time" (EU-wide section).

| Applicant-tracking vendor | Public feed for an employer's board | Documentation | Check |
|---|---|---|---|
| HireHive | yes, per its documentation: "Public Jobs API", `GET https://<account>.hirehive.com/api/v2/jobs`, no credentials in the examples | https://docs.hirehive.com/website-integration/jobs-api/list | corrected |
| Rezoomo (Rezoomo Ireland Limited, Cork) | no: employers' job pages are public on rezoomo.com, but no feed is documented and the terms forbid "any systematic or automated data scraping" | https://www.rezoomo.com/terms-of-use/ | corrected |
| Oleeo | none found: its home page names no API or feed | https://www.oleeo.com/ | unverified |
| Occupop | none found: its help article answers 404 and its site redirects to cezannehr.com | none found | unverified |

publicjobs.ie links its job boards and candidate login to `publicjobs.tal.net`; that tal.net is Oleeo's system was not confirmed on Oleeo's pages. HireHive is on the EU-wide include list; its use by Irish employers was not established. Rezoomo is on the Ireland exclude list. Teamtailor, Greenhouse, Lever, SmartRecruiters, Workable, Recruitee, Personio and Workday are in the EU-wide section; no source says which systems Irish employers use most.

### Caveats and recent changes

- JobsIreland (https://jobsireland.ie): robots.txt, the EURES terms page and every other address return the same 38,436-byte script shell, so its terms, fields and volume could not be read. No documentation of a feed, API or dataset: none found (data.gov.ie and data.europa.eu searched).
- publicjobs.ie (https://www.publicjobs.ie/en/): the terms say "This site is for your personal, non-commercial use." and "The material may be downloaded to file or printer for personal use only."; no clause on robots or scraping. The vacancies are on three boards of a vendor-hosted system (`publicjobs.tal.net/.../candidate/jobboard/vacancy/3/adv/`, `/6/adv/`, `/7/adv/`), which was not requested.
- IrishJobs.ie and Jobs.ie belong to "The Stepstone Group Ireland Recruit Limited Database (Group made up of IrishJobs.ie, Jobs.ie and NIJobs.com)". Their terms: "4.7.1 You may only use the Website and/or the Website Services for lawful purposes when seeking employment or help with your career, or when recruiting staff."; "4.7.3 You are prohibited from using or removing any Content from the Website by any means for any purposes deemed to be in competition with our business activities"; "Content on the IrishJobs.ie website can be downloaded for personal non-commercial use." Their robots.txt closes `/jobs/permanent`, paged filtered lists and apply addresses to every agent, so both are on the Ireland exclude list for those addresses; the other lists (`/jobs/contract`, `/jobs/temporary`, `/jobs/part-time`) and paged keyword searches, which robots.txt allows by name, stay open, but with the terms silent on programs they are not on the include list.
- Rezoomo lists live job pages of Irish employers, among them the health service, the defence forces and education boards (by the link texts), and its terms forbid automated collection: on the Ireland exclude list.
- Indeed (ie.indeed.com) and LinkedIn forbid automated reading; they are on the EU-wide exclude list. Ireland is not in the third-party lists of Adzuna's API countries, Google's job search does not cover it, and 3 `.ie` hosts carry JobPosting markup in the Web Data Commons sample (EU-wide section).
- Paid: CRIFVision-Net ("Full Company Search" "€2.10", "Annual Subscription" "FREE"); the CRO's fee pages answered a bot check, so its prices were not read. Techmap includes Ireland in its "Anglosphere (US, UK, CA, AU, NZ, IE): $1,499/mo" bundle (EU-wide section); index Salesdriver's list of evaluated markets does not include Ireland, though its site has an Ireland choice in a country menu.
- Could not be verified: JobsIreland's publisher and terms; that the health service's career hub uses Rezoomo (a search result); the CRO's "Bulk Data" fee schedule (a search result title); HireHive's old blog address; third-party scrapers of JobsIreland, publicjobs.ie, IrishJobs.ie and Jobs.ie on apify.com and an Irish job postings feed on AWS Marketplace (search results only).
- Vacancy statistics are left out: the CSO tables EHQ16, EHQ59, F2098 and VAC17, and Indeed Hiring Lab's Irish job postings index.
- Not looked at: Recruit Ireland, university and sector boards, local-authority and health-service job pages; the register of business names; SoloCheck and Creditsafe Ireland; Kaggle and Hugging Face by their own search.
