---
layout: article
title: "office-stamper: The Bug Surefire Couldn't See"
categories: [ office-stamper ]
tags: [ office-stamper, java, jpms, serviceloader, testing ]
author: Joseph
description: >
  OfficeStampers.stamper("pptx") worked on the module path and threw on the plain classpath,
  because module-info's provides clauses and META-INF/services had drifted. Every test passed —
  Surefire runs on the module path. Caught and outlawed before 4.0 shipped.
toc: true
---

office-stamper 4.0 added format-aware provider discovery: you ask for a stamper by format, and
`ServiceLoader` finds the provider module that supports it.

```java
OfficeStamper stamper = OfficeStampers.stamper("pptx");
```

Every test passed. The first Maven user who tried it on the plain classpath would have seen this:

```
No OfficeStamper provider supports the pptx format
```

## ServiceLoader has two registries

`ServiceLoader` reads provider registrations from two places. On the classpath, it reads
`META-INF/services/<interface>` files. On the module path, it reads the `provides` clauses in each
module's `module-info.java`. These are two separate registries, and **neither implies the other**.

The pptx provider commit registered `PptxStamperProvider` in the module descriptor:

```java
provides pro.verron.officestamper.api.OfficeStamper with
        pro.verron.officestamper.docx.DocxStamperProvider,
        pro.verron.officestamper.docx.PptxStamperProvider;
```

…but the services file in both provider jars still named the DOCX provider only. Classpath users —
which is essentially every normal Maven user — got the services file. Module-path users got the
descriptor. The two registries disagreed, and nothing failed at build time.

## Why every test passed

Surefire runs test classes on the module path when the project has a `module-info`. So the
discovery tests exercised the descriptor — which was right — and never touched the services file —
which was wrong. The gap between the registries was exactly the gap the test setup didn't cover.

## Reproducing the classpath outside the build

To prove the bug before fixing it, I stepped outside Maven entirely: a tiny main class run with
plain `java -cp`, using the built engine, utils and provider jars plus a classpath file generated
with `mvn dependency:build-classpath`. On the pre-fix tree it threw; after the fix it resolved
`docx` and `pptx` both, for both provider jars. If a test only ever reproduces the bug through
Surefire, it has not reproduced the bug — it has reproduced the test environment.

## The outlaw

The fix is one line per provider — add `PptxStamperProvider` to the services file. The
interesting part is the prevention: a shared test, run in both provider modules, that parses the
`provides` clause out of `module-info.java` and asserts the services file mirrors it **exactly**.
Add a provider to the descriptor without the services file and the build fails; the reverse
direction too. The test was proven against the broken tree first — red before, green after.

The rule: when a mechanism has two registries, the invariant that keeps them equal belongs in the
build, not in a code-review checklist.

## Questions for Joseph (delete before publishing)

1. Target week: Dec 21. OK?
2. Framing: the bug was caught *before* 4.0 shipped, so the post can end clean — do you want that
   stated explicitly ("the release that never carried it"), or kept implicit?
3. Should the actual repro commands (`dependency:build-classpath`, the `java -cp` invocation) be
   listed verbatim for readers, or summarized?
4. Include the other two loud failure modes (missing provider / no provider for format / ambiguous)
   in the discovery section, or keep the post narrowly on the registry drift?
5. How much JPMS background do you want — assume readers know `provides`, or one paragraph of
   setup?
