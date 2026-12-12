# Ireland (IE) - sources for future investigation

Date: 2026-11-28

| Hosts | Source | What it would give | Why it is not included | What would settle it | Obstacle |
|---|---|---|---|---|---|
| jobsireland.ie | JobsIreland - the State's job site | vacancies placed by employers with the public employment service | every address, robots.txt and the terms page included, returns the same script shell (38,436 bytes); no terms, fields or feed could be read | read the site's terms and publisher in a browser | terms-unclear |
| www.publicjobs.ie | publicjobs.ie - the State's recruitment body | civil-service and public-sector competitions | terms (`https://www.publicjobs.ie/en/terms-conditions`): "This site is for your personal, non-commercial use"; material "may be downloaded to file or printer for personal use only"; silent on programs; robots.txt closes system directories only | ask publicjobs whether a program may read the vacancy listings for one person's own job search | terms-unclear |
| publicjobs.tal.net | publicjobs.ie job boards on a vendor-hosted system (`/vacancy/3/adv/`, `/6/adv/`, `/7/adv/`) | the public-sector vacancies themselves and the application | not requested; no vendor documentation of a feed found; whose terms apply there was not read | read the board's terms in a browser | terms-unclear |
| irishjobs.ie, www.irishjobs.ie | IrishJobs.ie (The Stepstone Group) | a commercial board's vacancies | the terms (`https://www.irishjobs.ie/recruiters/terms/`) are silent on programs and say "Content on the IrishJobs.ie website can be downloaded for personal non-commercial use"; robots.txt closes `/jobs/permanent`, paged filtered lists and apply addresses for every agent (on the exclude list) | ask the Stepstone Group whether a program may read adverts for one person's own job search | terms-unclear |
| jobs.ie, www.jobs.ie | Jobs.ie (The Stepstone Group) | a commercial board's vacancies | the same terms (`https://www.jobs.ie/recruiters/recruitment-news/terms/`) and robots.txt rules as IrishJobs.ie | ask the Stepstone Group, as for IrishJobs.ie | terms-unclear |
