---
layout: article
title: "Hygiene Gates and the Baseline Ratchet"
categories: [ craftsmanship ]
tags: [ craftsmanship, quality-gates, refactoring, emberzi, office-stamper ]
author: Joseph
description: >
  Formatting on staged files, why a total warning budget lets debt move house, and how a
  committed per-file baseline turns an old codebase into a one-way improvement.
toc: true
---

This is one of a series on quality gates. The [introduction]({% post_url 2026-12-28-a-gate-for-every-cheap-move %}) explains the general idea; this article covers the cheapest layer, the one that keeps small mistakes out of review and gives old debt a one-way path down.

Formatting and lint are the first gate most repos add, and for good reason. They catch a stray debug line, a raw hex colour where a design token belongs, a missing import. Nobody wants to spend review time on those. The interesting part is what happens when the repo already has debt, which is nearly always.

## Stop sign versus budget

Some rules can be enforced everywhere from day one: type errors, syntax errors, formatting on files you are about to commit. [Prettier](https://prettier.io/docs/en/) on staged files through [lint-staged](https://github.com/lint-staged/lint-staged) is a stop sign with no negotiation. If you have 824 committed files that predate Prettier, you do not add a repo-wide formatter check that stays red forever. You format what you touch and pay the rest down in one mechanical commit when you want to.

Lint warnings are harder, because many of them represent existing debt. Ember's workspaces each end their `lint` script with `--max-warnings <n>` (see the [ESLint CLI docs](https://eslint.org/docs/latest/use/command-line-interface)). That is a total budget for the workspace. It stops the count growing, but it cannot see where the warnings are. Clean one file and another file can add the same number back. Debt moves house and the gate stays green. That is how `no-restricted-syntax` warnings for raw numbers reached 178 in `@ember/ui` and 215 in `@ember/mobile` without anyone deciding to add raw numbers.

## The custom fix: a per-file, per-rule baseline

`scripts/check-lint-baseline.mjs` keeps the granularity where the debt actually lives. It walks the repo looking for directories with an `eslint.config*`, runs `pnpm exec eslint . -f json` inside each workspace, and reduces the report to `file -> rule -> count`. That map is written to `<workspace>/lint-baseline.json`.

On every later run, each count must be less than or equal to the recorded ceiling for that file and that rule. A file with no baseline may not start producing warnings at all, which keeps clean workspaces clean. `--update` rewrites the ceilings, and the output prints how much slack has been paid off and is waiting to be banked. Regenerating after a cleanup locks in the improvement. Raising a number is a decision and belongs in the commit message.

One subtlety in the pre-commit layer is worth copying. In a flat-config monorepo, ESLint config does not cascade, so running the root config on `apps/mobile` silently drops `eslint-config-expo`. `scripts/eslint-staged.mjs` runs ESLint per workspace with that workspace's own config, on staged `.ts` and `.tsx` files only.

## The general pattern: a committed one-way number

The lint baseline is one instance of a pattern that shows up across several gate families: write today's number into a committed JSON file, let it move in one direction only, and make `--update` part of the review. A baseline diff is a small, readable record of a decision. Every line that falls is debt paid; a line that rises needs a reason in the commit.

This is how you adopt strict checks on an old codebase without a heroic refactor. Freeze the current state, refuse new violations, and let ordinary work nudge the number down. Over months the repo converges without one big-bang cleanup that never gets scheduled.

## Tools by stack

In TypeScript monorepos, the combination of Prettier, ESLint, `lint-staged`, husky and Turbo covers staged and pre-push hygiene. Turbo runs lint per workspace in dependency order, so a workspace check sees its own config and its own warnings.

In Maven and Java, formatting is usually a plugin such as Spotless or Formatter Maven Plugin, and static analysis comes from [SonarCloud](https://docs.sonarsource.com/sonarqube-cloud/), [Qodana](https://www.jetbrains.com/help/qodana/) or [CodeQL](https://codeql.github.com/docs/). Office-stamper has no pre-commit hook and no formatter gate. `mvn verify` catches syntax and type errors, and the opinionated checks live in CI and in dedicated contract tests rather than in a local hook. That is a fair trade-off for a library with few contributors, provided the CI checks actually hold.

SonarCloud's new-code period is an interesting relative of the committed baseline. On office-stamper it is set to `previous_version`, so the 4.0 line counted as 28,348 lines of new code with 76 violations, and PR #812 changed only `renovate.json` yet passed while main failed the new-code reliability gate. Instead of baselining per file, Sonar baselines by release boundary. It answers a similar question with different granularity, which is why a dedicated main-branch guard was still needed.

## When to apply it, and when not to

Use staged formatting on any repo with more than one contributor, human or agent. Add a per-file lint baseline once workspace warning totals start hiding where the debt is. Keep the baseline files committed and read their diffs.

Skip lint debt ratchets on a brand-new project: enforce zero warnings from the start, it is cheaper. Skip repo-wide formatting enforcement on an old repo until you have paid the debt down; staged-only formatting plus a `--max-warnings` budget is enough to stop things getting worse. And never enforce a rule that produces frequent false positives. A check people learn to bypass with `--no-verify` makes the whole build less trustworthy.

## The newcomer test for this gate

- Add a raw hex colour to a new file. Does a check fail on the first commit?
- Clean 20 warnings out of one file and add 20 to another. Does the gate still pass? It must not.
- Regenerate the baseline after paying a file down. Is the next change held to the smaller number?
- Bypass the hook once. Does CI catch the same violation?

The machinery supplies the pressure. Paying the debt down is still the author's work.
