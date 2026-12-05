---
layout: article
title: "Ember: The Mosaic Rule — a Square That Wedges"
categories: [ emberzi ]
tags: [ emberzi, react-native, svg, design, testing ]
author: Joseph
description: >
  One grade square stands for one card — until there are too many cards to print. The rule that
  keeps the mosaic readable: the frame never grows, only the grain falls, and every full square
  takes the same power-of-two number of wedges.
toc: true
---

Ember's progress surfaces — the session bar, the done board, the Today page, the Today share card —
draw your graded cards as squares. One square, one card, until the surface cannot print that many.
The rule that keeps this readable as a deck grows is written at the top of `bucketGrades.ts`:

> Pasting one square per card at 401 cards gives a sheet three screens long, and at 100 cards a
> track whose cells are 0.8 dp wide — thinner than a pixel, so the mosaic is gone rather than
> small. The frame never grows; only the grain falls.

When the cards outnumber the squares, every full square takes the same **power-of-two** number of
cards: 2, 4, 8, 16. One factor for the whole mosaic — never a mix.

## Wedges, seams, and the fill order

A square holding two cards splits on the diagonal; three or four split into quarters; five to eight
into eight compass sectors. Past eight, the wedges stop subdividing: each wedge becomes the *modal*
grade of its share of cards — the grade most of them took, ties going to the worse. Modal, not
worst: one lapse among four good cards should not paint the whole bucket, because the mosaic is the
shape of the work, not a verdict on it.

The seams are ruled like a copybook: axis-aligned boundaries solid, diagonals dashed — the 田字格
guide under every Chinese character. And since Amendment 3, every square holding two or more cards
shows its seams, even when all its grades agree. Plain squares are reserved for the honest cases:
zero cards, or exactly one.

The fill runs from the front, left half first, right half last, top to bottom. Only the **last used
square** may be short, and only its trailing wedges are blank. An earlier design spread the
remainder evenly across squares; the amendment that replaced it exists so blanks cannot look like
scattered unfinished work in the middle of a finished mosaic.

## Two device bugs the emulator never showed

The wedge geometry is SVG, and SVG on a real Android device is not quite SVG in a preview.

`vectorEffect="non-scaling-stroke"` — the standard way to keep a hairline a hairline — reset the
native CTM on device, stacking every dashed diagonal at the card's top-left corner. The fix was to
give up on the attribute and pre-scale the stroke widths. Separately, the session bar's ring was
clipped in half at viewport edges; the fix baked the inset into the path data itself
(`translate(8 8) scale(0.84)`), so the path carries its own margin.

Both fixes landed the same day, both found only on device. The rule I took from it: for stroke
geometry, the emulator is a sketch, the device is the review.

## What a sitting looks like, end to end

The same geometry serves four surfaces with different needs. The session bar freezes its cell count
from the study plan, so a growing grade list cannot shrink the filled width. The done board and the
Today page take the factor that fits what they draw. The Today share card re-uses the exact grades
expression the Home page uses, so the picture you share is the picture you had. One rule, four
surfaces, zero special cases — that was the point of writing it as a pure function in
`packages/ui` instead of four implementations in app code.

## Questions for Joseph (delete before publishing)

1. Target week: Dec 7 (first forward slot). OK?
2. Do you want figures — actual mosaic screenshots for the 1/2/4/8 tiers and the seam ruling? I'd
   need them from you or a device screenshot.
3. Should the amendment history (7 amendments in 7 days) be narrated as a story, or suppressed in
   favor of only the final rule?
4. How much of `bucketSpans` should appear as code — just `bucketFactor`, or the fill function too?
5. Title: keep "The Mosaic Rule — a Square That Wedges", or match the release-log voice ("Grade
   squares got easier to read")?
