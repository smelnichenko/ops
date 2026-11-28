# Portugal (PT) - check of the research

Checked on 2026-11-28 (19:33-19:41 UTC). Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`), no
added headers, no `-L`, one request at a time; transfers capped at 2 MB, and from about 19:39 UTC at 20 MB for
terms of use, price lists and documentation (the coordinator's change) - no Portuguese document had been cut by
the lower cap. One web search, for finding a page. No account, key or login; no API key was requested. Requests
per host: dados.gov.pt 6, www.itjobs.pt 3, iefponline.iefp.pt 3, ajuda.sapo.pt 3, data.europa.eu 1 (and two
shared with the other files of this pass), and 1 each to www.net-empregos.com (connection reset again),
www.sicae.pt (connection failed again), landing.jobs (its terms page), www.iefp.pt, www.bep.gov.pt, www.gov.pt,
registo.justica.gov.pt, publicacoes.mj.pt, emprego.sapo.pt, e-justice.europa.eu and www.einforma.pt. No request to
api.itjobs.pt (a data endpoint that needs a key), to an employer's board or to a vendor's data endpoint. Terms
were searched in Portuguese (robô, automat, scrap, crawl, spider, extracç, recolh, reprodu, cópia, copiar, base
de dados, proib, vedad, sistemátic). Request log: `evidence/request-logs/southwest-europe-check.tsv`.

The research file has the section "Through the employers"; it is checked below (claims 30-41).

## Corrections and unverified claims (apply these first)

- CORRECTED (claim 4): the footer links of iefponline are plain links. "Privacidade e Termos de Utilização" leads
  to https://www.iefp.pt/politica-de-privacidade-de-dados-pessoais - a policy on personal data only (10,615
  characters): no word on robots, automated reading, copying or reuse, and the words "termos de utilização" do
  not occur in it. So the portal publishes no terms of use for its content; the verdict stays "unclear".
- CORRECTED (claim 7): the vacancy search answers a plain client without a login, and an entry of its list shows:
  a nine-digit ID, the occupation, municipality and schedule, type of contract, expected start, form of work
  (on site or mixed) and the schooling asked, with a link "Mais Detalhes"
  (`/IEFP/pesquisas/detalheOfertas2.do?idOferta=...`). No employer's name in the list. 5,640 offers (5,620 in
  Portugal, 20 abroad), 10 a page (25 or 50 on choice). The detail page was not requested.
- CORRECTED (claim 13): ITJobs' API page names no price and does not call the key free - "free" occurs only in
  "feel free to email us". What it says: "To get your read-only API key, just fill in your email and you will
  recieve your API key right away." So: self-service against an e-mail address, with no charge mentioned.
- CORRECTED (claim 14, added): ITJobs' terms carry a date, "Última atualização: 9 de novembro de 2026", and the
  API page links no terms of its own - only those general terms.
- CORRECTED (claim 20): SAPO Emprego's terms page is dated "16 de Novembro, 2026", but its candidates' part ends
  "Última atualização: 28/11/2024". Read whole (24,081 characters): the ten mentions of "base de dados" are the
  CV and advert databases; no clause on robots, automated reading, copying or extraction.
- CORRECTED (claim 28): Landing.jobs' clause numbers are confirmed: section "PROHIBITED USE OF THE PLATFORM",
  "8.2. You shall not: ... (vii) ..." and "(ix) ..."; clause (ix) goes on "... unless expressly permitted in
  these Terms, the "Subscription Terms and Conditions" specific to our Services and the "Privacy Policy"". Also
  5.7: "You must not copy, reproduce, distribute, modify, create derivative works of, publicly display, publicly
  perform, republish, download, store or transmit any of the material of the Platform, except files and copies
  automatically cached by your browser".
- CORRECTED (claim 38): **the price of the permanent certificate is published.**
  https://registo.justica.gov.pt/en/Companies/Request-permanent-certificate : "Permanent registration
  certificate" €25.00, €40.00, €60.00, €70.00 for 1, 2, 3, 4 years; "Permanent registration and document
  certificate" €55.00, €88.00, €132.00, €154.00; "Permanent certificate of memorandum and articles of
  association" €20.00, €35.00, €45.00, €50.00. One entity per certificate.
- UNVERIFIED: SAPO's general conditions, which complete the SAPO Emprego terms (their clause 1.2). The address
  tried, https://ajuda.sapo.pt/condicoes-de-utilizacao/ , is an index that lists "Condições de Utilização do
  Portal SAPO" (`/condicoes-de-utilizacao-do-portal-sapo/`) and a "Política de Utilização de IA do Portal SAPO"
  (`/politica-de-utilizacao-de-ia-do-portal-sapo`); the host's three requests were then spent. Either may hold a
  clause on automated access.
- UNVERIFIED: Net-Empregos, everything (claim 23: connection reset, the one request allowed).
- UNVERIFIED: SICAE (claim 35: no connection, the one request allowed).
- UNVERIFIED: BEP beyond its home address (claim 9): the search address and robots.txt were not requested again;
  nothing is readable without following a redirect to a login helper on another host.
- UNVERIFIED: ITJobs' `/api/docs` (methods, fields, limits), its robots.txt and its volume (the host's three
  requests went to the API page, the terms and the assistant-server page); Landing.jobs' robots.txt (one
  request); the EURES count of 934; Indeed's Portuguese terms and LinkedIn (EU-wide file); CVWarehouse; the
  statistics office's company counts; scrapers on apify.com; the second gov.pt service page.

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | IEFP's portal iefponline: job, traineeship and training offers and CVs, searchable by category and municipality; search at `/IEFP/pesquisas/search.do?cat=ofertaEmprego` | CONFIRMED | https://iefponline.iefp.pt/IEFP/index2.jsp -> 200, text/html, 118,929 bytes: the selectors and that link | - |
| 2 | Web only: no feed, API or dataset on the home page or on dados.gov.pt | NOT DISPROVED | Home page: no occurrence of RSS, API, feed, "dados abertos", webservice. dados.gov.pt: six searches (claims 10-11). data.europa.eu, first 30 results for "ofertas de emprego anúncios vagas" (Portugal): statistics only | - |
| 3 | Counters "5640 Ofertas de Emprego", "1074 Ofertas de Estágio", "540 Ofertas de Formação", "378118 Currículos Disponíveis" | CONFIRMED | Same page: 5640, 1074, 540; CVs now 378125 | - |
| 4 | The footer's "Privacidade e Termos de Utilização" and "Sobre o Iefponline" are not plain links; terms not read | CORRECTED | Both are plain links: `/IEFP/navegacao/sobre2.jsp` and https://www.iefp.pt/politica-de-privacidade-de-dados-pessoais -> 200, 101,748 bytes, "Política de Privacidade de Dados Pessoais - IEFP, I.P.": none of the search terms occurs | A privacy policy stands where terms of use are announced; no terms on the content |
| 5 | No robots.txt | CONFIRMED | https://iefponline.iefp.pt/robots.txt -> 404, 104 bytes | - |
| 6 | No registration is needed to search | CONFIRMED | https://iefponline.iefp.pt/IEFP/pesquisas/search.do?cat=ofertaEmprego -> 200, text/html, 361,608 bytes: "OFERTA DE EMPREGO (5640)", ten offers listed | - |
| 7 | The fields of an offer were not read | CORRECTED | Same page: per entry "Oferta de Emprego", "ID:", the occupation, "Localização e Horário", "Tipo de contrato", "Início Previsto", "Forma de prestação de trabalho", "Condições de Acesso - Habilitação", "Mais Detalhes"; the word "Entidade" does not occur | See the corrections |
| 8 | The home page announces "O iefponline irá ficar indisponível a partir das 20:00h do dia 30 de novembro de 2026 até às 8:00h do dia 01 de dezembro de 2026"; it links "Trabalhar em Portugal - Vagas para cidadãos de Países Terceiros não residentes" and EURES | CONFIRMED | Both pages carry the notice; the two links are on the home page | - |
| 9 | BEP: its addresses redirect to a login helper on another host | CONFIRMED | https://www.bep.gov.pt/ -> 302, 213 bytes, to `https://www.sgu.gov.pt/v3/loginAux.aspx?retorno=...`; not followed. The search address and robots.txt were not requested again | - |
| 10 | dados.gov.pt holds one vacancy record: the statistics office's monthly count of IEFP offers (licence "cc-by", JSON on ine.pt) | CONFIRMED | https://dados.gov.pt/api/1/datasets/?q=ofertas%20de%20emprego&page_size=20 -> 200, application/json, 5,894 bytes, total 1: "Ofertas de emprego em centros de emprego do IEFP (movimento ao longo do mês - N.º)", Instituto Nacional de Estatística, cc-by, monthly | - |
| 11 | No feed or dataset of IEFP or BEP offers on dados.gov.pt | NOT DISPROVED | Five more searches -> 200: "IEFP" 3 (a school network, two monthly counts), "vagas" 7 (medical training and university places, cold waves), "recrutamento" 1 (a list of school websites), "emprego público" 20 (statistics of the public workforce), "anúncios de emprego" 0 | - |
| 12 | ITJobs: "Welcome to ITJobs public API"; "The ITJobs API is a mostly read-only RESTful API"; "All API calls should be made with HTTP GET unless stated otherwise"; JSON or XML at `https://api.itjobs.pt/<method>.json` | CONFIRMED | https://www.itjobs.pt/api -> 200, text/html, 25,433 bytes: each sentence, and "All API calls must contain an API KEY" | - |
| 13 | A read-only key is sent at once to an e-mail address; cost: free | CORRECTED | Same page: "An API Key is required on all API calls. To get your read-only API key, just fill in your email and you will recieve your API key right away. If you are a registered company and plan on submitting ads via the API please refer to the API section on your personal area." A form with one field, "Email". No price, and no statement that it is free. Not requested | Self-service against an e-mail address; no charge is mentioned |
| 14 | ITJobs' terms, clause 6: "O Utilizador deverá utilizar os materiais, elementos e informação a que aceda através da utilização da Página unicamente para as suas necessidades pessoais, obrigando-se a não realizar, directa ou indirectamente, uma exploração comercial ..."; duty (h): "submeter candidaturas apenas a ofertas de emprego relevantes para o seu perfil profissional, abstendo-se de submeter candidaturas em massa, automatizadas ou manifestamente não direccionadas às ofertas em causa"; no clause on robots or automated reading | CONFIRMED | https://www.itjobs.pt/termos_condicoes -> 200, 39,484 bytes (16,830 characters of text): both word for word; "Última atualização: 9 de novembro de 2026". No occurrence of robô, scrap, crawl, spider, extracç, cópia, "base de dados"; "automatizadas" only in (h). Clause 6 also bars reproducing or making public the page's elements without leave; a duty not to use the page "para recolher ou armazenar dados pessoais de terceiros" | Reading for one's own needs is allowed; applications must not be sent in bulk or by automation |
| 15 | Publisher: footer "Copyright © 2026 Red Maze"; a Spanish sister site | CONFIRMED | Footer of the three pages: "Copyright © 2026 Red Maze. Todos os direitos reservados" and a link "España" | - |
| 16 | The assistant server: "Connect your AI assistant to your ITJobs candidate account: search jobs and companies, see your applications and apply"; tools `job_search`, `job_list`, `job_get`, `company_search`, `company_get`, `my_applications`, `job_apply`; "You need an ITJobs candidate account ... There is no API key to copy"; OAuth 2.1 with PKCE and dynamic client registration; a POST without a token answers 401 | CONFIRMED | https://www.itjobs.pt/mcp -> 200, text/html, 26,144 bytes: all of it; the API page says the same: "there is also an MCP server, with no API key needed: candidates connect with their ITJobs account" | - |
| 17 | "job_apply only works for jobs that take applications through ITJobs: for jobs on the company's own site it returns that address ... Up to 20 applications a day through assistants"; "your assistant asks you before sending" | CONFIRMED | Same page, word for word | - |
| 18 | `/api/docs` not opened; robots.txt not read; volume not read | UNVERIFIED | The host's three requests were spent on claims 12-17 | - |
| 19 | SAPO Emprego is "disponibilizado pela MEO" | CONFIRMED | https://ajuda.sapo.pt/condicoes-de-utilizacao-emprego-53404/ -> 200, 166,401 bytes: clause 1.1 | - |
| 20 | Its terms are dated 16 November 2026 | CORRECTED | Page date "16 de Novembro, 2026"; the candidates' conditions end "Última atualização: 28/11/2024"; a second part, "CONDIÇÕES DE UTILIZAÇÃO - EMPRESAS", follows | See the corrections |
| 21 | Terms 4.6: "Está expressamente vedada a utilização do portal SAPO Emprego para quaisquer fins, comerciais ou não, que não sejam a procura e a oferta de emprego, estágio, formação ou pesquisa de informação relacionada"; no clause on robots, automated reading or copying; they refer on to SAPO's general conditions | CONFIRMED | Same page, read whole: 4.6 word for word (it goes on to forbid selling services or earning through the portal); none of the search terms on automation or copying occurs; 1.2 names the "Política de Utilização do website - www.sapo.pt". The general conditions were not reached (see the unverified list) | - |
| 22 | SAPO Emprego's robots.txt, every agent: "Allow: /offers", "Disallow: /offers/search", "Disallow: /offers/*/report", "Disallow: /offers/*/contact", "Disallow: /offers/*/email", "Disallow: /company/", "Disallow: /apply-job/", "Disallow: /user/", "Disallow: /courses/search", the "net-empreg" addresses; "Allow: /offers/company/"; a sitemap | CONFIRMED | https://emprego.sapo.pt/robots.txt -> 200, text/plain, 791 bytes: those lines, with "Disallow: /logged/", "/superuser/", "/frontoffice/", "/contact", "/auth/", "/storage/", "/invite/", "/courses/*/report", "/courses/*/email", "/courses/clicks/" | - |
| 23 | Net-Empregos reset the connection | CONFIRMED | GET https://www.net-empregos.com/robots.txt -> no answer, curl error 56, "Recv failure: Connection reset by peer". One request; nothing else is known of the site | - |
| 24 | SAPO's robots.txt rules on "net-empreg" suggest a link between the two sites | UNVERIFIED | The rules are there (claim 22); what they mean was not established | - |
| 25 | Landing.jobs: terms "last updated on 13 November 2026"; publisher Landing.Jobs, Unipessoal, Lda. (2.5) | CONFIRMED | https://landing.jobs/tos -> 200, text/html, 117,564 bytes: "These terms were last updated on 13 November 2026."; "2.5. You are entering into this agreement with Landing.Jobs, Unipessoal, Lda." | - |
| 26 | Its terms forbid "(vii) Use, support or develop software, devices, scripts, robots or any other means or processes to access, monitor, scrape or copy the Platform, including profiles, contacts or other data, or create or otherwise drive inauthentic engagement" and "(ix) Use any manual process to monitor or copy any of the material of the Platform, unless expressly permitted in these Terms" | CONFIRMED | Same page: both, under "8.2. You shall not:" | - |
| 27 | Its robots.txt closes `/api/` (from the production system's notes) | UNVERIFIED | Not requested: one request to the host | - |
| 28 | The section number of that clause was not re-read | CORRECTED | 8.2(vii) and 8.2(ix), seen today; also 5.7 and, for the site's "AI Connector", 11.8: "Section 8.2 applies to your use of our AI Connector as it applies to any other use of the Platform" | See the corrections |
| 29 | Indeed and LinkedIn forbid automated access | UNVERIFIED | Not requested here. Indeed's Spanish terms were read today (Spain check, claim 85); the Portuguese edition was not | - |
| 30 | Register: company acts "são publicados em sítio da Internet de acesso público (https://publicacoes.mj.pt/), cuja consulta permite aceder gratuitamente à informação por ordem cronológica ou através de outros critérios de pesquisa como a denominação, o número de identificação de pessoa coletiva ou o concelho da localização da sede" | CONFIRMED | https://e-justice.europa.eu/topics/registers-business-insolvency-land/business-registers-eu-countries/pt_pt -> 200, 73,395 bytes: word for word | - |
| 31 | "A emissão das certidões, cópias e informações está sujeita ao pagamento dos emolumentos previstos no Regulamento Emolumentar dos Registos e do Notariado." | CONFIRMED | Same page | - |
| 32 | publicacoes.mj.pt: "Publicações de Atos Societários e de outras entidades", a search form; all companies since 1 January 2006 | CONFIRMED | https://publicacoes.mj.pt/ -> 200, text/html, 26,156 bytes: "Consultar e pesquisar todas as publicações" (`Pesquisa.aspx`); "A partir de 1 de Janeiro de 2006, o novo regime de publicações passou a aplicar-se a todas as empresas." | - |
| 33 | Nothing in bulk or by API; no terms on the publications site | NOT DISPROVED | Home page: no occurrence of API, termos, condições, reutiliza, robô or automat; three links (search, request a publication, legislation). The search itself was not requested | - |
| 34 | No Portuguese high-value dataset in "Companies and company ownership"; 282 Portuguese high-value datasets | CONFIRMED | data.europa.eu (Spain check, claim 72): Portugal 282; of the 24 in the category none is Portuguese | - |
| 35 | SICAE did not accept a connection | CONFIRMED | GET https://www.sicae.pt/ -> no answer, curl error 7, "Failed to connect to www.sicae.pt port 443". One request | - |
| 36 | The gov.pt service page: "Qualquer pessoa ou empresa pode pedir uma certidão permanente de registo comercial."; three kinds; valid 1 to 4 years; no amount on the page | CONFIRMED | https://www.gov.pt/servicos/pedir-a-certidao-permanente-do-registo-comercial -> 200, 50,808 bytes: all of it, "Atualizado em 19.10.2026", "ficando a certidão disponível após confirmação do pagamento"; no euro amount | - |
| 37 | Vendors: none listed; CVWarehouse from a search result; Noesis quoted on Bizneo's page | UNVERIFIED | No vendor's page for Portugal was opened by either pass. Noesis is quoted on Bizneo's page (Spain check, claim 76) with no country. Not sourced: drop | - |
| 38 | Paid: the permanent certificate - price not on the page | CORRECTED | https://registo.justica.gov.pt/en/Companies/Request-permanent-certificate -> 200, text/html, 41,407 bytes: "Cost. The cost of the request varies depending on the validity chosen for the certificate", then the table quoted in the corrections | From €25.00 for one year, for one entity |
| 39 | Paid: "Ficheiros de Dados Públicos" of INFORMA D&B - "Insolvências", "Dissoluções", "Ações", "Contratação Pública: Anúncios de Contratação Pública e/ou Contratos Públicos", "a partir de 80€/mês" ("Solicitar contacto") | CONFIRMED | https://www.einforma.pt/ficheiros-dados-publicos -> 200, 64,034 bytes: the four files, "a partir de 80€/mês", "Solicitar contacto" | - |
| 40 | Paid: INFORMA D&B's marketing databases - "todas as empresas portuguesas ... mas também os empresários em nome individual"; a twelve-month licence; no price on the page | CONFIRMED | Same page: "A nossa base de dados inclui todas as empresas portuguesas, nas diferentes formas jurídicas, mas também os empresários em nome individual"; "doze meses" occurs once; the only amount on the page is the 80€ | - |
| 41 | Links and directories: ITJobs' assistant server returns the company's own address for jobs applied for there; company profiles through `company_search` and `company_get`; SAPO's robots.txt keeps `/offers/company/` open | CONFIRMED | Claims 16, 17 and 22 | - |
| 42 | No archive of past adverts was found | NOT DISPROVED | dados.gov.pt, six searches (claims 10-11): counts and statistics only; data.europa.eu, first 30 results: statistics; nothing on the pages of IEFP read | - |
| 43 | 934 EURES vacancies with a workplace in Portugal | UNVERIFIED | EU-wide check, claim 1.11: not recounted | - |

## For a personal job search and applications

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| IEFP - iefponline | unclear | No terms on the content (the footer's "terms" are a privacy policy) and no robots.txt; a web list readable without a login, no feed; no employer's name in the list |
| BEP - public-employment exchange | unclear | A plain client is sent to a login helper; nothing read |
| ITJobs - public API | yes | A documented public API; a read-only key against an e-mail address; the terms allow use "unicamente para as suas necessidades pessoais". Applications in bulk or by automation are forbidden |
| ITJobs - assistant server | yes | Made for a candidate's own assistant, tied to the candidate's account; applying asks the user first, at most 20 a day |
| SAPO Emprego | unclear | Its own terms are silent on automated reading; SAPO's general conditions and its policy on AI were not read; robots.txt closes the search address to every agent |
| Net-Empregos | unclear | The connection was reset; nothing read |
| Landing.jobs | no | 8.2(vii): "Use, support or develop software, devices, scripts, robots or any other means or processes to access, monitor, scrape or copy the Platform" |
| Indeed (pt.indeed.com) | no | Its terms (EU-wide file; the Spanish edition read today) |
| LinkedIn | no | Its user agreement (EU-wide file); not requested here |
| Company publications - publicacoes.mj.pt | unclear | Free to consult, one search at a time; no terms on the page, no bulk or API offer |
| SICAE (activity codes) | unclear | No connection today |
| Permanent certificate of the commercial register | no | Paid: "Permanent registration certificate €25.00" for one year, one entity |
| INFORMA D&B files and marketing databases | no | Paid: "a partir de 80€/mês" |

The statistics office's monthly count of IEFP offers is left out of the table: a statistic, not adverts.

## Found beyond the research

- **iefponline's vacancy list is in plain HTML without a login** (5,640 offers, up to 50 a page, each with a
  detail link); the research had read the home page only. The list does not name the employer.
- **The price list of the permanent certificate** on the Ministry of Justice's registry site (see the
  corrections).
- **SAPO has a policy on AI** ("Política de Utilização de IA do Portal SAPO") beside its general conditions;
  neither was read. They decide whether SAPO Emprego may be read by a program.
- **Landing.jobs' terms speak of an "AI Connector"** for its customers (section 11) and apply the ban of 8.2 to
  it.
- **ITJobs' terms forbid automated applications, not automated reading** - and its assistant server asks the
  user before each application. A program may search and prepare; the person sends.
- No archive of past adverts on dados.gov.pt or data.europa.eu. The web archive Arquivo.pt publishes on
  dados.gov.pt lists of sites with their history (schools, professional associations) - none of job boards.
