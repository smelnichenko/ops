# Spain (ES) - check of the research

Checked on 2026-11-28 (19:18-19:42 UTC). Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`), no
added headers except `Accept: application/json` on the BOE API (as its documentation describes) and one
`Accept-Encoding: gzip` on the Feina Activa file; no `-L`, one request at a time, every transfer capped at 2 MB.
Two web searches, for finding pages only. No account, key or login. Requests per host: opendata.aragon.es 8,
www.boe.es 6, datos.gob.es 5, data.europa.eu 3 (of ten shared with the Portugal, Italy and Malta files), 3 each to
www.tecnoempleo.com, www.sepe.es, feinaactiva.gencat.cat, datos.juntadeandalucia.es,
analisis.datosabiertos.jcyl.es, administracion.gob.es and www.juntadeandalucia.es, 4 to
datosabiertos.regiondemurcia.es, 2 each to www.einforma.com, www.comunidad.madrid, sede.sepe.gob.es, help.factorialhr.com and
abertos.xunta.gal, and 1 each to www.empleate.gob.es (certificate failed verification again: nothing bypassed),
es.indeed.com (its terms page), www.infoempleo.com, www.euskadi.eus, www.bizneo.com, web.gencat.cat,
sefapps.carm.es (answered with a redirect to a bot check: host dropped), sede.registradores.org,
openmercantil.es, opendata.euskadi.eus, oficinavirtualempleo.comunidad.madrid, emprego.xunta.gal,
datos.comunidad.madrid, datosabiertos.navarra.es (timed out), apps.lanbide.euskadi.net (timed out),
analisi.transparenciacatalunya.cat and ametic.es. No request to www.infojobs.net, developer.infojobs.net or
opendata.registradores.org: what depends on them is UNVERIFIED (blocked). No employer's board and no vendor data
endpoint was requested. Request log: `evidence/request-logs/southwest-europe-check.tsv`.

The Feina Activa file declares 7,578,638 bytes and its server ignores Range and does not compress, so curl's size
guard refuses it outright. It was read once more with the transfer cut by the client after 400,000 bytes (409,306
bytes received) - a partial read, well under the cap. Records of the vacancy files carry contact details: field
names and counts only were read, and every saved body was deleted after reading.

From about 19:39 UTC the cap for terms of use, price lists and documentation was 20 MB (the coordinator's change);
data files stayed at 2 MB or a small sample. No Spanish document had been cut by the 2 MB cap. Three legal
notices were then read again whole and searched with the wider Spanish list (robot, automatiz, automátic, scrap,
spider, crawl, rastre, extracci, extraer, masiv, reproduc, copia, base(s) de datos, prohib, minería, sistemátic,
inteligencia artificial): the BOE's, the Junta de Andalucía's and Murcia's. The legal notice of
administracion.gob.es could not be read again (its three requests were spent): its search covered robot,
automatiz, scrap, extracci, masiv, spider, crawler, prohib and reutiliza only.

The research file has the section "Through the employers"; it is checked below (claims 60, 67-69, 71-77, 86-88;
its paid products in claims 78-81).

## Corrections and unverified claims (apply these first)

- CORRECTED (claim 11, and the takeaway): **Catalonia's Feina Activa file names the employer.** The research did
  not read the file and concluded "None of the regional files seen names the employer in a field". Each `<ad>` of
  https://feinaactiva.gencat.cat/api/offers/offers-xml holds `id`, `url`, `title`, `content`, `company`,
  `experience`, `requirements`, `studies`, `category`, `contract`, `workingHours`, `date`, `salaryMin`, `salaryMax`,
  `city`, `region`, `disability`, `postcode`, `status`, `origin`. In the first 267 records `company` is filled in
  all 267 (189 distinct values), `salaryMin` in 136, `studies` in 26, `category` in none; there is no occupation
  code and no link to the employer's own page (`url` is the advert on feinaactiva.gencat.cat).
- CORRECTED (claim 14): Feina Activa holds about 5,070 offers - an estimate: 7,578,638 bytes at 1,495 bytes a
  record in the part read. Dates in the part read run from 31/08/2026 to 23/11/2026.
- CORRECTED (claim 13): the Catalan portal's own record was last changed on 17 September 2026
  (`viewLastModified` 2026-09-17 09:55 UTC), not 16/09.
- CORRECTED (claim 24): Castilla y León's `fuente_contenido` has four values, not two: "ECYL" 810, "Internet /
  Prensa" 153, "Organismo oficial" 63, "Red EURES" 44 (sum 1,070). Publication dates run from 2026-04-01 to
  2026-11-26.
- CORRECTED (claim 23): the Castilla y León dataset has 14 fields; beyond the ten named there are
  `provincia_alternativa`, `localidad_asset`, `localidad_asset2` (province code) and `documentos_asociados`.
- UNVERIFIED (claim 29): **Murcia's endpoint did not serve this client.** GET
  https://sefapps.carm.es/sefApps/rest/ofertas/ofertas at 19:21 UTC -> 302 to `validate.perfdrive.com` (a Radware
  bot-manager check), after the researcher's two requests to the host an hour earlier had been answered. Not
  followed; the host was dropped. The 204 offers and the 485,534 bytes are the researcher's.
- CORRECTED (claim 32): the Murcia dataset page is at
  https://datosabiertos.regiondemurcia.es/carm/catalogo/empleo/ofertas-de-empleo-activas-en-la-region-de-murcia ;
  the address in the research (with a trailing id) answers 404.
- CORRECTED (claim 33): Murcia's update cycle is stated: "Frecuencia de actualización: Instantánea / Continua (en
  el momento de solicitarse)"; first published 01/04/2019, last modified 27/11/2026.
- CORRECTED (claims 39-40): Andalusia's public-sector dataset has a licence and a size. Its record names
  http://juntadeandalucia.es/informacion/legal.html , which says "Dichos textos están disponibles a través de una
  licencia-tipo Creative Commons Reconocimiento 3.0" and allows copying, commercial use and derived works; the
  `/count` operation answers without a key: 5,234 records. Verdict "unclear" becomes "yes".
- CORRECTED (claim 44): the Comunidad de Madrid's legal notice was read: "La Comunidad de Madrid permitirá la
  reutilización de todos los contenidos y datos difundidos por medio de este sitio, siempre que no se indique lo
  contrario", with the source and the date of extraction named. Verdict "unclear" becomes "yes" (a web page only).
- CORRECTED (claim 49): Aragón's record states a cycle: Frequency "Instantánea".
- CORRECTED (claim 53): **Aragón's BOE history file is a large archive.** It holds more than 100,000 rows and
  fewer than 250,000: row 20,000 (newest first) is dated 17/12/2025, row 40,000 27/01/2025, row 100,000
  03/09/2022, and row 250,000 does not exist. Newest rows 28/11/2026.
- CORRECTED (claim 48, added): in Aragón's file of calls open for application, 690 of the 1,079 rows are of
  `tipo` "Interna" (posts for people already in the civil service), 354 "Libre", 35 "Libre+Interna"; and
  `organo_convocante` has only 28 values (the gazette's section, e.g. "ADMINISTRACIÓN LOCAL") - the body that
  hires is named in `titulo`.
- CORRECTED (claim 3): SEPE's page does not say that searching Empléate needs no registration. It says "Es
  conveniente que te registres en el portal de empleo Empléate ... para poder beneficiarte de los siguientes
  servicios: Buscar, consultar e inscribirte en las ofertas de trabajo ...". Whether search works without an
  account could not be tested.
- CORRECTED (claim 57): the legal notice of administracion.gob.es was read (200, 82,152 bytes): no word on
  robots, automated reading or reuse in the text received. The verdict stays "unclear".
- CORRECTED (claim 70): Tecnoempleo's home page links a page "API, integraciones y partners"
  (https://www.tecnoempleo.com/api-integraciones.php). The research's "Documentation: none for reading by
  program" falls; the page itself was not opened (the host's three requests were spent).
- CORRECTED (claim 58): Infoempleo's robots.txt closes more than the research lists: for every agent also
  `/*/pagina_*` (later pages of a list), `/trabajo/palabra_` (keyword search), `/trabajo/*/_*`, `/*salario_*`,
  `/*categoria-profesional*`, `/localidad_/*`, `/alertas/` and the legal pages `/avisolegal/*`; it names a sitemap
  of recent active offers (`sitemap-ofertas-activas-recientes.xml`).
- CORRECTED (claim 75): OpenMercantil was opened (its listing on datos.gob.es and its home page): a third-party
  site, "292.395 empresas por nombre o CIF", search by province and CNAE sector, pages "API REST", "Datasets y
  descargas", "Mi API key" and "Términos de uso" (none opened).
- UNVERIFIED (blocked), claims 61-66 and 78: everything on InfoJobs - the developer site, the operations, how a
  key is issued, the API terms of November 2012 and their clauses, the website's robots.txt, the robot check
  (405), the partner programme. No request was made to www.infojobs.net or developer.infojobs.net.
- UNVERIFIED (blocked), claims 68 and 81: the registrars' open-data portal (what it shows, its terms) and the
  price of register extracts. No request to opendata.registradores.org; the services address redirects to its
  home page; one web search found no price page.
- UNVERIFIED: Empléate itself - terms, robots.txt, fields, volume (claim 4: the certificate fails verification).
- UNVERIFIED: Lanbide's endpoint (claim 20) - no answer, again a timeout after 30 s; volume unknown.
- UNVERIFIED: Navarra's company directory (claim 72) - the portal's API timed out again; fields unread.
- UNVERIFIED: Infoempleo's terms (claim 59) - their address is closed to every agent by robots.txt
  (`Disallow: /avisolegal/*`), so it was not requested.
- UNVERIFIED: the EURES count of 26,927 (the EU-wide check did not recount per country); the six feeds by level
  of qualification on the public-employment RSS page (the page was seen, that detail not re-read); the old
  Castilla y León `.json` address; the catalogue's "daily" for Castilla y León; the second Generalitat dataset;
  DIRCE; ENISA's list; scrapers on apify.com (search results, third parties); LinkedIn (EU-wide file).

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | SEPE's page describes Empléate - "En Empléate se incorporan todas las ofertas de empleo de los portales colaboradores" - and links one vacancy search per autonomous community | CONFIRMED | https://www.sepe.es/HomeSepe/encontrar-trabajo/ofertas-empleo.html -> 200, text/html, 263,715 bytes: the sentence, and 17 regional links (Andalucía to La Rioja) | - |
| 2 | Empléate offers no feed, API or dataset | NOT DISPROVED | The sentence "no dispone de datos abiertos ni de una interfaz documentada para su reutilización" is the requester's, on the request page (claim 7). SEPE's own "Catálogo de datos del SEPE" (claim 5) lists four statistical datasets, none of offers; the national catalogue (claim 54) and data.europa.eu (40 first results for "ofertas de empleo", Spain) show no dataset of SEPE. The portal itself was not reachable | - |
| 3 | No registration is needed to search Empléate (per SEPE's page) | CORRECTED | Same page: "Es conveniente que te registres ... para poder beneficiarte de los siguientes servicios: Buscar, consultar e inscribirte en las ofertas de trabajo. Crear tu currículum. ..." | SEPE's page lists searching among what registration is advised for; untested |
| 4 | www.empleate.gob.es cannot be reached with a verified certificate | CONFIRMED | GET https://www.empleate.gob.es/robots.txt -> no answer, curl error 60, "SSL certificate problem: unable to get local issuer certificate". One request, nothing bypassed. Terms, robots.txt, fields and volume stay unread | - |
| 5 | SEPE's open-data catalogue is statistics (from a search summary) | CONFIRMED | https://sede.sepe.gob.es/portalSede/datos-abiertos/catalogo-de-datos-del-SEPE.html -> 200, 56,238 bytes: "A continuación se listan los datos reutilizables disponibles en datos.gob.es": contracts by municipality, job seekers by municipality, spending on unemployment benefits, registered unemployment by municipality. The word "oferta" does not occur | - |
| 6 | www.sepe.es/robots.txt: for every agent "Crawl-delay: 10", "Disallow: /HomeSepe/rssgen/", "Disallow: /*?", "Disallow: /*.pdf$"; the whole site closed to named AI crawlers | CONFIRMED | -> 200, text/plain, 2,944 bytes: those lines under "User-agent: *"; "Disallow: /" for GPTBot, OAI-SearchBot, ChatGPT-User, ClaudeBot, Claude-User, Claude-SearchBot, PerplexityBot, CCBot, Bytespider, Amazonbot, meta-externalagent and Google-Extended | - |
| 7 | A request for Empléate's offers as open data: filed 09/11/2026, updated 23/11/2026, 3 requesters, "Asignado", SEPE | CONFIRMED | https://datos.gob.es/es/solicitud-de-datos/ofertas-de-empleo-del-portal-unico-de-empleo-empleate-sepe-en-formato-reutilizable -> 200, 95,775 bytes: all five values | - |
| 8 | Scrapers of Empléate are sold on apify.com | UNVERIFIED | Not opened (third party) | - |
| 9 | 26,927 EURES vacancies with a workplace in Spain | UNVERIFIED | EU-wide check, claim 1.11: per-country counts not recounted | - |
| 10 | Feina Activa: one XML file at https://feinaactiva.gencat.cat/api/offers/offers-xml , no key, 7,578,638 bytes, the server ignores Range | CONFIRMED | GET with `Accept-Encoding: gzip` -> 200, application/xml, `content-length: 7578638`, refused by the size guard (curl 63); GET cut by the client after 400,000 bytes -> 200, the file starts `<ofertes><feinaactiva><ad>` | - |
| 11 | Its fields were not read; whether it names the employer is not established | CORRECTED | Part read: 267 complete `<ad>` records with the 20 elements listed above; `company` filled in all, e.g. "GENERALITAT DE CATALUNYA" in 11; `origin` "FA" and `status` "PUBLISHED" in all; `contract` and `workingHours` as text | The file names the employer (`company`), gives pay bounds in about half the records, contract type, hours, town, postcode, and the advert's address on the portal |
| 12 | Licence: "La Llicència oberta d'ús d'informació - Catalunya és un acord de llicència que permet els usuaris compartir, modificar i utilitzar lliurement aquesta informació ..." | CONFIRMED | https://web.gencat.cat/ca/generalitat/dades-indicadors/dades-obertes/llicencies -> 200, 155,312 bytes: that sentence; "Què permet aquesta llicència? La reutilització de la informació. La distribució i la comunicació pública de la informació. La transformació de la informació per fer-ne obres derivades"; "Condicions d'ús: No es pot alterar el contingut de la informació. ... Cal citar la font ... S'ha d'informar de la darrera data d'actualització". The record's licence field is "See Terms of Use" with a link to that page | - |
| 13 | "Freqüència d'actualització: Diària"; record last changed 16/09/2026 | CORRECTED | https://analisi.transparenciacatalunya.cat/api/views/32kr-h32h.json -> 200, 4,082 bytes: "Diària"; `viewLastModified` 1789638900 = 2026-09-17 09:55 UTC; created 2023-05-17 | Daily; record last changed 17 September 2026 |
| 14 | Offers not counted | CORRECTED | 267 records in 400,000 bytes, 1,495 bytes each on average | About 5,070 offers (estimate) |
| 15 | feinaactiva.gencat.cat/robots.txt: a `User-agent: *` group with no Disallow line, and a sitemap | CONFIRMED | -> 200, text/plain, 83 bytes: "User-agent: *", "Sitemap: https://feinaactiva.gencat.cat/sitemap.xml" | - |
| 16 | The Catalan record: assetType "href", category "Treball", language Catalan, access point the XML address | CONFIRMED | Same answer as claim 13 | - |
| 17 | A second Generalitat dataset "Ofertas de trabajo temporales" (RSS, hourly) | UNVERIFIED | Not looked for | - |
| 18 | Lanbide's open dataset: JSON, JSONP and RSS, daily, CC BY 4.0, without the offers Lanbide only relays | CONFIRMED | https://opendata.euskadi.eus/catalogo/-/ofertas-de-empleo-de-lanbide/ -> 200, 155,777 bytes: three downloads on apps.lanbide.euskadi.net; "Licencia: Reconocimiento CC BY" linked to https://creativecommons.org/licenses/by/4.0/ ; "Fecha de creación 25/01/2019", "Fecha de actualización 28/11/2026", "Frecuencia de actualización: Diario"; "No incluye las ofertas de trabajo que Lanbide no gestiona pero publica en su portal" | - |
| 19 | The guide's record: `codigo`, `desEmpleo`, `desPuesto`, `tipo`, `pais`, `provincia`, `municipio`, `mod`, `fecMod`, `fecPub`, `disc`, `url`; no employer, pay or occupation code | CONFIRMED | https://www.euskadi.eus/contenidos/ds_eventos/ofertas_empleo_lanbide/es_calendar/adjuntos/ofertas-lanbide-json.pdf -> 200, application/pdf, 568,668 bytes, one page: the example record and the notes ("el JSON solo contiene ofertas gestionadas por Lanbide"; types 2-4: press and Infoempleo, public employment, EURES) | From the guide's example, not from live data |
| 20 | The Lanbide endpoint did not answer | CONFIRMED | GET https://apps.lanbide.euskadi.net/apps/OF_OFERTAS_ODE_JSON -> no answer, curl error 28 after 30 s; not retried. Volume and the RSS variant unread | - |
| 21 | Castilla y León: dataset `ofertas-de-empleo`, API and bulk export, no key | CONFIRMED | https://analisis.datosabiertos.jcyl.es/api/explore/v2.1/catalog/datasets/ofertas-de-empleo -> 200, 6,374 bytes; two record queries -> 200; no key sent | - |
| 22 | Licence "CC BY 4.0 ES" | CONFIRMED | Same answer: `license` "CC BY 4.0 ES", `license_url` https://creativecommons.org/licenses/by/4.0/deed.es_ES , publisher "Junta de Castilla y León" | - |
| 23 | Fields: `titulo`, `provincia`, `fecha_publicacion`, `descripcion`, `fuente_contenido`, `localidad_asset0`, `identificador`, `actualizacionmetadatos`, `enlace_al_contenido`, `geografico`; no employer field | CORRECTED | 14 fields in the answer | Those ten plus `provincia_alternativa`, `localidad_asset`, `localidad_asset2`, `documentos_asociados`; no employer field, no occupation code, no pay field |
| 24 | `fuente_contenido`: "ECYL", "Organismo oficial" | CORRECTED | Grouped query -> 200, 524 bytes: ECYL 810, Internet / Prensa 153, Organismo oficial 63, Red EURES 44 | Four sources; three quarters are ECyL's own offers |
| 25 | 1,070 records | CONFIRMED | `records_count` 1070; `total_count` 1070 | - |
| 26 | The portal says "Frecuencia de actualización: Mensual"; data modified 2026-11-27; newest records 2026-11-26 | CONFIRMED | "Frecuencia de actualización: Mensual."; `update_frequency` "MONTHLY"; `modified` 2026-11-27T21:00:48Z; two newest records dated 2026-11-26 (a cook's post in León from ECYL; a town council's competition in Salamanca) | Monthly by its label, refreshed the evening before in fact |
| 27 | `enlace_al_contenido` leads to the offer's page on empleo.jcyl.es | CONFIRMED | Both records: https://empleo.jcyl.es/web/jcyl/Empleo/es/Plantilla100Detalle/... | - |
| 28 | The older `.json` address redirects to the export | UNVERIFIED | Not requested again | - |
| 29 | Murcia: https://sefapps.carm.es/sefApps/rest/ofertas/ofertas returns a JSON array of 204 offers, 485,534 bytes, no key | UNVERIFIED | GET -> 302, text/html, 1,418 bytes, `location: https://validate.perfdrive.com/?...` (server "rdwr"; a bot-manager validation). Not followed; host dropped | Today the endpoint sent a plain client to a bot check on the third request from this address |
| 30 | Murcia's fields: offer number, start and end dates, municipality, title, full text, contact, level, sector, months of experience, driving licences, highlighted, details address | CONFIRMED | From the publisher's data dictionary on the dataset page (claim 32): "descripcion, municipio, Identificador de la oferta, fecha de Inicio, fecha de Fin, descripción adicional, contacto, meses de experiencia, Nivel Profesional, permisos de Conducir, destacado (true/false), url Detalle, sector Profesional". Not seen in the data | No employer field in the dictionary |
| 31 | Murcia's terms: "Las presentes condiciones generales permiten la reutilización de los documentos sometidos a ellas pera fines comerciales y no comerciales. La reutilización autorizada incluye, a modo ilustrativo, actividades de copia, difusión, modificación, adaptación, extracción, reordenación y combinación de la información." | CONFIRMED | https://datosabiertos.regiondemurcia.es/avisolegal -> 200, 20,843 bytes: word for word; the site belongs to the Fundación Integra. Read whole (6,614 characters): no word on robots or automated reading; conditions "Está prohibido desnaturalizar el sentido de la información", cite the source, give the date of the last update | - |
| 32 | Murcia's dataset page address | CORRECTED | The research's address -> 404 ("El recurso requerido ... no se encuentra disponible"); without the trailing id -> 200, 22,273 bytes: publisher CARM, licence http://datosabiertos.regiondemurcia.es/avisolegal , download = the endpoint | https://datosabiertos.regiondemurcia.es/carm/catalogo/empleo/ofertas-de-empleo-activas-en-la-region-de-murcia |
| 33 | Murcia's update cycle is not stated | CORRECTED | Same page: "Frecuencia de actualización: Instantánea / Continua (en el momento de solicitarse)"; "Fecha de primera publicación 01/04/2019"; "Fecha de última modificación 27/11/2026" | Computed at the moment of the request |
| 34 | Galicia's dataset page: "Data de alta: 07-02-2012", "Data de actualización: 28-11-2026", "Frecuencia de actualización: diario", "Licenza: Creative Commons BY SA 4.0", "RSS (5 Kb)" | CONFIRMED | https://abertos.xunta.gal/catalogo/economia-empresa-emprego/-/dataset/0042/ofertas-emprego -> 200, 191,312 bytes: all five | - |
| 35 | Its feed is dead: 302 to emprego.xunta.gal, then 404 | CONFIRMED | The `.rss` address -> 302 to https://emprego.xunta.gal/portal/ws_difusion_rss.php -> 404, 26,355 bytes, "Páxina non atopada" | - |
| 36 | Andalusia's public-sector API: OpenAPI "Ofertas de empleo de las eeii", version 1.1.0, 11 paths | CONFIRMED | https://datos.juntadeandalucia.es/api/v0/job-offering-public-sector/openapi.json -> 200, 10,815 bytes: `/all`, `/search` (GET and POST), `/count`, `/{bid}`, `/generate_files`, six `/option-values/...` | - |
| 37 | No key | CONFIRMED | `/count` -> 200 without credentials. The file declares one security scheme, "HTTPBasic"; which operation asks for it was not read | - |
| 38 | It holds "las ofertas de empleo de personal laboral de las entidades instrumentales ... publicadas a partir de 18 de noviembre de 2019" | CONFIRMED | https://datos.gob.es/es/catalogo/a01002820-ofertas-de-empleo-de-entidades-instrumentales -> 200, 127,846 bytes: that description; created 13/11/2019, last updated 24/04/2025 | - |
| 39 | Licence not read | CORRECTED | The record's licence is http://juntadeandalucia.es/informacion/legal.html ; https://www.juntadeandalucia.es/informacion/legal.html -> 200, 140,769 bytes: "La Junta de Andalucía promueve el libre uso y reutilización de los textos disponibles en el presente Portal ... a través de una licencia-tipo Creative Commons Reconocimiento 3.0 ... te autoriza a: Copiar, redistribuir y comunicar públicamente ... Hacer un uso comercial ... Generar obras derivadas". Read whole (14,248 characters): no word on robots, automated reading, extraction or databases; one limit on access: "no podrá acceder al Portal de modo que dañe, deteriore, inutilice o sobrecargue los servicios" | Reuse allowed with attribution; do not overload the service |
| 40 | Volume not read | CORRECTED | `/count` -> 200, `{"count":{"result":5234}}` | 5,234 records since November 2019 |
| 41 | Search parameters `announcement_status`, `organism`, `job_name`, `job_official_degree_requirements`, `announcement_type`, `provinces`, `locality`, `job_agreement` | CONFIRMED | In the OpenAPI file, with `job_specific_degree_requirements`, `order_by`, `mode`, `format`, `size`. A search without its filters -> 422, "field required" | - |
| 42 | Madrid's list: columns Identificador, Título, Ocupación, Fecha de publicación, Nivel formativo requerido, Localización, Oficina de empleo; 196 offers; public without a login; no employer column | CONFIRMED | https://oficinavirtualempleo.comunidad.madrid/AreaPublica/Ofertas/ -> 200, text/html, 903,972 bytes: those headers (and a hidden one), 196 detail links, dates back to 21/01/2026 | - |
| 43 | No vacancy dataset on Madrid's open data portal | NOT DISPROVED | https://datos.comunidad.madrid/api/action/package_search?q=ofertas%20empleo -> 200, count 2: Metro de Madrid and the municipal transport company (statistics) | - |
| 44 | Madrid's terms not read | CORRECTED | The list links the region's legal notice; https://www.comunidad.madrid/atencion-ciudadano/aviso-legal-privacidad -> 200, 112,416 bytes: reuse of all contents and data allowed "a condición de que no se altere el contenido de la información, ... se mencione la fuente, se indique la fecha de extracción o uso"; it names "el dominio www.comunidad.madrid, todos los subdominios"; no word on robots | Reuse allowed with attribution |
| 45 | Aragón's dataset "Datos de anuncios de oposiciones y ofertas de empleo público", licence "Creative Commons Attribution 4.0" | CONFIRMED | https://opendata.aragon.es/aod/api/3/action/package_search?q=ofertas%20empleo -> 200, 28,108 bytes, count 1: `license_title` "Creative Commons Attribution 4.0", `license_id` "CC-BY-4.0", https://creativecommons.org/licenses/by/4.0/ ; created 2025-03-14, modified 2026-03-17 | - |
| 46 | Resources 304, 308, 306 (BOE: open, in the application period, history) and 305, 309, 307 (Aragón's gazettes), each as JSON, CSV, XML, XLSX | CONFIRMED | 24 resources in the record, as described | - |
| 47 | Fields `fuente`, `fecha_publicacion`, `tipo`, `denominacion`, `organo_convocante`, `enlace`, `estado`, the application dates, `plazo`, `titulo`, `rango`, `fecha_disposicion`, `num_plazas_detectado`, `escala`, `subescala`, `grupo`, `cuerpo`, `datos_contacto` | CONFIRMED | Resource 308: those and `uri_eli`, `id_orden` (21 keys); `datos_contacto` filled in 626 rows (not read) | - |
| 48 | 1,079 calls in the application period, 927,687 bytes; covers the whole country | CONFIRMED | https://opendata.aragon.es/GA_OD_Core/download?resource_id=308&formato=json -> 200, application/json, 927,687 bytes, 1,079 records, all `fuente` "BOE", `estado` "Abierta", published 05/10/2026-27/11/2026; first record a town council in Valencia province. `tipo`: Interna 690, Libre 354, Libre+Interna 35; `organo_convocante`: 28 values | Two thirds are internal calls; the hiring body is in `titulo` |
| 49 | Update cycle not stated | CORRECTED | The record's "Frequency": "Instantánea" | Continuous by its record |
| 50 | The caveat on automatic extraction | CONFIRMED | The record's notes: "los datos ofrecidos son generados mediante procesos autónomos: reconocimiento de texto, machine learning, ingesta, conversión... por lo que podría existir alguna discordancia" | - |
| 51 | `enlace` leads to the notice on boe.es | CONFIRMED | All 1,079: www.boe.es | - |
| 52 | SEPE links a vacancy search for nine more regions; the national catalogue has no vacancy dataset of theirs (the Canaries' record offers an HTML page) | NOT DISPROVED | The nine links are on SEPE's page (claim 1). Catalogue: claim 54; the Canaries' record is listed there, not opened. None of the nine sites was requested | - |
| 53 | Aragón's history file: years and size not established | CORRECTED | https://opendata.aragon.es/GA_OD_Core/preview?view_id=306&_pageSize=1&_page=N -> 200 for N = 20000 (17/12/2025), 40000 (27/01/2025), 100000 (03/09/2022); an empty list for N = 250000; page 1: 28/11/2026. Same fields as the live files | More than 100,000 rows, back to September 2022 at least |
| 54 | The national catalogue holds 33 records with "ofertas de empleo" in the title; none of national scope | CONFIRMED | https://datos.gob.es/apidata/catalog/dataset/title/ofertas%20de%20empleo?_format=json&_pageSize=50 -> 200, application/json, 120,299 bytes, 33 items: regional services (Catalonia, Basque Country, Castilla y León, Murcia, Galicia, Canaries), Andalusia's four, Aragón, cities, ports, CIEMAT, the Parliament of the Canaries, Lanbide's yearly files, Vigo's statistics | "None of national scope" is NOT DISPROVED |
| 55 | administracion.gob.es has an RSS subscription page for public employment; no feed address in the HTML | CONFIRMED | https://administracion.gob.es/empleopublico/ofertas-empleo-publico/empleo/rss-empleopublico -> 200, 92,263 bytes, "Suscripción RSS. Empleo público"; no address ending in .rss or .xml and no feed link in the HTML | The six feeds by level were not re-read |
| 56 | Its robots.txt: "Disallow: /buscador", "Disallow: /content/pag-home/", "Disallow: *.pdf$", "Crawl-delay: 60", "Visit-time: 0100-0645", "Request-rate: 1/1m" | CONFIRMED | -> 200, text/plain, 1,001 bytes, "robots.txt del PAG v1.3 (18/01/2021)", with the comment "Permitimos todos los bots. Se exceptua la URI /buscador" | - |
| 57 | Its terms were not read | CORRECTED | https://administracion.gob.es/avisolegal -> 200, 82,152 bytes: no occurrence of robot, automatiz, scrap, extracci, masiv, prohib, reutiliza | Legal notice silent on automated reading and on reuse |
| 58 | Infoempleo's robots.txt closes to every agent `/trabajo/fecha_*/*`, `/trabajo/categoria-profesional_*/*`, `/trabajo/pais_*/*`, `/ver_rss/`, `/rss/`, `/buscar.empleo`, `/ofertas/ofertasrelacionadas/`, `/candidato42/asp/imprimirOferta/`; "User-agent: msnbot Crawl-delay: 5" | CORRECTED | https://www.infoempleo.com/robots.txt -> 200, text/plain, 2,861 bytes: those, and the further lines listed above; whole site closed to ShopWiki and PetalBot; two sitemaps | See the corrections |
| 59 | Infoempleo's terms were not found (`/aviso-legal/` -> 404) | UNVERIFIED | Not requested: robots.txt closes `/avisolegal/*` to every agent | - |
| 60 | BOE open-data API: `https://www.boe.es/datosabiertos/api/borme/sumario/{aaaammdd}`, XML or JSON, no key | CONFIRMED | https://www.boe.es/datosabiertos/api/api.php -> 200, 98,673 bytes: "La Agencia Estatal Boletín Oficial del Estado pone a disposición de la ciudadanía una API para facilitar el acceso, la descarga y la reutilización"; the BORME operation; no word of a key or token | - |
| 61 | InfoJobs developer site and API (`GET /offer`, `GET /offer/{offerId}`) | UNVERIFIED | Blocked: no request | - |
| 62 | A key comes from registering an application with an InfoJobs account | UNVERIFIED | Blocked: no request | - |
| 63 | API terms of November 2012: no aggregators, no other job portal, caching allowed, partner contract to store or export data or above 50,000 users or 250,000 calls a day | UNVERIFIED | Blocked: no request | - |
| 64 | www.infojobs.net/robots.txt closes older list and advert addresses to every agent | UNVERIFIED | Blocked: no request | - |
| 65 | The website answers a plain client with a robot check (405) | UNVERIFIED | Blocked: no request | - |
| 66 | Publisher Adevinta Jobs, S.L.U.; "Build a job app for >2.5 million users" | UNVERIFIED | Blocked: no request | - |
| 67 | BORME summary of 27/11/2026: number 228; section A with one document per province and an index; section C with seven groups; each document with `identificador`, `titulo`, `url_pdf`, `url_html`, `url_xml` | CONFIRMED | https://www.boe.es/datosabiertos/api/borme/sumario/20261127 with `Accept: application/json` -> 200, 91,714 bytes: 27 items in A (26 provinces and "ÍNDICE ALFABÉTICO DE SOCIEDADES"), seven groups in C (meetings 22, mergers 19, splits 5, ...) | - |
| 68 | The registrars' open-data portal: a free directory, one company at a time, no bulk download; it rejected the request | UNVERIFIED | Blocked: no request. https://sede.registradores.org/site/mercantil -> 302 to the home page, as the research says | - |
| 69 | BORME summaries exist since January 2009 (from a search summary) | CONFIRMED | https://www.boe.es/datosabiertos/faq/borme.php -> 200, 16,545 bytes: "¿Desde cuándo están disponibles los sumarios del BORME? Desde enero de 2009." and "una API REST que permite la descarga, uso y reutilización de los actos, anuncios y avisos publicados en el BORME" | - |
| 70 | Tecnoempleo: no documentation for reading by program | CORRECTED | https://www.tecnoempleo.com/ -> 200, 72,872 bytes: a link "API, integraciones y partners de tecnoempleo" to `/api-integraciones.php`; not opened | A page on an API exists; unread |
| 71 | BOE reuse conditions: "conforme a la licencia tipo aprobada por Resolución de la Agencia de fecha 27 de junio de 2024"; reuse "para fines comerciales y no comerciales" | CONFIRMED | https://www.boe.es/informacion/aviso_legal/index.php -> 200, 36,293 bytes: both; the sentence goes on "siempre que dicho uso no constituya una actividad administrativa pública y que se realice una utilización diligente de los contenidos". Read whole (19,259 characters): "La autorización de reutilización incluye: La copia, reproducción, distribución y difusión pública de la información. La modificación, adaptación, extracción, reordenación y combinación de la información"; "Está prohibido desnaturalizar el sentido de la información"; the citation "Fuente de los datos: Agencia Estatal Boletín Oficial del Estado"; reuse of personal data under the GDPR; no word on robots or automated reading ("framings" are forbidden) | - |
| 72 | 23 Spanish high-value datasets in "Companies and company ownership": 22 of Navarra, 1 of Barcelona; none from the mercantile register; 3,911 high-value datasets for the four countries, 24 in the category | CONFIRMED | data.europa.eu search, `is_hvd` true, four countries -> 200: count 3,911 (ES 2,755, IT 696, PT 282, MT 178), category count 24; the 24 listed -> 23 from datos.gob.es (22 Comunidad Foral de Navarra, 1 Ayuntamiento de Barcelona; CC BY 4.0) and 1 from Malta. Navarra's own API -> no answer (curl 28) | Navarra's fields stay unread |
| 73 | BORME is a stream of acts, not a table of companies: no status list, no activity code, no website or e-mail | CONFIRMED | https://www.boe.es/diario_borme/xml.php?id=BORME-A-2026-228-01 -> 200, application/xml, 11,119 bytes: per act a numbered heading with the company's name and a paragraph with the kind of act, the officers' names and "Datos registrales" (sheet and entry). No tax number, address or activity in the acts seen | Machine-readable (XML), with company name and act; officers are named |
| 74 | The request for mercantile data: filed 20/02/2026, updated 19/11/2026, 4 requesters, "Asignado" to the Ministry of the Presidency, Justice and Relations with Parliament; "buscando empresa por empresa ... no permite acceder a una descarga masiva" | CONFIRMED | https://datos.gob.es/es/solicitud-de-datos/datos-mercantiles-informacion-basica-de-empresas -> 200, 94,752 bytes: all of it (a requester's words) | - |
| 75 | OpenMercantil: a third-party application listed on 15 July 2026 (from a search summary) | CORRECTED | https://datos.gob.es/es/aplicaciones/openmercantil -> 200, 97,298 bytes: "Fecha de publicación 15/07/2026", "Licencia: Acceso web gratuito; reutilizacion sujeta a términos, metodología y licencias de las fuentes públicas"; https://openmercantil.es/ -> 200, 232,886 bytes (see the corrections) | Seen at source; its terms and API page unread |
| 76 | Vendors. Bizneo: a "Career Site" and "60+ API endpoints", no public address for an employer's vacancies; customers quoted | CONFIRMED | https://www.bizneo.com/en/recruiting-software-applicant-tracking-system/ -> 200, 434,833 bytes: "Career Site", "Build custom connections with 60+ API endpoints"; quotes from Food Delivery Brands (Telepizza Group), Localiza Rent a Car, PriceTravel, Noesis; no occurrence of XML, RSS or JSON | No public feed documented: nothing for the employer route |
| 77 | Vendors. Factorial: help articles "Publish a job only on your company's career page" and "How to Create API Keys"; no public feed documented | CONFIRMED | https://help.factorialhr.com/en_US/multiportal-integration -> 200, 324,420 bytes: both titles; the article speaks of jobs sent to LinkedIn "through a different XML feed" and of a "Company page" that must be active; no address of a public feed | "Used here" is not sourced (no customer page): drop |
| 78 | Paid: InfoJobs partner programme - price not published | UNVERIFIED | Blocked: no request | - |
| 79 | Paid: eInforma "Listados de marketing": name, address, telephone, contact, CNAE activity, date of incorporation, employees, website "0,05€ unidad (0,06€ unidad IVA Incluido)"; "CIF, Número DUNS: 0,06€ unidad"; financial items "0,07€ unidad"; all directors "0,25€ unidad"; shareholders "0,35€ unidad" | CONFIRMED | https://www.einforma.com/tarifas -> 200, 256,179 bytes: each of those, with the gross prices 0,06€, 0,07€, 0,08€, 0,30€, 0,42€; also "Nota Informa eInforma, Opinión de crédito 0,65€ unidad" and "Listados de Marketing Internacional Desde 0,30 € / Registro". Who can buy is not stated | - |
| 80 | Paid: eInforma new-incorporation lists "Desde 150,00 €"; packages 368,00€ (445,28€), 231,00€ (279,51€), 1.575,00€ (1.905,75€); "Sabi INFORMA Desde 450,00€/Mes (desde 544,50€ IVA Incluido)"; APIs without a price | CONFIRMED | Same page: every one of those amounts is on it; "Sabi INFORMA Desde 450,00€/Mes desde 544,50€ IVA Incluido" read in place; "API Empresas", "API Registros Oficiales", "API Marketing" with no amount. Which package each of the three pairs belongs to was not re-read | - |
| 81 | Paid: extracts of the Registro Mercantil - price not read | UNVERIFIED | Blocked: no request to the registrars' portal; eInforma's page names "Nota Simple del Registro Mercantil" and "Depósitos de Cuentas" with no amount beside them | - |
| 82 | Tecnoempleo's robots.txt: for every agent the RSS alert feed, `/profesionales/`, `/demanda-trabajo-informatica.php?`, `/politica.php` and site internals; whole site closed to named AI crawlers | CONFIRMED | https://www.tecnoempleo.com/robots.txt -> 200, text/plain, 953 bytes: 17 Disallow lines under "User-agent: *", among them "/alertas-empleo-rss.php"; "Disallow: /" for AnthropicBot, Claude, ClaudeBot, anthropic-ai, Claude-Web, Claude-SearchBot, yacybot, emsi_bot, GPTBot; a sitemap | - |
| 83 | Tecnoempleo's terms have no clause on robots, automated reading or copying; "Tecnoempleo.com se reserva el derecho de bloquear o eliminar cuentas con envíos masivos" | CONFIRMED | https://www.tecnoempleo.com/politicaymarco.php -> 200, 59,707 bytes: no occurrence of robot, automat, scrap, spider, crawl, extra, reproduc, copia, prohib; that sentence | - |
| 84 | Tecnoempleo's home page: "2.186 Ofertas IT", "29.214 Empresas" | CONFIRMED | Same request as claim 70: both, and "788.264 CVs" | - |
| 85 | Indeed's Spanish terms ("Última actualización: 1 de abril de 2026") forbid automated systems | CONFIRMED | https://es.indeed.com/legal -> 200, 635,498 bytes: "use ningún sistema automatizado (bots, scrapers, arañas, IA o Agentic AI) para acceder, extraer datos o enviar contenido al Sitio, de forma masiva o de otro modo, sin el permiso expreso por escrito de Indeed (concedemos condicionalmente permiso para rastrear el Sitio únicamente como se describe en nuestro archivo robots.txt)" | - |
| 86 | AMETIC's member page redirects to its home page | CONFIRMED | https://ametic.es/asociados/ -> 301 to https://ametic.es/ | - |
| 87 | Archives: Andalusia's public-sector offers since 18 November 2019; Lanbide's yearly files are statistics; nothing found with past adverts of private employers | NOT DISPROVED | Andalusia: claims 38 and 40. Lanbide's yearly files sit under `/catalogo/estadistica/` on the Basque portal (data.europa.eu listing; not opened). data.europa.eu, first 40 results for "ofertas de empleo" (Spain): no file of past private-sector adverts | - |
| 88 | None of the open vacancy files links to the employer's own page | CONFIRMED | Castilla y León (claim 27), Aragón (claim 51), Lanbide's guide (the offer's page on Lanbide's site), Feina Activa (`url` is the advert on the portal). Murcia's not seen | Feina Activa names the employer, without a link |

## For a personal job search and applications

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| SEPE - Empléate (national portal) | unclear | Its host fails certificate verification; terms and robots.txt unread; no feed or dataset found |
| Catalonia - Feina Activa XML | yes | Open data under the Generalitat's open licence, no key; about 5,070 offers with the employer's name; daily |
| Basque Country - Lanbide JSON and RSS | yes | Open data, CC BY 4.0, no key by its documentation; the endpoint did not answer today (two timeouts) |
| Castilla y León - offers dataset | yes | Open data, CC BY 4.0 ES, no key; 1,070 records, no employer field |
| Region of Murcia - active offers | yes | Reuse allowed for any purpose, no key - but today the endpoint sent this client to a bot check |
| Galicia - RSS of offers | yes | CC BY-SA 4.0 by its record - but the feed's address is dead (404) |
| Andalusia - public-sector offers API | yes | Open data, reuse with attribution, no key; 5,234 public-sector calls since November 2019 |
| Andalusia - SAE's own vacancies (web) | unclear | Not examined |
| Comunidad de Madrid - vacancy list (web) | yes | The legal notice allows reuse of the site's contents and data with attribution; an HTML page of 196 offers, no feed |
| Aragón - public-sector calls from the gazettes (live files and history) | yes | Open data, CC BY 4.0, no key; public-sector posts of the whole country, two thirds of the open ones internal |
| Aragón - INAEM's vacancies (web) | unclear | Not examined |
| The nine other regional services | unclear | Not examined |
| Public employment - administracion.gob.es | unclear | Legal notice silent; robots.txt asks one request a minute, 01:00-06:45 GMT, and closes `/buscador`; no feed address found |
| Other datasets in the national catalogue (cities, ports, public bodies) | unclear | Listed as open data; their files and terms were not opened |
| InfoJobs - developer API | unclear | Not checked: no request allowed to its hosts today |
| InfoJobs - website | unclear | Not checked: no request allowed to its hosts today |
| Tecnoempleo | unclear | Terms silent on automated reading; robots.txt closes the RSS alert feed to every agent; its page on an API was not read |
| Infoempleo | unclear | Terms unread; robots.txt closes feeds, searches, filtered lists and later list pages to every agent |
| Indeed (es.indeed.com) | no | "use ningún sistema automatizado (bots, scrapers, arañas, IA o Agentic AI) para acceder, extraer datos o enviar contenido al Sitio ... sin el permiso expreso por escrito de Indeed" |
| LinkedIn | no | Its user agreement (EU-wide file); not requested here |
| BORME through the BOE's API (company acts) | yes | Open API without a key; reuse "para fines comerciales y no comerciales"; daily acts since 2009, not a list of companies |
| Registrars' open-data portal | unclear | Not checked: no request allowed to its host today |
| Navarra's company directory (DENA) | yes | CC BY 4.0 on its record; Navarra only; the portal's API did not answer today |
| OpenMercantil (third party, built on BORME) | unclear | Terms and API page unread; an API key is tied to an account |
| Employers' boards on Bizneo or Factorial | unclear | No public feed documented on the vendors' pages |
| eInforma lists and APIs | no | Paid: "0,05€ unidad" and up |
| Extracts of the Registro Mercantil | no | Paid (price not read) |

## Found beyond the research

- **Feina Activa's record layout** (see the corrections): the one regional vacancy file found that names the
  employer in a field - 189 distinct employers in the first 267 records.
- **Aragón's BOE history file as an archive of past adverts**: more than 100,000 public-sector calls since
  September 2022 at least, CC BY 4.0, no key; each row has the post, the gazette section, the notice's title
  (which names the hiring body), dates and a link to boe.es. No registration number, no occupation code. The
  portal's `preview` operation returns single pages (`_page`, `_pageSize`), newest first; its `_sort` parameter
  had no effect.
- **Murcia's endpoint sits behind a bot manager** (Radware; a redirect to `validate.perfdrive.com`), which
  challenged a plain client today. The redirect address carries this client's address in encoded form; it is in
  the request log as received.
- **Tecnoempleo links a page "API, integraciones y partners"** (`/api-integraciones.php`) from its home page;
  unread. One web search found no description of it.
- **Infoempleo publishes a sitemap of recent active offers** (`sitemap-ofertas-activas-recientes.xml`, named in
  robots.txt; not requested), while closing searches and later list pages to every agent.
- **BORME's province documents are XML with text**, one paragraph per act: usable to see which companies were
  founded or changed officers on a day. They name natural persons (officers).
- **SEPE's own data catalogue** (four statistical datasets) confirms at source that SEPE publishes no vacancy
  data.
- **A city's vacancy record the title search missed**: "Oferta de Empleo" of the Ayuntamiento de Zaragoza, and
  "Oferta de empleo público" of several towns of Córdoba province (data.europa.eu listing; not opened).
- A draft royal decree on the registrars' fees was in public consultation in July 2026 (search result on the
  Ministry of Justice's site; not opened).
