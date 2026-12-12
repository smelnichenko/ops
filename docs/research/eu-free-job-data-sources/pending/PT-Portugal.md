# Portugal (PT) - sources for future investigation

Date: 2026-11-28

| Hosts | Source | What it would give | Why it is not included | What would settle it | Obstacle |
|---|---|---|---|---|---|
| iefponline.iefp.pt | iefponline vacancy search (Instituto do Emprego e Formação Profissional, IEFP) | live vacancies of the state employment service: 5,640 offers in HTML without a login, up to 50 a page, with occupation, municipality, schedule, contract, expected start, form of work, schooling and a detail link; no employer's name | no terms of use for its content: the footer's "Privacidade e Termos de Utilização" leads to a privacy policy only; no robots.txt (404); no feed, API or dataset found | ask IEFP whether a program may read `https://iefponline.iefp.pt/IEFP/pesquisas/search.do?cat=ofertaEmprego` for one person's own job search | terms-unclear |
| www.bep.gov.pt, www.sgu.gov.pt | BEP - Bolsa de Emprego Público (public-employment exchange) | public-sector vacancies | https://www.bep.gov.pt/ answers 302 to a login helper, `https://www.sgu.gov.pt/v3/loginAux.aspx?retorno=...`; nothing read | open https://www.bep.gov.pt/ in a browser and read its terms | unverified |
| www.net-empregos.com | Net-Empregos | live vacancies of a Portuguese job board | the connection was reset on both passes (curl error 56); nothing read | read the site's terms and robots.txt in a browser | refused |
| publicacoes.mj.pt | "Publicações de Atos Societários e de outras entidades" | company acts of all companies since 1 January 2006, free to consult by name, tax number (NIPC) or municipality of the seat | no terms, API or reuse statement on its home page; the search itself was not requested; nothing in bulk | ask the site's publisher whether a program may read the publications search | terms-unclear |
| www.sicae.pt | SICAE (lookup of activity codes) | a company's activity codes | the host did not accept a connection on both passes (curl error 7) | open https://www.sicae.pt/ in a browser and read its terms | unverified |
