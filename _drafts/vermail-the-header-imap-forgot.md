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
`Cc` for audience facts. Two of them come free. One does not. The derivation those headers feed is
the subject of {% post_url 2026-12-14-deriving-conversations-from-broken-chains %}.

## What ENVELOPE gives and withholds

RFC 3501's `ENVELOPE` response carries `Cc` and `In-Reply-To`, so they arrive with the envelope at
no extra cost. `References` is not in the envelope structure. The naive fix is a second fetch per
message: another round trip per mailbox, doubled latency, doubled server load.

The actual fix is a named-header fetch item batched into the same round trip:

```
BODY.PEEK[HEADER.FIELDS (References In-Reply-To)]
```

The full-fetch profile walks a received-date window; the state-diff profile walks a MODSEQ search.
Both build their profile the same way and both add the named-header item through one helper:

```java
jakarta.mail.FetchProfile profile = new jakarta.mail.FetchProfile();
profile.add(jakarta.mail.FetchProfile.Item.ENVELOPE);
profile.add(jakarta.mail.FetchProfile.Item.FLAGS);
profile.add(IMAPFolder.FetchProfileItem.INTERNALDATE);
threadingHeaders(profile);
folder.fetch(window, profile);
```

Two details make it correct rather than merely fast. `PEEK`, not the bare `BODY[...]`, plus a
read-only examine session, so asking for a header never moves the `\Seen` flag. And the captured
facts must survive flag deltas. `FlagChanges.appliedTo` copies the threading headers through a
flag change, because a flag update must not silently unthread a conversation.

A provider can still strip the header on its way out. GreenMail proves our handling of the fetch and
nothing about what a provider returns. The 2026-11-29 Gandi measurement found no chain on 73 of 75
messages in `INBOX`, so the audit reports capture, not intent.

## Storing them without tripping over SQL

The store gained three nullable columns in schema v7: `cc`, `in_reply_to`, and
`references_header`. That last name is deliberate. `REFERENCES` is a SQLite keyword, and naming a
column after it is a bug you discover at migration time. Schema changes are forward-only, so
envelopes captured before v7 load with empty facts.

## The bound that truncates from the left

Hostile senders routinely violate RFC 5322's line limits, and a mailbox-sized `References` header
must not be stored whole. The capture bound is 8192 characters per threading header, applied after
collapsing folded whitespace. The interesting decision is which end survives:

```java
/** ... truncated from the left so the most recent message ids survive. */
public static String bounded(String raw) { ... }
```

The chain is read right to left. The last hop is `In-Reply-To`; the earliest hops are the thread's
remote past. Truncating from the left keeps the most recent end, which is what the derivation kernel
groups by. A chain cut from the right would keep the ids we can no longer connect to anything and
drop the ones we could.
