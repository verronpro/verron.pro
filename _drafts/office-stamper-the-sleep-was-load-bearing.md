---
layout: article
title: "office-stamper: The Sleep Was Load-Bearing"
categories: [ office-stamper ]
tags: [ office-stamper, java, testing, gc, sonar ]
author: Joseph
description: >
  A linter flagged Thread.sleep in a GC regression test. Removing it broke CI — because the sleep
  was masking a real race between a cleared WeakReference and the pool that holds it.
toc: true
---

The v3.9 memory-leak story ended with `OpenPackage`'s document pool going fully weak: an outer
`WeakHashMap`, weak part keys, and the documents themselves held through `WeakReference` — because
a `Part` strongly refers back to its package, only true weakness proves the pool lets go.

The regression test drops a document, forces GC, and asserts two things: the reference cleared, and
the pool's size came back to baseline. An early version gave the collector room to work with a
`Thread.sleep`. Sonar flagged it — **S2925**, don't sleep in tests. The sleep looked exactly like
the thing linters exist to remove. I removed it.

## What the sleep was masking

CI failed: `expected 0 but was 1`. Not flaky hardware — a real race the sleep had been hiding.

Clearing a `WeakReference` and the JVM reference-handler thread *enqueueing* it into the pool's
`WeakHashMap` queue are two different moments. And `WeakHashMap` only expunges stale entries when
the map is *accessed*. Between "the document became collectable" and "the pool actually shrank"
there is an asynchronous gap, and a bare loop that checks the reference can pass while the pool
still holds the ghost.

## The fix: assert both invariants

```java
for (var i = 0; i < 50 && (reference.get() != null || poolSize() != expectedPoolSize); i++) {
    System.gc();
}
assertNull(reference.get(), "the document was not collectable");
assertEquals(expectedPoolSize, poolSize(), "the pool must not retain dropped documents");
```

The loop waits for *both* signals — reference cleared **and** pool size back to baseline — and the
loop's own access to the pool is what lets `WeakHashMap` expunge. No wall-clock slack, no
`Thread.sleep`; the second assertion is the thing the sleep was doing implicitly.

## The coda: it can still lose the race

Even with the dual-signal loop, the test can occasionally lose against a GC that runs on its own
schedule — one CI lane failed it once on an identical tree that another lane passed. The remedy
was a rerun, not a code change: a GC test that fails once in a blue moon and passes on rerun is
telling the truth about nondeterminism, and wrapping it in more machinery would only move the
flakiness somewhere worse.

## Questions for Joseph (delete before publishing)

1. Alternate office-stamper post. Slot it anywhere the calendar has room — Dec 21 backup?
2. Should it explicitly link back to the v3.9 memory-leak post as its prequel?
3. Include the S2925 rule reference, or keep Sonar unnamed to keep the post linter-agnostic?
4. The rerun-coda paragraph: honest texture or does it undercut the fix's credibility?
