---
layout: article
title: "Coverage and Mutation Gates"
categories: [ craftsmanship ]
tags: [ craftsmanship, quality-gates, testing, refactoring, emberzi, office-stamper ]
author: Joseph
description: >
  Why a single coverage percentage is a bad gate, how reach stops suite deletion from looking
  like improvement, and why mutation testing asks the sharper question.
toc: true
---

This is one of a series on quality gates. The [introduction]({% post_url 2026-12-28-a-gate-for-every-cheap-move %}) gives the general idea; this article covers the family of gates that ask whether the tests are worth anything.

Coverage is the most misused number in software engineering. A percentage does not measure correctness. Used as a target, it rewards shallow assertions and tests that touch lines without checking them. Used as a **ratchet**, it has one honest property: under a fixed measurement pipeline, a falling number means something stopped being executed. That is enough to make it useful.

There is a second trap. Delete a test suite and the remaining tests still pass. They can even cover 100% of the lines they touch, because the lines only that suite reached are no longer in the report. A coverage gate without a way to notice disappeared tests can reward deleting them.

## Three metrics, one floor per area

Ember's `scripts/check-coverage.mjs` records a floor per suite and per area for three metrics:

- `lines`: share of lines executed.
- `branches`: share of branches taken, which catches the untested `else`.
- `reach`: share of the area's source files the suite loads at all.

`reach` exists solely to make suite deletion fail. If a suite stops running, the files it alone loaded leave the report and `reach` falls. Floors are stored in a committed `coverage-baseline.json` and may only rise. That is the ratchet.

The newer detailed post on [mutation testing]({% post_url 2025-06-01-monthly-topic-mutation-testing-the-truth-beyond-coverage %}) explains the next step up: coverage tells you a line ran, mutation testing tells you whether a test would notice if the line changed.

## The custom machinery

Jest's built-in `--coverage` option (documented in the [Jest CLI reference](https://jestjs.io/docs/cli)) instruments only what sits under its `rootDir`. In Ember that is `apps/mobile`, so a full run reported 40 files and none from `packages/`, where nearly all the logic lives. `collectCoverageFrom` cannot escape `rootDir` with `../../packages/**`, and `forceCoverageMatch` is not a command-line option in Jest 29.

So both test layers are measured the same way instead. `scripts/check-coverage.mjs` runs the Jest unit suite and the headless [Cucumber](https://cucumber.io/docs/) behaviour suite under `NODE_V8_COVERAGE`, then calls [c8](https://github.com/bcoe/c8) with `report --allowExternal` to turn V8 block coverage into an Istanbul summary. V8 instruments whatever a process loads, wherever it lives, and the environment reaches Jest workers and the Cucumber process alike. The Jest phase runs with `--runInBand` because force-exited parallel workers roughly one run in three never flushed their coverage file, making identical trees disagree by several points.

Floors are truncated to one decimal and compared with `FLOOR_TOLERANCE = 0.1`. Two runs on an unchanged tree were seen to disagree by about 0.02 points, one or two branch counts out of roughly 1,800. A tenth of a point absorbs that jitter while still making a single lost branch fail; the old integer floors quietly allowed losing 0.9 points per metric. A red suite fails the gate because lines after a failing test never ran. `--allow-red` measures anyway while a suite is being fixed, on the safe principle that a floor taken from a partial run is lower than the truth.

Absolute percentages are pessimistic, roughly 10% above source line counts because transpiled output carries no source map. Movement is exact, and movement is what a ratchet needs.

That precision mattered when adding 1,776 almost fully covered lines across 36 files to `srs-core` moved branch coverage to 86.35% against a floor of 86.5%, with no code regression. Two runs on the identical tree measured 86.4 then 86.35: out of nearly 3,950 branches, two branches are 0.05%. Running `--update` would have rewritten every floor from one run, so the fix was a hand-edit of `coverage-baseline.json` from 86.5 to 86.3 with the arithmetic in the commit message. Six weeks later the same gate caught a real fall: loading the new account modules into the BDD graph took mobile branch coverage to 76.33%, and six account and purchase scenarios recovered the floor without re-pinning anything.

## Tools by stack

For JavaScript and TypeScript, `c8` on top of V8 coverage works across Jest and Cucumber and across workspace boundaries. Jest's own coverage provider is simpler but tied to `rootDir`, and Istanbul instrumentation needs build hooks that are easy to get wrong in a monorepo.

For Java, [JaCoCo](https://www.jacoco.org/jacoco/trunk/doc/) is the standard agent-based coverage tool. Office-stamper pins JaCoCo 0.8.16 in its root POM and produces coverage data as part of `mvn verify`, but enforces no floor. [SonarCloud](https://docs.sonarsource.com/sonarqube-cloud/) adds coverage to its quality gate on new code, which is a different kind of ratchet: instead of a committed file, it compares against the previous released version. Both are legitimate, and neither replaces a suite-level `reach` check.

For mutation testing, [Pitest](https://pitest.org/) is the Java reference. Office-stamper has a `mut` profile in both `engine/pom.xml` and `utils/pom.xml`, running `mutationCoverage` at `verify` with `+auto_threads`, `pitest-junit5-plugin` and `--add-opens java.base/java.lang=ALL-UNNAMED` for JPMS. It is opt-in with `mvn verify -Pmut`, not enforced by CI. In the JavaScript world there are mutation runners such as Stryker, but Ember has none wired in yet.

## Mutation testing as a ratchet, not a target

Mutation testing seeds small faults into the code, such as changing `>` to `>=`, then checks whether a test fails. A fault that fails a test is killed. A fault the suite absorbs has survived and points at a gap in the assertions, not necessarily at missing lines.

A global 90% mutation score is a poor first goal. It is slow, easy to game with shallow rendering tests, and treats glue code the same as core logic. The shape that fits the rest of this gate family is a per-file ceiling of survived mutants on changed classes, starting as a readout and tightening only once the signal is trustworthy. Pitest's opt-in profile is already the right starting point for office-stamper: run it when touching `engine` or `utils`, look at the survivors, and decide later whether to make it a gate.

## When to apply it, and when not to

Apply coverage floors when the suites run reliably and the transform pipeline produces repeatable numbers. Keep floors per area and per suite, not one global number, so a genuinely new area does not force a re-pin of everything. Add `reach` if you can; without it, deleting tests can look like an improvement.

Skip enforcement while a suite is red or flaky. A floor taken from a broken run is fiction, and a gate that fails for unrelated reasons gets ignored. Use a readout first, stabilise the runner, then ratchet. Skip mutation testing entirely for generated adapters, thin glue code and slow end-to-end setups until the core domain is covered well enough for survivors to mean something.

## The newcomer test for this gate

- Delete one test suite. Do the coverage numbers improve? They must not.
- Leave one test failing. Does the coverage gate fail too? It must.
- Flip one `>` to `>=` in core code. Does any test complain?
- Add 1,000 almost fully covered lines. Does a percentage drop trip the floor without a code regression, and can you explain the arithmetic before changing it?

The machinery supplies the pressure. Writing assertions that would notice a broken line is still the author's work.
