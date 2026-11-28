# Malta (MT) - explicitly prohibited sources

Status: first pass - not yet independently checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| jobsplus.gov.mt | Jobsplus (public employment service) | any "page-scrape", "robot", "spider" or other automatic device, program, algorithm or methodology, or any similar or equivalent manual process, to access, acquire, copy or monitor any portion of the services or any content provided through the website; also reproducing, duplicating or copying any part of the website in contravention of the terms | "Not to use any “page-scrape”, “robot”, “spider” or other automatic device, program, algorithm or methodology, or any similar or equivalent manual process, to access, acquire, copy or monitor any portion of the services or any content provided through this website, or in any way reproduce or circumvent the navigational structure or presentation of the services or any content, to obtain or attempt to obtain any materials, documents or information through any means not purposely made available through the website. We reserve the right to bar any such activity." | https://jobsplus.gov.mt/terms-of-use | terms |

Notes for the reader of this file (not rows):
- Jobsplus's robots.txt closes nothing ("User-agent: * Disallow:"); the prohibition is in its terms of use,
  which carry no date in the text read.
- Left out on purpose: recruitment.gov.mt and portal.data.gov.mt (HTTP 403 with a Cloudflare page, "You are
  unable to access gov.mt" - technical refusals, no clause read); JobsinMalta (robots.txt allows everything, an
  RSS feed is linked from its home page, no terms of use found); Keepmeposted (robots.txt asks "Crawl-delay: 30"
  of every agent and closes no vacancy address; terms not found); Talexio's support site (a challenge page - a
  technical refusal); the Malta Business Registry's open data API (CC BY 4.0).
- LinkedIn is the same in every country and goes in the EU-wide file. Indeed's Maltese presence was not checked.
