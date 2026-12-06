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

## 3. Projects page — Play listing link unconfirmed

- The Ember section links
  `play.google.com/store/apps/details?id=com.emberzi.study` (built from the
  applicationId and the prepared ASO docs).
- **Awaiting Joseph**: confirm the listing is actually published; if not, swap
  the link for `emberzi.com` only.
