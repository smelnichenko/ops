# Portugal (PT) - explicitly prohibited sources

Status: first pass - not yet independently checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| landing.jobs | Landing.jobs (Landing.Jobs, Unipessoal, Lda.) | software, devices, scripts, robots or any other means or processes to access, monitor, scrape or copy the platform; also any manual process to monitor or copy its material unless expressly permitted | "(vii) Use, support or develop software, devices, scripts, robots or any other means or processes to access, monitor, scrape or copy the Platform, including profiles, contacts or other data, or create or otherwise drive inauthentic engagement" and "(ix) Use any manual process to monitor or copy any of the material of the Platform, unless expressly permitted in these Terms" | https://landing.jobs/tos | terms |
| emprego.sapo.pt | SAPO Emprego (MEO) | crawling, for every agent, of the search addresses (`/offers/search`, `/courses/search`), the report, contact and e-mail actions of an advert (`/offers/*/report`, `/offers/*/contact`, `/offers/*/email`), `/company/`, `/apply-job/`, the account areas, and every address containing "net-empreg", "netempreg", "net.empreg" or "net empreg"; the list and advert pages under `/offers` and `/offers/company/` stay open and a sitemap is offered | "User-agent: * Allow: / Allow: /offers Allow: /offers/ [...] Disallow: /company/ [...] Disallow: /apply-job/ [...] Disallow: /offers/search Disallow: /offers/*/report Disallow: /offers/*/contact Disallow: /offers/*/email Disallow: /courses/search [...] Disallow: /*net%20empreg* Disallow: /*net+empreg* Disallow: /*net-empreg* Disallow: /*netempreg* Disallow: /*net.empreg* Allow: /offers/company/" | https://emprego.sapo.pt/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- Landing.jobs' terms say "These terms were last updated on 13 November 2026". The production system's notes
  give the clause as §8.2(vii) and add that robots.txt closes `/api/`; neither the section number nor robots.txt
  was re-read today (one request to the host).
- SAPO Emprego's row rests on robots.txt alone and closes only some addresses; its terms
  (https://ajuda.sapo.pt/condicoes-de-utilizacao-emprego-53404/ , dated 16 November 2026) hold no clause on
  automated reading - 4.6 limits the portal to "a procura e a oferta de emprego, estágio, formação ou pesquisa
  de informação relacionada".
- ITJobs is left out on purpose: its terms (https://www.itjobs.pt/termos_condicoes) forbid "candidaturas em
  massa, automatizadas ou manifestamente não direccionadas" - a ban on mass or automated applications, not on
  reading - and limit use to the user's "necessidades pessoais"; reading is offered through a public API and an
  assistant server.
- Left out on purpose: iefponline (no robots.txt; terms not read); BEP (redirects to a login helper; nothing
  read); Net-Empregos (connection reset - a technical refusal, no clause read); the commercial register's
  publications site (no terms read; not a job source).
- Indeed and LinkedIn are the same in every country and go in the EU-wide file; pt.indeed.com was not requested.
