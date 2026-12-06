---
layout: article
title: "Ember: Share Cards Drawn, Not Photographed"
categories: [ emberzi ]
tags: [ emberzi, react-native, svg, expo, architecture ]
author: Joseph
description: >
  Ember's share-your-progress cards are drawn as SVG scenes and rasterized with Svg.toDataURL —
  no view-shot, no photo permissions, no custom native modules, and a screenshot bug that never
  ships.
toc: true
---

Ember's share cards needed to become images: a Today card, a done board, the session mosaic, ready
for the OS share sheet and for WeChat, where a picture travels better than text.

The obvious tool is a screenshot library — render the React tree, snap it, share the PNG. The ADR
rejected that path, and the reason is the whole post.

## The ruling

The cards are **drawn as SVG scenes** with `react-native-svg` — already in the app for the session
track — then rasterized through the library's own `Svg.toDataURL()`. The PNG is cached via
`expo-file-system` and handed to the OS share sheet via `expo-sharing`. Card size is 1080×1920:
a 360×640 scene at 3×.

Zero custom native modules. No prebuild, no change to the release procedure, no photo-library
permission, and — the part I care most about — no screenshot bug. A screenshot captures whatever
the view hierarchy happens to be doing: a half-completed animation, an overlay, an off-screen
element. A drawn scene captures *exactly what the code says*, on every device, every time.

The cost is fidelity discipline: the share card must match what the user sees on the Home page.
The Today card reads the same grades expression the page uses, deduplicated per card, worst grade
if a card was re-graded — same input, same squares, because a share card that disagrees with the
app is a bug the user can see with their own eyes.

## Text twins

For places where text beats pixels — pasting into a chat, accessibility — every image card has a
clipboard twin: the same model rendered as words via `expo-clipboard`. One model in `srs-core`, two
renderings, no drift between them by construction.

## The grain that wasn't free

The beauty pass wanted paper texture — a grain overlay on the manuscript-paper grid.
`react-native-svg` 15 has no `FeTurbulence`, so the grain ships as a **pre-baked tiled vector
pattern** built from the design tokens. Feasibility was measured on device before committing:
161 frames rendered, 6.83% janky, against a control run of 157 frames at 10%. A decorative
feature that cannot show it is cheap doesn't ship.

Same discipline for the ruled paper: 1 px `page.line` edges, `page.cell` ground, inset fills, and
**no corner rounding** — the old 6 px-radius tile is gone, because manuscript paper has square
cells.

## Questions for Joseph (delete before publishing)

1. Alternate Ember post — pairs naturally right after the mosaic post (the share card draws the
   same mosaics). Preferred position?
2. Should the measured jank numbers stay (they're from your device runs) — and are they OK to
   publish as-is?
3. Include the rejected-options paragraph (react-native-view-shot, media library, photo
   permission) explicitly, or keep only the chosen design?
4. Any code excerpt wanted from `shareImage.ts` (the toDataURL→cache→share pipeline)?
