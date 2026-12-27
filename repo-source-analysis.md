# Repository source analysis — blog and career profile

> **Internal working document. Not published.** Listed in `_config.yml` `exclude`.
> Snapshot: 2026-12-10. Owner: Joseph.
> Purpose: one place to decide which GitHub work becomes a post and which becomes profile evidence.
> Refresh after each profile review or when a repository changes role. Do not publish this file.

## 1. Scope and identity

`caring-coder` is the current personal handle, but the work that feeds verron.pro spans three accounts. Limiting the scan to the personal account would miss Office-stamper, AsciiDoc, ImageIO, the Maven skin, Vermail and Ember — nearly all current source material.

| Account | Repos | Notes |
|---|---|---|
| `caring-coder` | 32 total: 15 forks, 3 private (`talon`, `euler`, `disk-store`) | Personal handle. Most original repos date from 2019–2022; recent commits are mostly Renovate bumps. |
| `verronpro` | 9 total: 3 private (`mail`, `office-genie`, `vieilles.photos`) | Flagship projects and the blog itself. |
| `jing-joes` | 4, all private | Ember and the partnership projects. Proprietary. |

Identity facts already settled on 2026-12-08: only live handles go in `sameAs` / `rel=me` (`caring-coder`, `verronpro`, `jing-joes`, LinkedIn `josephverron`). The old `josephverron` GitHub handle returns 404. Source: `ide-46e68e9e-3537-4895-8b8c-594cdf265c7e.md`, `_data/career.yml`.

Evidence vocabulary from `_data/career.yml`: `documented` (public deliverable), `self-reported` (CV), `interpretation`. A repository documents a deliverable; it does **not** document an employer-level claim such as team size or budget.

## 2. Repository inventory, ranked by source value

### Tier A — primary sources

| Repository | State | Blog use | Profile use |
|---|---|---|---|
| `verronpro/office-stamper` | 40★, MIT, active 2026-12-10 | Flagship. 4.0 split, 4.1 notes, weak-pool GC race, provider discovery, API-diff CI | Core. Only repo currently cited as role evidence |
| `verronpro/asciidoc` | 4.2.0-SNAPSHOT, active 2026-12-06 | DOCX round-trips, docx4j-flavor independence, compiler decoupling | Docs-as-code, Java architecture |
| `verronpro/imageio` | Active 2026-12-10 | SVG/EMF/WMF vector formats, metadata-only reads | Niche Java and image expertise |
| `verronpro/maven-skin` | 1.0.16 released 2026-12-10 | Untapped. WCAG AA contrast, 24px targets, Lighthouse audit, consent-gated analytics, IndexNow | Publishing pipeline, accessibility |
| `verronpro/verron.pro` | 90 published posts, 10 drafts | The archive itself | "Online Content Editor" role |
| `verronpro/mail` (private) | Vermail, active | Threading, IMAP, sync posts | Product development — name only, no link |
| `jing-joes/ember` (private) | 1★, release 1.2.40 on 2026-12-10 | Emberzi posts — **authorization required** | Product development — name only, no link |

### Tier B — backfill and teaching material

`caring-coder/presentations` (AsciiDoc slides, NDC 2023 "Artisanal HTTP" workshop), `caring-coder/dojo` (legacy-code refactoring kata), `caring-coder/hyrule-id-generator` (2★, Java 25, mutation testing), `caring-coder/adventofcode`, `caring-coder/sonar-extractor`, `caring-coder/java-evolutions`, `caring-coder/orgnosis` (2★), `verronpro/mapify`, `verronpro/vieilles.photos`.

These substantiate the *nature* of the coaching and independent-development work. Most have no substantive commits since 2025; recent activity is dependency bumps only. Do not describe them as active work.

### Tier C — forks, exclude from authorship claims

15 forks under `caring-coder`: `ts-fsrs`, `react-native-hanzi-writer`, `MeetSpot`, `git-commit-message-ai-prompt`, `gource-action`, `trip-service-kata`, `open-test-reporting`, `http-workshop`, `dep-tree`, `Gource`, `workshop-secure-messenger`, `tessdata`, `GitHubVisualizer`, `codeology`, `code_swarm`. Useful as reading or workshop references, never as evidence of authored work.

### Tier D — limited value

`caring-coder/caring-coder` profile README is less precise than `career.yml` ("teams up to 10" vs documented 8) and uses the old anonymized employer phrasing. Superseded. `caring-coder/notes`, `manga_library`, `graphical-sorter`, `codingame` are old experiments. `jing-joes/demo-repository`, `ember-front`, `emberzi-site` are private support repos.

## 3. Blog source map

### 3.1 Already covered

- Office-stamper 3.x → 4.0: engine split, audited breaking release, SpEL safety, CLI, SVG support, shared headers, brace-balanced placeholders.
- AsciiDoc modernization, diagrams-as-code (three posts), ImageIO unification.
- Emberzi: monorepo, canvas v4, scoping, content split, review queue, grammar cards, Maestro device testing, naming, startup snapshot, study day and share cards, slimming decks.
- Vermail: decisions before code, real-server testing, CJK search, sync engine, conversations from broken chains.
- Management and governance: CISO guides, trust in high-stakes sectors, psychological safety, solo maintainer toolbelt, founding a company, the scam-crisis post.

### 3.2 Fresh, unpublished work (as of 2026-12-10)

| Source | Commit evidence | Proposed angle | Type |
|---|---|---|---|
| `maven-skin` | Releases 1.0.14/15/16 on 2026-12-10: `fix(a11y): raise code and status colours to WCAG AA contrast`, `fix(a11y): give navigation and list links a 24px target`, `feat(ci): audit accessibility with Lighthouse weekly`, `feat(site): gate analytics behind shared consent`, `feat: drive every site-specific value from site.xml` | Four releases in one day to make a documentation skin accessible and privacy-aware. What the audit actually caught, and why consent gating is a design constraint. | How-to or opinion |
| `office-stamper` | `fix(deps): update docx4j17.version to v17.3.8 (#823)`, `fix(docx): preserve all-branch traversal across providers`, `test(docx): canonicalize image relationship ids`; 4.1 release notes | Provider-scoped version pins and the retired 16-leg compatibility matrix: when CI breadth becomes noise, and how to keep two docx4j lines honest. | Monthly Commit |
| `asciidoc` | `feat(docx): round-trip vAlign, textDirection, paperSrc and rtlGutter` (2026-12-06), bump to 4.2.0-SNAPSHOT | Characterization testing for Word properties nobody thinks about until a round trip loses them. Same lineage as the existing WordprocessingML posts. | How-to |
| `verron.pro` superproject | IndexNow rollout, Phase 4–6 plan, submodule pointer bumps | Publishing-pipeline choreography across six submodules: what a "site update" actually means here. | Monthly Commit |
| `jing-joes/ember` | Releases 1.2.38–1.2.40: "assumed rungs and owned-deck wall", "grants reach the content host immediately", "three progress segments, named probes and honest empty states", timezone-independent date suites | Rich material, but proprietary. Hold until explicitly authorized. | Draft only |

### 3.3 Drafts queued on disk

10 drafts exist (not 11 as `todo.md` §2 claims — the audit draft was removed in commit `f7e6350`). Every one ends with a "Questions for Joseph" section that must be answered and deleted before publishing.

> Historical snapshot from 2026-12-13. Joseph answered every question and those sections were removed. On 2026-12-27 the batch was pruned: `ember-the-gate-that-fired-on-nothing.md` was absorbed into the 2026-12-28 gates post, and `office-stamper-when-docs-break-the-build.md` was merged into `office-stamper-a-green-pr-over-a-red-main.md`. Live drafts are in `_drafts/`.

| Draft | Source repo | Blocker |
|---|---|---|
| `ember-a-purchase-belongs-to-the-account.md` | `jing-joes/ember` | Proprietary authorization; Joseph's answers |
| `ember-share-cards-drawn-not-photographed.md` | `jing-joes/ember` | Proprietary authorization; Joseph's answers |
| `ember-texts-you-can-install.md` | `jing-joes/ember` | Proprietary authorization; Joseph's answers |
| `ember-the-gate-that-fired-on-nothing.md` | `jing-joes/ember` | Proprietary authorization; Joseph's answers |
| `office-stamper-the-bug-surefire-couldnt-see.md` | `office-stamper` | Joseph's answers |
| `office-stamper-the-sleep-was-load-bearing.md` | `office-stamper` | Joseph's answers |
| `office-stamper-when-docs-break-the-build.md` | `office-stamper` | Joseph's answers |
| `vermail-the-header-imap-forgot.md` | `verronpro/mail` | Joseph's answers |
| `2026-06-16-the-future-of-office-stamper-v4-vision-and-community.md` | `office-stamper` | June 2026; now overtaken by 4.0/4.1. Rework or retire |
| `2026-06-17-why-i-care-document-generation-as-a-mission.md` | `office-stamper` | June 2026; check still accurate |

### 3.4 Refresh candidates

17 posts older than 2026-04 were flagged by the Ahrefs crawl on 2026-12-02 (`todo.md` §1). Cheapest honest refresh: a dated addendum on keepers, e.g. the v3-overhaul post pointing at 4.0, "3.1 stabilizing" pointing at 3.9/4.0. Historical monthly-commit posts may be better left as history.

## 4. Career profile source map

### 4.1 Current evidence state

`_data/career.yml` is the single source of truth for `/profile.json`, `/career/`, `/career.md` and the three aliases. It has 17 dated roles, `lastVerified: 2026-12-08`, but only **two GitHub evidence links**: the `caring-coder` identity and `verronpro/office-stamper`. `llms.txt` is an index, not the source of truth; it compresses 2021–2024 into one line and hides the concurrent Social Committee role.

### 4.2 Capability → repository → post mapping

This is the raw material for the deferred capability map (`todo.md` §3.1–3.12). Link to stable role ids in `career.yml`, not prose.

| Capability | Repo evidence | Post evidence | Role id |
|---|---|---|---|
| Software architecture | `office-stamper` 4.0 provider split, `asciidoc` flavor-agnostic compiler | `2026-11-30-office-stamper-the-engine-that-stopped-needing-docx4j` | `caring-coder-2023-content-editor` |
| Documentation as code | `asciidoc`, `maven-skin`, `verron.pro` | `2026-06-22-monthly-topic-the-asciidoc-modernization-journey` | `caring-coder-2023-content-editor` |
| CI/CD and DevOps | Workflows across all Tier A repos: release, Sonar gate, Qodana, CodeQL, API diff, Lighthouse | `2026-12-04-office-stamper-shipping-a-breaking-release-you-can-audit` | `caring-coder-2023-content-editor` |
| Java and distributed systems | `office-stamper`, `asciidoc`, `imageio` | `2026-05-17-monthly-topic-expression-safety-patterns-with-spel` | `caring-coder-2023-content-editor` |
| Team mentoring and coaching | `presentations`, `dojo`, `hyrule-id-generator` demonstrate the *method*, not the scale | `2026-11-14-psychological-safety-is-the-managers-job` | `totalenergies-2022-craftsmanship-coach` |
| Independent product development | `ember`, `mail`, `mapify`, `vieilles.photos` (first two private — name only) | `2026-10-12-emberzi-the-startup-snapshot`, `2026-11-02-vermail-the-sync-engine` | `caring-coder-2023-content-editor` |
| Security and risk management | Office-stamper restricted SpEL mode posts; no public repo proves the CISO scope | `2026-06-12-secure-by-default-the-ciso-guide-to-safe-templating` | `edf-china-2024-ciso-it-manager` |
| Adoption / engagement | 40 stars, Maven Central coordinates, issues #775/#799/#805/#808 — engagement evidence, not praise | `about.md` "What users say" | `caring-coder-2023-content-editor` |

### 4.3 Gaps repositories cannot close

From `todo.md` §5, the three-agent CTO validation:

- No line management above 8–10. The 200+ scope is coaching, not authority.
- No P&L figure, budget size, hiring authority or multi-team delivery evidence.
- No security certification, named framework or incident outcome behind the CISO title.
- All data is `self-reported` with only `about.html` / GitHub as evidence; no third-party references.
- Career intent does not name a CTO or executive ambition explicitly. Decide in item 3.1 whether to state it.

Adding more repo links will not fix these. They need Joseph's facts or third-party evidence.

## 5. Issues and decisions

- [ ] **Fix the invisible Vermail post.** `_posts/2026-12-14-deriving-conversations-from-broken-chains.md` uses `date: 2026-12-14 09:00:00` — a zone-less datetime and a date four days in the future. Jekyll 3 skips it; there is no `_site/2026/12/14/`. Change to `YYYY-MM-DD` with a past date (house rule: zone-less datetimes are parsed as UTC and silently drop the page).
- [ ] **Reconcile the stale anonymity policy.** `~/.codebuddy/skills/blog-weekly-update/references/policies.md` still says "never name the employer" and "do not use EDF or TotalEnergies". Joseph confirmed those names public on 2026-12-08 and the live site uses them. Update the skill reference before using the skill again.
- [ ] **Refresh `todo.md` §2.** It claims 11 drafts with Dec 7/14/21/28 slots; there are 10 drafts and those dates have passed.
- [ ] **Answer the "Questions for Joseph" sections** in the 10 drafts, then delete them before publishing.
- [ ] **Decide Ember authorization.** Existing Emberzi posts are published, but the skill policy requires explicit authorization per post. Record a standing decision if that is intended.
- [ ] **Do not link private repos** (`verronpro/mail`, `jing-joes/ember`, `office-genie`, `talon`) as public profile evidence. Name the products only.
- [ ] **Never present a fork as authored work.**
- [ ] **Feed §4.2 into the capability map** (`todo.md` §3.1–3.12) using stable role ids, then publish `capabilities.md` and add it to `llms.txt`.
- [ ] **Fix the CTO-scale gaps** in §4.3 from Joseph's facts; repos cannot supply them.

## 6. Maintenance rules

Refresh the inventory with:

```bash
gh repo list caring-coder --limit 200 --json name,isFork,isPrivate --jq 'length'
gh repo list verronpro --limit 200 --json name --jq 'length'
gh repo list jing-joes --limit 200 --json name --jq 'length'
```

A post must have a problem worth caring about, a struggle, a decision with a rejected alternative, and a transferable lesson. Restating commit subjects is not a post. Ask Joseph for the four things rather than inventing them.

House rules that bite: front matter dates `YYYY-MM-DD` only; folded `description: >-` continuation lines indented; internal links via `{% post_url YYYY-MM-DD-slug %}`; commits GPG-signed and verified with `%G? = G`; build with `bundle exec jekyll build --drafts` using absolute paths and `BUNDLE_GEMFILE`.

When editing `_config.yml`, keep `vendor` and `.bundle` in `exclude`. In Jekyll 3.x a user exclude list replaces the defaults; dropping them breaks Deploy Site on CI.
