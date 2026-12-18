---
name: full-review
description: Unified review for schnappy repos — runs the built-in code-review and security-review skills, the code-architecture-reviewer agent, a SonarQube server-state check, an ALWAYS-ON test-quality audit that reverts mechanisms to prove which tests bite, and conditional domain passes (math for control/estimation/geometry/DSP/tuning code; physics for hardware/plant/RF/optics/sensor code; aviation-domain for aircraft-modeling/ADS-B/trajectory code; naval-domain for vessel/AIS code; concurrency for threads/locks/shared-state code; platform-reliability for infra/topology/HA changes; web-UI for CSS/layout/DOM/served-frontend changes) over one scope, then merges everything into a single deduplicated report and auto-fixes every actionable issue it found, in-diff and pre-existing alike (the rest are listed as Remaining). Asks once before it starts any subagent, then runs to the end without further prompts. Use when the user asks for a full/complete/thorough review of changes, a PR, or a plan doc.
argument-hint: "[low|medium|high|xhigh|max|ultra] [PR# | commit | files... | plan-doc] [--no-simplify]"
---

# Full review

Run up to ten independent passes over one scope, merge them into a single report, then apply the automatic follow-ups (steps 4–5). Ask once, before the first subagent (section 2); after that answer, run to the end without another question. `ultra` (billed cloud review) also needs the user's own keystroke. Step 4 defines what gets fixed automatically and what lands under **Remaining**.

**Standing rule (user, 2026-08-20): the `test-engineer` pass runs in EVERY review and before
ANYTHING ships.** It is pass 12 below and it is not conditional. "The suite is green" is not a
finding of quality — the pass must revert mechanisms and re-run to show which tests actually bite.

## 1. Establish scope

Parse `$ARGUMENTS`:
- An effort level (`low|medium|high|xhigh|max|ultra`) applies to the code-review pass. Default: `medium`.
- A PR number, commit SHA, file paths, or a plan-doc path narrows the scope. Default: pending changes on the current branch (working tree + commits ahead of main); if the tree is clean and nothing is ahead, the `HEAD` commit.
- A plan/design doc (e.g. `ops/docs/plans/*`): run only the architecture pass — the other two need code diffs.
- `ultra` launches the billed cloud review — pass it through only when the user typed it themselves.

## 2. Run the passes

**Ask before starting any subagent** (the user, 2026-12-18): typing `/full-review` is not a yes to them. Once the scope
is known, say in a line or two which passes apply and how many subagents they would start, the built-in `code-review`'s
own included, and wait for the answer. On a no, do those passes yourself in this session by the same skills and criteria,
the test-quality pass too, and say so in the report.

Run these as parallel tool calls in one message where possible; all passes get the same scope description.

1. **Correctness & quality** — invoke the built-in `code-review` skill (Skill tool) with the effort level and target (PR number, commit, or files).
2. **Security** — invoke the built-in `security-review` skill. It only works on pending changes on the current branch; when the scope is a PR, an already-pushed commit, or a plan doc, skip it and say so in the report rather than running it against the wrong diff.
3. **Architecture & house rules** — spawn the `code-architecture-reviewer` agent (Agent tool) with the scope. Tell it generic correctness and security are covered by other passes, so it should weight its architecture/infra dimensions, environment fit, and house-rules checklist. Its profile lives in `ops/.claude/agents/code-architecture-reviewer.md`.
4. **SonarQube (server state)** — run the bundled helper from the repo root: `bash <this skill's base directory>/sonar.sh [projectKey]`. It resolves the project key from `sonar-project.properties` (falling back to `schnappy-<repo dir>`), reads `SONARQUBE_TOKEN` from the `.env` of the ops checkout it lives in, and prints the quality-gate status and unresolved issues as JSON (capped at 500 issues, the API max — check `paging.total` and say so when it exceeds the page). Filter issues to the scoped files. Do not run a local scanner, and do not query the API with ad-hoc curl — the helper is permission-allowlisted so it runs without prompting. SQ reflects the last CI-analyzed commit: when reviewing unpushed changes, say so and treat line numbers as approximate; a failing quality gate is always worth reporting regardless of scope.
5. **Math (conditional)** — run only when the scoped diff touches mathematical machinery: control loops/servos/PID, state estimation or filters (Kalman etc.), geometry/geodesy/angle arithmetic, coordinate or unit conversions, signal processing/demodulation, coding theory (CRC and friends), probability/statistics, or numerically tuned constants (gains, leads, noise parameters, thresholds). If none of that is in scope, skip it and say so in the report. When it applies, spawn the `math-reviewer` agent (Agent tool) with the scope. Its profile carries the adversarial brief; give it only the scope and anything specific you want attacked.
6. **Physics (conditional)** — run only when the scoped diff touches the physical world: actuator/motor/plant control and its tuning, RF chains (antennas, SDR gain/sampling, link budgets), optics or pointing (fields of view, refraction), sensor/measurement models (ADC bits, quantization noise, sample-and-hold, clock sources), or embedded power/thermal assumptions. If none of that is in scope, skip it and say so in the report. When it applies, spawn the `physics-reviewer` agent (Agent tool) with the scope.
7. **Aviation domain (conditional)** — run only when the scoped diff models aircraft or interprets aviation data: trajectory prediction/tracking of aircraft, ADS-B/Mode-S decoding or field consumption (ground speed/track/heading, baro vs geometric altitude, TC19 subtypes, message cadences), flight-envelope or plausibility constants (speeds, climb/turn rates, maneuver process noise), aircraft classification, ground-observation geometry (angular rates, keyhole, radio horizon), or aerial-vehicle design. If none of that is in scope, skip it and say so in the report. When it applies, spawn the `aviation-domain-reviewer` agent (Agent tool) with the scope.
8. **Naval navigation domain (conditional)** — run only when the scoped diff models vessels or interprets AIS data: AIVDM/AIS decoding or field consumption (SOG/COG/heading, MMSI/MID structure, crew-set nav-status, Class A vs B, position/static sentinels, static-vs-position message cadences), vessel tracking/prediction, vessel-kinematics or plausibility constants (speeds, turn rates, inertia), vessel classification, or sea-target/surface observation geometry (horizon distance, refraction/multipath, the elevation clamp). If none of that is in scope, skip it and say so in the report. When it applies, spawn the `naval-domain-reviewer` agent (Agent tool) with the scope.
9. **Concurrency (conditional)** — run only when the scoped diff touches threads, asyncio, locks, shared mutable state, background loops/tasks, queues, Kafka consumers, WebSocket handlers, or shutdown/cancellation paths. If none of that is in scope, skip it and say so. When it applies, spawn the `concurrency-reviewer` agent (Agent tool) with the scope.
10. **Platform reliability (conditional)** — run only when the scoped diff touches infra/platform/ops manifests, Helm charts, Argo applications, NetworkPolicies, service topology, retries/health checks, HA/failover, or storage layout. If none of that is in scope, skip it and say so. When it applies, spawn the `platform-reliability-reviewer` agent (Agent tool) with the scope.
11. **Web UI (conditional)** — run only when the scoped diff touches front-end presentation: CSS/layout, HTML structure, DOM show/hide toggling, sizing/spacing, responsive or fluid layout, theme, touch targets, or a served-static/vanilla-JS frontend driven by fetch/WebSocket. If none of that is in scope, skip it and say so. When it applies, spawn the `web-ui-reviewer` agent (Agent tool) with the scope. Its findings must be grounded in the rendered DOM, which its profile states.
12. **Test quality (ALWAYS — never skipped, never conditional)** — the user's standing instruction (2026-08-20): this pass runs in EVERY review and before ANYTHING ships. It is not gated on the diff touching tests; a diff with no tests is precisely the case it must report on. Run it whenever the scoped diff changes behaviour at all, and when its commit message or PR body CLAIMS coverage ("tests added", "verified", "regression test"). This is the pass that asks whether the tests are worth anything, and it is the one most often skipped precisely when it is most needed. A diff with no tests is NOT a reason to skip: a change that fixes a bug and adds no test is itself the finding, and so is a change whose tests do not bite. Spawn the `test-quality-reviewer` agent (Agent tool) with the scope, and tell it which reverts you have already run so it can re-run them rather than trust them.

The domain passes (5-11) run together when a diff spans their territories — they check different things (algebra vs air domain vs sea domain vs physical reality vs interleavings vs failure modes vs rendered UI). A diff can be in-scope for BOTH aviation and naval navigation only if it genuinely spans air and sea; a pure-vessel diff runs the naval pass and skips aviation, and vice versa.

When the user asked to review a PR (the built-in `/review` use case), give the PR reference to passes 1 and 3; pass 3 can fetch the diff with git.

If a built-in skill is unavailable in the current session (headless runs may not have the bundled skills), perform that pass inline yourself with the same criteria and note the substitution in the report.

## 3. Merge

- Deduplicate: when two passes flag the same issue, keep the most specific writeup and note the corroboration — corroborated findings are higher-confidence.
- Single report ordered Critical / Warning / Suggestion. Each finding: `file:line`, what's wrong, why it matters here, concrete fix, and which pass found it.
- Conflicting verdicts between passes: investigate yourself and resolve to one verdict; never print both.
- End with a **Verified** section (what was checked and found clean) and a one-line note of which passes ran and which were skipped (with the reason).

## 4. Fix issues (automatic)

After the report, fix the issues it surfaced — both findings on the diff under review and pre-existing problems flagged by any pass: bugs, stale docs, broken CI paths, references to retired services, open SonarQube issues with a mechanical remediation (rule quick-fixes such as unused-variable renames). Apply each fix minimally in the working tree without asking for confirmation, even when it lands in a sibling schnappy repo. Do not commit and do not run tests. Out of bounds — list under **Remaining** instead of fixing: anything needing a product decision, new tests (e.g. a failing coverage gate), schema or API changes, or touching live hosts. Summarize every file changed under the report.

## 5. Simplify (automatic)

When the scope is local pending changes, finish by invoking the built-in `simplify` skill to apply quality cleanups (reuse, dead code, altitude, efficiency — it edits the working tree; it does not hunt bugs), then summarize what it changed under the report. Skip it — with a note saying why — when the user passed `--no-simplify`, when the scope is a PR, pushed commit, or plan doc (no local tree to clean up), or while Critical findings remain unaddressed: fix-worthy bugs come first, and simplifying code that's about to be rewritten is wasted motion.
