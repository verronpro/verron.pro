---
layout: article
title: "Ember字: What Delete Left Behind"
date: 2026-12-13
categories: [ emberzi ]
tags: [ emberzi, privacy, accounts ]
author: Joseph
description: >
  The app said the account was erased. The handler had rewritten the email and revoked sessions,
  but the password hash and tokens stayed. What one transaction now removes, and the anonymous row
  that deliberately remains.
toc: true
---

The Delete account screen in Ember字 said the data was erased. The handler did two things: it
rewrote the email address and revoked the sessions. The password hash, the session rows and the
email tokens stayed in the database.

The copy and the rows disagreed.

## Why not simply delete everything

ADR-0094 keeps an entitlement history so refunds and fraud checks can be reviewed after an account
goes away. The privacy policy says so. A handler that removed every trace of the account would
break a promise made in the other direction.

The two commitments can both hold. Personal data goes. An anonymous record of what was bought
stays, with no way back to the person.

## The transaction

`DELETE /v1/account` now runs in one transaction:

- sessions and email tokens are deleted;
- the password hash and the verification are wiped;
- the email is freed.

An anonymous row keeps the entitlement history. Migration 003 applies the same scrub to accounts
deleted before the fix, so the earlier deletions are not left behind as a special case.

The unit suite passes 34 out of 34, with the handler test checking the wiped row and the kept
history. The Postgres suite passes 7 out of 7 on PG 16.

## The part still open

A deletion endpoint is a promise about rows, not about the wording on a screen. Joseph has one plan
entry left: align the app's Delete account copy with what the handler now does.
