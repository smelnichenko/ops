# Latvia (LV) - explicitly prohibited sources

Status: checked
Date: 2026-11-28 (the sources of the first check); 2026-12-12 (Lursoft row); 2026-12-22 (cv.lv and Visidarbi.lv rows: first pass, read once in a browser)

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| lursoft.lv, www.lursoft.lv | Lursoft IT databases and services (SIA Lursoft IT; company data of Latvia, Estonia and Lithuania) | any automated systems or robots for access to the system without Lursoft IT's written agreement; copying by actions performed automatically, without direct human involvement (programs, robots), whatever their purpose | "Lietotājam aizliegts izmantot jebkādas automatizētas sistēmas vai robotus piekļuvei sistēmai bez rakstiskas saskaņošanas ar Lursoft IT."; terms of use (edition of 16.06.2026): "Lietotājs nedrīkst veikt sistēmas vai tās daļu nelegālu kopēšanu (par nelegālām darbībām ar sistēmu tiek uzskatītas visas tās darbības, kuru izpildei netiek izmantotas atļautās (uz ekrāna redzamās) komandas, vai kuras tiek izpildītas automātiski, bez cilvēka tiešas līdzdalības datu apstrādes pakalpojumu pieprasījumu procesā (izmantojot jebkura veida programmas, piem., robotus), neatkarīgi no šo darbību mērķa)." | https://www.lursoft.lv/lv/izmantosanas-noteikumi | terms |
| cv.lv, www.cv.lv | cv.lv (SIA Alma Career Latvia) | extracts and copies of the database, and its use for any other purpose than contacting employers to apply - for the unregistered and for the registered job seeker (automated reading is not named) | terms for unregistered and unauthenticated job seekers, 1.2: "Jūs nedrīkstat veikt Datubāzes izrakstus vai kopijas, vai izmantot to citiem mērķiem."; terms for registered job seekers, 2.5: "Lietotājs nedrīkst veikt Datubāzes izrakstus vai kopijas, vai izmantot to citiem mērķiem, izņemot Pakalpojumu izmantošanu." | https://www.cv.lv/lv/terms (the text sits in the frame https://hr.cv.lv/darba-mekletajs) (first pass) | terms |
| visidarbi.lv, www.visidarbi.lv | Visidarbi.lv (SIA Alma Career Latvia) | any extracts or copies of the database, by computer programs included, and its use for any other purpose than contacting employers to apply - registered job seekers; copying the database whole or in part, by programs included - employers; the part for unregistered visitors has no such clause of its own and sends them to the registered part for their rights | terms for registered job seekers, 2.5: "Lietotājs nav tiesīgs izveidot nekādus Datubāzes izrakstus vai kopijas vai izmantot to jebkādiem citiem nolūkiem, tajā skaitā, bet ne tikai, izmantojot jebkādas datorprogrammas (lietotnes, šifrus, komandrindu pieprasījumus utt.)."; employers' terms, 2.7: "Klients nav tiesīgs veikt nekādas darbības, kuru mērķis ir kopēt vai bojāt Datubāzi daļēji vai kopumā vai traucēt tās darbību, tajā skaitā, bet ne tikai, izmantojot jebkādas datorprogrammas (lietotnes, šifrus, komandrindu pieprasījumus utt.)." | https://www.visidarbi.lv/dokuments/lietosanas-noteikumi-un-privatuma-politika (first pass) | terms |

Notes for the reader of this file (not rows):
- cv.lv is the same ban as cv.ee's clause 1.2 in the Estonia file, by the same group: extracts and copies, no
  program named. Its robots.txt has no rules. The operator, as SIA "CV-Online Latvia", has gone to court over the
  reuse of its advert database.
- Visidarbi.lv: its terms for unregistered visitors invite them to read the registered part "lai saprastu, kādas ir
  Jūsu tiesības izmantot Portālu" (to understand your rights to use the portal). It gathers adverts from other
  sites, so most of them can be had elsewhere.
- The Lursoft row confirms the candidate reported by the first pass of the employer route. Both sentences were read
  on 2026-12-12 on Lursoft's own terms page ("Lursoft IT datu bāzu un pakalpojumu izmantošanas noteikumi", "Aktuālā
  noteikumu redakcija uz 16.06.2026."); the first is also the footer of every page read, among them
  https://www.lursoft.lv/lv/abonesana, and in English on https://www.lursoft.lv/en/subscription: "The user is
  forbidden to use any automatic systems or robots in order to access the system without a written approval from
  Lursoft IT."
- The terms bind "ikvienam to lietotājam" (every user) and cover the free public search too: more than 100
  requests a day from one IP address to it may be blocked. Lursoft is also a paid product (subscriptions from
  "9 .90 EUR"); the row is for reading by program, which the terms forbid whether paid or not.
- One row, in the file of the country where the terms were read: Lursoft's Lithuanian and Estonian company data are
  sold under the same terms; the Lithuania and Estonia files have no row of their own. Hosts are the two whose
  terms were read; Lursoft's other subdomains linked from the pages (`company.lursoft.lv`, `nace.lursoft.lv`,
  `blog.lursoft.lv`) are not in the row.
- CVMarket.lv IS prohibited, in the Estonia file: it falls under the CV Keskus terms, read on cvkeskus.ee, whose
  clause 1.1 names www.cvmarket.lv and whose clause 2.10 forbids automated queries. One row, in the file of the
  country where the terms were read.
- Left out on purpose: NVA's portal CVVP (terms silent on automated reading; robots.txt allows every path to
  unnamed agents and closes the site to named AI and crawler agents only); the Register of Enterprises' open data (CC0, no restriction).
