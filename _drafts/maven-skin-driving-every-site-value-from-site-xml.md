---
layout: article
title: "maven-skin: Driving Every Site Value From site.xml"
date: 2026-12-13
categories: [ documentation-as-code ]
tags: [ maven, documentation-as-code, ci ]
author: Joseph
description: >
  The skin carried ecosystem links, a Twitter handle and author names inside its templates.
  Moving them to site.xml changed no HTML. A separate regression showed what happens when a
  config block keeps its values but loses its shape.
toc: true
---

One skin generates the Maven sites for seven repositories here. Until 1.0.16 it also carried
Verron.pro-specific values inside its Velocity templates: the ecosystem links, the `@j_verron`
handle, the publisher and the author names. Reusing the skin meant editing the templates.

## Moving the values out

Everything site-specific now comes from `<custom>` in `site.xml`.

`<ecosystem>` renders the related-sites card from `<link href label>` entries and renders nothing
when the element is absent. `<social><twitterSite>` and `<social><locale>` replace the hardcoded
handle and locale, both omitted when unset. `<themeColor>` replaces the fixed colour. Structured
data reads the publisher from `<organization>` and the author from the first `<developer>`.

The skin's own `site.xml` declares the Verron.pro values. `installation.adoc` documents every
supported element. The generated HTML is unchanged apart from whitespace. That last point was the
acceptance test: a refactor of this size is only safe if the output stays put.

## The regression from the other side

A few months earlier, commit `f7f0d00f` flattened `<asciidoc><attributes>` into a bare
`<attributes>` block in the `maven-site-plugin` configuration on office-stamper. The values were
still there. The shape was not.

The Asciidoctor Doxia parser reads highlighting settings from `<asciidoc><attributes>`. A bare map
is exposed only as Velocity template properties, so `source-highlighter=coderay` never reached
Asciidoctor. The CodeRay-remap CSS shipped in maven-skin 1.0.15 had nothing to act on. Code blocks
on the published site went monochrome.

Restoring the `<asciidoc>` wrapper brought the token spans back. A clean JDK 25 `mvn -N clean site`
showed `#080` for keywords, `#777` for comments, `#339` for types and `#B44` for includes. Dark mode
coloured the code again.

## One idea, two directions

Both changes are about the same thing. Configuration is an interface with a shape, not a bag of
values. Moving values into `site.xml` works because the schema stayed intact. Flattening one block
broke highlighting without a warning, because every value was still present.

maven-skin's own POM still carries the flattened configuration from `87068f3`, on the same date as
the original. Its site has the same defect and needs its own fix.
