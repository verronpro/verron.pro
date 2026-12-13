---
layout: article
title: "Ember: Texts You Can Install, Not Just Ship"
categories: [ emberzi ]
tags: [ emberzi, react-native, content, cdn, versioning ]
author: Joseph
description: >
  Ember's reader texts leave the binary in a format whose version is derived from content: twelve
  hex characters of the sha256 of the rows. A rebuild without a text change stays byte-identical.
toc: true
---

Reader texts used to be compiled assets. Fixing a typo meant a new app release, a store review,
and a week of waiting. Amendment 19 to the reader ADR moves them out of the binary. Texts become
**installable**, delivered like the packages they sit beside.

The part worth taking away is the version. It computes itself from the content, so a build that
changes nothing produces the same bytes and the same number. Hand-maintained version strings rot;
this one cannot.

## One format, two channels

Every text is an `ember.reader-texts.v1` document. The reader sees the union of two channels:
**bundled** texts that ship in the app, and **installed** texts that arrive from the CDN. A text
may exist in both, and installation wins. Nothing about the reader's contract changes. Only the
source of the bytes and the moment they can change move.

## The version that computes itself

An installable text's version is derived from its content. The pipeline writes the first twelve
hex characters of the sha256 of the packaged rows. The build script states the rule plainly: a
rebuild without a text change keeps the artifact byte-identical, and a corrected edition is a
genuinely new version. There are no phantom updates and no diff churn because the number is the
content.

The header also carries `id` and `version`. Both are optional at the format level, because bundled
packages carry neither and stay valid. An installable package must declare an `id`. The delivery
engine refuses one without it, since the index, the storage file and the uninstall path all hang
off that id. An explicit `version` is accepted as written. A missing version falls back to `'1'`,
and the manifest compares the stored value with the available one to answer "installed" or
"updateable". The content-derived value is a pipeline decision, not a rule the parser enforces on
every package.

## Why it had to come before purchases

The installable-texts format landed just before the paid-levels decision, and it is the road the
paid texts travel. An entitlement grants a download, the download installs through exactly this
format, and a refund's uninstall is simply the reverse of an install. Content delivery, paid or
free, is one mechanism. A content fix is a CDN republish and never an app release.
