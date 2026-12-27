---
layout: article
title: "Duplication and Dead Code Gates"
categories: [ craftsmanship ]
tags: [ craftsmanship, quality-gates, refactoring, emberzi, office-stamper ]
author: Joseph
description: >
  Why copying six lines is never just six lines, how a zero-clone rule forces shared primitives
  to be named, and why dead code belongs in the same gate.
toc: true
---

This is one of a series of articles on quality gates. The [introduction]({% post_url 2026-12-28-a-gate-for-every-cheap-move %}) explains why I want the cheapest bad move to fail; each article takes one type of gate and shows what it measures, when it is worth having, and how different stacks enforce it.

The cheapest move a newcomer or a coding agent can make is to copy something that already works. Six lines from one screen into another, one crawler stage into the next, one provider into a sibling module. The diff is small, the local test passes, and the concept behind those six lines never gets a name.

Two months later the two copies disagree. Someone fixes a bug in one and not the other, or adds a case that only one branch handles. The copy was never a time saving. It was a debt with a delayed invoice.

Dead code has the same shape. An unused export or an orphan file does not break anything today, but an agent looking for an example of how this codebase does things will find it, copy it, and carry it forward. Dead code is not neutral background. It is a bad teacher.

## What the gate actually checks

A duplication detector compares token sequences rather than text, so renaming variables does not hide a clone. You choose three numbers: the minimum number of lines, the minimum number of tokens, and the threshold of tolerated cloned tokens. Dead-code detection works differently: it builds a graph of files, exports, dependencies and types, then reports anything nothing reaches.

The two checks belong together because they attack the same reflex. Duplication says name the shared thing. Dead code says remove the thing nobody uses. Both force the author to decide whether a piece of code is part of the system or not.

## When to apply it, and when not to

Apply both to any codebase that will be edited more than a handful of times, especially a monorepo or a library with several modules. Duplication is cheap to check and catches the exact shortcut an agent takes when it cannot find a helper.

Do not start at zero clones on an existing repo with years of copy-paste. Record today's amount and tighten the threshold as you pay it down. A check that is red on day one gets switched off, and a switched-off check teaches everyone to ignore the build.

Skip duplication checks on generated files, vendored code, test fixtures and large declarative tables. Two similar JSON dictionaries are not a design smell. Exclude those directories explicitly, or the gate spends its time crying wolf. Dead-code detection needs a similar caveat: if plugins or external consumers import your exports, the tool cannot see them, so declare those entry points.

## Tools by stack

In the Ember TypeScript monorepo, [jscpd](https://github.com/kucherenko/jscpd) runs over `packages` and `apps` with `.jscpd.json` set to `threshold: 0`, `minLines: 6` and `minTokens: 50`. Tests, docs, corpus, decks, content, data and build output are ignored. Zero clones is the end state of the ratchet, reached after the existing duplicates were removed. It is strict enough that a six-line block pasted between two crawler stages fails the push, so a shared primitive has to be named instead.

[knip](https://knip.dev/) runs with `--include files,dependencies,unlisted,exports,types,duplicates`. It covers orphan files, unused exports, unused dependencies and duplicate dependencies. One option is deliberately left out: `unresolved` is off because Jest maps `@ember/*` to sources, which would otherwise flag every workspace import as unresolved.

In the Java world, [PMD CPD](https://pmd.github.io/pmd/pmd_userdocs_cpd.html) is the direct equivalent of jscpd, and [SonarCloud](https://docs.sonarsource.com/sonarqube-cloud/) reports duplicated lines as part of its maintainability rating. Office-stamper uses SonarCloud as a readout rather than a strict zero-clone stop sign: duplicated lines sit around 1.2% on main, and the quality gate passes. Its architecture already forces a fair amount of sharing through the two docx4j provider modules and the shared `officestamper-test-sources` module, so the duplication pressure is lower than in a UI monorepo. If I wanted the same hard gate there, CPD with a committed threshold would be the place to start.

## The interesting custom part

The custom work here is less about a new algorithm and more about the ratchet discipline around an off-the-shelf detector. `.jscpd.json` is a tiny committed file whose `threshold` is the ratchet number. Lowering it from, say, 20 to 10 to 5 to 0 as clones are removed makes the progress visible in the diff. Every drop is a deliberate commit with a cleanup attached, rather than a big-bang rule that nobody can satisfy.

The knip configuration carries the same kind of local knowledge. The `unresolved` exclusion exists because of how this repo's Jest mapper works, and `duplicates` is included so two copies of a package in the dependency graph fail the same check as two copies of a function in the source. That pairing matters: duplicated source and duplicated dependencies are the same failure at two levels.

## The newcomer test for this gate

- Paste six identical lines into two files. Does the build fail?
- Rename the variables in those six lines. Does it still fail?
- Delete an export that nothing uses. Does anything complain? If the repo claims to gate dead code, it should.
- Add a second version of the same library to a package. Does the version check catch it?

The machinery supplies the pressure. Extracting the shared primitive is still the author's work.
