---
layout: article
title: "Vermail: Threading Is Mostly Guesswork"
categories: [ vermail ]
tags: [ vermail, imap, email, threading, measurement ]
author: Joseph
description: >
  I measured the reference chains in real mailboxes before designing conversation threading.
  73 of 75 messages carried no chain at all. The measurement also found a provider that refuses
  a mailbox until the client identifies itself.
toc: true
---

Vermail derives conversations from `References` and `In-Reply-To`. Before designing the derivation
kernel around them, I wanted to know how often real mailboxes actually contain those headers. The
answer shapes everything downstream, so it had to be measured, not assumed.

## The audit

`ReferenceChainAudit` is a maintainer-run harness — never CI — that walks a real mailbox and
buckets every message by reference-chain depth: no chain, one hop, 2–5 hops, and so on. Against my
Gandi INBOX the headline number was brutal: **73 of 75 messages (97.3%) carry no reference chain at
all**. After generating fixture traffic between two accounts, the ratio barely moved: 76 of 80.

Two mailing-list-shaped messages had one hop. Everything else — the replies, the "Re:" subjects,
the conversations that clearly exist — arrived with no chain, because the sending client or an
intermediary stripped it.

## The provider that says no to the mailbox

163 (Coremail) taught a different lesson. LOGIN succeeded; `EXAMINE INBOX` answered:

```
NO Unsafe Login. Please contact kefu@188.com for help
```

The mailbox refuses a client that has not identified itself. The fix is RFC 2971's `ID` command —
announced once per connection, capability-gated (only when the server advertises `ID`), with no
personal fields, and a refusal that never fails the operation. After the handshake, `EXAMINE`
opened in 1.3 seconds. The folder I audited turned out to be empty — zero chain evidence — which
is itself a finding about where the interesting mail lives.

A small human beat: the terminal could not render the CJK folder names, so the audit selects
folders by index.

## Measure twice

The first audit run had a bug worth confessing: it bucketed no-chain messages as "2–5 hops",
because the bucket test was `0 <= 5`. The evidence file records the mistake and the rerun. A
measurement harness that never produces a surprising zero is not measuring.

## What the number means

If threading identity is *chain-only*, 97% of a real mailbox is singletons — every message its own
conversation. The obvious repair is subject normalization: "Re: X" joins "X". But that heuristic
needs a gate: automated mail — newsletters, alerts — writes "Re:" and "Fwd:" subjects too, and
folding a newsletter into a thread it was never part of is worse than a singleton. So the subject
repair stays unshipped until the no-chain classifier separates human replies from automated mail;
the audit harness grew a first classifier pass for exactly this purpose.

## Questions for Joseph (delete before publishing)

1. Target week: Dec 14. OK?
2. Is naming Gandi and 163/Coremail acceptable, or should the providers be anonymized?
3. The no-chain classifier work (`NoChainClass`/`ClassReason`) is still uncommitted in d:/mail —
   include it as "in progress" or leave it out of this post?
4. Do you want the exact bucket tables (the evidence-file numbers) reproduced, or just the 73/75
   headline?
5. Should the `ID` handshake get its own paragraph here, or is it worth splitting into the
   alternate "Unsafe Login" short post?
