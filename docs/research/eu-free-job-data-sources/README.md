# Free online job data sources, EU-27 - research behind the report

Question: for every EU member state, which job data sources (job vacancies and postings) are
available online for free, and on what terms? Same method as `../eu-free-address-data-sources/`.
Started 2026-11-28.

**Purpose (set by the operator on 2026-11-28, 18:40):** the data is for one person's own job search
and job applications only - a program finds vacancies, reads them and prepares applications for
that person. Not for redistribution, publishing, resale, statistics or model training. Each source therefore
gets one verdict - usable for own job search: yes / no / unclear - with the deciding clause quoted
for a "no". A ban on bots counts whatever the purpose; a clause that only restricts redistribution
or commercial reuse does not count against a source. (For half an hour on 2026-11-28 the briefs
asked for four separate readings per source; files from then carry them, and one verdict is taken
from them.) The files
`research/00-EU-wide.md` and the six Nordic and Baltic research files were written before the
purpose was stated; their checks apply it.

**Second route, added 2026-11-28, 18:43: through the employers.** The tool this serves already
finds jobs in Estonia from a list of companies and each employer's own careers feed, applying
straight to the employer. Each country file therefore also covers what that route needs: the
business register's free data, the applicant-tracking vendors employers use and whether their
boards have a documented public feed, where links to employers' own pages can be had, and which
archives of past adverts exist (they show which companies hire in a given skills area). Files
written before 18:43 get this in an add-on pass.

**State: see [STATUS.md](STATUS.md)** - per country, whether its research, its independent check
and its report section exist, with the check's verdict counts.

## Where the work stands and how to resume (written 2026-11-28 22:05)

STOPPED at 22:05 on the operator's instruction, near the usage limit. Merged to main as it stood on
2026-12-11, unfinished, so nothing depends on its branch: resume from main, on a new branch.
[STATUS.md](STATUS.md) says which country has which layer.

Done:
- Research (first layer): all 28 units. The six Nordic and Baltic files also have the added
  sections "Through the employers" and "Paid products" (first pass, NOT yet checked).
- Independent check: EU-wide; EE DK FI SE LV LT; FR BE NL LU IE; DE AT; PL CZ SK HU SI;
  ES PT IT MT. 23 of 28 units.
- The exclude list (`EXCLUDE-LIST.md`, `exclude-list.tsv`) for every unit; rows of the five
  unchecked countries are marked "first pass".

Stopped mid-way (both were stopped by hand, not by an error):
1. The check of Southeast Europe (GR, CY, HR, RO, BG): Greece's check file was written at 22:03,
   the minute it was stopped - read its end before trusting it as complete; Cyprus, Croatia,
   Romania and Bulgaria have no check file. Look at the "Status" line of each `prohibited/` file
   to see whether it is still first pass.
2. The EU-wide report writer: it had written no file yet.

Still to do, in order:
1. Check Southeast Europe (resume the stopped pass).
2. Check the sections added to the six Nordic and Baltic research files; add the two candidate
   rows it reported to the exclude list if confirmed (crawling of Denmark's cvr.dk; Lursoft).
3. The same add-on for France, Belgium, Netherlands, Luxembourg, Ireland (archives of past
   adverts, paid products) and for Germany and Austria (paid products are already checked), then
   its check.
4. Report sections and the five lists per unit, EU-wide first (resume the stopped writer): one
   writer per zone, by `briefs/WRITER-BRIEF.md`.
5. `python3 -I build_report.py` writes `docs/eu-free-job-data-sources.md`; copy it to
   `/home/sm/src/monitor/reports/EU free job data sources.md`; open the pull request with
   [CI SKIP] in its title; merge only when no upgrade run is freezing ops main.

## Layout

| Path | What | Written by |
|---|---|---|
| `research/<CC>-<Name>.md`, `research/00-EU-wide.md` | First layer: what a researcher found, with what it could not confirm | one researcher per zone, one file per country as it goes |
| `check/<CC>-<Name>.md`, `check/00-EU-wide.md` | Second layer: an independent re-check, claim by claim, corrections listed at the top | one checker per zone |
| `report/<CC>-<Name>.md`, `report/00-EU-wide.md`, `report/INTRO.md` | The report's sections, written from research + check | one writer per zone |
| `briefs/` | The instructions each layer worked under | |
| `prohibited/<CC>-<Name>.md` | The country's explicitly prohibited sources: host names, what is forbidden, the quoted clause, where it was read; rules in `briefs/PROHIBITED-BRIEF.md` | the checker ("checked"), or the researcher until then ("first pass") |
| [INCLUDE-LIST.md](INCLUDE-LIST.md), `include-list.tsv` | **The include list, the one a program acts on: a source that is not on it is excluded.** Only sources the check confirmed, whose terms allow reading for one's own job search, readable without approval; rules in `briefs/INCLUDED-BRIEF.md`; per-country rows in `included/` | generated by `include_list.py` at every checkpoint; rows written with the report sections |
| [INVESTIGATE-LIST.md](INVESTIGATE-LIST.md), `investigate-list.tsv` | **For future investigation**: sources excluded today only because something is open (unclear terms, access that must be granted, a host that refused, a finding the check could not confirm), each with what would settle it; rules in `briefs/INVESTIGATE-BRIEF.md`; per-country rows in `pending/` | generated by `investigate_list.py` at every checkpoint; rows written with the report sections |
| [PAID-LIST.md](PAID-LIST.md), `paid-list.tsv` | **Paid products**: what is sold that would serve the purpose, with the price exactly as published, who can buy and where the price is stated; rules in `briefs/PAID-BRIEF.md`; per-country rows in `paid/` | generated by `paid_list.py` at every checkpoint; rows written with the report sections |
| [ARCHIVE-LIST.md](ARCHIVE-LIST.md), `archive-list.tsv` | **Archives of past adverts** (they show which companies hire in a given skills area): years, size, whether the employer is named, occupation or skills fields, access; an archive is also on the list that matches its access; rules in `briefs/ARCHIVES-BRIEF.md`; per-country rows in `archives/` | generated by `archive_list.py` at every checkpoint; rows written with the report sections |
| [EXCLUDE-LIST.md](EXCLUDE-LIST.md), `exclude-list.tsv` | **The exclude list**: every prohibited source in one table, and one row per host for programs | generated by `exclude_list.py` at every checkpoint |
| `status.py` | Rebuilds STATUS.md | |
| `checkpoint.sh` | Rebuilds STATUS.md, commits this folder when something changed and pushes the branch (every commit carries [CI SKIP]; never on main) | run after every step and every few minutes while a pass runs |
| `build_report.py` | Joins `report/` into `docs/eu-free-job-data-sources.md` | |

Zones: EU-wide (EURES, aggregators' APIs, applicant-tracking vendors' public feeds, remote-job
feeds, Eurostat, Cedefop); Nordics and Baltics (DK EE FI LT LV SE); Western Europe (BE FR IE LU NL);
Germany and Austria; Central Europe (CZ HU PL SI SK); Southwest Europe (ES IT MT PT); Southeast
Europe (BG CY GR HR RO).

## How to read a verdict

- CONFIRMED: the checker requested the source itself and saw it.
- CORRECTED / WRONG: the research was off; the right value is in the check file. The research
  files are left as written.
- UNVERIFIED: could not be checked (site refused the client, login or key needed, timeout).
  Nothing was bypassed: no accounts created, no keys requested, no spoofed headers, no TLS override.
- NOT DISPROVED: a negative claim ("no API", "no open dataset") that a search failed to disprove.
  Not proof of absence.

## Limits set on the work

- Job boards and vendors are read by a production system from the same public address, so every
  pass was held to three requests per host, one at a time, no paging.
- "Free" was judged from published terms and from what answers without an account. No key was
  requested, so anything behind a free key is described from its documentation only.
