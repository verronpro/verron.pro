---
layout: article
title: "Ember: A Purchase Belongs to the Account, Not the Store"
categories: [ emberzi ]
tags: [ emberzi, android, billing, architecture, adr ]
author: Joseph
description: >
  Ember's paid levels are entitlements on an email account, not store receipts. One SKU per level,
  a gated CDN checked by ForwardAuth, refunds that uninstall packages — and a bundle that stops
  shipping content in the binary at all.
toc: true
---

Ember went from free app to paid product this quarter, and the ruling that shaped everything is in
the ADR's title: **the entitlement subject is the account, not the store receipt.**

## What is paid

Everything for levels 3 to 7+: the in-house texts, the vocabulary deck and the grammar package of
each level. Free stays: vocabulary L1–2, grammar L1–2, texts L1–2. Pricing is one SKU per level —
€3 for level 3, rising by €1 per level — and a level's three artifacts are bought together,
installed together.

## The bundle stops at Level 2 — for everything

The sharpest cut in the record is not about payment at all. Nothing above Level 2 ships in the
binary anymore, **including content that is free by licence**. The L3+ public-domain texts are
freely downloadable from the CDN — unauthenticated, the manifest's `paid` flag decides whether a
token is required — but never bundled by default. Two sentences that used to be the same sentence
are now different: "free" and "in the binary". The binary stops growing with the corpus, and a
content fix becomes a CDN republish instead of an app release and a store review.

## Buying anywhere, using everywhere

Play Billing on the Play build; a merchant-of-record web checkout — Paddle, settled for collecting
and remitting VAT worldwide — for the website, alternative stores and sideloaded builds. The
purchase never becomes the entitlement: the store receipt is evidence the account service records
against the account. The web checkout mails license codes; the app has a redeem field; codes work
everywhere (redemption exists, advertising it on Play does not — steering rules).

For Play Billing the app uses `expo-iap`, pinned, behind a one-file seam (`lib/accounts/purchases.ts`)
so nothing outside that file imports the SDK. A hand-rolled Kotlin module was rejected on
maintenance grounds; react-native-iap was rejected for a Nitro C++ toolchain dependency an Expo
app gains nothing from.

## The delivery path

Downloads are authorized by a short-lived JWT listing owned level SKUs, checked by Traefik's
ForwardAuth. One host, two admission rules: `paid: false` artifacts serve to anyone, `paid: true`
paths answer 401 without a valid token.

And staying owned is revalidating: on a quiet cadence the app re-checks entitlements, and a refund
**uninstalls that level's paid packages** on the next revalidation, with a single explanation in
the Library. That is lossless for what the learner knows — progress is never written into a
package, so uninstalling removes content, never knowledge.

## Why email-only accounts

The learners are non-Chinese; the accounts are email + verification mail. That is *more*
Mainland-friendly than any OAuth: no Google sign-in (unreachable behind the GFW), no
Google-hosted assets or reCAPTCHA anywhere in the auth path, and QQ/163/126 mail receive the
verification mail fine. The account is also the substrate for what comes later — the teacher
platform's seats, progress sync across devices. One registry, modeled as entitlements from the
start, so a future subscription module is a new SKU row, not a new architecture.

## Questions for Joseph (delete before publishing)

1. Target week: Dec 28. OK?
2. Sensitivity: the post names prices, the Paddle decision, and the GFW reasoning. All publishable,
   or should the GFW paragraph be softened/generalized?
3. Should the work split (your app-side work vs the off-device services) appear, or is the post
   about the architecture only?
4. Do you want the Stage 0–7 plan timeline referenced, or the post purely as the decision record?
5. The refund-uninstall semantics deserve a paragraph of their own — does the current draft over- or
   under-explain it?
