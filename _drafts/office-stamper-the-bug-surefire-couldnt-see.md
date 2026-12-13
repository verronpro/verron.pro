---
layout: article
title: "office-stamper: The Bug Surefire Couldn't See"
categories: [ office-stamper ]
tags: [ office-stamper, java, jpms, serviceloader, testing ]
author: Joseph
description: >
  OfficeStampers.stamper("pptx") worked on the module path and threw on the plain classpath,
  because module-info's provides clauses and META-INF/services had drifted. Every test passed.
  Surefire runs on the module path. No released version carried the bug.
toc: true
---

Java's service loader has two ways to find a provider. A JPMS module declares them in its
`module-info.java` with `provides` clauses. A plain classpath uses `META-INF/services` files. The
same jar can carry both, and the two registries do not read each other.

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

On the classpath, `ServiceLoader` reads `META-INF/services/<interface>` files. On the module path,
it reads the `provides` clauses in each module's `module-info.java`. These are two separate
registries, and **neither implies the other**.

The pptx provider commit registered `PptxStamperProvider` in the module descriptor:

```java
provides pro.verron.officestamper.api.OfficeStamper with
        pro.verron.officestamper.docx.DocxStamperProvider,
        pro.verron.officestamper.docx.PptxStamperProvider;
```

The services file in both provider jars still named the DOCX provider only. Classpath users,
essentially every normal Maven user, got the services file. Module-path users got the descriptor.
The two registries disagreed, and nothing failed at build time.

## Why every test passed

Surefire runs test classes on the module path when the project has a `module-info`. So the
discovery tests exercised the descriptor, which was right, and never touched the services file,
which was wrong. The gap between the registries was exactly the gap the test setup didn't cover.

## Reproducing the classpath outside the build

To prove the bug before fixing it, I stepped outside Maven entirely: a tiny main class run with
plain `java -cp`, using the built engine, utils and provider jars plus a classpath file generated
with `mvn dependency:build-classpath`. On the pre-fix tree it threw; after the fix it resolved
`docx` and `pptx` both, for both provider jars. A test that only reproduces the bug through
Surefire has reproduced the test environment, not the bug.

## The outlaw

The fix is one line per provider: add `PptxStamperProvider` to the services file. The interesting
part is the prevention. A shared test, run in both provider modules, parses the `provides` clause
out of `module-info.java` and asserts the services file mirrors it **exactly**. Add a provider to
the descriptor without the services file and the build fails. The reverse direction too. The test
was proven against the broken tree first, red before and green after.

The rule: when a mechanism has two registries, the invariant that keeps them equal belongs in the
build, not in a code-review checklist.

No released version carried the bug. It was caught and outlawed before 4.0 shipped.
