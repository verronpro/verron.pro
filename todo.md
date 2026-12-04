# Blog TODO — from Ahrefs Site Audit reports (Nov 25 + Dec 2, 2026 crawl)

Latest crawl: 96 internal URLs · Health Score 98 · Errors 2 · Warnings 77 · Notices 95.
Dashboard (full per-URL lists): <https://app.ahrefs.com/site-audit/9763240/issues>

## 1. Add Open Graph tags — 94 URLs flagged (notice) — DONE 2026-12-03

- [x] Created `_includes/head/social.html`:
  `og:type` (`article` for post/article layouts, `website` elsewhere), `og:title`,
  `og:description`, `og:url` (canonical), `og:site_name`,
  `og:image` (`page.image` front matter if set, else site default),
  `article:published_time` on posts.
- [x] Included in `_layouts/default.html` `<head>` (after canonical, before favicon/structured data).
- [x] Generated `assets/images/og-default.png` (1200×630, solarized palette + concentric-circle
  motif matching the logo). Posts can override with `image:` front matter.

## 2. Add X (Twitter) card tags — 94 URLs flagged (notice) — DONE 2026-12-03

- [x] Same `_includes/head/social.html`:
  `twitter:card` = `summary_large_image` (default image always exists),
  `twitter:title`, `twitter:description`, `twitter:image`,
  `twitter:site`/`twitter:creator` = `@j_verron` (from `_data/authors.yml`).

## 3. Trim long meta descriptions — 27 URLs flagged (warning) — DONE 2026-12-03

- [x] Dashboard not opened; measured instead from the built site (`_site`), threshold >160 chars.
      Found 32 pages: 10 were falling back to the 273-char `site.description`, 22 had own
      over-long front matter.
- [x] `site.description` in `_config.yml` shortened to 146 chars — fixes all 10 fallback pages.
- [x] All 22 page/post `description:` front matters rewritten to 137–153 chars
      (about.md + 21 posts; see commit for the list). Rebuild verified: zero pages >160.

## 4. Outdated content — 36 URLs (new notice, Dec 2 crawl) — PARTLY DONE

- [x] `jekyll-last-modified-at` 1.3.2 is ALREADY in Gemfile + Gemfile.lock + `_config.yml`
      (todo note was stale). `dateModified` in `structured-data.html` therefore tracks the
      last git commit that touched each file — committing the #3 description edits will
      refresh `dateModified` for those 22 pages automatically.
- [ ] The remaining flagged URLs are genuinely stale posts (not touched recently). Refresh
      content of the ones worth keeping; the flag clears on a later crawl once they're
      committed again. (Editorial work, not template work.)

## 5. Identify and fix the 2 errors — FIXED 2026-12-03 (orphan pages in sitemap)

- [x] The 2 errors were `/AGENTS.html` and `/action-plan.html` (Joseph pulled them from the
      dashboard): pages in the sitemap with ZERO internal links of any kind → Ahrefs
      "orphan pages in site map" error. They were internal repo docs that Jekyll was
      publishing as public pages, along with `backfill-plan-2026.html` and `todo.html`
      (the latter leaked the audit notes incl. the password-reset warning — good riddance).
- [x] Added an `exclude:` block to `_config.yml` (AGENTS.md, todo.md, action-plan.md,
      backfill-plan-2026.md, plus README.adoc/pom.xml/renovate.json static junk). Rebuild
      verified: files gone from `_site` and from `sitemap.xml`; sitemap now has only real
      content pages.
- [ ] After deploy, the four old URLs will 404 for a while — Ahrefs will stop flagging them
      once they fall out of the sitemap; the 404s have no inlinks, so they're harmless.
- [x] Bonus finding while probing: genuinely broken OUTGOING external links (404, verified
      Dec 3 — **FIXED 2026-12-04**): fosstodon.org/@caringcoder (footer Mastodon link removed),
      amazon.com TDD ebook (→ Goodreads), nelly-sattari.atlassian.net wiki page (no archive —
      link dropped, name kept), github.com/verronpro/vieilles.photos (entry removed),
      github.com/verronpro/office-stamper/stargazers (about.md badge → repo root; the repo is
      alive but its /stargazers tab 404s), github.com/verronpro/office-stamper/commit/5241817
      (pre-history commit — hash kept as plain text, link dropped),
      github.com/josephverron/{talon,euler,disk-store} (entries removed — the other
      josephverron/* repos still resolve via redirect), github.com/derhuerst/ascii2svg (no
      archive — entry removed), geek-and-poke.com (→ web.archive.org snapshot 2025-05-11).
      Verified by rebuild: zero dead patterns in the built HTML.

## 6. Housekeeping

- [x] Rebuilt locally (`bundle exec jekyll build`) — clean, all checks above verified on output.
- [ ] Commit + push from Joseph's terminal (sandbox can't use the SSH key); GitHub Actions
      (`jekyll.yml`) deploys. Next scheduled crawl should drop Warnings ~27 and Notices ~190+.
- [ ] Security note from the mailbox: an Ahrefs **password reset request** arrived
      Dec 3 (`support@ahrefs.com`). If you didn't request it, someone probed your
      account — check Ahrefs login activity and rotate the password if unsure.
