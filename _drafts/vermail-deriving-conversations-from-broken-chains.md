---
layout: article
title: "Vermail: Deriving Conversations from Broken Chains"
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
had to be measured, not assumed: **73 of 75 messages in my main INBOX — 97% — carry no reference
chain at all.** After generating known-reply traffic between two accounts, the ratio barely moved:
76 of 80. The replies with "Re:" subjects arrive stripped, because the sending client or an
intermediary removed the headers. Email threading is mostly guesswork in the wild, and any
conversation system built only on the chain would render almost every mailbox as singletons.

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
/** Decision 17's per-message fact: a non-empty strict subset of the parent's To/Cc audience. */
private static boolean narrower(Set<String> child, Set<String> parent) {
    return !child.isEmpty() && !parent.isEmpty() && parent.containsAll(child) && parent.size() > child.size();
}
```

The reply-all is the conversation; the private aside cut from it becomes its own thread, linked
back to the parent's. A five-message group with one narrower reply derives as two conversations
and one `Fork` record — which is exactly the shape you want for a mailbox you actually read.

**Sent copies.** A message you sent and the copy that came back are the same message twice. They
collapse for display but stay individually addressable — collapse is a view decision, not a store
decision, so the kernel takes copies and yields one `Message` per identity with its copies intact.

Everything is pure and Android-safe: no I/O, no bodies, no provider names. The account boundary
is an argument, never a lookup. Local split/merge pins (`ConversationOverrides`) are applied
last, so the human can overrule the derivation without the kernel knowing why.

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

## Questions for Joseph (delete before publishing)

1. Dec 14 slot, replacing the shelved audit post — OK?
2. Keep the audit number (73/75, 97%) as the opener without naming Gandi/163 anywhere?
3. The running example is folded into the narrower-replies paragraph ("five-message group with
   one narrower reply") — enough, or do you want a fuller walked example?
4. `ConversationOverrides` gets one sentence here; worth expanding or saving for a later post?
5. The audit draft stays shelved in _drafts/ as raw material (the 163 "Unsafe Login" story is
   the seed of a future short post) — or delete it from the repo?
