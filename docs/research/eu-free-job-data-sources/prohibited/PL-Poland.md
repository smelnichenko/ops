# Poland (PL) - explicitly prohibited sources

Status: checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| aplikuj.pl, www.aplikuj.pl | aplikuj.pl | web scraping and running any scripts, bots or similar tools within the service | 1.8 f: "przestrzegania zakazu dokonywania ekstrakcji danych internetowych (web scraping) oraz uruchamiania jakichkolwiek skryptów, botów lub podobnych narzędzi w ramach Serwisu." | https://www.aplikuj.pl/regulamin | terms |
| olx.pl, www.olx.pl | OLX.pl (with its jobs section OLX Praca) | any use of the content published in the service, adverts above all, without the right holders' written consent; any aggregating and processing of the service's data in order to pass it on to third parties | 2.3: "Zabrania się jakiegokolwiek wykorzystywania tych treści bez pisemnej zgody uprawnionych. Zabrania się jakiegokolwiek agregowania i przetwarzania danych oraz innych informacji dostępnych w Serwisie w celu ich dalszego udostępniania osobom trzecim w ramach innych serwisów internetowych jak i poza Internetem." | https://pomoc.olx.pl/olxplhelp/sfc/servlet.shepherd/document/download/069Wy00000MFKzdIAH | terms |
| praca.pl, www.praca.pl | Praca.pl | duplicating, printing, copying or distributing in any way the materials on the site's pages (the site's footer notice; the terms of use, read whole, hold no such clause) | "Wszelkie prawa zastrzeżone. Powielanie, drukowanie, kopiowanie lub rozpowszechnianie w jakikolwiek sposób materiałów zawartych na stronach Praca.pl jest zabronione." | https://www.praca.pl/regulamin.html | terms |
| nofluffjobs.com | No Fluff Jobs | for every agent: crawling `/api/` and the `/posting/` paths of every country edition (`/posting/`, `/pl/posting/`, `/hu/posting/`, `/cz/posting/`, `/sk/posting/`, `/nl/posting/`, `/ua/posting/`, `/ua-ru/posting/`; what they hold was not seen), also `/pdf/` and `*/job/job/*`; the adverts' own pages (`/pl/job/...`) and the category lists are not closed | "User-agent: *", "Allow: /", "Disallow: /pdf/", "Disallow: */job/job/*", "Disallow: /api/", "Disallow: /posting/", "Disallow: /pl/posting/", "Disallow: /hu/posting/", "Disallow: /ua/posting/", "Disallow: /cz/posting/", "Disallow: /sk/posting/", "Disallow: /nl/posting/", "Disallow: /ua-ru/posting/" | https://nofluffjobs.com/robots.txt | robots.txt-partial |
| justjoin.it | Just Join IT | for every agent: crawling `/api/` and the list addresses with a comma in the path (`/oferty-pracy/*,*`), also `/profile`, `/devs`, `/pdf/` and the terms page; the adverts' own pages (`/job-offer/...`) and the other list pages are not closed, and a sitemap of active jobs is offered | "User-agent: *", "Disallow: /oferty-pracy/*,*", "Disallow: /api/", "Disallow: /profile", "Disallow: /terms-and-privacy-policies", "Disallow: /pdf/", "Disallow: /devs", "Disallow: /admin/" | https://justjoin.it/robots.txt | robots.txt-partial |
| pracuj.pl, www.pracuj.pl | Pracuj.pl (Grupa Pracuj) | copying, distributing, transmitting or using any works and databases available on the site, beyond permitted use; bots are not named, but the same terms say access may be restricted to detect automated traffic | Regulamin "obowiązuje od 22.09.2026 r.", chapter 5, point 4 d: "Nie możesz: [...] kopiować, [...] rozpowszechniać, transmitować lub wykorzystywać jakichkolwiek utworów i baz danych dostępnych w naszym serwisie. Możesz z nich korzystać tylko w ramach dozwolonego użytku"; point 10 d: "wykrywaniem ruchu automatycznego lub niezgodnego z przeznaczeniem serwisu" | https://grupapracuj.pl/file/fc438d2b-fd43-4a47-abb1-0fc5039532b3 | terms |

Notes for the reader of this file (not rows):
- How the judgement calls were decided, by `briefs/PROHIBITED-BRIEF.md` (the last two after the check's addendum
  of 2026-11-28, 21:40, which read both terms documents whole):
  - OLX stays a row. Clause 2.3 of the terms in force from 13 March 2026 forbids any use of the content without
    written consent - more than a limit on passing it on, which only its second sentence is. It names no robots,
    scripts or automated queries (none of those words occurs in the 63 pages). The annexes, "OLX Praca" among
    them, are separate documents and were not read.
  - Praca.pl stays a row, with its scope stated exactly. The sentence is the site-wide footer notice, printed on
    the terms page too; it forbids copying and duplicating the pages' materials, not only republishing them.
    The terms of use proper (https://www.praca.pl/files/regulation/Regulamin_Serwisu_Praca_06_11_2026.pdf , 31
    pages, "Obowiązuje od 6 listopada 2026 r.") were read whole by the addendum: they hold no clause on automated
    reading or on copying the site's content - their prohibitions concern what users submit. The row rests on
    the footer notice only; a reader who counts only clauses of the terms would drop it.
  - Pracuj.pl is a row since the addendum read its terms whole (36 pages, "obowiązuje od 22.09.2026 r."):
    chapter 5, point 4 d forbids copying, distributing, transmitting or using the works and databases on the site
    beyond permitted use, and point 10 allows access to be restricted where justified by, among others,
    "wykrywaniem ruchu automatycznego". No clause names robots, bots, scripts or scraping. The site itself refused the first pass (HTTP 403, a
    Cloudflare challenge) and was not requested by the check, so its robots.txt is unread.
  - No Fluff Jobs and Just Join IT stay rows of the kind `robots.txt-partial`: a rule for every agent that
    closes some addresses. Neither closes its adverts' pages. The first pass called `/posting/` "the adverts'
    own pages"; the home page seen today links the adverts at `/pl/job/...`, which no rule closes.
- No Fluff Jobs: one site for Poland, Czechia, Slovakia, Hungary, the Netherlands and Ukraine, so this is its
  only row. robots.txt was last modified 2026-11-06. Its terms of use were not read.
- Just Join IT: its terms were not read - robots.txt closes their page. The sitemap of active jobs is served
  from public.justjoin.com (a redirect) and lists `https://justjoin.it/job-offer/...` addresses.
- Robots rules of three of the four `terms` rows (Pracuj.pl's is unread), for every agent: OLX closes `/api/`
  (but admits `/api/v1/offers/`), `*/ajax/`, `*/rss/` and query addresses (`/*?q=`, `/*&q=`); Praca.pl closes `/api/`,
  `/rekomendowane-oferty/`, `/apply/`, `/applying/` and account paths, and admits nine AI crawlers by name with
  "Allow: /" and the same closed paths (no restriction follows from that group); aplikuj.pl closes `/szukaj/`,
  `/oferty-pracy/`, `/firma/` and list addresses with a query.
- Left out on purpose: the ePraca web service of the labour offices (free, but for approved Polish-registered
  entities with one of three purposes: unavailable, not prohibited); the ePraca portal (no terms found, no
  robots.txt); nabory.kprm.gov.pl (robots.txt closes nothing; it publishes an XML file of its notices); rekrutacje.gov.pl (not readable: certificate); the REGON API and
  the CEIDG data warehouse (key or account needed: unavailable, not prohibited).
- Indeed and LinkedIn are the same in every country and go in the EU-wide file.
