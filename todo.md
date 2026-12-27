# Blog TODO — open work and working record

Merged 2026-12-08 from `AI-Review-Implementation-Plan.md` (retired and deleted) into this file.
Sections 1–5 are open work. Sections 6–12 are reference: closed conclusions kept because they
could inform future work.

## 1. Outdated content — stale posts (Ahrefs Site Audit, Dec 23 crawl; closed 2026-12-24)

Dec 23 crawl: 104 internal URLs analyzed, Health Score 97, Errors 4,
Warnings 76, Notices 48 (−2 vs the previous crawl per the email). The Dec 2 crawl had
flagged 17 posts untouched since the 2026-03-23/24 sweeps (everything from
`2023-06-01` up to `2026-01-01`, plus `2026-04-05` and `2026-05-03`); Dec 23
reports 36 pages "Content not refreshed in 12+ months". That uses a broader
12-month cutoff, so the two sets overlap but are not identical.

- [x] 1.1 Fix the 4 "Non-canonical page in sitemap" errors, the only critical
  issue in the Dec 23 crawl. Align each page's canonical with its sitemap URL.
  Start with the four clean-URL stubs (`/about/`, `/projects/`, `/archive/`,
  `/contact/`) added 2026-12-08.
- [x] 1.2 Cheapest honest refresh: a dated addendum paragraph on the keepers
  (e.g. the v3-overhaul post pointing at 4.0; "3.1 stabilizing" pointing at
  3.9/4.0) — clears `dateModified` when committed and the flag on the next crawl.
  **Awaiting Joseph's pick** — historical monthly-commit posts may be better
  left as history.
- [x] 1.3 Check the 7 "Structured data has schema.org validation error" notices,
  likely around the enriched `Person`/`ProfilePage` JSON-LD shipped 2026-12-08.
- [x] 1.4 Optional SEO hygiene from the Dec 23 crawl: 63 titles too long,
  9 meta descriptions too short, 5 too long, 4 missing or empty, 4 orphan
  pages, 1 3XX redirect, 1 missing H1. Closed 2026-12-24: shortened the title suffix,
  rewrote all 14 short/long descriptions plus 4 stub descriptions, added a homepage H1,
  shortened the 23 remaining long post titles to 70 chars or less, and added dated 4.0
  addenda to the four remaining version-superseded keepers. Zero title, description or
  H1 findings left.

## 2. Editorial calendar — reviewed 2026-12-24

- 15 drafts in `_drafts/`, including six gate-type deep dives (`gate-*.md`: duplication,
  complexity/size, coverage/mutation, hygiene/baselines, boundaries/contracts, branch/release).
  They replace the stack-organised companion draft, which was retired. All "Questions for Joseph"
  sections were answered on 2026-12-13 and removed. See root `TODO.md` for the decision record.
- Published: Dec 7 mosaic post; Dec 14 Vermail threading post; Dec 21 office-stamper Surefire
  post (`6df4f82`). Dec 28 gates post (`a-gate-for-every-cheap-move.md`) is prepared in `_posts/`,
  uncommitted.
- Calendar: Dec 28 gates post · next, the `gate-*` series (one article per gate type), Ember
  republish and confirmed state, installable texts, share cards, office-stamper governance and
  GC-sleep · purchase ADR, Maven Central rehearsal and Vermail header in the pool.

## 3. Capability map / evidence classification — DEFERRED

From ChatGPT's review, kept for a later item now that the CTO validation (§5) is done.
Each capability links to a role, a project, an article and an evidence tier.
Background and rationale in §8 and §10.

- [ ] 3.1 Define the capability taxonomy: software engineering, engineering
  leadership, organisational leadership, technology management, product
  development, independent product development. Keep labels close to the review
  wording so agent queries match.
- [ ] 3.2 Define the evidence vocabulary: `documented`, `self-reported`,
  `interpretation`. Map to Deepseek's `sourceType` / `confidence` /
  `lastVerified` fields.
- [ ] 3.3 For each capability, link to the role where it was exercised using the
  stable ids from `_data/career.yml` (e.g. `totalenergies-2022-craftsmanship-coach`),
  not prose.
- [ ] 3.4 For each capability, link to a demonstrating project or achievement:
  Office-stamper 4.0, Ember, Vermail, the internal TotalEnergies knowledge app.
- [ ] 3.5 For each capability, link to one explaining blog post. Prefer dated
  posts; avoid orphan links. This closes the earlier "post-level skill links"
  item from the phased plan.
- [ ] 3.6 Define a case-study shape per major achievement: Context, Scope,
  Responsibility, Action, Outcome, Evidence. First two: 200+ engineer coaching,
  EDF China security policy.
- [ ] 3.7 Publish `capabilities.md` and add it to `llms.txt`.
- [ ] 3.8 Add one inbound link per cluster from `about.md` and `/career/`. No
  link dumps.
- [ ] 3.9 Add `knowsAbout` cross-references in `_includes/head/structured-data.html`
  pointing at capability anchors, once those anchors are stable.
- [ ] 3.10 Validate with an agent: "is Joseph suitable for a CTO role in a
  30-person SaaS startup?" Check that cited capabilities resolve to evidence.
- [ ] 3.11 Review privacy labels on capabilities touching CISO and works-council
  facts. Joseph declared all CV content public; re-check before naming third
  parties.
- [ ] 3.12 Add GitHub issue proof points (#775, #805, #799, #808) to the relevant
  capabilities. Frame as adoption/engagement evidence, not praise — they are bug
  reports.

## 4. Deferred profile endpoints

- [ ] 4.1 `skills.json` / `projects.json` — not built. `profile.json` already
  carries `knowsAbout` and project evidence links. Revisit only if an agent
  asks for a separate taxonomy or a dedicated projects feed.
- Post-level structured metadata and skill links are folded into capability-map
  items 3.5 and 3.9. No separate work item.

## 5. Validation gaps that feed the capability map

Findings from the three-agent CTO validation (§6). Each one points at a capability-map item.

- No line management above 8–10; the 200+ scope is coaching, not authority.
  All three agents flagged this as the main CTO-scale gap → item 3.6.
- No P&L figure, budget size, hiring authority or multi-team delivery evidence
  → item 3.6.
- No security certification, named framework or incident outcome behind the
  CISO title → item 3.6.
- All data is "self-reported" with only `about.html`/GitHub as evidence; no
  third-party references → item 3.12.
- Career intent does not name a CTO/executive ambition explicitly → decide in
  item 3.1 whether to state it.
- `llms.txt` compresses 2021–2024 into one line and hides the concurrent Social
  Committee role; the dated `/career/` page is more precise. Keep `llms.txt` as
  an index, not the source of truth.

## 6. Shipped 2026-12-08 — AI-profiling work

`_data/career.yml` (17 dated roles) is the single source of truth. Generated from it:
`/profile.json` plus `career.json`, `resume.json`, `cv.json` aliases, `/career/`,
`/career.md`, `llms.txt`, enriched JSON-LD, `rel="me"` links, clean-URL stubs for
`/about/`, `/projects/`, `/archive/`, `/contact/`, and employer names on `about.md`.

Committed and pushed as `e679c2c` and `3294dee`, both GPG-signed (`%G?=G`). Pages deploy
`47980288013` succeeded.

- [x] 6.1 After deploy, fetched every live URL — all 200; internal docs 404.
  Verified live `profile.json` (17 roles, `lastVerified: 2026-12-08`), valid
  `ProfilePage` JSON-LD on `/career/` and `/about.html`, 4 `rel=me` links.
- [x] 6.2 Ran three independent model families (DeepSeek-V4.1-Flash, Kimi-K3.1-Pro,
  GLM-5.4) as profiling agents against the live site only, starting from
  `llms.txt`, with no local-file access. All three found the 200+ coaching scope
  labelled "coaching / matrix influence", the elected works-council role, the
  current CISO mandate, the career intent verbatim, and the machine-readable
  profile. All three separated demonstrated employment from open-source hobbies.
  ChatGPT, Claude and Gemini were not available from this workspace (no API keys
  or CLIs), so those three named agents were not run. Gaps in §5.

## 7. Decisions taken 2026-12-08

Durable answers from Joseph. Do not re-litigate without a new instruction.

1. **Employer names: public.** Name TotalEnergies, EDF China, BNP Paribas, Enedis,
   Softeam and all earlier employers openly.
2. **CV facts: public.** `AI Reviews/CV/` contains `CV_Joseph_Verron.docx`,
   `CV_Joseph_Verron.pdf`, `CV_Joseph_Verron_DSI.docx` and `Profile.pdf`. The richer
   LinkedIn-style `Profile.pdf` supplies dated roles; the shorter French CVs supply
   scope numbers (team of 8 at EDF, 200+ engineers at TotalEnergies, 10-person team
   at BNP Paribas).
3. **TotalEnergies, Paris was the previous job, before moving to China.** Current role
   is EDF China, Beijing / Chaoyang District, from February 2024. The old "Energy
   Sector, China" wording was correct for the current role; the contradiction was a
   stale CV, not a page error.
4. **GitHub identity:** `caring-coder` is current; `josephverron` was the old handle
   and now returns HTTP 404. Also `verronpro` (organisation) and `jing-joes`
   (partnership organisation), both live. Only live handles go into `sameAs`.
   LinkedIn stays `josephverron`.
5. **`/profile.json` is the canonical endpoint;** `career.json`, `resume.json` and
   `cv.json` are aliases generated from the same source of truth.
6. **Testimonials:** use GitHub issues raised by external people as proof points for
   now. Issue #775 contains "First of all, thank you very much for maintaining this
   project <3"; #805 documents a 95-document regression harness; #799 and #808 show
   adoption evaluations. The two existing anonymous quotes on `about.md` map to
   TotalEnergies and EDF China. Joseph will gather more personal-career feedback
   separately.
7. **Career intent (Joseph's own words, typo-corrected only):** "Improving the life
   of people by leveraging technology in a sustainable and quality oriented way.
   I'm looking for positions where my sense of responsibility and care, as well as
   system design and creative problem solving, can be appreciated and used to their
   best effects. I'm okay to move around the world for that, as long as I can keep
   caring for my family at the same time."
8. **`AI Reviews/` was discarded afterwards by Joseph.** It and the retired plan file
   were excluded from Jekyll and gitignored until then.
9. **Capability map / evidence classification deferred** to a later item, tracked as
   the 12 items in §3.

## 8. Background — the four AI reviews

Sources read in full: `AI Reviews/Verron.pro ChatGPT review.pdf` (17 pages),
`AI Reviews/Verron.pro Deepseek Review.pdf` (6 pages),
`AI Reviews/verron.pro doubao review.docx`, `AI Reviews/Verron.pro Kimi review.docx`.

All four converge on five asks:

1. A canonical machine-readable profile — one authoritative URL for identity, career and scope.
2. Structured data — schema.org `Person` / `ProfilePage` JSON-LD with role history.
3. A machine-readable CV endpoint — names varied: `career.json`, `profile.json`,
   `resume.json`, `cv.json`.
4. `llms.txt` — a short curated index for retrieval agents.
5. Facts an agent cannot infer — dates, employer, team size, line-management vs
   coaching vs advisory, budget/hiring authority, provenance and freshness.

They differ mainly in scope:

| Review | Character | Distinctive ask |
| --- | --- | --- |
| ChatGPT | Most elaborate | `/career/` with 6 sections, evidence classification, capability map, `/career.md` |
| Deepseek | Heaviest technically | JSON Resume base + `/cv.md`, `/cv.pdf`, `/experience/*.json`, `/skills.json`, `/projects.json`, `/changelog.json`, CORS, privacy tiers |
| doubao | Evidence-based | Reverse-engineered from a real failed retrieval; 5 tiers; explicit "what I do / what I am looking for" page |
| Kimi | Leanest, pragmatic | JSON-LD + `resume.json` + `llms.txt` + `rel="me"`; optional MCP server |

## 9. Ground truth — review claims that were already false

Several review claims were out of date when checked on 2026-12-08. Do not re-implement them.

| Review claim | Actual state |
| --- | --- |
| "No semantic markup / JSON-LD" | `_includes/head/structured-data.html` already emitted `WebSite` + `Person` on non-post pages and `BlogPosting` on posts. It was enriched, not added from scratch. |
| "No sitemap.xml" | `jekyll-sitemap` was configured; `_site/sitemap.xml` existed (101 URLs) and returned HTTP 200. |
| "No robots.txt" | `jekyll-sitemap` generated `_site/robots.txt` with a Sitemap line. |
| "No feed" | `jekyll-feed` was configured; `_site/feed.xml` existed. |
| "No canonical URL" | `_layouts/default.html` emitted `<link rel="canonical" ...>` on every page. |
| "About/Projects unreachable" | They were reachable at `/about.html` and `/projects.html`. Agents guessing `/about/` got a 404 — a redirect gap, not a missing page. Clean-URL stubs were added. |
| "Archive post links 404" | `_layouts/archive.html` emits `{{ post.url }}` matching sitemap URLs. Not reproduced. |
| "Employer CISO details buried" | `about.md` said "IT Manager & CISO — Energy Sector, China" and did not name employers. That was a disclosure decision, not a technical defect. Joseph later chose to publish the names (§7). |

Two real gaps were confirmed and closed: `/about/` returned 404, and no `llms.txt` existed.
`AI Reviews/` was untracked and would have been published by the next build; it was excluded,
gitignored and later discarded.

## 10. Deliberately not done — rationale for revisiting

Closed items whose conclusion could become future work if circumstances change.

- **MCP server / JSON API (Kimi)** — interesting and on-brand, but a static GitHub Pages
  site cannot host a live API. Revisit only with a separate service.
- **`/cv.pdf` (Deepseek)** — needs a generation step and a place in CI. The existing
  CV files already serve this role when linked.
- **CORS headers and rate limits on JSON endpoints (Deepseek)** — not controllable on
  GitHub Pages without extra infrastructure.
- **Global `permalink: pretty`** — would change all 101 post URLs and break inbound
  links. Targeted redirect stubs were used instead.
- **A second sitemap plugin** — `jekyll-sitemap` already does the job.
- **Rewriting `about.md` from scratch** — it was already in Joseph's voice and carried
  proof points. It was extended, not replaced.
- **Overriding `robots.txt`** — no change needed. `jekyll-sitemap` emits an open policy
  with a Sitemap line; GPTBot, ClaudeBot and PerplexityBot are not blocked. Revisit only
  if a crawler needs an explicit rule.
- **Adding `profile.json` and `llms.txt` to `sitemap.xml`** — `jekyll-sitemap` indexes
  HTML pages only. `llms.txt` links to both, which is the discovery path the reviews
  asked for. Revisit if a dedicated sitemap entry proves necessary.

## 11. House rules

- `_config.yml` `exclude`: any edit **must keep `vendor` and `.bundle`**. In Jekyll 3.x a
  user exclude list replaces the defaults; dropping those two broke Deploy Site on
  2026-12-03.
- Front matter dates: use `YYYY-MM-DD` only. A zone-less datetime is parsed as UTC by
  YAML 1.1 and makes Jekyll 3 silently skip the page.
- Folded `description: >-` blocks: every continuation line must be indented, or Jekyll
  drops the page.
- SVG figures (if any): plain `fill`/`stroke` presentation attributes, dark theme via
  `prefers-color-scheme` inside `<style>`. No CSS variables in fills.
- Voice for any new prose (`AGENTS.md` §"The voice (human-first, de-AI)"): no em-dash
  asides, no "Not X. It is Y.", no tidy triads, one clincher at most, contractions,
  Joseph's idiolect ("globally", "a punctual need").
- Commits are GPG-signed. If signing fails, stop and ask Joseph to warm the key; never
  bypass.
- Build verification: use absolute paths and `BUNDLE_GEMFILE` because the Bash tool
  resets cwd to the superproject between calls.

## 12. File map — profile work

New files: `_data/career.yml`, `_includes/head/person-jsonld.liquid`,
`_includes/profile-json.liquid`, `_includes/career-markdown.liquid`,
`career/index.md`, `career-md.txt`, `llms.txt`, `profile.json`, `career.json`,
`resume.json`, `cv.json`, `about/index.html`, `projects/index.html`,
`archive/index.html`, `contact/index.html`.

Edited files: `_config.yml` (two exclusions, now retired with the plan file),
`_includes/head/structured-data.html`, `_includes/head/social.html`, `about.md`.

Verification performed: full build clean; all four JSON endpoints parse with 17 roles
and `lastVerified: 2026-12-08`; every JSON-LD block parses with 17 `hasOccupation`
entries; four live `rel="me"` links; `/career.md` is raw Markdown; private docs absent
from `_site`; only live GitHub handles in `sameAs` and `rel="me"`.

## 13. Long-tail keyword map & on-page refresh (2026-12-27)

Hypotheses derived from existing content and search intent, not from Ahrefs keyword
data (Domain-mode audit still blocked on Joseph). Validate impressions and position in
Google Search Console before expanding. All `<title>` values stay at or below 70
characters including the ` · Joseph Verron` suffix added by `_layouts/default.html`.

| # | Long-tail query | Intent | Primary post (slug) | Status |
|---|---|---|---|---|
| K1 | compliant AI document generation enterprise Java | CISO / architect evaluating AI output | `2026-06-03-beyond-the-prompt-securing-enterprise-document-automation` | Refreshed title, description, H2s, 3 internal links |
| K2 | secure document automation safe templating SpEL | Security review of template engines | `2026-06-12-secure-by-default-the-ciso-guide-to-safe-templating` | Refreshed title, description, H2s, 3 internal links |
| K3 | prevent SpEL injection in document templates | Implementation / hardening | `2026-05-17-monthly-topic-expression-safety-patterns-with-spel` | Existing title and checklist match; linked from K1, K2, K4 |
| K4 | debug Java DOCX templates CLI dry run | Troubleshooting a failing template | `2026-06-15-how-to-diagnosing-docx-templates-with-the-new-cli-tooling` | Refreshed title, description, H2, 3 internal links |
| K5 | Java DOCX library without docx4j | Dependency / architecture choice | `2026-11-30-office-stamper-the-engine-that-stopped-needing-docx4j` | Refreshed title, description, H2, 3 internal links |
| K6 | office-stamper 4.0 migration guide API diff | Upgrade from 3.x to 4.0 | `2026-12-04-office-stamper-shipping-a-breaking-release-you-can-audit` | Refreshed title, description, H2, 3 internal links |
| K7 | Java generate Word document from Excel data | Task-focused integration | `2025-03-01-monthly-commit-excel-as-data-source` | Existing title and description match; deep link from K4 cluster |
| K8 | Java Word template library preserving styles | Replacement evaluation | `2024-03-01-monthly-topic-testing-wordprocessingml-characterization-tests` | Indirect coverage only |
| K9 | Apache POI alternative for Word templates | Replacement evaluation | **Content gap** — no post mentions Apache POI | Do not retitle an existing post to claim a comparison it does not make; write a dedicated, code-backed comparison post |
| K10 | office-stamper ServiceLoader classpath vs module path | Debugging provider discovery | `2026-12-21-office-stamper-the-bug-surefire-couldnt-see` | Existing title matches; linked from K4 |

Lab Core Web Vitals baseline (Chrome headless, mobile 390×844 at 4× CPU throttle and
desktop 1440×900, 1.5 s settle; PageSpeed Insights API returned HTTP 504 from this
network, so no CrUX field data yet):

| URL | Mobile LCP | CLS | TBT | Desktop LCP |
|---|---|---|---|---|
| `https://verron.pro/` | 1.91 s | 0 | 15 ms | 3.65 s (proxy jitter; 1.73 s on second run) |
| `/security/2026/06/03/beyond-the-prompt-…html` | 0.70 s | 0 | 0 ms | 0.70 s |
| `/office-stamper/2026/11/30/office-stamper-the-engine-…html` | 1.23 s | 0.0004 | 69 ms | 1.89 s |
| `https://office-stamper.verron.pro/` | 1.98 s | 0.0126 | 8 ms | 1.74 s |

All within Core Web Vitals "good" thresholds (LCP ≤ 2.5 s, CLS ≤ 0.1, TBT ≤ 200 ms).
`office-stamper.verron.pro` reached `load` in ~22 s wall time from this network, worth
re-checking from a clean connection before calling it a site regression.
