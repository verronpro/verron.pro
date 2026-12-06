---
layout: article
title: "office-stamper: When Docs Break the Build"
categories: [ office-stamper ]
tags: [ office-stamper, maven, javadoc, ci ]
author: Joseph
description: >
  The first push to main after the big 4.0 merge failed the documentation build — twice, for two
  unrelated Maven reporting reasons. What the javadoc plugin's reportSet merge rules had to say
  about it.
toc: true
---

The 4.0 decoupling merge was verified by CI on the pull request, on the exact tree that landed on
main. The first push to main still failed — not the tests, not the packaging, but the *site* build.
Two failures, two unrelated causes, both in Maven's javadoc reporting.

## Failure one: the engine's first test sources

The engine had never had test sources; the migration gave it its first. The parent pom's javadoc
reporting configures a `test-javadoc` reportSet, which now had something to document: one test
class. It was package-private.

```
No public or protected classes found to document
```

And once a public class existed, doclint found the next problem itself: a `reference not found` on
a package-private method referenced from public javadoc. The fix was a convention, not
configuration: test classes get at least one public class, matching what the other modules already
did.

## Failure two: the merge nobody reads

The deeper surprise was in how the fix had to be shaped. Child `<reporting>` blocks don't override
the parent's — they **merge as a union**. A child module cannot *remove* a goal the parent added;
it can only add more. So fixing the plugin behavior from the failing child was impossible by
construction. The fix belongs in the parent: the javadoc reportSet now lists the javadoc goal only
— `test-javadoc` dropped — with `sourceFileExcludes` for `module-info.java`.

Dropping test-javadoc entirely was the honest scope cut: the provider modules' `src/test/java/module-info.java`
is not on the site-generation module path ("module not found"), and `sourceFileExcludes` does not
reach the test-javadoc goal anyway. Two plugin limitations, one decision.

## Why PR CI couldn't see it

The PR ran everything except the one job that mattered: `Deploy Site` runs on push to main only,
never on pull-request branches. The lesson is not "run site builds in PR CI" (though that's an
option) — it's that a merge-verified tree and a *deployment*-verified tree are different claims.
The first push to main after a big merge is the first time some jobs have ever run on that code.

## Questions for Joseph (delete before publishing)

1. Alternate office-stamper post; natural companion to the Dec 21 ServiceLoader piece (both are
   "the gap between PR CI and main"). Companion, alternate, or skip?
2. Do you want the parent-pom reportSet XML shown, or keep it prose-level?
3. Should the "new test classes must have ≥1 public class" convention be written up as a
   contribution rule, or is it already in the contributing docs?
4. Too Maven-niche to publish at all? If so, it folds neatly into the Dec 21 post as a paragraph.
