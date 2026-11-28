# Spain (ES) - explicitly prohibited sources

Status: first pass - not yet independently checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| infojobs.net, www.infojobs.net | InfoJobs (Adevinta Jobs) | crawling, for every agent, of a list of older list and advert addresses (`/busqueda_ofertas_lista_home.cfm`, `/ofertas_lista.cfm`, `/ver-oferta.xhtml`, `/visualizar_oferta.ij/`, `/visualizar_oferta.cfm`, `/buscar.empleo/`, `/*-i.xhtml$`, `/*?session_oferta=*`), of `/react`, `/webapp`, `/*.prf$` and of the legal page `/lex.xhtml`; today's search address `/jobsearch/search-results/list.xhtml` is closed to LinkedInBot only, and the rest of the site stays open | "User-agent: * Disallow: /busqueda_ofertas_lista_home.cfm Disallow: /ofertas_lista.cfm Disallow: /ver-oferta.xhtml Disallow: /visualizar_oferta.ij/ Disallow: /visualizar_oferta.cfm [...] Disallow: /buscar.empleo/ [...] Disallow: /lex.xhtml [...] Disallow: /*?session_oferta=* Disallow: /*/dir$ Disallow: /*dgv=* Disallow: /*-i.xhtml$" and "User-Agent: * Allow: /ads.txt Allow: /app-ads.txt Disallow: /react Disallow: /webapp Disallow: /*.prf$" | https://www.infojobs.net/robots.txt | robots.txt-partial |
| tecnoempleo.com, www.tecnoempleo.com | Tecnoempleo | crawling, for every agent, of the RSS alert feed (`/alertas-empleo-rss.php`), `/profesionales/`, `/demanda-trabajo-informatica.php?`, `/politica.php`, `/accesoempresa.php` and site internals; the list and advert pages stay open and a sitemap is offered | "User-agent: * Disallow: /graficos_estadisticas/ Disallow: /imagenes/ Disallow: /politicas/ Disallow: /profesionales/ [...] Disallow: /alertas-empleo-rss.php Disallow: /demanda-trabajo-informatica.php? Disallow: /accesoempresa.php" | https://www.tecnoempleo.com/robots.txt | robots.txt-partial |
| infoempleo.com, www.infoempleo.com | Infoempleo | crawling, for every agent, of the feeds (`/rss/`, `/ver_rss/`), of lists filtered by date, professional category or country (`/trabajo/fecha_*/*`, `/trabajo/categoria-profesional_*/*`, `/trabajo/pais_*/*`, `/trabajo/omitir1_*/*`, `/trabajo/omitir2_*/*`), of `/buscar.empleo`, `/ofertas/ofertasrelacionadas/`, the print view of an advert (`/candidato42/asp/imprimirOferta/`) and the login and account areas; the other list and advert pages stay open | "User-agent: * [...] Disallow: /trabajo/fecha_*/* Disallow: /trabajo/categoria-profesional_*/* Disallow: /trabajo/omitir2_*/* Disallow: /trabajo/omitir1_*/* Disallow: /trabajo/pais_*/* Disallow: /ver_rss/ [...] Disallow: /buscar.empleo [...] Disallow: /candidato42/asp/imprimirOferta/ [...] Disallow: /rss/ Disallow: /ofertas/ofertasrelacionadas/" | https://www.infoempleo.com/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- All three rows rest on robots.txt alone and close only some addresses. InfoJobs' own legal conditions
  (`/lex.xhtml`) could not be read: the site answered the second request with a robot check (HTTP 405, "¿Eres
  humano o un robot?") - a technical refusal, no clause read. Whether the InfoJobs addresses named in its
  robots.txt are still in use was not established. Tecnoempleo's terms
  (https://www.tecnoempleo.com/politicaymarco.php) were read and hold no clause on automated reading.
  Infoempleo's terms were not found (`/aviso-legal/` answered 404).
- Rules that name particular crawlers only, not rows: Tecnoempleo closes the whole site to AnthropicBot, Claude,
  ClaudeBot, anthropic-ai, Claude-Web, Claude-SearchBot, yacybot, emsi_bot and GPTBot; InfoJobs closes the whole
  site to "jobrapido" and `/jobsearch/search-results/list.xhtml` to LinkedInBot; Infoempleo asks msnbot for a
  crawl delay.
- InfoJobs' API terms (https://developer.infojobs.net/legal/legal/terms-of-use.xhtml , "Noviembre 2012") are
  left out on purpose: they forbid kinds of application ("Aplicaciones que sean agregadores de ofertas", "Usar
  los contenidos o datos de InfoJobs para crear otro portal de empleo") and put storing or exporting data under
  a partner contract - limits on purpose and a paid or contract tier, not a ban on automated reading.
- Indeed is the same in every country and has its row in the EU-wide file. Its Spanish terms were read today at
  https://es.indeed.com/legal ("Última actualización: 1 de abril de 2026"): "use ningún sistema automatizado
  (bots, scrapers, arañas, IA o Agentic AI) para acceder, extraer datos o enviar contenido al Sitio, de forma
  masiva o de otro modo, sin el permiso expreso por escrito de Indeed" - so `es.indeed.com` belongs with the
  hosts of that row. LinkedIn likewise (not requested).
- Left out on purpose: Empléate (www.empleate.gob.es: the certificate failed verification, nothing read); the
  registrars' open-data portal opendata.registradores.org ("Request Rejected" - a technical refusal, and not a
  job source); the regional open datasets (open licences); the regional vacancy pages and
  administracion.gob.es (terms not read).
