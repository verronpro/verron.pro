---
layout: article
title: "Vermail: Deriving Conversations from Broken Chains"
date: 2026-12-14 09:00:00
categories: [ vermail ]
tags: [ vermail, threading, algorithms, bdd, java ]
author: Joseph
description: >
  Email replies arrive with their threading headers stripped — 97% of the messages I measured
  carry no chain at all. How Vermail's derivation kernel still groups a mailbox into
  conversations: union-find with alias nodes, cycles recorded not invented, forks for narrower
  replies.
toc: true
---

Vermail derives conversations from `References` and `In-Reply-To` — the message-id chains email
has used for threading since the nineties. Before designing anything around them, I measured how
often real mailboxes actually contain them. The answer shapes every design decision below, so it
had to be measured, not assumed: **73 of 75 messages in my Gandi INBOX — 97% — carry no reference
chain at all.** After generating known-reply traffic between two Gandi accounts, the ratio barely
moved: 76 of 80. A 163 (Coremail) mailbox audited even emptier — zero chain evidence anywhere.
The replies with "Re:" subjects arrive stripped, because the sending client or an intermediary
removed the headers. Email threading is mostly guesswork in the wild, and any conversation system
built only on the chain would render almost every mailbox as singletons.

So the design question becomes: given that the chain is *usually broken*, what does it mean to
derive conversations from it honestly? Vermail's answer is a pure kernel that groups what the
headers *say*, records what they contradict, and refuses to invent what they don't.

## The shape of the kernel

`ConversationDeriver` is union-find over message-id hops. Every stored copy is a node named for
its message identity; every message id the headers mention — held or not — is an *alias node*:

```java
private static String messageNode(MessageIdentity identity) {
    return "m:" + identity.value();
}

private static String aliasNode(String messageId) {
    return "h:" + messageId;
}
```

Each copy unions with its own id's alias and with every id in its chain. The interesting cases
fall out of that one mechanism:

**A chain that names an ancestor we don't hold.** Mail arrives out of order and partial; a reply's
`References` lists ids that are simply not in the mailbox. The alias node exists anyway, so two
messages that both reference the same missing parent still land in one group. What we hold is
grouped by what the headers say, not by what we can prove exists. No special case, no
reconstruction — absence is just another node.

**Cycles.** Self-references and mutual references terminate, and the termination is *recorded* as
a `Cycle` in the result. The kernel never invents history to break a loop and never drops the
evidence; the caller decides what a cycle means.

**Narrower replies.** The one place the kernel *cuts* instead of joins. ADR-0015 decision 15
ruled that a reply sent to fewer recipients than its parent is a fork, not a continuation. The
predicate is deliberately small:

```java
/**
 * Decision 17's per-message fact: the child's To/Cc audience is a non-empty
 * strict subset of its parent's.
 */
private static boolean narrower(Set<String> child, Set<String> parent) {
    if (child.isEmpty()) {
        return false;
    }
    if (parent.isEmpty()) {
        return false;
    }
    if (!parent.containsAll(child)) {
        return false;
    }
    return parent.size() > child.size();
}
```

The reply-all is the conversation; the aside trimmed from it becomes its own thread, linked back
to the parent's through a `Fork` record. Local split/merge pins (`ConversationOverrides`) are
applied last, so a human can overrule the derivation without the kernel knowing why.

## A mailbox, walked

Five messages as the store holds them — ids shortened to their local parts, audience meaning the
To/Cc addresses:

1. `a` — A writes to B and C: "Lunch tomorrow?" (no chain; own id `a`; audience {B, C})
2. `b` — B replies to all: `References: a` (audience {A, C})
3. `c` — A replies to all: `References: b a` (audience {B, C})
4. `d` — B trims the reply down to C alone: `References: c b a` (audience {C})
5. `e` — C replies to A and B: `References: missing b a` — the oldest ancestor `missing`
   never arrived (audience {A, B})

The derivation, in order:

- **Copies collapse.** None here, but a sent copy and its returned duplicate are already one
  identity with two copies before any grouping starts.
- **Parents resolve.** Each reply's `answers` id (the last reference, or `In-Reply-To`) is looked
  up among held messages. `d` and `e` both answer `a` — message 1.
- **The fork cuts.** `d`'s audience {C} is a non-empty strict subset of its parent's {B, C}:
  `narrower` fires, so `d` is *excluded* from the union step and becomes its own conversation,
  recorded as a `Fork` linking it back to message 1's group.
- **The chain joins, including absence.** `a`, `b`, `c` and `e` union with their own-id aliases
  and every id in their chains. `e` references `missing`, which names no held message — the
  alias node `h:missing` exists anyway, holding a place for mail the mailbox will never contain.
- **Components become conversations.** One component holds `a`, `b`, `c`, `e`; the other holds
  `d` alone. The result is two conversations and one fork — no cycles, nothing invented.

That is the whole algorithm: nothing here is email-specific beyond the two headers it reads. The
same kernel would derive threads from any store that can answer "who does this item reference,
and who received it".

## Spec first, kernel two weeks later

The preview spec (`docs/behavior/conversation/threading-identity.feature`) was written two weeks
before the kernel existed, in a suite where 17 of 19 feature files are executable. Scenarios for
parts that don't exist yet are marked `@kernel-pending` and excluded from the green count — the
marker names exactly what is missing, so "spec written, kernel pending" is a state the build
expresses, not a note in someone's head. The kernel's 22 unit tests pin the edges by name:
`aSelfReferenceTerminatesWithoutInventingHistory` and friends. The tests are the ADR's
decisions, restated so they can fail.

## What stays out

The obvious repair for the 97% is subject normalization — "Re: X" joins "X". It stays unshipped.
Automated mail writes "Re:" and "Fwd:" subjects too, and folding a newsletter into a thread it
was never part of is worse than a singleton, so the repair waits for a no-chain classifier that
can tell human replies from automated mail. A message with no usable chain is, for now, its own
conversation — the kernel would rather be visibly incomplete than confidently wrong.
