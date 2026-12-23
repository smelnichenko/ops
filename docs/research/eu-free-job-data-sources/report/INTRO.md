# Free online job data sources in the EU, country by country

State as of 12 December 2026. Question: for every EU member state, which job data sources (vacancies and
job postings) are available online for free, for one person's own job search and job applications? The
data serves that person's own tool: a program that finds vacancies, reads them and prepares applications.
It is not wanted for redistribution, publishing, resale, statistics or model training.

## Key findings

- **3 countries have a national vacancy source that a program may read at no cost:** Czechia (the Labour
  Office's open-data file, which the publisher declares free of copyright and database rights), Sweden
  (Arbetsförmedlingen's Platsbanken APIs and bulk files, CC0) and Slovakia (the labour ministry's open-data
  file, CC BY 4.0; first published on 24 November 2026, with no advert text and no link to the advert).
- **20 countries are "Partly": something can be read at no cost, with a limit that matters:**
  - one sector, region or employer only, but on the include list: Austria (two employers' feeds), Belgium
    (Le Forem's dataset, Wallonia-centred, summaries only), Bulgaria (the IT board DEV.BG), Germany
    (service.bund.de, public sector), Spain (Feina Activa, Catalonia), Finland (the City of Vantaa), France
    (Choisir le service public, public service), Greece (Diavgeia, public-sector notices), Italy (inPA, public
    sector), Latvia (the State Employment Agency's state-sector vacancies), the Netherlands (Werken voor
    Nederland, central government) and Poland (the civil-service base, which has taken no new notices since
    6 November 2026);
  - past adverts rather than live ones, on the include list: Lithuania (the Employment Service's dataset,
    with few live records) and Luxembourg (Techmap's free historical dataset of Luxembourg postings);
  - readable, but not on the include list, because the terms are silent or unread or a key is not stated to
    be free: Denmark (Jobindex's RSS feed), Estonia (the Ministry of Finance's list of public-sector
    competitions), Croatia (Posao.hr's RSS feeds), Hungary (Profession.hu's feed of its 15 newest adverts),
    Romania (posturi.gov.ro, public contractual posts) and Portugal (ITJobs' API, IT jobs only).
- **4 countries are "No":** Cyprus (the employment service's vacancies sit behind a personal login), Ireland
  (web pages only, with terms silent on programs), Malta (the employment service Jobsplus and the board
  JobsinMalta forbid automated reading) and Slovenia (the Employment Service forbids robots; the government's
  list of public-sector vacancies is plain HTML with an unread legal notice).
- **EURES is the one source with every member state's public vacancies in full text, and it is not on the
  include list.** Its web search's JSON back end answers without a key (1,914,393 adverts on 28 November
  2026), but it is undocumented, the portal logs use "to detect web crawlers", and no published clause allows
  a program to read it. It is on the investigation list. Its coverage is very uneven: from 6 adverts with a
  workplace in Lithuania to 660,831 in Germany (first-pass counts).
- **The cross-border sources a program may read are narrow:**
  - the documented public feeds of applicant-tracking vendors (Greenhouse, Lever, Ashby, Workable,
    Teamtailor, Personio, Pinpoint, HireHive, and Traffit in Poland) give one employer's own vacancies, often
    in full text, but only once the employer's board name is known: no directory of boards was found, and no
    vendor states a reuse licence;
  - Adzuna's API (free self-service key) names "Personal job search" among its permitted uses, but gives
    snippets only and requires every query to go through Adzuna;
  - smaller APIs and feeds: Arbeitnow (Germany-centred), JobData API's keyless allowance (about 10 requests
    an hour), the remote-job APIs of Himalayas, Jobicy and Working Nomads, Hacker News' monthly hiring thread,
    and the EU Careers RSS feed (the newest 30 vacancies of the EU institutions).
- **Several employment services offer a machine interface to organisations only.** France Travail's "API
  Offres d'emploi" is suspended for new users; Finland's Job Market Finland interface is granted to
  organisations that display postings in their own services; Denmark's JobannonceService needs a signed
  agreement, and none are being made at present; Poland's ePraca web service is for approved
  Polish-registered entities.
- **Most often forbidden: automated reading or copying of the job boards themselves.** 75 sources are on the
  exclude list: 37 by a clause of their terms, 34 by a robots.txt that closes some addresses, 4 by a
  robots.txt that closes the whole site. Indeed and LinkedIn forbid automated reading under terms that are the same
  in every country, and so do many of the large national boards whose terms could be read (for example HelloWork and Welcome to
  the Jungle in France, CV Keskus in Estonia, CVbankas in Lithuania, aplikuj.pl in Poland). Four public
  employment services forbid robots or automated access in their terms (Austria's AMS, Germany's
  Bundesagentur für Arbeit, Malta's Jobsplus, Slovenia's Employment Service), and those of Greece and Croatia
  forbid copying or reproduction without consent. The partial robots.txt rules mostly close search, paging
  and apply addresses and leave the advert pages open; an open page is still not on the include list unless
  its terms allow reading.
- **The employer route is better served than the vacancy route.** Basic data on every company is free in
  bulk or by API without approval in 13 countries: Croatia, Cyprus, Czechia, Estonia, Finland, France,
  Ireland, Latvia, Lithuania, Malta, Romania, Slovakia and Sweden. The other 14 publish it with a limit (one
  company per request, a key or account that must be granted, an anonymised file, a fee for bulk). Few
  registers carry a website or e-mail address in their free data: Estonia and Finland (websites where
  entered), Croatia (e-mail), and, one company per request, Poland's KRS (both where filed) and Belgium's
  Public Search; Greece, Denmark and Austria carry them behind access that must be granted. From a list of companies, the vendors' feeds above give each employer's own
  vacancies.
- **Archives of past adverts show which companies hire for which skills.** 58 archives were found; 25 of
  them are on the include list. Among those, the national ones include Sweden's Platsbanken adverts since 2006
  (more than seven million, with employer, organisation number, occupation and skills), Lithuania's
  Employment Service vacancies since the 1990s (more than three million records, with the employer's registry
  code and an occupation code), Czechia's daily change files since 31 October 2024 (employer, company number,
  occupation and skills), France's yearly public-service files for 2022 to 2025 (employer named only in part), and Luxembourg's ADEM file of
  skills per vacancy since 2015 (no employer). Two are cross-border: 44,494 retail and e-commerce adverts of
  March to May 2024 from five countries on Zenodo (CC BY 4.0), and Techmap's 3,470,305 postings of September
  2021 on Kaggle (CC BY-NC-ND 4.0, free to download without an account, employer named). Twelve
  commercial archives are sold (paid list).
- **Recent changes, and older descriptions that no longer hold:**
  - France Travail's API stopped admitting new users ("actuellement suspendu pour les nouveaux requérants",
    19 October 2026).
  - EURAXESS's robots.txt (last modified 27 November 2026) closes its job search and every offer page.
  - Slovakia's vacancy file first appeared on 24 November 2026. Luxembourg's ADEM JobBoard was replaced on
    29 October 2026 after an IT incident, with a second version due "début décembre 2026"; anything written
    before November 2026 describes the old system.
  - Monster's sites in France, the Netherlands and Luxembourg now redirect to monster.com, and Blocket Jobb
    (Sweden) no longer resolves.
  - Techmap's Kaggle archive was checked on 12 December 2026 and added to the include list.

## How to read the overview table

- **Columns:** whether a program may read the country's vacancies for one person's own job search; the best
  source; how to read it (bulk file, API, feed, web pages; with or without a key); the terms in short; the
  number of live vacancies, with whose figure it is; whether the full advert text is given; and the update
  cycle.
- **Yes**: a source with broad national coverage can be read by a program at no cost (bulk file, API or feed;
  a key only if free and self-service), and its terms allow that, by an open licence or in so many words.
- **Partly**: something can be read at no cost, with a limit that matters here, named in the next cell: a key
  that needs approval, one sector or region only, snippets without full text, terms silent on automated
  reading, copies that may not be kept, or stale data.
- **No**: web pages for manual use only: nothing a program may read was found, or the terms forbid automated
  reading.
- The table "Company registers by country" uses the same three words for the employer route: **Yes** = basic
  data on every company free in bulk or by API without approval; **Partly** = free with a limit (one company
  per request, search only, a partial extract, a key that needs approval, a fee for bulk); **No** = paid or
  not published.
- **Terms get one verdict per source:** usable for own job search - yes, no or unclear. A "no" quotes the
  deciding clause. A clause that only restricts redistribution or commercial reuse does not count against a
  source.
- **Each section ends with five lists:**
  - **Included**: what a program may read. The independent check confirmed the source, its terms allow
    reading, and no one's approval is needed (no key, or a key that is free and self-service). **A source that
    is not on the include list is excluded**, whatever the section says about it.
  - **For future investigation**: excluded today only because something is open (unclear terms, access that
    must be granted, a host that refused, a claim the check could not confirm), each with the one step that
    would settle it.
  - **Explicitly prohibited**: sources whose own terms or robots.txt forbid automated reading or copying, with
    the clause quoted. A partial robots.txt rule names the addresses it closes; the rest of that site stays
    open but is not on the include list unless it is listed there.
  - **Paid products**: what is sold that would serve the purpose, with the price exactly as published.
  - **Archives of past adverts**: every archive found, with its years, size, and whether it names the
    employer and carries an occupation or skills field. An archive also sits on the list that matches its
    access, and a site can be prohibited for free reading and sell a paid product.
- **Machine-readable lists**, in the ops repository under `docs/research/eu-free-job-data-sources/`:
  `include-list.tsv` (97 sources), `exclude-list.tsv` (75 sources, one row per host: 156 host names),
  `investigate-list.tsv` (261 sources: 116 with unclear terms, 34 needing approval, 34 refused, 77
  unverified), `paid-list.tsv` (149 products) and `archive-list.tsv` (58 archives).

## How this was made, and how far to trust it

- **Three steps.** First a research pass per zone (the EU-wide layer and six groups of countries) collected
  the sources. Then an independent check re-requested each source on the publisher's own pages and judged the
  research claim by claim. The sections and lists were then written from both, with the check overriding the
  research.
- **Dates.** The research was done on 28 November 2026, with added sections (the employer route, paid
  products, archives of past adverts) for some countries on 12 December 2026. The checks were made on
  28 November 2026, and on 12 December 2026 for Bulgaria, Croatia, Cyprus and Romania and for the added
  sections. A few EU-wide items rest on notes recorded on 10 November 2026 and are marked as such.
- **Verdict words:**
  - CONFIRMED: the check requested the source itself and saw it; such claims are stated plainly.
  - CORRECTED or WRONG: the research was off; only the checked value is used.
  - UNVERIFIED: could not be checked (the site refused the client, a login or key was needed, a timeout).
    Such claims are listed under "Could not be verified" and are not stated as fact anywhere.
  - NOT DISPROVED: a negative claim ("no API", "no open dataset") that a search failed to disprove. The
    report says "none found" and where was searched; it is not proof of absence.
- **Nothing was bypassed.** No accounts were created, no keys requested, no headers spoofed and no TLS
  checks overridden. Each pass sent job boards and vendors at most three requests per host, one at a time,
  with no paging. "Free" was judged
  from published terms and from what answers without an account, so anything behind a key, even a free one,
  is described from its documentation only.
- **Limits.** Some hosts refused the client or did not answer: 34 sources on the investigation list carry
  that obstacle, and 77 more are there because the check could not confirm them. Vacancy counts are the publisher's figure
  or a first-pass count unless a section says otherwise; the EURES counts per country were counted once, on
  28 November 2026, and not recounted.
- **No legal advice.** The report states what the published terms say. It does not judge what the law
  allows.

The claim-by-claim evidence is in the same folder: `research/<code>-<country>.md` holds the first pass,
`check/<code>-<country>.md` the check, and `prohibited/`, `included/`, `pending/`, `paid/` and `archives/`
the per-country lists.
