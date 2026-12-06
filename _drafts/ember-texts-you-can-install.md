---
layout: article
title: "Ember: Texts You Can Install, Not Just Ship"
categories: [ emberzi ]
tags: [ emberzi, react-native, content, cdn, versioning ]
author: Joseph
description: >
  Ember's reader texts leave the binary: one installable format, bundled plus installed channels,
  and a content-derived version that is twelve hex characters of sha256.
toc: true
---

Reader texts used to be compiled assets: fixing a typo meant a new app release, a store review,
and a week of waiting. Amendment 19 to the reader ADR moves them out of the binary — texts become
**installable**, delivered like the packages they sit beside.

## One format, two channels

Every text is an `ember.reader-texts.v1` document. The reader sees the union of two channels:
**bundled** texts that ship in the app, and **installed** texts that arrive from the CDN. A text
may exist in both; installation wins. Nothing about the reader's contract changes — what changes
is where the bytes come from and when they can change.

## The version that computes itself

Installed content lives or dies by versioning, and hand-maintained version strings rot. So an
installable text's version is **derived from its content**: twelve hex characters of the sha256 of
the text's rows, with an optional explicit `id`/`version` header for cases where identity and
content hash must diverge.

The property this buys is quiet and lovely: a rebuild without a text change is byte-identical —
same hash, same version, no phantom update, no diff churn. Republishing is atomic per file, and
the reader can always answer "which exact rows am I reading?".

## Why it had to come before purchases

The installable-texts format landed just before the paid-levels decision, and it is the road the
paid texts travel: an entitlement grants a download, the download installs through exactly this
format, and a refund's uninstall is simply the reverse of an install. Content delivery, paid or
free, is one mechanism — which is also why a content fix is a CDN republish and never an app
release.

## Questions for Joseph (delete before publishing)

1. Alternate Ember post. It's the natural prequel to the purchase post — before it in the
   calendar?
2. Is the sha256-of-rows detail exact as stated (12 hex of rows' hash), or does the header
   id/version case change the formula?
3. Should the post mention the two-a-day reader cap and that installs don't touch it, or is that
   purchase-post territory?
4. Any word count/length cap you want on this one? It risks being the shortest of the set.
