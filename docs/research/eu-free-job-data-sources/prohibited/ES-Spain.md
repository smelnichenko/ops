# Spain (ES) - explicitly prohibited sources

Status: checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| tecnoempleo.com, www.tecnoempleo.com | Tecnoempleo | for every agent: crawling the RSS alert feed (`/alertas-empleo-rss.php`; by its name the feed of job alerts, not opened), the candidates' pages (`/profesionales/`, `/demanda-trabajo-informatica.php?`), `/accesoempresa.php`, the policy pages and site internals; the list and advert pages are not closed and a sitemap is offered | "User-agent: *", "Disallow: /graficos_estadisticas/", "Disallow: /imagenes/", "Disallow: /politicas/", "Disallow: /profesionales/", "Disallow: /marco.include.php", "Disallow: /marco.php", "Disallow: /politica.include.php", "Disallow: /politica.php", "Disallow: /validacion_enviar.php", "Disallow: /amp/*.mpt", "Disallow: /graficos/amp/", "Disallow: /_ajax/select_ajax.php", "Disallow: /assets5/fonts/flaticon/", "Disallow: /matomo/", "Disallow: /alertas-empleo-rss.php", "Disallow: /demanda-trabajo-informatica.php?", "Disallow: /accesoempresa.php" | https://www.tecnoempleo.com/robots.txt | robots.txt-partial |
| infoempleo.com, www.infoempleo.com | Infoempleo | for every agent: crawling the feeds (`/rss/`, `/ver_rss/`), the searches (`/buscar.empleo`, `/busqueda_ofertas_resultados.cfm`, `/busqueda_avanzada_ofertas.cfm`, `/trabajo/palabra_`), lists filtered by date, professional category, country, town or pay (`/trabajo/fecha_*/*`, `/trabajo/categoria-profesional_*/*`, `/trabajo/pais_*/*`, `/localidad_/*`, `/*salario_*`, `/trabajo/*/_*`), later pages of a list (`/*/pagina_*`), related offers and the print view of an advert, alerts, and the account and legal pages; the first page of an unfiltered list and the advert pages are not closed, and a sitemap of recent active offers is named | "User-agent: *", "Disallow: /trabajo/fecha_*/*", "Disallow: /trabajo/categoria-profesional_*/*", "Disallow: /trabajo/omitir2_*/*", "Disallow: /trabajo/omitir1_*/*", "Disallow: /trabajo/pais_*/*", "Disallow: /ver_rss/", "Disallow: /busqueda_ofertas_resultados.cfm", "Disallow: /buscar.empleo", "Disallow: /busqueda_avanzada_ofertas.cfm", "Disallow: /buscar.empleo/", "Disallow: /candidato42/asp/imprimirOferta/", "Disallow: /candidato42/html/imprimirOferta/", "Disallow: /rss/", "Disallow: /ofertas/ofertasrelacionadas/", "Disallow: /localidad_/*", "Disallow: /trabajo/*/_*", "Disallow: /trabajo/palabra_", "Disallow: /alertas/", "Disallow: /*salario_*", "Disallow: /*categoria-profesional*", "Disallow: /avisolegal/*", "Disallow: /*/categoria-profesional_*", "Disallow: /*/pagina_*" | https://www.infoempleo.com/robots.txt | robots.txt-partial |

Notes for the reader of this file (not rows):
- **InfoJobs is not a row here, and that is a gap, not a clearance.** The first pass carried a row for
  infojobs.net and www.infojobs.net from the site's robots.txt (older list and advert addresses closed to every
  agent). The check was not allowed any request to www.infojobs.net or developer.infojobs.net today (the site had
  answered the researcher with a robot check, and the developer host's limit was spent), so no clause of
  InfoJobs was seen by the check and none may stand in a checked file. Its website terms (`/lex.xhtml`) were
  never read by anyone in this study.
- Both rows rest on robots.txt alone and close some addresses only. Tecnoempleo's terms
  (https://www.tecnoempleo.com/politicaymarco.php) were read today and hold no clause on robots, automated
  reading or copying. Infoempleo's legal notice was not requested: robots.txt closes its address
  (`/avisolegal/*`) to every agent.
- Rules that name particular crawlers only, not rows: Tecnoempleo closes the whole site to AnthropicBot, Claude,
  ClaudeBot, anthropic-ai, Claude-Web, Claude-SearchBot, yacybot, emsi_bot and GPTBot; Infoempleo to ShopWiki and
  PetalBot; www.sepe.es to GPTBot, OAI-SearchBot, ChatGPT-User, ClaudeBot, Claude-User, Claude-SearchBot,
  PerplexityBot, CCBot, Bytespider, Amazonbot, meta-externalagent and Google-Extended.
- Indeed is the same in every country and has its row in the EU-wide file. Its Spanish terms were read today at
  https://es.indeed.com/legal ("Última actualización: 1 de abril de 2026"): "use ningún sistema automatizado
  (bots, scrapers, arañas, IA o Agentic AI) para acceder, extraer datos o enviar contenido al Sitio, de forma
  masiva o de otro modo, sin el permiso expreso por escrito de Indeed" - so `es.indeed.com` belongs with the
  hosts of that row. LinkedIn likewise (not requested).
- Not rows, with a rule worth knowing: administracion.gob.es (robots.txt, every agent: "Disallow: /buscador",
  "Crawl-delay: 60", "Visit-time: 0100-0645", "Request-rate: 1/1m"; the public-employment pages are not closed);
  www.sepe.es (every agent: "Crawl-delay: 10", "Disallow: /*?", "Disallow: /HomeSepe/rssgen/"; it holds no
  vacancies).
- Left out on purpose: Empléate (www.empleate.gob.es: the certificate failed verification, nothing read); the
  registrars' open-data portal (no request made; it had refused the researcher - a technical refusal, and not a
  job source); Murcia's endpoint (a redirect to a bot check today - a technical refusal; its terms allow reuse);
  the regional open datasets (open licences); Madrid's vacancy list (its legal notice allows reuse).
