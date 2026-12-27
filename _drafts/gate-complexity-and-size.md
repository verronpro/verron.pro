---
layout: article
title: "Complexity and Size Gates"
categories: [ craftsmanship ]
tags: [ craftsmanship, quality-gates, refactoring, emberzi, office-stamper ]
author: Joseph
description: >
  Why counting decisions in a function and counting lines in a file are two different gates,
  how a per-file ratchet forces concept extraction, and what to do with comment density.
toc: true
---

This is one of a series on quality gates. The [introduction]({% post_url 2026-12-28-a-gate-for-every-cheap-move %}) sets out the idea; this article covers the gate that changes how code gets shaped when an agent is doing the typing.

Picture a file that handles six kinds of notifications with one long `if` / `else if` ladder. A bug arrives about the seventh kind. The smallest possible fix is a seventh rung. It passes the tests, the diff is four lines, and the ladder is now one rung closer to being unreadable.

A **complexity gate** counts the independent paths through a function and refuses to let the worst one in a file grow. The seventh rung fails, so the seventh kind has to become a named thing with its own tests. That is the whole mechanism: the gate does not do the extraction, it makes skipping the extraction more expensive than doing it.

## Why size needs its own gate

Counting decisions is not enough. A file can be forty small functions, each with a complexity score of 3, and still be an impossible dumping ground. Every function has a name, none of them is tangled, and the domain concept that holds them together is nowhere to be found.

That is why I measure **size** as a second axis: the number of lines in a code file, ratcheted per file. In Ember, `useSessionStore.ts` was 912 lines of code plus 1,078 lines of prose, with no lint warning, no duplicate block, no unused export, no cycle and green coverage. Every other gate was blind to it. The size gate was added because of that file. Commit `73f649cf` introduced a hard 2,000-line cap and extracted 664 lines into `store/session-state.ts`; commit `8f6e85f1` decomposed five `srs-core` pipelines.

Complexity sees a tangled recipe. Size sees a cookbook with every recipe taped into one chapter. You need both.

## How the custom check works

Ember's `scripts/check-complexity.mjs` uses the TypeScript compiler API that is already a root devDependency, rather than adding a third-party complexity package. The counting rules are therefore the ones this repo ships: every function starts at 1, plus 1 for `if`, `?:`, `&&`, `||`, `??`, `for`, `for-in`, `for-of`, `while`, `do`, each `case` and each `catch`. Nested functions are counted separately, with each branch attributed to its innermost enclosing function. Optional chaining (`?.`) is not counted, because it is a null check rather than an independent path.

One exclusion came from watching the tool lie. Conditional JSX rendering is skipped when the branching expression sits inside a JSX element or expression. Counting `{ready && <Card/>}` made `WordDetail` score 76, almost entirely display choices. A screen full of conditional markup looked like spaghetti, so the gate now measures the real logic before the `return` and ignores the display layer. That is a general lesson about complexity tools: if the metric does not match what a reader experiences as hard, fix the metric before enforcing it.

The script records the **worst function per file** in `complexity-baseline.json`, and line counts in `size-baseline.json`. Both ceilings may only fall. A new file with no baseline starts at `DEFAULT_CEILING = 20` for complexity and `DEFAULT_SIZE_CEILING = 400` lines. On top of the size ratchet sits `MAX_FILE_LINES = 2000`, a hard cap that cannot be baselined away, and `--update` refuses to write a new baseline while any code file is over it. Tests, fixture helpers and type declarations are excluded: a 1,600-line table of test cases is a feature.

Paying a file down and regenerating the baseline banks the smaller number, so the next agent starts from the better shape. Printing the remaining slack makes the payoff visible.

## The comment readout that gates nothing

The same script reports comment share, split into JSDoc (`/**` blocks, a contract about what a caller may rely on) and prose (`//` lines and other comments, the rationale and history). It notes a file whose share moved by 5 points or more since the baseline, on files with at least 200 non-blank lines, plus any single comment block over 30 lines.

All of this is **readout, never gate**. A density target is satisfied by writing `// set the state`. The repo's own spread runs from 7% in a settings form to 54% in the store that carries the reasoning, so no single number is honest. A block over 30 lines is a decision living in exile: move it to its ADR and leave a one-line pointer. JSDoc contracts stay short beside the code. The test for any comment is to delete it and ask whether the code is now wrong to a reader, or merely unexplained. Wrong means keep; unexplained belongs in the ADR.

## Tools by stack

In TypeScript, [ESLint](https://eslint.org/docs/latest/use/command-line-interface) has a `complexity` rule, but a fixed global ceiling is blunt on a mature codebase and its counting rules do not know about JSX. That is why Ember wrote its own per-file ratchet on top of the compiler API.

In the Java and Maven world, [SonarCloud](https://docs.sonarsource.com/sonarqube-cloud/) and [Qodana](https://www.jetbrains.com/help/qodana/) report cognitive complexity and file size as part of code analysis, with thresholds configurable in the platform. Office-stamper uses them as analysis and quality-gate inputs rather than as a committed per-file baseline. If I wanted the same convergence pressure there, the cleanest equivalent would be a JUnit test that walks the source tree, records the worst method per file and the line count per file in a committed JSON baseline, and fails when either grows. The mechanism is language-independent; only the parser changes.

## When to apply it, and when not to

Apply complexity and size ratchets to shipped source in a language with functions and files you can count, and where concept extraction is a real design move. Exclude tests, generated code, vendored libraries and declarative data explicitly.

Skip them on small single-purpose scripts and on mostly declarative repos. On a mature codebase with huge functions, do not set a low global ceiling: freeze the current numbers per file and let touched files pay down. A per-file ratchet avoids the one big refactor that never gets scheduled.

Watch for false precision. Complexity is a proxy for how hard a function is to hold in your head, not a measurement of it. If a rule blocks reasonable code again and again, the counting rule is wrong, not the developer.

## The newcomer test for this gate

- Add a 60th branch to the ugliest ladder. Does the build fail?
- Put a new domain concept into the biggest file, with small clean functions. Does the size gate still fail?
- Add a new file with 45 decisions on its first day. Does the default ceiling refuse it?
- Pay a file down from 24 to 18 and regenerate. Does the next change get held to 18?

The machinery supplies the pressure. Naming the extracted concept is still the author's work.
