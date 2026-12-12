# Portugal (PT) - included sources

Date: 2026-11-28

| Hosts | Source | What it gives | How to read it | Key | Why it is allowed | Kind |
|---|---|---|---|---|---|---|
| api.itjobs.pt | ITJobs public API (ITJobs; footer "Copyright © 2026 Red Maze") | live IT vacancies of Portugal's IT job board, per its documentation; methods and fields not read | JSON or XML API, "mostly read-only RESTful", HTTP GET, `https://api.itjobs.pt/<method>.json` (or `.xml`); method list at https://www.itjobs.pt/api/docs | free self-service | "Welcome to ITJobs public API"; "To get your read-only API key, just fill in your email and you will recieve your API key right away" (no charge mentioned); terms clause 6: use "unicamente para as suas necessidades pessoais"; applications "em massa, automatizadas" forbidden | vacancies |
| www.itjobs.pt | ITJobs assistant server (MCP) | job and company search for a candidate's own AI assistant: `job_search`, `job_list`, `job_get`, `company_search`, `company_get`, own applications, `job_apply`; for jobs applied for on the company's own site it returns that address | remote MCP server at `https://www.itjobs.pt/mcp`, OAuth 2.1 with PKCE and dynamic client registration, bound to the candidate's ITJobs account | free self-service | made for this use: "Connect your AI assistant to your ITJobs candidate account: search jobs and companies, see your applications and apply"; "your assistant asks you before sending"; "Up to 20 applications a day through assistants" | vacancies |
