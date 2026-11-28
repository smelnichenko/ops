# Spain (ES) - free online job data sources: research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`; no added headers except
`Accept: application/json` on the BOE API, as its documentation describes), one capped GET or HEAD per URL (2 MB,
30 s), redirects not followed automatically and followed by hand only where they stayed with the same publisher;
web search for finding pages. No account, key or login was used. Requests made, per host: datos.gob.es 6,
opendata.aragon.es 4 (one a redirect, one HEAD), developer.infojobs.net 4 (see the note below), data.europa.eu 3
(shared with the Portugal, Italy and Malta files), www.tecnoempleo.com 3, www.boe.es 3, feinaactiva.gencat.cat 3
(one HEAD; two cut by the size cap), www.bizneo.com 3 (one a redirect), analisis.datosabiertos.jcyl.es 2,
abertos.xunta.gal 2 (one a redirect), datos.comunidad.madrid 2 (one a redirect), www.infoempleo.com 2 (one 404),
www.infojobs.net 2 (the second answered 405 with a robot check: host dropped), www.sepe.es 2, sede.sepe.gob.es 2,
administracion.gob.es 2, oficinavirtualempleo.comunidad.madrid 2, emprego.xunta.gal 2 (one 404), sefapps.carm.es
2, www.einforma.com 2, help.factorialhr.com 2, and 1 each to www.empleate.gob.es (certificate failed
verification: host dropped), euskadi.eus (redirect), www.euskadi.eus, apps.lanbide.euskadi.net (timed out),
analisi.transparenciacatalunya.cat, administraciodigital.gencat.cat (redirect), web.gencat.cat,
datosabiertos.jcyl.es (redirect), datosabiertos.regiondemurcia.es, datos.juntadeandalucia.es,
opendata.registradores.org ("Request Rejected": host dropped), sede.registradores.org (redirect to its home
page), datosabiertos.navarra.es (timed out), es.indeed.com (its terms page; a host the production system names)
and ametic.es (redirect to its home page).

Note on the counts: eleven of these requests were for `/robots.txt` (www.sepe.es, sede.sepe.gob.es,
oficinavirtualempleo.comunidad.madrid, administracion.gob.es, developer.infojobs.net, www.bizneo.com,
help.factorialhr.com, www.einforma.com, feinaactiva.gencat.cat, sefapps.carm.es, emprego.xunta.gal), made between
20:48 and 20:49 while the brief carried a "robots.txt first" rule that said such a request does not count towards
a host's limit. The rule was withdrawn minutes later. With it gone, developer.infojobs.net stands at four
requests, one over the three allowed for a job-board host; no other host is over its limit.

## Takeaway

No single free source covers Spain. The national portal Empléate of the state employment service (SEPE) has no
open data and no documented interface - a request for exactly that was filed on the national open data portal on
9 November 2026 and is "Asignado" to SEPE - and its host failed certificate verification for this client. What is
free and open comes from the regional employment services, each for its own region: Catalonia (Feina Activa, one
XML file of 7.6 MB, daily, under the Generalitat's open licence), Castilla y León (1,070 offers as JSON, CSV or
XML, CC BY 4.0), the Region of Murcia (204 offers as JSON, reuse allowed for any purpose), the Basque Country
(Lanbide, JSON and RSS, CC BY 4.0, but its endpoint did not answer today) and Galicia (an RSS dataset under CC
BY-SA 4.0 whose link is dead today); Andalusia, Madrid, Aragón and the rest show their vacancies on web pages
only. For public-sector jobs Aragón publishes a dataset extracted from the state gazette that covers the whole
country (1,079 open calls today, CC BY 4.0) with a history file. None of the regional files seen names the
employer in a field. InfoJobs still runs its developer API (a key comes from registering an application with an
InfoJobs account; its terms of November 2012 forbid aggregator applications and put storing or exporting data
under a partner contract), while its website answered this client with a robot check. On the employer route the
mercantile register's open-data portal rejected the request, a bulk copy of register data has been asked for
since February 2026, and what is free is the register's gazette (BORME) through the BOE's open API - daily acts,
not a list of companies.

## Sources

### SEPE - Empléate (national portal of the state employment service)
- Publisher: Servicio Público de Empleo Estatal (SEPE; State Public Employment Service), Ministry of Labour and
  Social Economy.
- Documentation: https://www.sepe.es/HomeSepe/encontrar-trabajo/ofertas-empleo.html (what the portal offers; no
  documentation for reading by program).
- Data or endpoint: https://www.empleate.gob.es/empleo/ (web application).
- Holds: "En Empléate se incorporan todas las ofertas de empleo de los portales colaboradores" beside offers
  employers publish there directly; filters and fields were not read (see "Seen").
- Access: web only. No feed, API or dataset: the request on datos.gob.es (below) says the portal "no dispone de
  datos abiertos ni de una interfaz documentada para su reutilización".
- Registration or key: none to search (per SEPE's page; registration is for applying, CV and alerts).
- Cost: free.
- Licence or terms (exact wording, with URL): not read - the portal's host could not be reached with a verified
  certificate.
- Usable for own job search: unclear - terms and robots.txt could not be read.
- Volume: not read. On EURES 26,927 vacancies had a workplace in Spain on 2026-11-28 (EU-wide file).
- Update cycle: continuous.
- Seen on 2026-11-28: GET https://www.empleate.gob.es/robots.txt -> no answer: curl error 60, "SSL certificate
  problem: unable to get local issuer certificate". The host was dropped; nothing was bypassed. GET of SEPE's
  page -> 200, text/html, 263,715 bytes: it describes Empléate and links one vacancy search per autonomous
  community (the list used below). GET https://sede.sepe.gob.es/portalSede/datos-abiertos.html -> 200, 1,883
  bytes, a script redirect to `/portalSede/datos-abiertos/catalogo-informacion-publica.html` (not followed; a
  search summary describes SEPE's open-data catalogue as statistics on registered unemployment, contracts and
  benefits). GET https://www.sepe.es/robots.txt -> 200, text/plain, 2,944 bytes: for every agent "Crawl-delay:
  10", "Disallow: /HomeSepe/rssgen/", "Disallow: /*?", "Disallow: /*.pdf$" and others; the whole site is closed
  to named AI crawlers (GPTBot, ClaudeBot, Claude-User, PerplexityBot, CCBot and others). That file governs
  www.sepe.es, not the Empléate host.
- Caveats: the request "Ofertas de empleo del Portal Único de Empleo Empléate (SEPE) en formato reutilizable"
  (https://datos.gob.es/es/solicitud-de-datos/ofertas-de-empleo-del-portal-unico-de-empleo-empleate-sepe-en-formato-reutilizable ,
  filed 09/11/2026, updated 23/11/2026, 3 requesters, status "Asignado", body responsible: SEPE) asks for the live
  offers as daily open data with a link to the original offer; nothing has been published yet. Third parties sell
  scrapers of the portal on apify.com (search result; not an offer of the source).

### Catalonia - Feina Activa (Servei Públic d'Ocupació de Catalunya)
- Publisher: Servei Públic d'Ocupació de Catalunya (SOC), Generalitat de Catalunya, Departament d'Empresa i
  Treball.
- Documentation: https://analisi.transparenciacatalunya.cat/d/32kr-h32h ("Portal Feina Activa. Ofertes de
  feina"; a catalogue record that points to the file) and its copy
  https://datos.gob.es/es/catalogo/a09002970-portal-feina-activa-ofertas-de-empleo .
- Data or endpoint: https://feinaactiva.gencat.cat/api/offers/offers-xml
- Holds: "Ofertes de feina publicades al portal Feina Activa." Fields not read: the file is over the 2 MB cap
  and the server ignores byte ranges.
- Access: bulk file (one XML).
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): the record's licence is
  https://administraciodigital.gencat.cat/ca/dades/dades-obertes/informacio-practica/llicencies/ (redirects to
  https://web.gencat.cat/ca/generalitat/dades-indicadors/dades-obertes/llicencies ): "La Llicència oberta d’ús
  d'informació - Catalunya és un acord de llicència que permet els usuaris compartir, modificar i utilitzar
  lliurement aquesta informació de manera flexible només respectant certes condicions establertes a la secció de
  Condicions d’ús" (cite the source and the date of the last update; state the purposes where the data contains
  personal data).
- Usable for own job search: yes - open data under the Generalitat's open licence, no key.
- Volume: 7,578,638 bytes (Content-Length); offers not counted.
- Update cycle: "Freqüència d'actualització: Diària". The catalogue record itself was last changed on 16/09/2026.
- Seen on 2026-11-28: HEAD of the file -> 200, application/xml;charset=UTF-8, Content-Length 7,578,638 (curl
  stopped it at the cap); GET with `Range: bytes=0-11999` -> 200 with the full length again, so cut by the cap
  with nothing saved. GET `https://analisi.transparenciacatalunya.cat/api/views/32kr-h32h.json` -> 200, 4,082
  bytes (assetType "href", category "Treball", language Catalan, access point = the XML address). GET
  https://feinaactiva.gencat.cat/robots.txt -> 200, 83 bytes: a `User-agent: *` group with no Disallow line and
  a sitemap.
- Caveats: language Catalan. Whether records name the employer, carry an occupation code or a link to the
  employer was not established. A second Generalitat dataset, "Ofertas de trabajo temporales" (RSS, hourly), is
  the department's own temporary posts, not the SOC portal (search summary of datos.gob.es).

### Basque Country - Lanbide
- Publisher: Lanbide - Servicio Vasco de Empleo (Basque Employment Service), Basque Government.
- Documentation: https://opendata.euskadi.eus/catalogo/-/ofertas-de-empleo-de-lanbide/ (not opened; its record
  on datos.gob.es was: https://datos.gob.es/es/catalogo/a16003011-ofertas-de-empleo-de-lanbide1 ) and the guide
  https://www.euskadi.eus/contenidos/ds_eventos/ofertas_empleo_lanbide/es_calendar/adjuntos/ofertas-lanbide-json.pdf
  ("Listado de ofertas Lanbide - (JSON)").
- Data or endpoint: `https://apps.lanbide.euskadi.net/apps/OF_OFERTAS_ODE_JSON` (Spanish; `?LG=E` for Basque;
  `?jsonCallback=ofertasLanbide` for JSONP) and `https://apps.lanbide.euskadi.net/apps/OF_OFERTAS_ODE_RSS`.
- Holds (from the guide's example record): `codigo`, `desEmpleo` (occupation as title), `desPuesto` (text),
  `tipo` (origin; "el JSON solo contiene ofertas gestionadas por Lanbide"), `pais`, `provincia`, `municipio`,
  `mod` and `fecMod` (changed, and when), `fecPub` (publication date), `disc` (reserved for people with a
  disability), `url` (the offer's page on Lanbide's site). No employer field, no salary field, no occupation
  code.
- Access: API returning the whole list; RSS.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): the datos.gob.es record gives "Licencia:
  https://creativecommons.org/licenses/by/4.0/".
- Usable for own job search: yes - open data, CC BY 4.0, no key (the endpoint did not answer today).
- Volume: not established (no answer). The record says: "No incluye las ofertas de trabajo que Lanbide no
  gestiona pero publica en su portal (Ejemplo: las que provienen de medios de comunicación)."
- Update cycle: daily (record last modified 12/11/2026).
- Seen on 2026-11-28: GET of the JSON endpoint -> no answer (curl error 28, connection timed out after 30 s);
  not retried. GET of the guide -> 301 to www.euskadi.eus -> 200, application/pdf, 568,668 bytes, one page.
- Caveats: the search page SEPE links for the region is on the same host. The yearly files "Ofertas de empleo
  registradas en Lanbide durante el <year>" are statistics, not adverts (see Archives).

### Castilla y León - ECyL
- Publisher: Junta de Castilla y León; the offers come from the Servicio Público de Empleo de Castilla y León
  (ECyL) and from official bodies (field `fuente_contenido`: "ECYL", "Organismo oficial").
- Documentation: https://analisis.datosabiertos.jcyl.es/explore/dataset/ofertas-de-empleo/ (dataset
  `ofertas-de-empleo`, "Listado de ofertas de empleo en Castilla y León"); catalogue record
  https://datos.gob.es/es/catalogo/a07002862-ofertas-de-empleo1 .
- Data or endpoint: `https://analisis.datosabiertos.jcyl.es/api/explore/v2.1/catalog/datasets/ofertas-de-empleo/records`
  (API) and `.../exports/json` (bulk; CSV and XML alike). The older addresses
  `https://datosabiertos.jcyl.es/web/jcyl/risp/es/empleo/ofertas-empleo/1284354353012.json` (.csv, .xml, .xls)
  redirect to those exports.
- Holds: `titulo`, `provincia`, `fecha_publicacion`, `descripcion` (HTML text; for ECyL offers it ends with a
  link to the offer in ECyL's virtual office), `fuente_contenido`, `localidad_asset0` (town), `identificador`,
  `actualizacionmetadatos`, `enlace_al_contenido` (the offer's page on empleo.jcyl.es), `geografico`
  (coordinates). No employer field (a public body is named inside the text of its own calls), no occupation
  code, no salary field.
- Access: API and bulk export.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): the portal's metadata for the dataset: licence "CC BY 4.0 ES".
- Usable for own job search: yes - open data, CC BY 4.0, no key.
- Volume: 1,070 records (private-sector offers handled by ECyL and public-employment calls mixed).
- Update cycle: the catalogue says daily; the portal's own description says "Frecuencia de actualización:
  Mensual"; the data was modified on 2026-11-27 and the newest records are dated 2026-11-26.
- Seen on 2026-11-28: GET of the portal's catalogue search -> 200, 6,407 bytes (one dataset, 1,070 records, the
  field list); GET `.../records?limit=2&order_by=fecha_publicacion desc` -> 200, application/json, 2,999 bytes
  (a cook's post in León from ECyL; a municipal competition in Salamanca with links to the gazettes); GET of the
  old .json address -> 302 to the export.
- Caveats: the text of an ECyL offer names an employment office and its telephone, not the employer.

### Region of Murcia - SEF
- Publisher: Servicio Regional de Empleo y Formación (SEF), Comunidad Autónoma de la Región de Murcia.
- Documentation:
  https://datosabiertos.regiondemurcia.es/carm/catalogo/empleo/ofertas-de-empleo-activas-en-la-region-de-murcia/d0d00b24-281e-4d9c-b441-c8cc1d163cf9
  (not opened; record on datos.gob.es:
  https://datos.gob.es/es/catalogo/a14002961-ofertas-de-empleo-activas-en-la-region-de-murcia ).
- Data or endpoint: https://sefapps.carm.es/sefApps/rest/ofertas/ofertas
- Holds: a JSON array; per offer `numeroOferta`, `fechaDeInicio`, `fechaDeFin`, `municipio` (code, name,
  province), `descripcion` (the title), `adicionales` (the full text: tasks, requirements, conditions, often
  pay), `contacto`, `descNivelProfesional`, `sectorProfesional`, `mesesExperiencia`, `permisosConducir`,
  `destacado`, `urlDetalles` (the offer's page). No employer field (some texts name the employer); no occupation
  code.
- Access: API returning the whole list (bulk).
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): https://datosabiertos.regiondemurcia.es/avisolegal - "Las
  presentes condiciones generales permiten la reutilización de los documentos sometidos a ellas pera fines
  comerciales y no comerciales. La reutilización autorizada incluye, a modo ilustrativo, actividades de copia,
  difusión, modificación, adaptación, extracción, reordenación y combinación de la información."
- Usable for own job search: yes - open data, reuse allowed for any purpose, no key.
- Volume: 204 offers.
- Update cycle: not stated in what was read (record modified 06/11/2026; offers dated up to 27/11/2026).
- Seen on 2026-11-28: GET of the endpoint -> 200, application/json, 485,534 bytes, 204 records (the first two: a
  trainee post of a town council, a geriatric assistant's post naming the company in its text).
- Caveats: the `contacto` field holds contact details; the sample was deleted after reading.

### Galicia - Servizo Público de Emprego de Galicia
- Publisher: Xunta de Galicia.
- Documentation: https://abertos.xunta.gal/catalogo/economia-empresa-emprego/-/dataset/0042/ofertas-emprego
  ("Ofertas de emprego do Servizo Público de Emprego de Galicia"; "Data de alta: 07-02-2012", "Data de
  actualización: 28-11-2026", "Frecuencia de actualización: diario").
- Data or endpoint:
  `https://abertos.xunta.gal/catalogo/economia-empresa-emprego/-/dataset/0042/ofertas-emprego/001/descarga-directa-ficheiro.rss`
  ("RSS (5 Kb)"), which redirects to `https://emprego.xunta.gal/portal/ws_difusion_rss.php`.
- Holds: not established (see "Seen").
- Access: RSS feed, by its catalogue page.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): the dataset page: "Licenza: Creative Commons BY SA 4.0"
  (https://creativecommons.org/licenses/by-sa/4.0/deed.gl).
- Usable for own job search: yes by its licence - but the feed address is dead today.
- Volume: not established.
- Update cycle: daily, by the catalogue.
- Seen on 2026-11-28: GET of the RSS address -> 302 to emprego.xunta.gal; GET of that address -> **404**,
  text/html, 26,355 bytes ("Páxina non atopada"). GET of the dataset page -> 200, 191,105 bytes.
- Caveats: the catalogue page was stamped today although its only distribution leads to a missing page. The
  search page SEPE links for Galicia (`emprego.xunta.gal/portal/index.php/es/?option=com_content&view=article&id=396`)
  was not requested.

### Andalusia - Servicio Andaluz de Empleo (SAE) and the Junta's public-sector offers
- Publisher: Junta de Andalucía.
- Documentation: for SAE's vacancies none; the search SEPE links is
  `https://ws054.juntadeandalucia.es/eureka2/eureka-demandantes/busquedaOfertas.do` (not requested). For the
  public-sector dataset: https://datos.juntadeandalucia.es/api/v0/job-offering-public-sector/openapi.json
  ("Ofertas de empleo de las eeii", version 1.1.0) and
  https://datos.gob.es/es/catalogo/a01002820-ofertas-de-empleo-de-entidades-instrumentales (not opened).
- Data or endpoint: `https://datos.juntadeandalucia.es/api/v0/job-offering-public-sector/all?format=json` (or
  csv), `/search`, `/count`, `/{bid}`.
- Holds: the open dataset holds only "las ofertas de empleo de personal laboral de las entidades instrumentales
  de la Administración de la Junta de Andalucía (agencias ..., fundaciones, sociedades mercantiles y consorcios
  del sector público andaluz) publicadas a partir de 18 de noviembre de 2019"; search parameters:
  `announcement_status`, `organism`, `job_name`, `job_official_degree_requirements`, `announcement_type`,
  `provinces`, `locality`, `job_agreement`. SAE's own vacancy database is not in it. Three more records cover
  civil-service calls (general administration, education, health service).
- Access: API with full download for the public-sector offers; web only for SAE's vacancies.
- Registration or key: none mentioned in the OpenAPI file.
- Cost: free.
- Licence or terms (exact wording, with URL): not read.
- Usable for own job search: unclear - licence and terms not read (the API is published as open data).
- Volume: not read (the `/all` and `/count` operations were not called).
- Update cycle: the Junta's page says "Disponible en datos abiertos. Periodicidad: Diario" (search summary).
- Seen on 2026-11-28: GET of the OpenAPI file -> 200, application/json, 10,815 bytes (11 paths).
- Caveats: this is public-sector hiring since 2019, so it doubles as an archive of those calls.

### Comunidad de Madrid - Oficina Virtual de Empleo
- Publisher: Comunidad de Madrid.
- Documentation: none found.
- Data or endpoint: https://oficinavirtualempleo.comunidad.madrid/AreaPublica/Ofertas/ (web page; detail pages
  `/AreaPublica/Ofertas/DetalleOferta/?id=...`, not requested).
- Holds: a table with "Identificador", "Título", "Ocupación", "Fecha de publicacíon", "Nivel formativo
  requerido", "Localización", "Oficina de empleo"; no employer column.
- Access: web only; the list is public without a login.
- Registration or key: none to read the list.
- Cost: free.
- Licence or terms (exact wording, with URL): not read. No vacancy dataset on the region's open data portal: a
  search of datos.comunidad.madrid for "ofertas empleo" returned two unrelated records.
- Usable for own job search: unclear - terms not read.
- Volume: 196 offers in the page received.
- Update cycle: continuous (dates up to 23/11/2026 in the rows seen).
- Seen on 2026-11-28: GET of the list -> 200, text/html, 903,972 bytes (197 table rows); GET of the portal's
  search API -> 307 -> 200, 9,531 bytes, count 2.
- Caveats: none.

### Aragón - INAEM, and the public-employment dataset drawn from the gazettes
- Publisher: Gobierno de Aragón (Dirección General de Administración Electrónica y Aplicaciones Corporativas
  for the dataset; INAEM is the employment service).
- Documentation: https://opendata.aragon.es/ - dataset "Datos de anuncios de oposiciones y ofertas de empleo
  público" (`datos-de-anuncios-y-ofertas-de-empleo-publico`; issued 13/03/2025, modified 2026-03-17). INAEM's
  own vacancies: https://inaem.aragon.es/ofertas-de-empleo (web; not requested).
- Data or endpoint: `https://opendata.aragon.es/GA_OD_Core/download?resource_id=<n>&formato=json` (csv, xml,
  xlsx): 304 "Empleo Público Boletín Oficial del Estado BOE. Ofertas Abiertas", 308 "... BOE. Ofertas en plazo
  de presentación", 306 "... BOE. Ofertas Histórico"; 305, 309 and 307 are the same three for Aragón's own and
  provincial gazettes.
- Holds: public-sector competitions and job calls extracted from the gazettes - `fuente`, `fecha_publicacion`,
  `tipo`, `denominacion` (the post), `organo_convocante`, `enlace` (the notice on boe.es), `estado`,
  `fecha_inicio_presentacion`, `fecha_fin_presentacion`, `plazo`, `titulo`, `rango`, `fecha_disposicion`,
  `num_plazas_detectado`, `escala`, `subescala`, `grupo`, `cuerpo`, `datos_contacto`. The BOE files cover the
  whole country, not only Aragón.
- Access: bulk files.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): the portal's record: "Creative Commons Attribution 4.0".
- Usable for own job search: yes - open data, CC BY 4.0, no key (public-sector posts only).
- Volume: 1,079 calls in the application period in the BOE file (927,687 bytes).
- Update cycle: not stated; the newest rows are dated 27/11/2026.
- Seen on 2026-11-28: GET of resource 308 as JSON -> 200, application/json, 927,687 bytes, 1,079 records; GET of
  the portal's catalogue search for "ofertas empleo" -> 301 -> 200, 28,108 bytes, one dataset (this one).
- Caveats: "los datos ofrecidos son generados mediante procesos autónomos: reconocimiento de texto, machine
  learning, ingesta, conversión... por lo que podría existir alguna discordancia entre el anuncio publicado en
  el Boletín y los datos ofrecidos". INAEM's vacancies for private employers are not open data.

### The other regional employment services (not examined)
- SEPE's page links a vacancy search for each: Asturias (trabajastur.asturias.es/busca-trabajo), Balearic
  Islands (soib.es), Canary Islands (gobiernodecanarias.org/empleo/sce/..., whose record on datos.gob.es,
  "Ofertas de empleo del Servicio Canario de Empleo", offers only that HTML page), Cantabria
  (empleacantabria.es/ofertas-cantabria), Castilla-La Mancha (e-empleo.jccm.es/ofertas/jsp/buscar.jsp), Valencia
  (puntlabora.gva.es/consoferta/consulta), Extremadura (sexpeemplea.juntaex.es/empleo_ofertas_empleo/), Navarra
  (administracionelectronica.navarra.es/EmpleoIntermediacion/listadodeofertas), La Rioja
  (bi.larioja.org/pentaho/empleo_cae/ofertas/difusion). None was requested; the national catalogue lists no
  vacancy dataset for them.
- Usable for own job search: unclear - none examined.

### Public-sector jobs - Punto de Acceso General (administracion.gob.es)
- Publisher: Ministry for Digital Transformation and the Civil Service (per a search summary of the site's
  guide: a public-employment database kept by its transparency and citizens' service unit).
- Documentation: https://administracion.gob.es/empleopublico/guia-buscador (not opened);
  https://administracion.gob.es/empleopublico/ofertas-empleo-publico/empleo/rss-empleopublico ("Suscripción RSS.
  Empleo público").
- Data or endpoint: https://administracion.gob.es/empleopublico/resultados-empleo (search); the RSS page offers
  six feeds by level of qualification ("Recibe las novedades sobre oposiciones y convocatorias de empleo con el
  servicio de suscripción de RSS"), but in the HTML a plain client receives all six links point to the same page
  and no feed address appears; a weekly bulletin at `/empleopublico/boletin`.
- Holds: calls of the state administration and the autonomous communities, local bodies' calls when published
  in the BOE (search summary).
- Access: web search, RSS (addresses not obtained), weekly bulletin.
- Registration or key: none.
- Cost: free.
- Licence or terms (exact wording, with URL): not read.
- Usable for own job search: unclear - terms not read; the feed addresses were not obtained.
- Volume: not read. Update cycle: continuous; bulletin weekly.
- Seen on 2026-11-28: GET of the RSS page -> 200, text/html, 92,267 bytes; GET /robots.txt -> 200, text/plain,
  1,001 bytes.
- Caveats: robots.txt ("robots.txt del PAG v1.3 (18/01/2021)") sets for every agent "Disallow: /buscador",
  "Disallow: /content/pag-home/", "Disallow: *.pdf$", "Crawl-delay: 60", "Visit-time: 0100-0645" ("Acceso de 1
  am a 6:45 am (hora GMT)") and "Request-rate: 1/1m"; the employment search and RSS pages are not closed.
  Aragón's BOE dataset above is a machine-readable route to the same kind of notice.

### Vacancy datasets on the national open data portal (datos.gob.es)
- Publisher: the portal is run by Red.es; each dataset belongs to its body.
- Data or endpoint: `https://datos.gob.es/apidata/catalog/dataset/title/ofertas%20de%20empleo?_format=json&_pageSize=50`
- Holds: 33 records with "ofertas de empleo" in the title. Vacancy files of employment services: Catalonia,
  Basque Country, Castilla y León, Murcia, Galicia (all above) and the Canary Islands (HTML only). Public-sector
  job calls: Andalusia (four records), Aragón, the cities of Madrid and Donostia / San Sebastián and other
  municipalities, port authorities, CIEMAT, a public body with an API on parcan.es (CSV and JSON). Statistics:
  Lanbide's yearly "Ofertas de empleo registradas" 2017-2026, a municipal portal's usage statistics.
- Usable for own job search: yes for the open datasets named above, each on its own licence.
- Seen on 2026-11-28: GET of the API search -> 200, application/json, 120,299 bytes, 33 items.
- Caveats: no dataset of national scope; the request for one is described under SEPE. data.europa.eu showed 5
  Spanish datasets for "job vacancies" (EU-wide file).

### InfoJobs
- Publisher: Adevinta Jobs, S.L.U. (Madrid; CIF B-70813365), as its API terms state.
- Documentation: https://developer.infojobs.net/ ("InfoJobs Developer Site": "Get started with InfoJobs API and
  create your web, mobile or desktop app");
  https://developer.infojobs.net/documentation/operation-list/index.xhtml ; terms:
  https://developer.infojobs.net/legal/legal/terms-of-use.xhtml ("Condiciones de uso de la API de InfoJobs.
  Noviembre 2012").
- Data or endpoint: `https://api.infojobs.net` (not requested) - `GET /offer` ("Returns a list of Job Offers
  that comply with the search criteria") and `GET /offer/{offerId}` ("Includes job offer details: job
  description, candidate requirements and company details"); the website https://www.infojobs.net .
- Holds: adverts of the board; the developer site says "Build a job app for >2.5 million users".
- Access: API (JSON or XML); website.
- Registration or key: "In order to use our API operations you must provide the developer credentials issued
  when you registered your app" - one logs in to the developer site with an InfoJobs account and registers an
  application; candidate operations also need OAuth2. Not done here, so whether credentials are still issued was
  not tested.
- Cost: free below the partner thresholds.
- Licence or terms (exact wording, with URL): API terms (URL above): prohibited uses include "Usar los
  contenidos o datos de InfoJobs para crear otro portal de empleo", "Aplicaciones que sean agregadores de
  ofertas", "Aplicaciones que compitan con el modelo de negocio, servicios y prestaciones de InfoJobs"; allowed:
  "Puedes almacenar en la memoria caché los datos que recibas a través del uso de la API de InfoJobs con objeto
  de mejorar la experiencia de los candidatos de la aplicación"; "3.5.- Uso comercial. Si tu aplicación cae en
  una o más de estas categorías, tendrás que formar parte de nuestro programa de Partners y firmar un acuerdo
  con InfoJobs": applications selling job posting or hiring, with "más de 50.000 usuarios por mes", making "más
  de 250.000 llamadas diarias a nuestra API", or "que desean almacenar o exportar datos de InfoJobs". Website:
  robots.txt (https://www.infojobs.net/robots.txt) closes to every agent a list of older list and advert
  addresses (`/ofertas_lista.cfm`, `/ver-oferta.xhtml`, `/visualizar_oferta.ij/`, `/visualizar_oferta.cfm`,
  `/buscar.empleo/`, `/*-i.xhtml$`, `/*?session_oferta=*`), `/react`, `/webapp`, `/*.prf$` and the legal page
  `/lex.xhtml`; the address `/jobsearch/search-results/list.xhtml` is closed to LinkedInBot only and the whole
  site to "jobrapido". The site's legal conditions (`/lex.xhtml`) were not read.
- Usable for own job search: unclear - the API is documented and free with a self-service key, but its terms
  forbid aggregator applications and put storing or exporting data under a partner contract, and whether a
  one-person search tool falls under them is not said; the website's terms could not be read (robot check).
- Volume: not read.
- Update cycle: continuous.
- Seen on 2026-11-28: GET of the developer home -> 200, 13,914 bytes; of the operation list -> 200, 39,675
  bytes; of the API terms -> 200, 24,032 bytes; GET https://developer.infojobs.net/robots.txt -> 404. GET https://www.infojobs.net/robots.txt -> 200, text/plain,
  3,893 bytes. GET https://www.infojobs.net/ -> **405**, text/html, 31,801 bytes: "¿Eres humano o un robot?
  Hemos detectado una actividad poco habitual y necesitamos comprobar que no eres una máquina." The host was
  dropped.
- Caveats: the developer site's terms date from 2012 and name "INFOJOBS, SA" in places; the site carries no
  later notice. A court case of Adevinta against Bizneo over the sui generis database right in the InfoJobs
  database turned up in search (Sentencia 130/2025; third-party summary, not read).

### Tecnoempleo
- Publisher: Tecnoempleo (legal entity not read), an IT and telecoms job board.
- Documentation: none for reading by program. Terms: https://www.tecnoempleo.com/politicaymarco.php
- Data or endpoint: https://www.tecnoempleo.com/ofertas-trabajo/ (list pages; not requested); an RSS alert
  address `/alertas-empleo-rss.php` exists by its robots.txt, which closes it.
- Holds: IT adverts; the home page shows "2.186 Ofertas IT", "29.214 Empresas".
- Access: web; an RSS alert feed that robots.txt closes to every agent.
- Registration or key: none to browse.
- Cost: free for job seekers.
- Licence or terms (exact wording, with URL): the terms page has no clause on robots, automated reading or
  copying of the adverts (searched for robot, automatiz, scrap, spider, extracci); it says "Tecnoempleo.com se
  reserva el derecho de bloquear o eliminar cuentas con envíos masivos". robots.txt
  (https://www.tecnoempleo.com/robots.txt), all agents: "Disallow: /alertas-empleo-rss.php", "Disallow:
  /profesionales/", "Disallow: /demanda-trabajo-informatica.php?", "Disallow: /politica.php" and site internals;
  whole-site bans for the named crawlers AnthropicBot, Claude, ClaudeBot, anthropic-ai, Claude-Web,
  Claude-SearchBot, yacybot, emsi_bot and GPTBot; "Sitemap: https://www.tecnoempleo.com/sitemap.xml".
- Usable for own job search: unclear - the terms are silent on automated reading; robots.txt closes the RSS
  alert feed to every agent and leaves the list and advert pages open.
- Volume: 2,186 IT offers (home page, 2026-11-28).
- Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 953 bytes; GET / -> 200, 72,938 bytes; GET
  /politicaymarco.php -> 200, 59,707 bytes.
- Caveats: none.

### Infoempleo
- Publisher: Infoempleo (legal entity not read).
- Documentation: none found.
- Data or endpoint: https://www.infoempleo.com ; no documented feed (robots.txt closes `/rss/` and `/ver_rss/`).
- Access: web only. Registration or key: none to browse. Cost: free for job seekers.
- Licence or terms (exact wording, with URL): terms not read (`/aviso-legal/` answered 404). robots.txt
  (https://www.infoempleo.com/robots.txt), all agents, among others: "Disallow: /trabajo/fecha_*/*", "Disallow:
  /trabajo/categoria-profesional_*/*", "Disallow: /trabajo/pais_*/*", "Disallow: /ver_rss/", "Disallow: /rss/",
  "Disallow: /buscar.empleo", "Disallow: /ofertas/ofertasrelacionadas/", "Disallow:
  /candidato42/asp/imprimirOferta/"; "User-agent: msnbot Crawl-delay: 5".
- Usable for own job search: unclear - terms not read; robots.txt closes the feeds and some filtered lists.
- Volume: not read. Update cycle: continuous.
- Seen on 2026-11-28: GET /robots.txt -> 200, text/plain, 2,861 bytes; GET /aviso-legal/ -> 404, 37,769 bytes.
- Caveats: Lanbide's guide names Infoempleo as a source of the external offers its portal shows.

### Indeed (es.indeed.com)
- Terms read today at https://es.indeed.com/legal ("Condiciones del servicio. Última actualización: 1 de abril
  de 2026"): a user may not "use ningún sistema automatizado (bots, scrapers, arañas, IA o Agentic AI) para
  acceder, extraer datos o enviar contenido al Sitio, de forma masiva o de otro modo, sin el permiso expreso por
  escrito de Indeed (concedemos condicionalmente permiso para rastrear el Sitio únicamente como se describe en
  nuestro archivo robots.txt). No puede rastrear, extraer información, reproducir, duplicar, copiar, vender,
  explotar, comercializar o revender ninguna parte del Sitio".
- Usable for own job search: no - the clause above.
- Seen on 2026-11-28: GET https://es.indeed.com/legal -> 200, text/html, 635,498 bytes (the one request this
  pass made to an Indeed host).
- Caveats: no reading API (EU-wide file). Indeed's row is in this study's EU-wide prohibited file.

### LinkedIn
- Not requested; its user agreement forbids scraping (EU-wide prohibited file). Usable for own job search: no.

### EURES
- 26,927 vacancies with a workplace in Spain on 2026-11-28 (EU-wide file). Lanbide's guide lists "Ofertas
  Europeas (EURES)" as a type its portal shows; no national source read today describes the feed to EURES.

### Official vacancy statistics
- Skipped by the brief.

## Through the employers

### Business register
- Publisher: the Registro Mercantil is kept by the provincial mercantile registrars; their professional body,
  the Colegio de Registradores de la Propiedad, Mercantiles y de Bienes Muebles de España, runs the online
  services. The gazette of the register, the Boletín Oficial del Registro Mercantil (BORME), is published by the
  Agencia Estatal Boletín Oficial del Estado (BOE).
- Documentation: BORME - https://www.boe.es/datosabiertos/api/api.php ("API de datos abiertos"),
  https://www.boe.es/datosabiertos/documentos/APIsumarioBORME.pdf (not opened),
  https://www.boe.es/datosabiertos/faq/borme.php (not opened). Register - https://opendata.registradores.org/
  (refused, see "Seen").
- Data or endpoint: `https://www.boe.es/datosabiertos/api/borme/sumario/{aaaammdd}` (XML or JSON by the Accept
  header).
- Holds:
  - BORME summary of a day: section A "Empresarios. Actos inscritos" with one document per province and an
    alphabetical index of companies, section C "Anuncios y avisos legales" (meetings, mergers, capital
    reductions) with one document per company; each document has `identificador`, `titulo`, `url_pdf`,
    `url_html`, `url_xml`. The acts themselves (incorporations, appointments, dissolutions, with company name
    and the registry data printed in the notice) are in those documents; a search summary of the BOE's FAQ says
    summaries exist "desde enero de 2009". It is a stream of events, not a table of companies: no status list,
    no activity code as a field, no website or e-mail.
  - The register's open-data portal: per a registrars' speech and the open request on datos.gob.es (both below),
    a free company directory with name, registered office and whether a company is active, dissolved or
    liquidated, "buscando empresa por empresa", with no bulk download. Not confirmed today: the portal rejected
    the request.
  - Against the eight minimum attributes: none could be confirmed as free in bulk from the register. From BORME
    one can derive name, province of registration and the date and kind of each act.
- Access: BORME - API per day, documents by URL. Register - web search one company at a time (third-party
  description); paid extracts.
- Registration or key: none for the BOE API.
- Cost: BORME free. Register extracts paid (price list not read).
- Licence or terms (exact wording, with URL): https://www.boe.es/informacion/aviso_legal/index.php
  ("Condiciones de reutilización ... conforme a la licencia tipo aprobada por Resolución de la Agencia de fecha
  27 de junio de 2024"): "Las presentes condiciones permiten la reutilización de los documentos sometidos a
  ellas para fines comerciales y no comerciales"; "La autorización de reutilización incluye: La copia,
  reproducción, distribución y difusión pública de la información. La modificación, adaptación, extracción,
  reordenación y combinación de la información"; the source must be cited ("Fuente de los datos: Agencia Estatal
  Boletín Oficial del Estado").
- Usable for own job search: yes for BORME (open API, reuse allowed); unclear for the register's portal (it
  rejected the request; terms not read).
- High-value dataset: **not published as one by the register.** On data.europa.eu the category "Companies and
  company ownership" holds 23 Spanish datasets: 22 of the Comunidad Foral de Navarra (among them "Directorio de
  empresas con actividad económica en Navarra (DENA)", "Empresas con actividad económica en Navarra (DENA)",
  "Directorio de establecimientos ...", the industrial, cooperatives, labour-companies and tourism registers; CSV,
  JSON, XML, XLSX; CC BY 4.0) and one of the city of Barcelona (its contractors). None comes from the
  mercantile register or any national body.
- Volume: BORME of 27/11/2026 is number 228 of the year: 26 provinces in section A, seven groups in section C.
- Update cycle: BORME daily on working days.
- Seen on 2026-11-28: GET of the BOE API page -> 200, 98,671 bytes; GET `/api/borme/sumario/20261127` with
  `Accept: application/json` -> 200, application/json, 91,714 bytes; GET of the BOE legal notice -> 200, 36,293
  bytes. GET https://opendata.registradores.org/ -> 200, 269 bytes: "Request Rejected. The requested URL was
  rejected. Please consult with your administrator." (a refusal by the site's protective layer; host dropped).
  GET https://sede.registradores.org/site/mercantil -> 302 to the site's home page (not followed). GET of the
  data.europa.eu search (countries es, pt, it, mt; high-value datasets) -> 200: 3,911 high-value datasets, 24 in
  the companies category. GET of Navarra's DENA through its portal's API -> no answer (timed out after 30 s).
- Caveats: the request "Datos mercantiles (información básica de empresas)" on datos.gob.es
  (https://datos.gob.es/es/solicitud-de-datos/datos-mercantiles-informacion-basica-de-empresas ; filed
  20/02/2026, updated 19/11/2026, 4 requesters, "Asignado" to the Ministry of the Presidency, Justice and
  Relations with Parliament) says: "el portal abierto de los registradores ofrecen la información mercantil en
  https://opendata.registradores.org/ buscando empresa por empresa. El problema es que no permite acceder a una
  descarga masiva de esos datos" - a requester's statement, not the publisher's. The statistics office's company
  directory (DIRCE) publishes aggregate tables only (search summary of the INE's metadata, which cites the
  statistical-secrecy law; not opened). "OpenMercantil", a third-party non-profit application listed on
  datos.gob.es on 15 July 2026, offers company search, downloads and an API built from BORME (search summary;
  not opened, licence not read).

### Applicant-tracking vendors seen in the country

| Vendor | Local or international | Public feed for an employer's board (format, key?) | Documentation URL | Basis for "used here" |
|---|---|---|---|---|
| Bizneo HR (Bizneo ATS) | Local (Spain) | None documented on the page read: it offers a "Career Site" for the employer and "60+ API endpoints" for integrations, with no public address for an employer's vacancies | https://www.bizneo.com/en/recruiting-software-applicant-tracking-system/ | Customer quotes on that page: Food Delivery Brands (Telepizza Group), PriceTravel, Noesis |
| Factorial | Local (Spain) | None documented in the help centre page read: its articles include "Publish a job only on your company's career page" and "How to Create API Keys" (an API needs a key) | https://help.factorialhr.com/en_US/multiportal-integration | The vendor's own help centre; no customer list was opened, so "used here" rests on the vendor being Spanish, nothing more |

No other vendor's documentation was opened today. The cross-border vendors with public feeds (Teamtailor,
Greenhouse, Lever, Workable, Personio, SmartRecruiters and others) are in the EU-wide file; their use by Spanish
employers was not measured.

### Links to employers' own pages
- None of the open vacancy files seen carries a link to the employer's own page: Castilla y León's
  `enlace_al_contenido`, Murcia's `urlDetalles` and Lanbide's `url` lead to the employment service's page for
  the offer; Aragón's `enlace` leads to the notice on boe.es. The Feina Activa file was not read.
- InfoJobs' API returns "company details" with an offer (operation list); whether that includes the employer's
  site was not read.
- EURES: the vacancy record carries the employer's name and website where given (EU-wide file).

### Employer directories
- Navarra's "Directorio de empresas con actividad económica en Navarra (DENA)" - open data, CC BY 4.0, flagged
  as a high-value dataset; fields not read (the portal's API timed out).
- Tecnoempleo counts "29.214 Empresas" on its home page: IT employers with a profile on the board (pages not
  requested; terms as above).
- ENISA's search of certified startups (a ministry press note and trade press, via search: more than 2,500
  certified, searchable by region and date on enisa.es) - not opened, terms not read.
- AMETIC (the digital-technology industry association): `https://ametic.es/asociados/` redirected to the home
  page; no member list was found today.

### Archives of past adverts
- **Aragón, "Ofertas Histórico"** (resources 306 for the BOE, 307 for Aragón's gazettes; CSV, JSON, XML, XLSX;
  CC BY 4.0): past public-sector calls with the same fields as the live files - calling body
  (`organo_convocante`), post (`denominacion`), dates, link to the notice; no registration number, no occupation
  code. Years covered and size not established (a HEAD request gave no length; the dataset was first issued on
  13/03/2025).
- **Andalusia's public-sector offers** since 18 November 2019 (API above): body, post, degree required, place.
- **Lanbide's yearly files** "Ofertas de empleo registradas en Lanbide durante el 2017 ... 2026" and "(anual)":
  "Estadísticas sobre las ofertas de empleo registradas en Lanbide" - counts, not adverts.
- Nothing was found that holds past adverts of private employers with the employer named. SEPE's occupational
  observatory publishes studies, not advert files (search summary). No search of Kaggle, Zenodo or university
  repositories was made.

## Paid products

| Product and seller | What it gives | Price as published (with date) | Who can buy | Price or product page |
|---|---|---|---|---|
| InfoJobs API, partner programme (Adevinta Jobs, S.L.U.) | Use of the InfoJobs API beyond the free terms: more than 250,000 calls a day, more than 50,000 users a month, or storing or exporting InfoJobs data | Not published ("tendrás que formar parte de nuestro programa de Partners y firmar un acuerdo con InfoJobs"); as on the page on 2026-11-28 | By contract | https://developer.infojobs.net/legal/legal/terms-of-use.xhtml |
| eInforma "Listados de marketing" (einforma.com; legal entity not read) | Lists of companies by chosen criteria, priced per record and per group of fields: name, full address, telephone, contact person, sales, legal form, CNAE activity, date of incorporation, number of employees, website; then tax number (CIF), financial figures, all directors, shareholders | "Nombre de la Empresa, Dirección Completa, Telefono, Fax, Persona de contacto ..., Número de Empleados, Página Web: 0,05€ unidad (0,06€ unidad IVA Incluido)"; "CIF, Número DUNS: 0,06€ unidad"; financial items "0,07€ unidad"; "Todos los directivos de la empresa: 0,25€ unidad"; "Participaciones, Accionistas: 0,35€ unidad"; as on the page on 2026-11-28 | Not stated on the page (an account on the site) | https://www.einforma.com/tarifas |
| eInforma "Listado de empresas Nuevas Constituciones" (same seller) | Lists of newly incorporated companies | "Desde 150,00 €"; "Paquete Ahorro Madrid 368,00€ (445,28€ IVA Incluido)", "Barcelona 231,00€ (279,51€ IVA Incluido)", "Nacional 1.575,00€ (1.905,75€ IVA Incluido)"; as on the page on 2026-11-28 | Not stated on the page | https://www.einforma.com/tarifas |
| eInforma "API Empresas", "API Registros Oficiales", "API Marketing"; "Sabi INFORMA" (same seller) | Remote access to its company database; register data; lists into a CRM; Sabi is its financial-analysis database | APIs: no price on the page read. "Sabi INFORMA Desde 450,00€/Mes (desde 544,50€ IVA Incluido)"; as on the page on 2026-11-28 | Not stated on the page | https://www.einforma.com/tarifas |
| Extracts of the Registro Mercantil (the registrars; resold by eInforma as "Nota Simple" and "Depósitos de cuentas") | One company's registered entries or filed accounts | Not read: the registrars' open-data portal rejected the request and their services address redirected to its home page (2026-11-28); eInforma's page lists the products without the price in the text received | Not read | not obtained |

Checked and nothing sold: (2) the employment service - no paid or partner feed of SEPE or of a regional service
was found; Empléate takes offers in from "portales colaboradores", the opposite direction. (3) The largest board -
InfoJobs' only data product found is the API above; scrapers of InfoJobs sold on apify.com are third parties'
(search results, not opened). Cross-border data vendors are left to the EU-wide file.

## Not free or not allowed

- Indeed: automated access forbidden by its terms (clause above).
- LinkedIn: scraping forbidden by its user agreement (EU-wide file).
- InfoJobs: the website answers a plain client with a robot check (HTTP 405); the API terms forbid aggregator
  applications and require a partner contract to store or export data.
- Tecnoempleo: the RSS alert feed is closed to every robot; the whole site to named AI crawlers.
- Infoempleo: feeds and some filtered lists closed to every robot.
- Registro Mercantil: no bulk data; the open-data portal rejected the request; extracts are paid.
- Empléate: no data offer at all; host not reachable with a verified certificate.

## Gaps

- **Empléate**: nothing read from the portal itself (certificate): terms, robots.txt, volume, fields, whether it
  links to the original offer on the partner portals.
- **Feina Activa**: the XML's fields (employer? occupation code? link?) and record count - the file is 7.6 MB
  and the server ignores ranges, so no sample was taken.
- **Lanbide**: the endpoint timed out; volume and the RSS variant not seen. **Galicia**: feed dead; whether
  another address serves it is not known. **Murcia**: update cycle. **Castilla y León**: daily or monthly.
- **Regional services not examined**: nine of them; Andalusia's, Madrid's and Aragón's vacancy pages' terms.
- **InfoJobs**: whether the developer site still issues credentials; the response fields of `GET /offer`; the
  site's legal conditions. **Tecnoempleo**: publisher; whether the RSS alert address still serves anything.
  **Infoempleo**: terms. Boards not checked: Jobtoday, Milanuncios, Trabajos.com, Manfred, Jooble.
- **Register**: nothing read from the registrars (portal rejected the client): fields, terms, price list.
  **Navarra's DENA**: fields (website?) not read. **DIRCE** and **OpenMercantil**: search summaries only.
- **Public-employment RSS**: feed addresses not obtained; terms of administracion.gob.es not read.
- **Vendors**: two vendors' pages read, neither documents a public feed; Talent Clue, Sesame, Endalia and
  others not examined. **Directories**: ENISA's and AMETIC's lists not opened.
- **Archives**: years and size of Aragón's history files; no archive of private-sector adverts found.
