---
layout: article
title: "office-stamper: The Bug Surefire Couldn't See"
date: 2026-12-21
categories: [ office-stamper ]
tags: [ office-stamper, java, jpms, serviceloader, testing ]
author: Joseph
description: >
  ServiceLoader reads providers from module-info provides on the module path and META-INF/services
  on the classpath. Every test passed anyway.
toc: true
---

Java's [ServiceLoader](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/ServiceLoader.html)
has two ways to find a provider. A JPMS module declares them in its `module-info.java` with `provides`
clauses. A plain classpath uses `META-INF/services` files. The same jar can carry both, and the two
registries do not read each other.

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

[The pptx provider commit](https://github.com/verronpro/office-stamper/commit/2088475a) registered
`PptxStamperProvider` in the module descriptor:

```java
provides pro.verron.officestamper.api.OfficeStamper with
        pro.verron.officestamper.docx.DocxStamperProvider,
        pro.verron.officestamper.docx.PptxStamperProvider;
```

The services file in both provider jars still named the DOCX provider only:

```
pro.verron.officestamper.docx.DocxStamperProvider
```

Classpath users, essentially every normal Maven user, got the services file. Module-path users got
the descriptor. The two registries disagreed, and nothing failed at build time.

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

## The invariant belongs in the build

The fix is one line per provider. Both services files gained the same second line:

```
pro.verron.officestamper.docx.DocxStamperProvider
pro.verron.officestamper.docx.PptxStamperProvider
```

The interesting part is prevention, and it is an invariant: the `provides` clause and the services
file must name the same providers. A shared test,
`ServiceProviderRegistrationTest` in `officestamper-test-sources`, runs in both provider modules.
It parses the `provides` clause out of `module-info.java` and asserts that the services file
mirrors it **exactly**. Add a provider to the descriptor without the services file and the build
fails; add one to the services file without the descriptor and the build fails too. The test was
proven against the broken tree first, red before and green after.

The rule: when a mechanism has two registries, the invariant that keeps them equal belongs in the
build, not in a code-review checklist.

No released version carried the bug. The
[4.0 release notes](https://office-stamper.verron.pro/engine/release-notes.html) describe the
format-aware discovery that shipped, and the fix is
[commit 1c85f71c](https://github.com/verronpro/office-stamper/commit/1c85f71c). The invariant was
in place before 4.0 shipped.
