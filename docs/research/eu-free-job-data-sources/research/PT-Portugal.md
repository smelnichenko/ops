# Portugal (PT) - free online job data sources: research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`, no added headers), one
capped GET per URL (2 MB, 30 s), redirects not followed automatically and followed by hand only where they stayed
with the same publisher and did not lead to a login; web search for finding pages. No account, key or login was
used. Requests made, per host: iefponline.iefp.pt 3 (robots.txt 404, one redirect, the home page),
www.bep.gov.pt 3 (robots.txt 404 and two redirects to a login helper on another host, not followed),
www.itjobs.pt 3, emprego.sapo.pt 2, ajuda.sapo.pt 2 (one a redirect), www.gov.pt 2, data.europa.eu 3 (shared
with the Spain, Italy and Malta files), and 1 each to dados.gov.pt, www.net-empregos.com (connection reset: host
dropped), landing.jobs (its terms page; a host the production system names), e-justice.europa.eu,
www.einforma.pt, publicacoes.mj.pt and www.sicae.pt (connection failed).

## Takeaway

Portugal has no open vacancy data from the state: the employment service IEFP shows its offers (5,640 on its home
page today) on the web portal iefponline only, the national open data portal holds a single monthly count of
them, and the public-employment exchange BEP redirects a plain client to a login helper. The best free source is
a commercial one for IT work: ITJobs runs a documented public API (JSON or XML; a read-only key is sent at once
to an e-mail address) and, new, a server for AI assistants that a candidate connects to their own ITJobs account
(search, read, list own applications, apply; at most 20 applications a day through assistants). Its terms allow
use "unicamente para as suas necessidades pessoais" and forbid mass or automated applications. Landing.jobs
forbids scripts and robots outright; SAPO Emprego's terms are silent and its robots.txt closes the search
address; Net-Empregos reset the connection. On the employer route the commercial register gives no bulk data and
no high-value dataset: company acts can be searched free, one at a time, on the Ministry of Justice's
publications site, and certificates are paid. No archive of past adverts was found.

## Sources

### IEFP - iefponline (state employment service)
- Publisher: Instituto do Emprego e Formação Profissional, I.P. (IEFP; Institute of Employment and Vocational
  Training).
- Documentation: none for reading by program. The portal's footer has "Privacidade e Termos de Utilização" and
  "Sobre o Iefponline" (their addresses are not plain links in the HTML received; not read).
- Data or endpoint: https://iefponline.iefp.pt/IEFP/index2.jsp (home);
  `https://iefponline.iefp.pt/IEFP/pesquisas/search.do?cat=ofertaEmprego` (the vacancy search; not requested).
- Holds: job offers, traineeship offers, training offers and CVs, searchable by category and municipality;
  fields of an offer not read.
- Access: web only. No feed, API or dataset was found on the portal's home page or on dados.gov.pt.
- Registration or key: none to search (an account is for applying).
- Cost: free.
- Licence or terms (exact wording, with URL): not read. robots.txt: none (https://iefponline.iefp.pt/robots.txt
  -> 404).
- Usable for own job search: unclear - the terms of use were not read; there is no robots.txt.
- Volume: the home page counters: "5640 Ofertas de Emprego", "1074 Ofertas de Estágio", "540 Ofertas de
  Formação", "378118 Currículos Disponíveis". On EURES 934 vacancies had a workplace in Portugal on 2026-11-28
  (EU-wide file) - about a sixth of what the portal lists.
- Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 404, 104 bytes; GET / -> 302 to `/IEFP/index2.jsp`; GET of that -> 200,
  text/html, 117,185 bytes.
- Caveats: the home page announces "O iefponline irá ficar indisponível a partir das 20:00h do dia 30 de
  novembro de 2026 até às 8:00h do dia 01 de dezembro de 2026". It links a page "Trabalhar em Portugal - Vagas
  para cidadãos de Países Terceiros não residentes" and the EURES network.

### BEP - Bolsa de Emprego Público (public-employment exchange)
- Publisher: the Portuguese public administration (operating body not read).
- Documentation: none read.
- Data or endpoint: https://www.bep.gov.pt/ ; `https://www.bep.gov.pt/pages/oferta/Oferta_Pesquisa_basica.aspx`
  (a search address from older references).
- Access: not established for a plain client - both addresses redirect to
  `https://www.sgu.gov.pt/v3/loginAux.aspx?retorno=...`, a login helper on another host, which was not followed.
- Licence or terms (exact wording, with URL): not read. robots.txt: none (404).
- Usable for own job search: unclear - nothing could be read without following a redirect to a login helper.
- Seen on 2026-11-28: GET /robots.txt -> 404, 1,245 bytes; GET / -> 302 (213 bytes) and GET of the search
  address -> 302 (249 bytes), both to www.sgu.gov.pt/v3/loginAux.aspx.
- Caveats: whether the helper passes anonymous visitors through was not tested; no feed or dataset of BEP offers
  was found on dados.gov.pt.

### Vacancy datasets on the national open data portal (dados.gov.pt)
- Publisher: the national open data portal (operator not read today); the one record found is the statistics
  office's.
- Data or endpoint: `https://dados.gov.pt/api/1/datasets/?q=ofertas%20de%20emprego&page_size=20`
- Holds: one dataset - "Ofertas de emprego em centros de emprego do IEFP (movimento ao longo do mês - N.º)" of
  the Instituto Nacional de Estatística (monthly count; licence "cc-by"; JSON at
  `https://www.ine.pt/ine/json_indicador/pindica.jsp?op=2&varcd=0014471&lang=PT`). A statistic, not adverts.
- Usable for own job search: no adverts in it (skipped as statistics by the brief).
- Seen on 2026-11-28: GET of the API search -> 200, application/json, 5,894 bytes, total 1.
- Caveats: data.europa.eu showed 4 Portuguese datasets for "job vacancies" (EU-wide file), all statistics by
  their titles there.

### ITJobs
- Publisher: ITJobs (the site's footer: "Copyright © 2026 Red Maze"); an IT job board, with a Spanish sister
  site www.itjobs.es.
- Documentation: https://www.itjobs.pt/api ("Welcome to ITJobs public API"), https://www.itjobs.pt/api/docs (not
  opened), https://www.itjobs.pt/mcp ("ITJobs MCP").
- Data or endpoint: `https://api.itjobs.pt/<method>.json` or `.xml` (for example `/job/get.json`); the MCP
  server `https://www.itjobs.pt/mcp`. Neither was called.
- Holds: IT adverts and company profiles. The MCP page lists what can be read: `job_search` ("Search jobs by
  text, with location, type, contract, salary and remote filters"), `job_list` ("Latest jobs"), `job_get` ("One
  job, in full"), `company_search`, `company_get`, the filter lists, and for the signed-in candidate `me`,
  `my_cv`, `my_applications` and `job_apply`.
- Access: (1) REST API: "The ITJobs API is a mostly read-only RESTful API"; "All API calls should be made with
  HTTP GET unless stated otherwise"; JSON or XML. (2) MCP server over HTTP: "Connect your AI assistant to your
  ITJobs candidate account: search jobs and companies, see your applications and apply"; "Other MCP clients: any
  client that supports remote servers with OAuth".
- Registration or key: API - "An API Key is required on all API calls. To get your read-only API key, just fill
  in your email and you will recieve your API key right away." (not requested). MCP - "You need an ITJobs
  candidate account ... There is no API key to copy"; OAuth 2.1 with PKCE and dynamic client registration.
- Cost: free (paid plans at `/planos` are for companies that advertise).
- Licence or terms (exact wording, with URL): https://www.itjobs.pt/termos_condicoes - clause 6: "O Utilizador
  deverá utilizar os materiais, elementos e informação a que aceda através da utilização da Página unicamente
  para as suas necessidades pessoais, obrigando-se a não realizar, directa ou indirectamente, uma exploração
  comercial dos materiais, elementos e informação obtidos através dos mesmos"; among the user's duties, (h):
  "submeter candidaturas apenas a ofertas de emprego relevantes para o seu perfil profissional, abstendo-se de
  submeter candidaturas em massa, automatizadas ou manifestamente não direccionadas às ofertas em causa". No
  clause on robots or automated reading was found. The MCP page: "job_apply only works for jobs that take
  applications through ITJobs: for jobs on the company's own site it returns that address ... Up to 20
  applications a day through assistants"; "your assistant asks you before sending".
- Usable for own job search: yes - a documented API with a free read-only key and an account-bound server made
  for a candidate's own assistant; the terms allow personal use and forbid mass or automated applications.
- Volume: not read.
- Update cycle: continuous.
- Seen on 2026-11-28: GET /api -> 200, text/html, 25,433 bytes; GET /termos_condicoes -> 200, 39,484 bytes; GET
  /mcp -> 200, 26,144 bytes (the documentation page; the page says a POST without a token answers 401).
- Caveats: IT jobs only. The API's own terms beyond the site's general conditions, its rate limits and the
  fields of the job methods were not read (`/api/docs` not opened; a search summary of `/api/docs/job` lists
  `/job/get.json` and, for registered companies, methods to create and edit adverts). robots.txt not read.

### SAPO Emprego
- Publisher: MEO (the terms: "Portal SAPO Emprego, disponibilizado pela MEO").
- Documentation: none for reading by program. Terms:
  https://ajuda.sapo.pt/condicoes-de-utilizacao-emprego-53404/ ("Condições de utilização - SAPO Emprego", dated
  16 November 2026).
- Data or endpoint: https://emprego.sapo.pt/offers (list; not requested).
- Access: web only; no feed found.
- Registration or key: none to browse.
- Cost: free for job seekers ("Publicar Anúncio Grátis" for employers).
- Licence or terms (exact wording, with URL): terms 4.6: "Está expressamente vedada a utilização do portal SAPO
  Emprego para quaisquer fins, comerciais ou não, que não sejam a procura e a oferta de emprego, estágio,
  formação ou pesquisa de informação relacionada"; no clause on robots, automated reading or copying of adverts
  was found (searched for robô, automat, scrap, crawl, extração, reprodu). robots.txt
  (https://emprego.sapo.pt/robots.txt), all agents: "Allow: /offers", "Disallow: /offers/search", "Disallow:
  /offers/*/report", "Disallow: /offers/*/contact", "Disallow: /offers/*/email", "Disallow: /company/",
  "Disallow: /apply-job/", "Disallow: /user/", "Disallow: /courses/search", and every address containing
  "net-empreg", "netempreg" or "net empreg"; "Allow: /offers/company/"; a sitemap is named.
- Usable for own job search: unclear - the terms are silent on automated reading and allow use for job search;
  robots.txt closes the search address and leaves the list and advert pages open.
- Volume: not read. Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 791 bytes; GET /terms -> 200, 268,542 bytes (a search
  result page for the word "terms", from which the terms link was taken); GET of the terms -> 301 -> 200,
  166,401 bytes.
- Caveats: the terms refer on to SAPO's general conditions (not read).

### Net-Empregos
- Publisher: not read.
- Data or endpoint: https://www.net-empregos.com
- Usable for own job search: unclear - nothing could be read.
- Seen on 2026-11-28: GET https://www.net-empregos.com/robots.txt -> no answer: curl error 56, "Recv failure:
  Connection reset by peer". The host was dropped and not retried.
- Caveats: the lead that it offers RSS feeds could not be checked. SAPO Emprego's robots.txt has rules about
  addresses containing "net-empreg", which suggests a link between the two sites; not established.

### Landing.jobs
- Publisher: Landing.Jobs, Unipessoal, Lda. (terms, 2.5).
- Documentation: terms https://landing.jobs/tos ("These terms were last updated on 13 November 2026").
- Access: web; no feed or API for reading was looked for (one request allowed).
- Licence or terms (exact wording, with URL): among the prohibited uses: "(vii) Use, support or develop
  software, devices, scripts, robots or any other means or processes to access, monitor, scrape or copy the
  Platform, including profiles, contacts or other data, or create or otherwise drive inauthentic engagement" and
  "(ix) Use any manual process to monitor or copy any of the material of the Platform, unless expressly
  permitted in these Terms".
- Usable for own job search: no - the clause above.
- Seen on 2026-11-28: GET https://landing.jobs/tos -> 200, text/html, 117,564 bytes (the one request this pass
  made to the host).
- Caveats: the production system's notes give the clause as §8.2(vii) and say robots.txt closes `/api/`; the
  section number and robots.txt were not re-read today.

### Indeed (pt.indeed.com) and LinkedIn
- Not requested. Indeed's terms forbid automated access (read today on its Spanish site, see the Spain file; a
  search result shows the same "Última atualização: 1º de abril de 2026" on pt.indeed.com/legal). LinkedIn's
  user agreement forbids scraping. Both are rows of the EU-wide prohibited file. Usable for own job search: no.

### EURES
- 934 vacancies with a workplace in Portugal on 2026-11-28 (EU-wide file), against 5,640 offers on iefponline:
  the national channel to EURES carries only part of them, or filters them; not explained by anything read.

### Official vacancy statistics
- Skipped by the brief (the INE indicator above is one).

## Through the employers

### Business register
- Publisher: Instituto dos Registos e do Notariado (IRN), Ministry of Justice - the commercial register
  (Registo Comercial).
- Documentation: the member state's page on the European e-Justice portal,
  https://e-justice.europa.eu/topics/registers-business-insolvency-land/business-registers-eu-countries/pt_pt ;
  https://publicacoes.mj.pt/ ("Publicações de Atos Societários e de outras entidades");
  https://www.gov.pt/servicos/pedir-a-certidao-permanente-do-registo-comercial .
- Data or endpoint: https://publicacoes.mj.pt/ (search form "Consultar e pesquisar todas as publicações"; the
  search itself was not requested).
- Holds: "Os atos relativos às sociedades comerciais sujeitos a publicação obrigatória, bem como de algumas
  outras entidades, são publicados em sítio da Internet de acesso público (https://publicacoes.mj.pt/), cuja
  consulta permite aceder gratuitamente à informação por ordem cronológica ou através de outros critérios de
  pesquisa como a denominação, o número de identificação de pessoa coletiva ou o concelho da localização da sede
  da pessoa coletiva" (e-Justice page). Publications since 1 January 2006 for all companies (the site's own
  introduction). The register itself records incorporation, activity, seat and office holders.
  - Against the eight minimum attributes: nothing is offered in bulk or by API. One company at a time, the free
    publications show name, identification number (NIPC), municipality of the seat and the published acts; the
    full record (status, legal form, activity code, address) is the paid certificate.
  - No website, e-mail or telephone of companies in what was read.
- Access: web search, one query at a time; certificates online against payment.
- Registration or key: none for the publications search (not tested).
- Cost: publications free; "A emissão das certidões, cópias e informações está sujeita ao pagamento dos
  emolumentos previstos no Regulamento Emolumentar dos Registos e do Notariado."
- Licence or terms (exact wording, with URL): none read on publicacoes.mj.pt.
- Usable for own job search: unclear - free to consult, but no terms on automated reading were read and there
  is no bulk or API offer.
- High-value dataset: **none.** On data.europa.eu the category "Companies and company ownership" holds no
  Portuguese dataset (Portugal has 282 datasets flagged high-value, none in that category).
- Volume: not stated. Update cycle: continuous.
- Seen on 2026-11-28: GET of the e-Justice page -> 200, 73,395 bytes; GET https://publicacoes.mj.pt/ -> 200,
  text/html, 26,156 bytes; GET of the two gov.pt service pages -> 200 (53,797 and 50,808 bytes; "Atualizado em
  10.11.2026" and "19.10.2026"). GET https://www.sicae.pt/ -> no answer (curl error 7, could not connect).
- Caveats: SICAE, the official lookup of a company's activity codes (CAE) by its number, is described in search
  results as free and web-based; its host did not accept a connection today. The statistics office publishes
  counts of enterprises, not a list (search summary of a dados.gov.pt record).

### Applicant-tracking vendors seen in the country

| Vendor | Local or international | Public feed for an employer's board (format, key?) | Documentation URL | Basis for "used here" |
|---|---|---|---|---|
| (none listed) | - | - | - | No vendor's own documentation or customer page for Portugal was opened today |

Bizneo's page (read for the Spain file) quotes a customer named Noesis, without saying where it is based; the
page documents no public feed. CVWarehouse turned up in a search as offering "API para programadores" and an RSS
feed and having offices in Portugal (its own flyer, via search; not opened).

### Links to employers' own pages
- ITJobs: its assistant server returns, for a job that is applied for on the company's own site, "that address"
  (MCP page) - a source of employers' apply addresses, bound to the candidate's account. Whether the REST API's
  job record carries the same link was not read.
- iefponline, SAPO Emprego: not established. EURES: the vacancy record carries the employer's name and website
  where given (EU-wide file), but only 934 Portuguese vacancies are there.

### Employer directories
- ITJobs company profiles (`company_search`, `company_get` on the MCP server; company methods of the API not
  read): IT employers that advertise there.
- SAPO Emprego lists offers per company under `/offers/company/` (robots.txt keeps it open; not requested).
- Not examined: Startup Portugal's listings, AICEP's exporters directory, the IT associations' member lists.

### Archives of past adverts
None found. dados.gov.pt holds one monthly count of IEFP offers; neither the portal nor the pages of IEFP read
today offer past adverts. No search of Kaggle, Zenodo or university repositories was made (an ISCTE master's
thesis on aggregating adverts from Net-Empregos turned up in search; not opened).

## Paid products

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| Certidão permanente de registo comercial (Instituto dos Registos e do Notariado) | Online access, by a code, to one entity's register entries; three kinds (register; register and documents; current articles); valid 1, 2, 3 or 4 years; Portuguese or English | Not on the page: the service pages read on 2026-11-28 state no amount (the e-Justice page refers to "os emolumentos previstos no Regulamento Emolumentar dos Registos e do Notariado") | "Qualquer pessoa ou empresa pode pedir uma certidão permanente de registo comercial." | https://www.gov.pt/servicos/pedir-a-certidao-permanente-do-registo-comercial |
| "Ficheiros de Dados Públicos" (INFORMA D&B, einforma.pt) | Files of public-record events about companies: "Insolvências", "Dissoluções", "Ações", "Contratação Pública: Anúncios de Contratação Pública e/ou Contratos Públicos" | "a partir de 80€/mês" ("Solicitar contacto"); as on the page on 2026-11-28 | Not stated on the page (contact request) | https://www.einforma.pt/ficheiros-dados-publicos |
| Marketing databases of companies (INFORMA D&B, einforma.pt) | Lists from "todas as empresas portuguesas ... mas também os empresários em nome individual", sourced from "Registo Comercial, Portal da Justiça, IES ... e INE"; a licence "durante um período de doze meses, não renováveis", for the client's own "ações de marketing, comerciais e analíticas", resale forbidden | No price on the page read (2026-11-28) | By licence contract | https://www.einforma.pt/ficheiros-dados-publicos (the conditions are quoted in its questions and answers) |

Checked and nothing sold: (2) the employment service - no paid or partner feed of IEFP was found. (3) The largest
board - Net-Empregos could not be reached; ITJobs' API is free and its paid plans are for advertisers. Scrapers
of ITJobs and of the commercial register sold on apify.com are third parties' (search results, not opened).
Cross-border data vendors are left to the EU-wide file.

## Not free or not allowed

- Landing.jobs: scripts, robots and scraping forbidden by its terms (clause above).
- Indeed, LinkedIn: forbidden by their terms (EU-wide file).
- ITJobs: mass or automated applications forbidden; reading through the API or the assistant server is the
  offered way.
- SAPO Emprego: the search address is closed to every robot.
- BEP: a plain client is sent to a login helper. Net-Empregos: the connection was reset.
- Commercial register: no bulk data; certificates are paid.

## Gaps

- **iefponline**: terms of use, the fields of an offer, whether offers name the employer, any feed - only the
  home page was read. **BEP**: nothing read. Public-sector vacancies in the official gazette were not looked at.
- **ITJobs**: `/api/docs` (methods, fields, limits), robots.txt, volume; no key was requested, so the API was
  not called.
- **Net-Empregos**: nothing read (connection reset). **SAPO Emprego**: SAPO's general conditions; volume.
  Boards not checked: Expresso Emprego, Alerta Emprego, Indeed's Portuguese site itself, Jooble.
- **Register**: the price of the certificate; terms of publicacoes.mj.pt and whether its search may be read by
  program; SICAE unreachable. No free list of companies with activity codes was found.
- **Vendors**: none examined. **Directories**: none opened beyond what ITJobs and SAPO document.
- **Archives**: none found; research repositories not searched.
