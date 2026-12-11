# Slovenia (SI) - check of the research

Checked on 2026-11-28. Client: curl 8.14.1 with its default User-Agent (`curl/8.14.1`), no added headers, no
`-L`, one request at a time, every transfer capped at 2 MB. One web search (run by the search service, not from
this address) to find the address of the Slovenian original of the employment service's terms. No account, key
or login.
Requests per host: www.ess.gov.si 3, www.gov.si 3 (one a redirect), www.ajpes.si 3, www.optius.com 3,
www.mojedelo.com 2, data.europa.eu 2 (plus those shared with the other files of this pass; eight in all for
the pass), and 1 each to podatki.gov.si (407 again) and www.bizi.si. No request to www.deloglasnik.si (it
refused the researcher with 403). After the terms of the employment service were read, nothing else of it was
requested. No employer's board and no vendor data endpoint was requested.
Request log: `evidence/request-logs/central-europe-check.tsv`.

The research file has the section "Through the employers"; it is checked below (claims 9-14).

## Corrections and unverified claims (apply these first)

- CORRECTED (claim 1): the employment service's clause, in the Slovenian original, read today at
  https://www.ess.gov.si/splosni-pogoji/ : "Prepovedana je uporaba avtomatskih posegov, poizvedb ali drugih
  robotov, ki avtomatsko pridobivajo podatke s spletnih strani Zavoda, iz spletnih aplikacij, portalov ali
  programov Zavoda ali na drugačen način avtomatsko posegajo v spletne strani, aplikacije, portale ali programe
  ali komunicirajo z njimi. Prepovedano je meta iskanje po spletnih straneh, aplikacijah, portalih in programih
  Zavoda, razen iskanja z uporabo splošnih spletnih iskalnikov." Two differences from the English page the
  research quotes: the exception is for general web **search engines** ("iskalnikov"; the English says
  "browsers"), and the list of sites the service runs has one more entry, https://trgdela.si/ . The research's
  English quotation is word for word what the English page says.
- CORRECTED (claim 10): AJPES's web service is now presented as **restPrsInfo** (JSON or XML, search of active
  subjects by tax number, name, address, activity, sector, legal form, and a list of registration numbers
  changed in a period), with the sentence "Spletni servis restPrsInfo ni namenjen masovnemu prevzemu podatkov
  PRS v uporabniške podatkovne zbirke." The document of 22 July 2026 the research read still calls it
  wsPrsInfo and the file server "FTP"; the page says "SFTP".
- CORRECTED (claim 7): Optius' publisher and terms were read today (the research has "Terms not read"): Moja
  zaposlitev d.o.o., Trzin; terms last changed 4. 11. 2026. They have no clause on robots; point 14 forbids
  copying the portal's content without written permission and in the next sentence allows "tiskanje in nalaganje
  vsebin z namenom branja in uporabe za nekomercialne namene". The verdict stays "unclear" (silent on programs).
  The site's footer links an "RSS" page (`/rss/`), not requested.
- UNVERIFIED (blocked): Deloglasnik.si - no request made.
- UNVERIFIED: the free list of the business register on the open data portal - its size, columns and licence
  text. podatki.gov.si answered this pass's one request (the dataset's own page, not the catalogue API) with
  407 "Proxy Authentication Required" as well, so the refusal covers the host, not one interface. The record
  was read through the EU portal only (claim 9).
- UNVERIFIED: GOV.SI's legal notice - `https://www.gov.si/o-spletiscu/` redirects to `/o-spletnem-mestu/`,
  which was not followed (the host's limit of three requests).
- UNVERIFIED: MojeDelo's terms and publisher (a script page with no text); the content of AJPES's "minimal",
  "narrower" and "wider" data sets (website, e-mail, activity, size); whether AJPES charges a buyer who does not
  act for gain - its document ties the fee to use "za pridobitni namen" and says no more; the status of
  charging after 24.4.2026 (a search summary in the research; the fee page read today still lists the fees);
  ePRS (needs a registered account; not opened).
- UNVERIFIED: the EURES count of 3,085 (EU-wide file); the figure of 157,384 vacancies reported in 2024 and the
  scraper listing (search results in the research).

## Claims

| # | Claim | Verdict | Evidence (URL, status, what was seen) | Corrected statement |
|---|---|---|---|---|
| 1 | The employment service's general terms ("Last update: December 2025") prohibit robots: "It is prohibited to use automated browsing, searching or other robots that automatically obtain data from the ESS’s website, from web applications, portals or programmes of the ESS or in some other way automatically browse the website, applications, portals or programmes or communicate with them. Meta searching on the website, applications, portals and programmes of the ESS is prohibited, except for searching through the use of general web browsers." | CORRECTED | GET https://www.ess.gov.si/en/general-terms-and-conditions -> 200, text/html, 152,137 bytes: both sentences word for word; "Last update: December 2025"; the service "has created and manages the following web pages: www.ess.gov.si, www.PoisciDelo.si, www.ZaDelodajalce.si, https://esvetovanje.ess.gov.si/, www.KamInKako.si in https://sdg.ess.gov.si". GET https://www.ess.gov.si/splosni-pogoji/ -> 200, 212,705 bytes: the Slovenian original quoted at the top, and the list "www.ess.gov.si, www.PoisciDelo.si, www.ZaDelodajalce.si, https://trgdela.si/, https://esvetovanje.ess.gov.si/, www.KamInKako.si in https://sdg.ess.gov.si" | The original says "splošnih spletnih iskalnikov" (general web search engines) and names one more site, trgdela.si. |
| 2 | The same terms: "Information and documents published on the ESS’s website may not be copied, reproduced, altered, sent by ordinary or electronic mail or distributed in some other way without the express written permission of the owner of the website."; "the use of any element from the ESS’s website in any way other than exclusively for personal, non-commercial purposes is strictly prohibited." | CONFIRMED | Same English page: both sentences; before them "Information and documents may be downloaded from the ESS website for personal use". Slovenian page: "Brez izrecnega pisnega dovoljenja lastnika spletnih strani informacij in dokumentov, objavljenih na spletni strani Zavoda, ni dovoljeno kopirati, reproducirati, spreminjati, pošiljati po navadni ali elektronski pošti, niti razširjati na kak drug način." | - |
| 3 | robots.txt of ess.gov.si: "User-agent: * Allow: /" with technical paths and parameter addresses (`/*?id=*`, `/*cHash`) closed; the terms are the stricter text | CONFIRMED | GET https://www.ess.gov.si/robots.txt -> 200, text/plain, 340 bytes: "User-agent: *", "Allow: /", "Disallow: /typo3/", "/typo3conf/", "/*?id=*", "/*cHash", "/*tx_powermail_pi1", a sitemap | - |
| 4 | No open-data dump, documented API or feed of the service's vacancies; none on the open data portal (460 hits for `prosta delovna mesta` on data.europa.eu show only the Statistical Office's vacancy statistics); no Slovenian dataset is flagged high-value | NOT DISPROVED | GET of the EU portal's search, `q=prosta delovna mesta`, country si -> 200, 382,981 bytes, count 460: the first three are the Statistical Office's tables of vacancies by activity, the next twelve unrelated. High-value facet (Poland check, claim 12b): no "si" among flagged records. The national portal could not be asked (claim 9) | - |
| 5 | GOV.SI "Delovna mesta", https://www.gov.si/zbirke/delovna-mesta/ : a table "Seznam razpisov za prosta delovna mesta" (title, publication date, deadline, institution, kind of notice, kind and type of employment, status); filter "V teku" / "Zaključeno"; plain HTML with `?start=`; 20 a page, 7 pages; newest notice 27. 11. 2026; robots.txt "User-agent: * Disallow: /admin Disallow: /resources Disallow: /pomoc" and a sitemap | CONFIRMED | GET https://www.gov.si/robots.txt -> 200, 112 bytes, those lines. GET of the collection -> 200, text/html, 70,792 bytes: the table with the columns "Naziv, Datum objave, Rok za prijavo, Institucija, Tip objave, Način zaposlitve, Tip zaposlitve, Status"; filter "Status: Vsa / V teku / Zaključeno"; kinds "Interni natečaji, Javni natečaji, Zaposlitve v tujini, Razpisi mednarodnih organizacij, Druga prosta delovna mesta, Interni trg dela, Posebni javni natečaji"; 20 notices linked, pages `?start=0` to `?start=120`; first rows dated 27. 11. 2026; no feed link | - |
| 6 | MojeDelo.com: terms at https://www.mojedelo.com/splosni-pogoji are a script page with no text (5,323 bytes); robots.txt "User-agent: * Disallow: /oglas/predogled/ Disallow: /en/job-ad/preview/ Allow: / Sitemap: http://www.mojedelo.com/sitemap.xml" | CONFIRMED | GET https://www.mojedelo.com/robots.txt -> 200, 126 bytes, those lines. GET /splosni-pogoji -> 200, 5,323 bytes, `<title>Moje delo</title>`, no text; the page loads `/assets/index-CM_y4bAM.js` and names `https://api.mojedelo.com` (not requested) | - |
| 7 | Optius.com: robots.txt "User-agent: * Disallow: /admin Allow: / Sitemap: https://www.optius.com/sitemap.xml"; terms not read. Deloglasnik.si: 403 | CORRECTED | GET https://www.optius.com/robots.txt -> 200, 85 bytes, those lines. GET / -> 200, 125,416 bytes: footer links "Splošni pogoji uporabe", "Politika varstva zasebnosti in piškotkov", "RSS" (`/rss/`). GET https://www.optius.com/splosni-pogoji-uporabe/ -> 200, 109,586 bytes: operator "Moja zaposlitev d.o.o., Borovec 2 [...] Matična številka: 2307421000"; "Datum zadnje spremembe: 4. 11. 2026"; 6. "Portala ni dovoljeno uporabljati na način, ki bi ga lahko poškodoval, onemogočil, preobremenil ali mu škodil."; 14. "Uporabniki ne smejo spreminjati, prenašati, kopirati, distribuirati, objavljati, prikazovati ali prodajati vsebin portala brez pisnega dovoljenja upravljavca. Dovoljeno je tiskanje in nalaganje vsebin z namenom branja in uporabe za nekomercialne namene."; no word of robots, scripts or automated access. Deloglasnik: no request made | Optius' terms are silent on programs and allow reading and non-commercial use of what is downloaded. Deloglasnik stays unverified. |
| 8 | EURES listed 3,085 vacancies with a workplace in Slovenia; the service's terms cite the EURES Regulation for passing data on | UNVERIFIED | Count from the EU-wide file, not re-requested. The terms read today have a section "Data transfer to the EURES portal" on jobseeker profiles (that half is confirmed) | - |
| 9 | Business register (PRS, AJPES): free is a list on the open data portal (`.../opsiprs.csv`, also XML and ZIP) with "podatki o matični številki, popolnem imenu, poslovnem naslovu, pravnoorganizacijski obliki ter registrskem organu", refreshed twice a month; the catalogue record names no licence and is not flagged high-value; the portal answered 407 | CONFIRMED | GET of the EU portal's search, `q=poslovni register Slovenije`, country si -> 200, 378,616 bytes: record `poslovni-register-slovenije`, publisher AJPES, `is_hvd` false, no licence on any distribution; distributions `opsiprs.csv`, `atributimr20.xml`, a ZIP of all files, two links to ajpes.si; description "AJPES je delno odprl podatke iz PRS in dva krat mesečno objavi datotetko v xml obliki z osnovnimi podatki iz PRS. Pri posameznem poslovnem subjektu so tako dostopni podatki o matični številki, popolnem imenu, poslovnem naslovu, pravnoorganizacijski o[bliki ...]". GET https://podatki.gov.si/dataset/9ee1a9aa-c224-4995-b2ad-3760d7af0748 -> **407**, text/html, 415 bytes, "Proxy Authentication Required" (Apache). One request, not repeated | The list itself was not fetched by either pass: the portal refuses this client on its pages as well as on its API. |
| 10 | AJPES's document "Uporaba podatkov Poslovnega registra Slovenije (PRS)" (file last modified 22 July 2026): "Uporabnikom je za ponovno uporabo brezplačno javno dostopen seznam subjektov, vpisanih v PRS, z osnovnimi javnimi podatki na portalu OPSI (Odprti podatki Slovenije). Seznam se osvežuje dvakrat mesečno."; "Za pridobitev podatkov PRS za pridobitni namen AJPES zaračuna nadomestilo na podlagi Tarife nadomestil [...]"; three paid ways - FTP server, web service wsPrsInfo, extracts by hand ("po dejavnostih SKD, [...] po velikosti"); "minimalnem, ožjem in širšem naboru"; ePRS for registered users, "Število zadetkov je omejeno na največ 100"; "Na zahtevo pošljemo testno uporabniško ime in geslo"; "Podatki se osvežujejo dnevno" | CORRECTED | GET https://www.ajpes.si/Doc/AJPES/UpravniPostopki_ZDSMA/Uporaba_podatkov_Poslovnega_registra_Slovenije.pdf -> 200, application/pdf, 267,625 bytes, 2 pages, Last-Modified 22 Jul 2026: every passage word for word ("Podatki se osvežujejo dnevno na dvanajstih izpostavah AJPES po Sloveniji"; "Na spletni strani AJPES je vsem uporabnikom, ki se brezplačno registrirajo, na voljo tudi iskalnik ePRS"). GET https://www.ajpes.si/Registri/Poslovni_register/Ponovna_uporaba -> 200, 62,107 bytes: "Spletni servis restPrsInfo omogoča neposredno iskanje in prevzem podatkov o poslovnih subjektih iz PRS v minimalni, ožji in širši strukturi podatkov [...] v JSON ali XML obliki"; the sentence on mass retrieval quoted at the top; "SFTP strežniku AJPES"; a link to `restPrsInfo_Opis_servisa_za_razvijalce.pdf` (not opened) | The service is now restPrsInfo (JSON or XML) and is not meant for mass retrieval; the rest stands. |
| 11 | Paid, PRS data on AJPES's server, per year without VAT (with 22% VAT): daily changes 16,335.00 EUR narrower / 22,052.00 wider (19,928.70 / 26,903.44); weekly 13,068.00 / 17,642.00 (15,942.96 / 21,523.24); monthly 10,890.00 / 14,702.00 (13,285.80 / 17,936.44); court-register subjects only 5,445.00 / 7,351.00 (6,642.90 / 8,968.22); sole traders only 3,267.00 / 4,410.00 (3,985.74 / 5,380.20) | CONFIRMED | GET https://www.ajpes.si/Registri/Poslovni_register/Nadomestila -> 200, text/html, 61,860 bytes: "Zagotavljanje ponovne uporabe podatkov poslovnega registra se zaračunava po Tarifi nadomestil [...]"; table 1.1 with exactly these figures in Slovenian notation ("16.335,00", "22.052,00", "19.928,70" ...), "vsako leto, mesečno" | - |
| 12 | Paid, web service, per year without VAT (with VAT), for up to 500 / 1,000 / 2,000 / 5,000 subjects: minimal 247.00 / 445.00 / 889.00 / 2,223.00 (301.34 / 542.90 / 1,084.58 / 2,712.06); narrower 333.00 / 600.00 / 1,200.00 / 3,001.00 (406.26 / 732.00 / 1,464.00 / 3,661.22); wider 450.00 / 810.00 / 1,621.00 / 4,051.00 (549.00 / 988.20 / 1,977.62 / 4,942.22); for up to 500 queries, paid in advance: 173.00 (211.06), 233.00 (284.26), 315.00 (384.30) | CONFIRMED | Same page, table 1.2 ("PREVZEM PODATKOV [...] PREKO SPLETNEGA SERVISA"): every figure; "pred opravljeno storitvijo" for the query packages | - |
| 13 | Paid, selection on a single order: 32.00 EUR narrower / 43.00 wider per 500 units begun (39.04 / 52.46); the whole collection 7,623.00 / 10,291.00 (9,300.06 / 12,555.02); summary figures 16.30 EUR per hour (19.89). Who can buy: natural or legal persons, by order form; the fee is charged for use for gain | CONFIRMED | Same page, tables 1.3 and 1.4: every figure ("za vsakih začetih 500 enot", "celotna zbirka", "stroški dela na uro"). The document (claim 10): re-use is "s strani fizičnih ali pravnih oseb za pridobitne ali nepridobitne namene", the order "z naročilnico", and the fee "za pridobitni namen". The page also has table 1.5 (European Business Register: 2.10 / 3.00 / 5.20 EUR a look-up) and court-register extracts at 2.69 EUR a page | - |
| 14 | Paid, Bizi (TSmedia): API "Clean Basic" "Že od 69 EUR +DDV/mesec" and "Clean Premium" "Že od 138 EUR +DDV/mesec"; "Zaračunava se letno. Cena osnovnega paketa vključuje 4.000 matičnih številk."; attributes include telephone, e-mail, "WWW naslov", activity, number of employees, key persons; search API "2.299 EUR +DDV/leto"; by enquiry | CONFIRMED | GET https://www.bizi.si/storitve/api-dostop/ -> 200, text/html, 89,070 bytes: each price and sentence; the comparison table lists "Telefon, E-pošta, WWW naslov, Faks, [...] SKD dejavnost, TSmedia dejavnost, Število zaposlenih iz PRS, [...] Ključne osebe"; "Bizi search [...] 2.299 EUR +DDV/leto"; "Pošlji informativno povpraševanje" under each | - |
| 15 | No applicant-tracking vendor documented for Slovenia; no free directory with websites; no archive of past adverts as data (GOV.SI can show closed notices as web pages) | NOT DISPROVED | None looked for (vendors, directories); claim 5 (the "Zaključeno" filter); claim 4 (no dataset) | - |

## For a personal job search and applications

| Source | Usable for own job search | Why (the deciding clause if "no") |
|---|---|---|
| Zavod RS za zaposlovanje - ess.gov.si, PoiščiDelo.si and its other portals | no | "Prepovedana je uporaba avtomatskih posegov, poizvedb ali drugih robotov, ki avtomatsko pridobivajo podatke s spletnih strani Zavoda, iz spletnih aplikacij, portalov ali programov Zavoda" |
| GOV.SI - "Delovna mesta" (public-sector notices, open and closed) | unclear | Legal notice not read; robots.txt leaves the collection open; plain HTML, no feed |
| MojeDelo.com | unclear | Terms unreadable for a plain client; robots.txt closes only advert previews |
| Optius.com | unclear | Terms silent on programs; they allow downloading "z namenom branja in uporabe za nekomercialne namene" and forbid copying without written permission; robots.txt closes only `/admin` |
| Deloglasnik.si | unclear | Refused the researcher (403); nothing read |
| Business register - free list on the open data portal | yes | AJPES: "Uporabnikom je za ponovno uporabo brezplačno javno dostopen seznam subjektov, vpisanih v PRS"; numbers, names, addresses, legal forms only; the portal answered this client with 407 twice today |
| Business register - ePRS look-up | unclear | Free, but for registered users; at most 100 hits |
| Business register - server files, restPrsInfo, selections (AJPES) | no | Paid by tariff: from "173,00" EUR for 500 queries to "16.335,00" EUR a year; a test account on request |
| Bizi API | no | Paid: "Že od 69 EUR +DDV/mesec", by enquiry |

## Found beyond the research

- The Slovenian original of the employment service's terms and its fuller list of sites (claim 1); the site
  trgdela.si is one of them.
- AJPES's re-use page (claim 10): restPrsInfo, its search keys and its sentence against mass retrieval; a
  developers' description exists as a PDF (not opened).
- Optius' terms, publisher and RSS link (claim 7).
- podatki.gov.si refuses this client on an ordinary dataset page too (claim 9) - the 407 is not specific to
  its catalogue API.
- MojeDelo's page names a data host of its own, `https://api.mojedelo.com` (undocumented; not requested).
