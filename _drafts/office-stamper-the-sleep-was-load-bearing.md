---
layout: article
title: "office-stamper: The Sleep Was Load-Bearing"
categories: [ office-stamper ]
tags: [ office-stamper, java, testing, gc, sonar ]
author: Joseph
description: >
  A linter flagged Thread.sleep in a GC regression test. Removing it broke CI, because the sleep
  was masking a real race between a cleared WeakReference and the pool that holds it.
toc: true
---

`OpenPackage`'s document pool went fully weak in v3.9: an outer `WeakHashMap`, weak part keys, and
the documents themselves held through `WeakReference`. Because a `Part` strongly refers back to its
package, only true weakness proves the pool lets go.

The regression test drops a document, forces GC, and asserts two things: the reference cleared, and
the pool's size came back to baseline. An early version gave the collector room to work with a
`Thread.sleep`. Sonar flagged it, **S2925**, don't sleep in tests. The sleep looked exactly like the
thing linters exist to remove. I removed it.

## What the sleep was masking

CI failed: `expected 0 but was 1`. That was a real race the sleep had been hiding, not flaky
hardware.

Clearing a `WeakReference` and the JVM reference-handler thread enqueueing it into the pool's
`WeakHashMap` queue are two different moments. And `WeakHashMap` only expunges stale entries when
the map is accessed. Between "the document became collectable" and "the pool actually shrank" there
is an asynchronous gap. A bare loop that checks the reference can pass while the pool still holds
the ghost.

## The fix: assert both invariants

```java
for (var i = 0; i < 50 && (reference.get() != null || poolSize() != expectedPoolSize); i++) {
    System.gc();
}
assertNull(reference.get(), "the document was not collectable");
assertEquals(expectedPoolSize, poolSize(), "the pool must not retain dropped documents");
```

The loop waits for both signals, the reference cleared and the pool size back to baseline. The
loop's own access to the pool is what lets `WeakHashMap` expunge. No wall-clock slack, no
`Thread.sleep`. The second assertion is the thing the sleep was doing implicitly.

## The coda: the pool was shared

Even with the dual-signal loop, the test could lose the race. The static pool still counted the
previous test's document when this test measured its baseline. Later GC then expunged that stale
entry together with the new document, so the pool fell below the stale baseline and the test failed
with `expected 1 but was 0`. A rerun was the short-term answer.

The real fix came later. Commit `2ab8486d` added a `@BeforeEach` hook that clears the shared pool
before every `OpenPackageTest`. The dual-signal loop stayed. A GC test that fails once in a blue
moon and passes on rerun is telling the truth about nondeterminism, but a failing baseline caused by
the previous test is a bug, and the pool is now empty at the start of each test.
