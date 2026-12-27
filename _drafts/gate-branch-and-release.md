---
layout: article
title: "Branch and Release Gates"
categories: [ craftsmanship ]
tags: [ craftsmanship, quality-gates, ci, refactoring, office-stamper, emberzi ]
author: Joseph
description: >
  Why a green pull request can sit over a broken main, how to guard the branch that ships, and
  why main-only jobs should be reproducible from a pull request.
toc: true
---

This is one of a series on quality gates. The [introduction]({% post_url 2026-12-28-a-gate-for-every-cheap-move %}) explains the general idea; this article covers the gates that protect the branch and the release rather than the code inside a single change.

Most CI checks analyse a pull request against the current main. That is the right place to catch a bad diff, and it leaves two blind spots. A pull request that changes one config file never runs the broken code sitting on main, so it can be green while the branch it will merge into is red. And any job wired only to run after a merge checks a different tree from the one the pull request validated.

Both blind spots are easy to fix once you see them. Neither needs a new tool, only better wiring and one extra check.

## Guard main directly

Office-stamper's `sonar-main-gate.yml` calls [SonarCloud](https://docs.sonarsource.com/sonarqube-cloud/)'s public API unauthenticated, discovers the branch where `isMain == true` and fails if its quality gate is not `OK`. No token is stored; SonarCloud's GitHub App runs the analysis. It was added after PR #812 changed only `renovate.json` and passed while main carried 28,348 lines of 4.0 new code and a reliability C from `Stamp.java:205`. A config-only PR could no longer pass over a red main.

Notice what this check is not. It does not re-run the whole suite on main. It asks the platform that already analyses main whether the result is acceptable. If your static analysis runs on main, make its verdict a required check. If it does not, this is the gap to close.

## Make main-only jobs reproducible from a PR

`pages.yml` (`Deploy Site`) in office-stamper runs `mvn clean verify site site:stage` on push to main only. The first push after the 4.0 decoupling merge failed there, because the parent pom's `test-javadoc` reportSet broke on new test sources even though PR CI was green. Publishing to GitHub Pages should stay main-only. Running the documentation build that precedes it should not.

[GitHub reusable workflows](https://docs.github.com/en/actions/how-tos/reuse-automations/reuse-workflows) make this straightforward: put the build in a `workflow_call` job and call it from both the pull request workflow and the main deployment workflow. A merge-verified tree and a deployment-verified tree are different claims, and users only ever see the second one. Any job in your CI that starts with `on: push` to main and does real work is a candidate for the same treatment.

## The platform gates around it

Office-stamper's pull request CI runs `integrate-os.yml` with `mvn verify` on Ubuntu and Windows, plus a retry loop for transient Maven Central failures and build-log uploads on failure. Two operating systems matter for a library handling ZIP files, XML and fonts. [Qodana](https://www.jetbrains.com/help/qodana/), [CodeQL](https://codeql.github.com/docs/) and SonarCloud analyse the changes. A repository ruleset requires both OS legs, Qodana, CodeQL, SonarCloud and `sonar-main-gate`, with branches up to date before merge.

Ember's equivalent is local rather than branch-based: `pnpm check` runs on pre-push, so the full gate set is verified before the branch leaves the machine. That works well for a solo-maintained repo and for agents that can run the same command before pushing. For a team with protected branches, the same checks belong in pull request CI as well, because a pre-push hook can be skipped.

## When to apply it, and when not to

Apply a main-branch quality guard as soon as main is protected or anything is published from it. Apply PR-side execution of main-only build steps as soon as a post-merge failure has cost you a rollback or a broken site. It is cheaper to add before the first incident.

Skip this layer on a solo prototype with no downstream consumers and no deployment, where fixing main after the fact is cheap. Skip also the temptation to run every slow check on every pull request if the signal is mostly noise: a retry loop for transient network failures is legitimate, a retry loop that hides a real failure is not.

One more practical rule: keep the check names readable. `sonar-main-gate` says what it protects, which makes a red required check obvious to a newcomer or an agent trying to understand why a merge is blocked.

## The newcomer test for this gate

- Change only a config file on a PR while main's quality gate is red. Does the PR pass? It must not.
- Break the documentation build in a way that only the main-only job runs. Does PR CI catch it? It should.
- Look at the list of required checks on main. Can you explain what each one verifies, and which tree it verifies?

The machinery supplies the pressure. Keeping main and the release honest is still the maintainer's work.
