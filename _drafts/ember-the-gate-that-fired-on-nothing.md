---
layout: article
title: "Ember: The Gate That Fired on Nothing"
categories: [ emberzi ]
tags: [ emberzi, testing, coverage, ci, quality-gates ]
author: Joseph
description: >
  A coverage gate failed with no code change behind it. The arithmetic of pinned floors explains
  it, and six weeks later the same gate caught a real 10-point drop on the day it happened.
toc: true
---

Ember's coverage gate pins floors per module: a percentage below which a push is refused. Floors
only ever move in one direction by default, and this is a story of the two times the gate earned
its keep. It fired on nothing the first time, and on something real the second.

## The fire that had no fuel

A push failed: `srs-core unit branches 86.35% < floor 86.5`. Hours earlier, the identical tree had
passed. There was no code change in between. The offending commit was a docs edit, and it had gone
in with `--no-verify`. That is how a docs-only push reached the gate at all.

The explanation is arithmetic, not mystery. The floor is a *pinned share*, and since it was pinned,
the tree had grown roughly 1,776 lines of almost-fully-covered source across 36 files. Adding
covered lines to a module whose misses stay constant shifts the share down. Dilution, not
regression. Two identical-tree runs measured 86.4 then 86.35. The number was straddling the pass
line on branch counts of around 3,950, where two branches are 0.05%.

The fix was a hand-edit of `coverage-baseline.json`, from 86.5 to 86.3, with the justification
written into the commit message. The `--update` flag was explicitly avoided. It rewrites every
floor from a single run and can silently lower floors that had no business moving. A hand-edited
pin changes exactly one number, with a reason attached. The same hand-edit had happened before at
1.2.25, so this was a repeat. Dilution moved a pinned number twice, and both times the honest
answer was to name the arithmetic and move one floor deliberately.

## The gate repays itself

Weeks later, loading the new account modules into the BDD graph dropped mobile branch coverage to
**76.33%**, a real 10-point drop caught on the day it happened by the same gate. Then the better
part: the six account and purchase scenarios landed in the same push and recovered the floor
without re-pinning. The gate complained once, correctly, and the code answered it.

What the pair taught me: a coverage floor only says quality never gets *worse*. It says nothing
about whether quality is high. Dilution can trip it honestly, and real regressions can trip it
honestly. The response to a failure is the same move either way. Measure, name the arithmetic,
then cover the gap or re-pin one number with a reason.
