---
layout: article
title: "A Gate for Every Cheap Move"
date: 2026-12-28
categories: [ craftsmanship ]
tags: [ craftsmanship, quality-gates, refactoring, testing, ci, emberzi, office-stamper ]
author: Joseph
description: >
  A newcomer and a coding agent both take the cheapest move that makes the local test pass.
  A plain introduction to quality gates, why they push code towards better shape, and when
  you do not need them.
toc: true
---

Imagine you hand someone a small bug fix in a codebase you know well. Maybe it is a newcomer on their first week. Maybe it is a coding agent on its third task of the afternoon. There is one big file full of `if` and `else if` branches that handles six kinds of notifications. The bug is about the seventh kind.

What happens? They add a seventh branch. The test passes. The diff is four lines. Nobody set out to make the code worse. They did the cheapest thing that worked, and the codebase gave them no other option, because giving the seventh kind its own name is a bigger job than the bug.

That is the problem I care about. I do not worry much about people or agents being careless. I worry about a repo where the cheapest move is the wrong move. If fixing one bug means adding one more line to an already crowded place, that place will keep growing, whoever is typing.

A gate is a check that runs before a change lands and refuses the cheap move. It lives in the build or the pre-push hook, not in a wiki page or a reviewer's good intentions. Think of a kitchen counter that is already full. If the counter accepts one more pot, the next cook puts a pot there too, and then the next one. If it refuses a new pot until something is put away, the cook has to decide where the pot belongs. That decision is the design work. The counter did not design the kitchen. It just made dumping the pot impossible.

That is what I want when an agent is working in my code. I cannot ask it to have taste on demand every afternoon. I can arrange things so the lazy path runs into a wall that asks for a concept to be named.

## Three kinds of check

It helps to separate three kinds of check before picking any tool.

A **stop sign** has no number attached. A file with a type error. Six identical lines pasted into two files. A broken link in the docs. You fix it or you do not ship. Use a stop sign only for rules you are willing to keep forever.

A **one-way number**, often called a ratchet, is for code you already have. Write today's number into a file in the repo: the worst function in each file, the length of each file, the share of lines your tests actually run. From then on that number may only move in one direction. You do not have to clean up an old codebase over one heroic weekend. You freeze it where it stands, and every later change has to leave it as good as it found it. When someone pays a file down and saves the smaller number, the bar rises for the next person and the next agent. Over months, the repo gets better without one scary refactor.

Keep that number **per file**, not as one total for the whole repo. With a single total, cleaning up one file lets another file grow by the same amount and the check still passes. Debt just moves house. Per file, a clean-up is a real gain and a new file starts clean.

A **dashboard** prints a number and fails on nothing. Use it while you are still finding out whether the number tells the truth. Plenty of numbers look useful and are not, so it is fine to watch first and only later decide to enforce.

Cheap checks go first, so a typo fails in seconds and the slow ones only run if the quick ones pass. And keep the whole set runnable on your own machine, so you and your agent can check before pushing instead of finding out on CI.

## The cheap moves worth blocking

Most repos I have worked on have the same handful of bad shortcuts. Each one has a simple gate.

### "I will just copy those six lines"

Copying is fast, and it is how two screens end up with the same logic that slowly stops agreeing. A duplication check refuses the copy above a small size, so the person or agent has to name a shared helper instead. Dead code belongs in the same conversation: an unused export is harmless until an agent copies it as an example of how things are done here, so removing dead files and exports keeps the examples honest.

In Ember, any clone of six lines or more fails the push. It is a strict rule, and it only became possible after the existing clones were cleaned up. That is how shared primitives appeared between crawler stages and screens.

### "One more branch will not hurt"

This is the notification ladder from the start of the post. A complexity check counts the decisions inside a function and refuses to let the worst one in a file grow. The next branch has to become a named thing of its own, with its own tests, instead of another rung on the ladder.

Counting decisions is not enough on its own. Forty small functions in one giant file each score well, and the file is still a dumping ground where nobody can find the domain concept. So Ember also caps the length of a code file, with a hard limit of 2,000 lines that nobody can raise. One of its store files had nearly that much with every other check green. Splitting it meant giving session state a home of its own. Test files are left out, because a long table of test cases is a feature.

For old files, both numbers are one-way numbers recorded in the repo. A new file starts with a modest cap, so new code cannot arrive already tangled.

### "These two lists cannot disagree"

Not every useful gate is a number. Some of the worst bugs come from two places that have to say the same thing.

In office-stamper, a Java module declares which providers it offers in `module-info.java`, and a services file lists the same providers so the library works on the plain classpath. Someone updated one list and not the other. Every test passed, because the test runner happened to read the updated list. Normal users got "No OfficeStamper provider supports the pptx format". Now a small test reads both lists and fails if they differ. That is a gate made of one assertion, and it catches a failure no lint rule could see.

### "The tests are green, so we are fine"

Tests fool us in two ways. Delete a test file and the remaining tests still pass. They can even cover 100% of the lines they touch, while whole files are no longer reached at all. So instead of one coverage percentage, Ember keeps a floor per area that may only rise, and also checks that the suite still loads the files it used to load. Deleting a suite cannot look like an improvement.

The second trap is worse. A test can run a line and never check what the line did. Mutation testing asks a sharper question: change one operator in the code, such as `>` to `>=`, and see whether a test complains. If nothing complains, that line was not really guarded. Office-stamper has this ready as an opt-in Maven command, `mvn verify -Pmut`, and [an earlier post]({% post_url 2025-06-01-monthly-topic-mutation-testing-the-truth-beyond-coverage %}) shows how it caught survived mutants that line coverage missed. Ember does not have it yet. It is the next gate I want there, applied to changed files rather than as one global score.

### "The pull request is green, so we can merge"

A pull request that changes one config file can pass while main is broken, because it never runs the failing code. And a job wired to run only after a merge checks a different tree from the one the pull request checked. In office-stamper, [the 4.0 breaking release]({% post_url 2026-12-04-office-stamper-shipping-a-breaking-release-you-can-audit %}) got an API comparison before merge, a separate check now looks at main's quality gate directly so a config-only PR cannot pass while main is red, and the documentation build is the next thing I would move into pull request CI. A tree that merged cleanly and a tree that builds cleanly are different claims.

## When you do not need a gate

A gate is a constraint you put on every future change, including the ones you cannot predict. Sometimes the price is not worth it.

For a prototype or a weekend script, keep typecheck and a couple of tests and stop there. You are still finding out what the code should be. Baselines are extra furniture in a room you are about to knock down.

On an old codebase with a lot of debt, do not switch on a strict global rule. Start with a one-way number from today's state and tighten it slowly. A check that is red on day one gets bypassed, and a bypassed check teaches everyone to ignore the build.

Do not enforce a number you can game or that cries wolf. Comment density is the classic trap: ask for more comments and you get `// set the state`. A total warning count lets debt move from one file to another without anyone noticing. If a check blocks you for reasons that have nothing to do with real risk, print it as a dashboard instead.

Exclude generated code, vendored libraries and large declarative files explicitly. Otherwise the gate spends its time fighting things nobody chose.

## Where to start

Pick the one cheap move your repo makes most often. Write down today's number. Make the next change that makes it worse fail. Add the rest later; each of the checks above has enough detail for its own article, and this one is just the map.

Before you trust a repo, run the newcomer test:

- Paste six identical lines into two files. Does a check fail?
- Add one more branch to the ugliest ladder. Does a check fail?
- Put a new domain concept in the biggest file. Does a check fail?
- Delete one test file. Do the numbers get better? They must not.
- Break a pairing that only fails at runtime, such as a module descriptor and its services file. Does a test fail?
- Change only a config file on a PR while main is red. Does the PR pass? It must not.
- Flip one `>` to `>=` in core code. Does any test complain?

The machinery supplies the pressure. The extraction is the agent's own work.

In Ember, `pnpm check` runs the whole set before a push. In office-stamper, `mvn verify -Pmut` is one command away when you want to ask whether your tests really guard the code.

## Further reading

The tools named or alluded to above, with their documentation:

- Formatting and staged checks: [Prettier](https://prettier.io/docs/en/), [lint-staged](https://github.com/lint-staged/lint-staged), [ESLint CLI](https://eslint.org/docs/latest/use/command-line-interface)
- Duplication, dead code, boundaries and dependency versions: [jscpd](https://github.com/kucherenko/jscpd), [knip](https://knip.dev/), [madge](https://github.com/pahen/madge), [syncpack](https://syncpack.dev/), [ArchUnit](https://www.archunit.org/)
- Types and API compatibility: [TypeScript](https://www.typescriptlang.org/docs/), [japicmp](https://siom79.github.io/japicmp/)
- Tests and coverage: [Jest CLI](https://jestjs.io/docs/cli), [Cucumber](https://cucumber.io/docs/), [c8](https://github.com/bcoe/c8), [Pitest](https://pitest.org/)
- Branch and analysis gates: [SonarCloud](https://docs.sonarsource.com/sonarqube-cloud/), [Qodana](https://www.jetbrains.com/help/qodana/), [CodeQL](https://codeql.github.com/docs/), [GitHub reusable workflows](https://docs.github.com/en/actions/how-tos/reuse-automations/reuse-workflows)
