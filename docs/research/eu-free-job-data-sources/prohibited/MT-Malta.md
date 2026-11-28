# Malta (MT) - explicitly prohibited sources

Status: checked
Date: 2026-11-28

| Hosts | Source | What is forbidden | Clause (quoted) | Clause read at | Kind |
|---|---|---|---|---|---|
| jobsplus.gov.mt | Jobsplus (public employment service) | any "page-scrape", "robot", "spider" or other automatic device, program, algorithm or methodology, or any similar or equivalent manual process, to access, acquire, copy or monitor any portion of the services or any content provided through the website; also reproducing, duplicating or copying any part of the website in contravention of the terms (printing copies and downloading extracts for personal reference is allowed) | "You also agree: Not to reproduce, duplicate, copy or re-sell any part of the website in contravention of the provisions of these terms and conditions. [...] Not to use any “page-scrape”, “robot”, “spider” or other automatic device, program, algorithm or methodology, or any similar or equivalent manual process, to access, acquire, copy or monitor any portion of the services or any content provided through this website" | https://jobsplus.gov.mt/terms-of-use | terms |
| jobsinmalta.com, www.jobsinmalta.com | JobsinMalta (Talexio Ltd) | any systematic or automated data collection - scraping, data mining, data extraction, data harvesting - on or in relation to the website or its services without the publisher's express written consent | "You must not conduct any systematic or automated data collection activities (including without limitation scraping, data mining, data extraction and data harvesting) on or in relation to this website without jobsinmalta’s express written consent." | https://jobsinmalta.com/privacy-policy | terms |

Notes for the reader of this file (not rows):
- **JobsinMalta is new in this file.** The first pass left it out as having no terms of use. Its terms stand on
  the page the footer calls "Privacy Policy and Terms & Conditions" ("Privacy Policy, Terms & Conditions and
  Cookie Policy for jobsinmalta.com", "Last updated: 03/03/2023"), and "govern your use of the website
  accessible on www.jobsinmalta.com". The same ban stands a second time in their list of prohibited uses ("...
  on or in relation to this Site or any services provided via or in relation to our Site"). The site links an
  "RSS Feed" (`/jobs.rss`) from its home page and its robots.txt says "User-Agent: * Allow: /"; the terms ask
  for written consent all the same. The check did not request the feed.
- Jobsplus's robots.txt closes nothing ("User-agent: *", "Disallow:"); the prohibition is in its terms of use,
  under "PROHIBITED USES"; they carry no date. The quoted sentence goes on about the site's navigational
  structure; only the part read in full today is quoted.
- Left out on purpose: recruitment.gov.mt and portal.data.gov.mt (no request made; they had answered the
  researcher 403 with a Cloudflare page - technical refusals, no clause read); Keepmeposted (robots.txt asks
  "Crawl-delay: 30" of every agent and closes no vacancy address; its privacy page was not reached, so its
  terms, if any, are unread); Talexio's support site (no request made; a challenge page for the researcher); the
  Malta Business Registry's open data API (CC BY 4.0, no key).
- LinkedIn is the same in every country and goes in the EU-wide file. Indeed's Maltese presence was not checked.
