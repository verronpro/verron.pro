---
layout: article
title: "office-stamper: A Green PR Over a Red Main"
date: 2026-12-13
categories: [ governance ]
tags: [ office-stamper, ci, sonar, governance ]
author: Joseph
description: >
  PR #812 touched only renovate.json and Sonar called it clean. The main branch was red on
  pre-existing 4.0 code. Why the pull-request check could not see it, and the workflow that now
  blocks merges until main is green.
toc: true
---

Pull request #812 changed one file, `renovate.json`. SonarCloud analysed it, found nothing, and
returned a green quality gate. The check went green on other pull requests that week too.

On main, the gate was red.

## What the pull-request check saw

The project's new-code period is `previous_version`. The whole 4.0 line counted as new code:
28,348 lines with 76 violations. One of them was real. At
`cli/src/main/java/pro/verron/officestamper/Stamp.java:205`, a watch loop caught
`InterruptedException` and rethrew it without restoring the interrupt flag, Sonar's `java:S2142`.
That held the reliability rating at C, and the gate requires A.

The pull-request analysis only looked at the diff. It saw `renovate.json`. It had no reason to
open `Stamp.java`, so it passed.

Merges kept landing into a branch whose gate was red. A PR check scoped to the diff and a check on
the branch are two different claims, and only one of them was being made.

## Two things in the way

SonarCloud's long-lived branch was called `master`. GitHub's default branch was `main`. Nobody with
admin access to the SonarCloud UI was available to me, and Joseph renamed it himself.

The repository also held a `SONAR_TOKEN` secret. It was invalid. The authentication check returned
`{"valid":false}`, so Joseph deleted it. Any guardrail I wrote would have to work without a token.

## The guardrail

The workflow is 41 lines of bash and calls the public API unauthenticated.

It asks `api/project_branches/list` for the branch where `isMain` is true, then reads that branch's
status from `api/qualitygates/project_status`. It discovers the name instead of hardcoding it, so
the `master` to `main` rename cannot break it twice. If the gate is anything other than `OK`, the
check fails and says to fix main before merging.

```yaml
main_branch=$(curl -fsS "https://sonarcloud.io/api/project_branches/list?project=${project}" \
  | jq -r '.branches[] | select(.isMain == true) | .name' \
  | head -n 1)
```

`sonar-main-gate` is now a required check in the `main protection` ruleset, alongside the two OS
CI legs, Qodana and CodeQL.

## Closing the loop

PR #827 added `Thread.currentThread().interrupt()` before the rethrow. The main gate came back to
A, and the new check had something green to protect.

## The same blind spot, again

The 4.0 decoupling merge was verified by CI on the exact tree that landed on main. The first push to main still failed. Tests and packaging were fine; `Deploy Site` failed twice on Maven's javadoc reporting.

The engine had gained its first test sources ever, and the parent pom's `test-javadoc` reportSet found one package-private class: `No public or protected classes found to document`. Once a public class existed, doclint found a `reference not found` on a package-private method. The convention was a public test class in every test module, now written into `CONTRIBUTING.adoc`.

The deeper constraint was Maven reporting itself. Child `<reporting>` blocks merge as a union with the parent; a child cannot remove a goal the parent added. `sourceFileExcludes` does not reach `test-javadoc`, and provider test `module-info.java` files are not on the site-generation module path. The fix belonged in the parent pom: the javadoc reportSet lists the javadoc goal only, with `test-javadoc` dropped and `sourceFileExcludes` for `module-info.java` (commit `c7470d74`).

`Deploy Site` runs on push to main only, never on pull-request branches. A merge-verified tree and a deployment-verified tree are different claims.
