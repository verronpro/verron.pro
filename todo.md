# Blog TODO — pending items only

Pruned 2026-12-06: completed audit items (Open Graph, Twitter cards, meta
descriptions, orphan pages, broken links, deploy fix, tag cloud, stale static
pages) are done and documented in git history. Only open work stays here.

## 1. Outdated content — stale posts (Ahrefs notice, Dec 2 crawl)

- 17 posts untouched since the 2026-03-23/24 sweeps (everything from
  `2023-06-01` up to `2026-01-01`, plus `2026-04-05` and `2026-05-03`).
- Cheapest honest refresh: a dated addendum paragraph on the keepers
  (e.g. the v3-overhaul post pointing at 4.0; "3.1 stabilizing" pointing at
  3.9/4.0) — clears `dateModified` when committed and the flag on the next crawl.
- **Awaiting Joseph's pick** — historical monthly-commit posts may be better
  left as history.

## 2. December editorial calendar — drafts awaiting answers

- 11 drafts queued in `_drafts/`, each ending with a "Questions for Joseph"
  section to answer, then delete before publishing.
- **Next slot: Dec 7** — `ember-the-mosaic-rule` (ADR-0091 wedges).
  Calendar: Dec 14 Vermail threading audit · Dec 21 office-stamper
  ServiceLoader post · Dec 28 Ember purchases (ADR-0094).

## 3. ~~Projects page — Play listing link unconfirmed~~ — RESOLVED 2026-12-06

- Confirmed by Joseph: the app is live on Google Play, in open testing (not yet
  production). Link kept, wording on the projects page says so.

## 4. Capability map / evidence classification — DEFERRED

From ChatGPT's review, kept for a later item after the AGENT-CTO validation in
§5. Each capability links to a role, a project, an article and an evidence tier.
Full reasoning in the (gitignored) `AI-Review-Implementation-Plan.md` §4.

- [ ] 4.1 Define the capability taxonomy: software engineering, engineering
  leadership, organisational leadership, technology management, product
  development, independent product development. Keep labels close to the review
  wording so agent queries match.
- [ ] 4.2 Define the evidence vocabulary: `documented`, `self-reported`,
  `interpretation`. Map to Deepseek's `sourceType` / `confidence` /
  `lastVerified` fields.
- [ ] 4.3 For each capability, link to the role where it was exercised using the
  stable ids from `_data/career.yml` (e.g. `totalenergies-2022-craftsmanship-coach`),
  not prose.
- [ ] 4.4 For each capability, link to a demonstrating project or achievement:
  Office-stamper 4.0, Ember, Vermail, the internal TotalEnergies knowledge app.
- [ ] 4.5 For each capability, link to one explaining blog post. Prefer dated
  posts; avoid orphan links. (Also closes plan item 3.3.)
- [ ] 4.6 Define a case-study shape per major achievement: Context, Scope,
  Responsibility, Action, Outcome, Evidence. First two: 200+ engineer coaching,
  EDF China security policy.
- [ ] 4.7 Publish `capabilities.md` and add it to `llms.txt`.
- [ ] 4.8 Add one inbound link per cluster from `about.md` and `/career/`. No
  link dumps.
- [ ] 4.9 Add `knowsAbout` cross-references in `_includes/head/structured-data.html`
  pointing at capability anchors, once those anchors are stable.
- [ ] 4.10 Validate with an agent: "is Joseph suitable for a CTO role in a
  30-person SaaS startup?" Check that cited capabilities resolve to evidence.
- [ ] 4.11 Review privacy labels on capabilities touching CISO and works-council
  facts. Joseph declared all CV content public; re-check before naming third
  parties.
- [ ] 4.12 Add GitHub issue proof points (#775, #805, #799, #808) to the relevant
  capabilities. Frame as adoption/engagement evidence, not praise — they are bug
  reports.

## 5. AI-profiling work — shipped 2026-12-08, validation pending

- Shipped locally: `_data/career.yml` (17 dated roles), `/profile.json` plus
  `career.json`/`resume.json`/`cv.json` aliases, `/career/`, `/career.md`,
  `llms.txt`, enriched JSON-LD, `rel="me"` links, clean-URL stubs for
  `/about/`, `/projects/`, `/archive/`, `/contact/`, and employer names on
  `about.md`.
- [x] 5.1 After deploy, fetched every live URL — all 200; internal docs 404.
  Verified live profile.json (17 roles, lastVerified 2026-12-08), valid
  ProfilePage JSON-LD on /career/ and /about.html, 4 rel=me links.
- [x] 5.2 Ran three independent model families (DeepSeek-V4.1-Flash, Kimi-K3.1-Pro,
  GLM-5.4) as profiling agents against the live site only, starting from
  llms.txt, with no local-file access. All three found the 200+ coaching scope
  labelled "coaching / matrix influence", the elected works-council role, the
  current CISO mandate, the career intent verbatim, and the machine-readable
  profile. All three separated demonstrated employment from open-source
  hobbies. NOTE: ChatGPT, Claude and Gemini were not available from this
  workspace (no API keys or CLIs), so those three named agents were not run.
- [x] 5.3 Gaps the agents still reported, to feed into §4:
  - No line management above 8–10; 200+ is coaching, not authority. Three
    agents flagged this as the main CTO-scale gap.
  - No P&L figure, budget size, hiring authority, or multi-team delivery
    evidence. Section 4 case studies (4.6) should target these.
  - No security certification, named framework or incident outcome behind
    the CISO title.
  - All data is "self-reported" with only about.html/GitHub as evidence;
    no third-party references. Section 4.12 proof points are the start of a fix.
  - Career intent does not name a CTO/executive ambition explicitly.
  - llms.txt compresses 2021–2024 into one line and hides the concurrent
    Social Committee role; the dated /career/ page was more precise. Keep
    llms.txt as an index, not the source of truth.
