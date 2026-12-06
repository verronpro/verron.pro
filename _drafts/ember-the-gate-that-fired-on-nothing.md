---
layout: article
title: "Ember: The Gate That Fired on Nothing"
categories: [ emberzi ]
tags: [ emberzi, testing, coverage, ci, quality-gates ]
author: Joseph
description: >
  A coverage gate failed with no code change behind it. The arithmetic of pinned floors explains
  it — and six weeks later the same gate caught a real 10-point drop on the day it happened.
toc: true
---

Ember's coverage gate pins floors per module: a percentage below which a push is refused. Floors
only ever move in one direction by default, and this is a story of the two times the gate earned
its keep — once by firing on nothing, once by firing on something real.

## The fire that had no fuel

A push failed: `srs-core unit branches 86.35% < floor 86.5`. Hours earlier, the identical tree had
passed. No code change in between — the offending commit was a docs edit.

The explanation is arithmetic, not mystery. The floor is a *pinned share*, and since it was pinned,
the tree had grown roughly 1,776 lines of almost-fully-covered source across 36 files. Adding
covered lines to a module whose misses stay constant shifts the share down — dilution, not
regression. Two identical-tree runs measured 86.4 then 86.35: the number was straddling the pass
line on branch counts of ~3,950, where two branches are 0.05%.

The fix was a hand-edit of `coverage-baseline.json` — 86.5 → 86.3 — with the justification written
into the commit message. Explicitly *not* `--update`, which rewrites every floor from a single
run and can silently lower floors that had no business moving. A hand-edited pin changes exactly
one number, with a reason attached.

## The gate repays itself

Weeks later, loading the new account modules into the BDD graph dropped mobile branch coverage to
**76.33%** — a real 10-point drop, caught on the day it happened, by the same gate. And then the
better part: the six account/purchase scenarios landed in the same push recovered the floor
*without re-pinning*. The gate complained once, correctly, and the code answered it.

The lesson I keep from the pair: a coverage floor is not a claim that quality is high; it is a
ratchet that says quality never gets *worse*. Dilution can trip it honestly, real regressions can
trip it honestly — and the response to a failure is always the same move: measure, name the
arithmetic, and either cover the gap or re-pin one number with a reason.

## Questions for Joseph (delete before publishing)

1. Alternate Ember post; evergreen, no calendar pressure. Keep in the pool?
2. The failed push included a docs-only commit pushed with `--no-verify` (recorded in the plan
   doc). Include that confession or omit it?
3. Should the earlier, similar re-pin (1.2.25's 86.5→86.3) be folded in as a repeat occurrence,
   or is one incident enough for one post?
4. Do you want the per-file audit technique (split summary path on 'srs-core', keep leading
   slash) included as a practical tip, or does it make the post too tool-specific?
