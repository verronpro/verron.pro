---
layout: article
title: "Vermail: Deriving Conversations from Broken Chains"
categories: [ vermail ]
tags: [ vermail, threading, algorithms, bdd, java ]
author: Joseph
description: >
  The derivation kernel groups messages into conversations when the reference chains are broken,
  a lineage it doesn't hold, or loop. Union-find with alias nodes, cycles recorded not invented,
  and forks for narrower replies.
toc: true
---

The audit told me chains are mostly missing (see the previous post). The kernel still has to make
conversations out of what *is* there — which means handling broken chains honestly.

## The shape of the kernel

`ConversationDeriver` is union-find over message-id hops. Each message is a node; a `References` or
`In-Reply-To` id union-finds sender and target. The interesting cases are all at the edges:

**A chain that names an ancestor we don't hold.** Mail arrives out of order and partial; a reply's
`References` lists ids that are simply not in the mailbox. The kernel inserts *alias nodes* for
absent ancestors, so two messages that both reference a missing parent still group together. What
we hold is grouped by what the headers say, not by what we can prove exists.

**Cycles.** Self-references and mutual references terminate, and the termination is *recorded* as a
`Cycle` — the kernel never invents history to break a loop, and never drops the evidence.

**Narrower replies.** ADR-0015 decision 15 ruled that a reply sent to fewer recipients than its
parent is a fork, not a continuation: it is cut into its own conversation, linked back to the
parent's. The reply-all is the conversation; the private aside is its own thread.

**Sent copies.** A message you sent and the copy that came back are the same message twice. They
collapse for display but stay individually addressable — collapse is a view decision, not a store
decision.

## Spec first, kernel two weeks later

The preview spec (`docs/behavior/conversation/threading-identity.feature`) was written two weeks
before the kernel existed, as part of a suite where 17 of 19 feature files are executable. Scenarios
for the parts that don't exist yet are marked `@kernel-pending` and excluded from the green count —
the marker names exactly what is missing, so "spec written, kernel pending" is a state the build
expresses, not a note in someone's head.

The kernel's 22 unit tests pin the edges by name: `aSelfReferenceTerminatesWithoutInventingHistory`
and friends. The tests are the ADR's decisions, restated so they can fail.

## Questions for Joseph (delete before publishing)

1. Alternate for the Vermail slot — better run *after* "Threading Is Mostly Guesswork" and
   "The Header IMAP Forgot". Keep in the alternates pool?
2. Should a concrete grouping example (five messages, one broken chain, one fork) walk through the
   post as a running case?
3. Include `ConversationOverrides` (the manual merge/split surface) or is that a later post?
4. How deep into union-find mechanics — is the alias-node explanation enough for your readers?
