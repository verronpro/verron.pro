---
layout: article
title: "office-stamper: When Docs Break the Build"
categories: [ office-stamper ]
tags: [ office-stamper, maven, javadoc, ci ]
author: Joseph
description: >
  The first push to main after the big 4.0 merge failed the documentation build, twice, for two
  unrelated Maven reporting reasons. What the javadoc plugin's reportSet merge rules had to say
  about it.
toc: true
---

The 4.0 decoupling merge was verified by CI on the pull request, on the exact tree that landed on
main. The first push to main still failed. The tests and the packaging were fine. The *site* build
failed, and it failed twice for two unrelated reasons in Maven's javadoc reporting.

This is a companion to the Sonar main-gate story. Both are about a check that only sees the pull
request, with main left to find out later.

## Failure one: the engine's first test sources

The engine had never had test sources; the migration gave it its first. The parent pom's javadoc
reporting configures a `test-javadoc` reportSet, which now had something to document: one test
class. It was package-private.

```
No public or protected classes found to document
```

And once a public class existed, doclint found the next problem itself: a `reference not found` on
a package-private method referenced from public javadoc. The fix was a convention, not
configuration. Test classes get at least one public class, matching what the other modules already
did. The rule is now written into `CONTRIBUTING.adoc`.

## Failure two: the merge nobody reads

The deeper surprise was in how the fix had to be shaped. Child `<reporting>` blocks don't override
the parent's. They **merge as a union**. A child module cannot remove a goal the parent added; it
can only add more. So fixing the plugin behavior from the failing child was impossible by
construction. The fix belongs in the parent: the javadoc reportSet now lists the javadoc goal only,
with `test-javadoc` dropped and `sourceFileExcludes` for `module-info.java`.

Dropping test-javadoc entirely was the honest scope cut. The provider modules' test
`module-info.java` is not on the site-generation module path, which gives "module not found", and
`sourceFileExcludes` does not reach the test-javadoc goal anyway. Two plugin limitations, one
decision.

## Why PR CI couldn't see it

The PR ran everything except the one job that mattered. `Deploy Site` runs on push to main only,
never on pull-request branches. A merge-verified tree and a *deployment*-verified tree are different
claims. Running the site build in PR CI would close this particular gap. The wider point is that
the first push to main after a big merge is the first time some jobs have ever run on that code.
