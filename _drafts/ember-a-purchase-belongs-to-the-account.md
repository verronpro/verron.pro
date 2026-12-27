---
layout: article
title: "Ember: The Account Owns the Entitlement"
categories: [ emberzi ]
tags: [ emberzi, android, billing, architecture, adr ]
author: Joseph
description: >
  Ember's paid levels are entitlements on an email account, not store receipts. One SKU per level,
  a gated CDN checked by ForwardAuth, refunds that uninstall packages, and a bundle that stops
  shipping content in the binary at all.
toc: true
---

Ember went from free app to paid product this quarter, and the ruling that shaped everything is in
the ADR's title: **the entitlement subject is the account, not the store receipt.**

## What is paid

Everything for levels 3 to 7+: the in-house texts, the vocabulary deck and the grammar package of
each level. Free stays: vocabulary L1–2, grammar L1–2, texts L1–2. Pricing is one SKU per level,
€3 for level 3 rising by €1 per level. A level's three artifacts are bought together, installed
together.

## The bundle stops at Level 2, for everything

The sharpest cut in the record is not about payment at all. Nothing above Level 2 ships in the
binary anymore, **including content that is free by licence**. The L3+ public-domain texts are
freely downloadable from the CDN without a token, because the manifest's `paid` flag decides
admission. They are never bundled by default. Two sentences that used to be the same sentence are
now different: "free" and "in the binary". The binary stops growing with the corpus, and a content
fix becomes a CDN republish instead of an app release and a store review.

## Buying anywhere, using everywhere

Play Billing on the Play build. A merchant-of-record web checkout in Paddle, which collects and
remits VAT worldwide, serves the website, alternative stores and sideloaded builds. The purchase
never becomes the entitlement: the store receipt is evidence the account service records against
the account. The web checkout mails license codes and the app has a redeem field. Codes work
everywhere. On Play the app may redeem them but must not advertise them, because of the steering
rules.

For Play Billing the app uses `expo-iap`, pinned, behind a one-file seam (`lib/accounts/purchases.ts`)
so nothing outside that file imports the SDK. A hand-rolled Kotlin module was rejected on
maintenance grounds. react-native-iap was rejected for a Nitro C++ toolchain dependency an Expo
app gains nothing from.

## The delivery path

Downloads are authorized by a short-lived JWT listing owned level SKUs, checked by Traefik's
ForwardAuth. One host, two admission rules: `paid: false` artifacts serve to anyone, `paid: true`
paths answer 401 without a valid token.

A republish is trusted only after `validateManifest` accepts it, and the prune that follows removes CDN records the manifest no longer lists. Sideloaded local packages are never pruned. Readability follows the text package's own status, installed or updateable, so an updated grammar file does not hide an owned level.

## What a refund removes

Staying owned is revalidating. On a quiet cadence the app re-checks entitlements. A refund revokes
the entitlement and the app **uninstalls that level's paid packages** on the next revalidation,
with a single explanation in the Library. That is lossless for what the learner knows. Progress is
never written into a package, so uninstalling removes content and never knowledge.

## What deletion removes

Account deletion makes the same distinction at the row level. The screen used to say the data was erased while the handler only rewrote the email and revoked sessions, leaving the password hash, session rows and email tokens in Postgres. `DELETE /v1/account` now runs in one transaction: sessions and email tokens go, the password hash and verification are wiped, and the email is freed. An anonymous row keeps the entitlement history so refunds and chargebacks still have an answer. Migration 003 applies the same scrub to accounts deleted before the fix. The handler test checks the wiped row and the kept history; 34 out of 34 unit tests and 7 out of 7 Postgres tests pass on PG 16.

## Why email-only accounts

The learners are non-Chinese and the accounts are email plus verification mail. That is *more*
Mainland-friendly than any OAuth. There is no Google sign-in, which is unreachable behind the GFW,
no Google-hosted assets or reCAPTCHA anywhere in the auth path, and QQ/163/126 mail receive the
verification mail fine. The account is also the substrate for what comes later: the teacher
platform's seats and progress sync across devices. One registry, modeled as entitlements from the
start, so a future subscription module is a new SKU row rather than a new architecture.
