# Portugal (PT) - explicitly prohibited sources

Status: checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| landing.jobs | Landing.jobs (Landing.Jobs, Unipessoal, Lda.) | software, devices, scripts, robots or any other means or processes to access, monitor, scrape or copy the platform; also any manual process to monitor or copy its material unless expressly permitted; and copying, downloading or storing its material beyond the browser's cache | 8.2: "You shall not: [...] (vii) Use, support or develop software, devices, scripts, robots or any other means or processes to access, monitor, scrape or copy the Platform, including profiles, contacts or other data, or create or otherwise drive inauthentic engagement; [...] (ix) Use any manual process to monitor or copy any of the material of the Platform, unless expressly permitted in these Terms, the "Subscription Terms and Conditions" specific to our Services and the "Privacy Policy"" and 5.7: "You must not copy, reproduce, distribute, modify, create derivative works of, publicly display, publicly perform, republish, download, store or transmit any of the material of the Platform, except files and copies automatically cached by your browser for display enhancement purposes." | https://landing.jobs/tos | terms |
| emprego.sapo.pt | SAPO Emprego (MEO) | for every agent: crawling the search addresses (`/offers/search`, `/courses/search`), the report, contact and e-mail actions of an advert (`/offers/*/report`, `/offers/*/contact`, `/offers/*/email`), `/company/`, `/apply-job/`, `/contact`, the account and internal areas, and every address containing "net-empreg", "netempreg", "net.empreg", "net empreg" or "net+empreg"; the list and advert pages under `/offers` and `/offers/company/` are not closed and a sitemap is offered | "User-agent: *", "Allow: /", "Allow: /offers", "Allow: /offers/", "Disallow: /logged/", "Disallow: /user/", "Disallow: /superuser/", "Disallow: /company/", "Disallow: /frontoffice/", "Disallow: /apply-job/", "Disallow: /contact", "Disallow: /auth/", "Disallow: /storage/", "Disallow: /invite/", "Disallow: /offers/search", "Disallow: /offers/*/report", "Disallow: /offers/*/contact", "Disallow: /offers/*/email", "Disallow: /courses/search", "Disallow: /*net%20empreg*", "Disallow: /*net+empreg*", "Disallow: /*net-empreg*", "Disallow: /*netempreg*", "Disallow: /*net.empreg*", "Allow: /offers/company/" | https://emprego.sapo.pt/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- Landing.jobs' terms say "These terms were last updated on 13 November 2026"; the clauses stand under the
  heading "PROHIBITED USE OF THE PLATFORM". Its robots.txt was not requested (one request to the host).
- Landing.jobs has its one row here, not in the EU-wide file: it is one board on one host, researched and
  checked as a Portugal source (publisher Landing.Jobs, Unipessoal, Lda., 2.5), and this file carries the clause
  numbers the Portugal check confirmed (8.2(vii), 8.2(ix), 5.7). The EU-wide check read the same terms page on
  2026-11-28 (its claim 6.10).
- SAPO Emprego's row rests on robots.txt alone and closes only some addresses. Its own terms
  (https://ajuda.sapo.pt/condicoes-de-utilizacao-emprego-53404/ , page dated 16 November 2026, read whole) hold
  no clause on automated reading or copying; 4.6 limits the portal to "a procura e a oferta de emprego, estágio,
  formação ou pesquisa de informação relacionada". **Not read**: SAPO's general conditions
  (`https://ajuda.sapo.pt/condicoes-de-utilizacao-do-portal-sapo/`), which complete those terms, and its
  "Política de Utilização de IA do Portal SAPO" - a clause there could turn this into a `terms` row.
- ITJobs is left out on purpose: its terms (https://www.itjobs.pt/termos_condicoes , "Última atualização: 9 de
  novembro de 2026") forbid "candidaturas em massa, automatizadas ou manifestamente não direccionadas" - a ban on
  mass or automated applications, not on reading - and allow use for the user's "necessidades pessoais"; reading
  is offered through a public API and an assistant server. Its robots.txt was not read.
- Left out on purpose: iefponline (no robots.txt; no terms on its content - the footer's link leads to a privacy
  policy); BEP (redirects to a login helper; nothing read); Net-Empregos (connection reset - a technical
  refusal, no clause read); SICAE (no connection); the commercial register's publications site (no terms on
  its home page; not a job source).
- Indeed and LinkedIn are the same in every country and go in the EU-wide file; pt.indeed.com was not requested and is among the hosts of the EU-wide Indeed row.
