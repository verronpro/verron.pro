---
layout: article
title: "Vermail: The Header IMAP Forgot"
categories: [ vermail ]
tags: [ vermail, imap, email, threading, sqlite ]
author: Joseph
description: >
  RFC 3501's ENVELOPE carries cc and in-reply-to but not References. Capturing the threading
  headers without a second fetch, and storing them without tripping over SQLite's keywords.
toc: true
---

To thread conversations, Vermail needs three headers per message: `References`, `In-Reply-To`, and
`Cc` (for audience facts). Two of them come free. One does not.

## What ENVELOPE gives and withholds

RFC 3501's `ENVELOPE` response carries `Cc` and `In-Reply-To` — they arrive with the envelope, no
extra cost. `References` is not in the envelope structure. The naive fix is a second fetch per
message: another round trip per mailbox, doubled latency, doubled server load.

The actual fix is a named-header fetch item batched into the same round trip:

```
BODY.PEEK[HEADER.FIELDS (References In-Reply-To)]
```

Both the full-fetch profile and the state-diff profile include it, so one request carries the
envelope and the two named headers together. Two details make it correct rather than merely fast:
`PEEK` (not the bare `BODY[...]`) plus a read-only examine session, so asking for a header never
moves the `\Seen` flag; and the captured facts must survive flag deltas — a flag change updates
flags and *preserves* the threading headers, because a flag change must not silently unthread a
conversation.

## Storing them without tripping over SQL

The store gained three nullable columns in schema v7: `cc`, `in_reply_to`, and
`references_header`. That last name is deliberate: `REFERENCES` is a SQLite keyword, and naming a
column after it is a bug you discover at migration time. Schema changes are forward-only;
envelopes captured before v7 load with empty facts.

## The bound that truncates from the left

Hostile senders routinely violate RFC 5322's line limits, and a mailbox-sized `References` header
must not be stored whole. The capture bound is 8192 characters per threading header, applied after
collapsing folded whitespace. The interesting decision is which end survives:

```java
/** ... truncated from the left so the most recent message ids survive. */
public static String bounded(String raw) { ... }
```

The chain is read right to left — the last hop is `In-Reply-To`, the earliest hops are the
thread's remote past. Truncating from the left keeps the most recent end, which is what the
derivation kernel actually groups by. A chain cut from the right would keep the ids we can no
longer connect to anything and drop the ones we could.

## Questions for Joseph (delete before publishing)

1. Alternate for the Vermail slot — run after (or instead of) "Threading Is Mostly Guesswork".
   Preferred order?
2. Include the `HEADER.FIELDS` wire excerpt for both fetch profiles, or one is enough?
3. Should the `FlagChanges.appliedTo` fix (flag deltas preserving facts) be its own section or a
   paragraph in the round-trip section?
4. Any provider gotchas from live testing of this capture worth a sentence?
