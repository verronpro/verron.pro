---
layout: article
title: "Boundary and Contract Gates"
categories: [ craftsmanship ]
tags: [ craftsmanship, quality-gates, refactoring, emberzi, office-stamper ]
author: Joseph
description: >
  Acyclic layers, one version per dependency, API diffs and the tiny pairing test that caught
  a classpath bug every other gate missed.
toc: true
---

This is one of a series on quality gates. The [introduction]({% post_url 2026-12-28-a-gate-for-every-cheap-move %}) explains why cheap moves need mechanical pushback; this article covers the gates that protect the seams between modules, packages and published versions.

Types, layers and public APIs are where a small shortcut turns into a structural problem. A UI component reaches directly into a store, a package imports a sibling's internals, two modules depend on each other, a published method signature changes without anyone noticing. Each of those passes local tests. Each of them makes the next change harder to make safely.

The useful thing about boundary gates is that most of them are stop signs with very few false positives. There is no threshold to tune for "is this a cycle?" or "do these two lists contain the same providers?".

## Four kinds of seam

**Type safety.** [TypeScript](https://www.typescriptlang.org/docs/) `tsc --noEmit` in every workspace catches shape mistakes before they run. In Java, the compiler and JPMS module descriptors do the same job, refusing packages that are not exported and modules that are not required.

**Dependency graph.** Cycles and version skew are the two ways a modular codebase quietly becomes one big blob. [madge](https://github.com/pahen/madge) with `--circular` refuses cycles in the TypeScript layer graph. [syncpack](https://syncpack.dev/) enforces one version per dependency across a workspace. In a monorepo without those two checks, one package drifts to a second version of a library and two copies of a type end up at runtime.

**Architecture rules.** Some boundaries are project-specific rather than language-level: which package may import which, which layer may talk to storage. [ArchUnit](https://www.archunit.org/) expresses those as ordinary Java unit tests by analysing bytecode, so they run in the same suite as everything else. In Ember, `madge` over the package and app source roots plays a similar role for the layer graph.

**Public API compatibility.** A published library owes its callers stability. [japicmp](https://siom79.github.io/japicmp/) compares the current build against a released baseline and reports source and binary incompatibilities. Office-stamper runs it through `api-diff.yml` when `engine`, `utils` or the root POM change, using `mvn -pl engine -am -Papidiff package`, and uploads `engine/target/japicmp/` as an artifact. That is how [the 4.0 breaking release]({% post_url 2026-12-04-office-stamper-shipping-a-breaking-release-you-can-audit %}) stayed auditable. The gate does not decide whether a break is allowed. It forces the break to be visible in the pull request, with a report attached.

## The pairing test: a gate made of one assertion

The most valuable boundary check I have written is not a metric and uses no external tool. `ServiceProviderRegistrationTest` lives in office-stamper's shared `officestamper-test-sources` module and runs in both docx4j providers. It parses each provider's `module-info.java` provides clause and asserts that `META-INF/services/pro.verron.officestamper.api.OfficeStamper` mirrors it exactly.

That test exists because of [a bug Surefire could not see]({% post_url 2026-12-21-office-stamper-the-bug-surefire-couldnt-see %}). On the module path, `ServiceLoader` reads `module-info.java`. On the plain classpath, it reads the services file. Both provider modules declared `DocxStamperProvider` and `PptxStamperProvider` in their descriptors, while both services files named only `DocxStamperProvider`. Surefire runs tests on the module path, so every test was green. Normal Maven users got "No OfficeStamper provider supports the pptx format".

The general pattern is worth stealing. Whenever two artefacts have to agree and the test runner only exercises one of them, write a test that reads both and compares them. The invariant is a set equality, not a threshold. It fails on the pre-fix tree, passes on the fixed tree, and never needs a baseline. Look for these pairings in your own repo: generated code and its source schema, a route table and its handler registry, a feature flag list and its documentation.

## Local knowledge belongs in the config

Boundary tools need a few honest exclusions, and those exclusions are part of the design. Ember's `knip` leaves `unresolved` off because Jest maps `@ember/*` to sources and would otherwise flag every workspace import. `syncpack` ignores `workspace:*` links and open `react` / `react-native` peer ranges in `.syncpackrc.json`. `madge` uses `tsconfig.madge.json` so it resolves path aliases the same way the compiler does.

A default configuration that has not been tuned to how the repo resolves imports produces noise, and noisy gates get disabled. Tune the tool until it only reports real boundary violations, then freeze it as a stop sign.

## When to apply it, and when not to

Apply type checking from the first day of any typed project. Apply cycles, version-skew and API-diff checks as soon as you have more than one package or a published version. Apply pairing tests wherever two declarations must stay in sync.

Skip API compatibility checks while the API is still being discovered; turn them on when the first version ships. Skip graph checks on a single-package app with three files, where the graph is trivial. Do not enforce architectural rules that are aspirational rather than true: an ArchUnit rule that fails on half the existing packages will be commented out within a week. Start with the invariants you can hold today, then add stricter ones as the structure improves.

## The newcomer test for this gate

- Add a cycle between two packages. Does the build fail?
- Install a second version of an existing dependency in one workspace. Does a check fail?
- Change a public method signature without updating the release notes or the compatibility report. Is the break visible in the pull request?
- Update `module-info.java` without touching `META-INF/services`. Does a test fail?

The machinery supplies the pressure. Keeping the seams clean is still the author's work.
