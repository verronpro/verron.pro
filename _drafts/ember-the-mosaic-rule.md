---
layout: article
title: "Progress Bar as a Mosaic of Wedged Squares"
categories: [ emberzi ]
tags: [ emberzi, react-native, svg, design, ai ]
author: Joseph
description: >
  A progress bar for a Chinese-learning app, drawn like the copybook grid that teaches
  characters: ruled squares that wedge into halves, quarters and sectors. Part design story,
  part field report on building an interface with text-only AI agents.
toc: true
---

Ember's progress surfaces — the session bar, the done board, the Today page, the Today share
card — draw your graded cards as squares. One square, one card, until the surface cannot print
that many. At 401 cards, one square per card is a sheet three screens long; at 100 cards squeezed
into one row, the cells are 0.8 dp wide — thinner than a pixel, so the mosaic is gone rather than
small. The frame never grows; only the grain falls.

When the cards outnumber the squares, every full square takes the same **power-of-two** number of
cards: 2, 4, 8, 16. One factor for the whole mosaic — never a mix. The rest of this post is two
stories about the same rule: why a Chinese-learning app draws progress as ruled squares at all,
and what a week of building it with text-only AI agents taught me.

## Part I — squares that learned from the copybook

![A tianzige practice square holding 田, beside an eight-wedge grade square ruled the same way](/assets/images/ember-mosaic-tianzige.svg)

Children in China learn to write on 田字格: a square ruled with dashed centre lines, so every
stroke knows where it lives. Ember's review cards sit on that grid, its Today page is ruled like
稿纸 manuscript paper, and the progress marks inherited the metaphor: a square is a square, and
when it must hold more than one card it subdivides the same way the practice grid does — along
lines that are either ruled solid or dashed on the diagonal. The seams are cut in the surface
behind the square, so they read as the page showing through, not as another border.

Two cell families carry this. A **progress mark** (the session bar) is flat, one size for every
session — 18 dp, so legibility comes from size, never from capping a tier. A **manuscript cell**
(Home's page, the done board, the share card) has the ruled edge and no rounding. Same geometry,
two materials, one brand.

### The grain rule

The counting is a pure function in `packages/ui`, shared by all four surfaces. Here is its
whole shape, lightly renamed for the page:

```ts
/** The smallest power of two that fits `total` cards in `cells` squares. */
export function bucketFactor(total: number, cells: number): number {
  if (total <= 0 || cells <= 0) return 1;
  const cardsPerSquare = Math.ceil(total / cells);
  let factor = 1;
  while (factor < cardsPerSquare) {
    factor *= 2;
  }
  return factor;
}

export function bucketSpans(
  total: number,
  cells: number,
  factor = bucketFactor(total, cells),
): BucketSpans {
  const usedSquares = total <= 0 ? 0 : Math.min(cells, Math.ceil(total / factor));
  const spans = Array.from({ length: cells }, (_, square): readonly [number, number] => {
    if (square >= usedSquares) return [total, total];
    const firstCard = square * factor;
    const lastCard = Math.min(total, firstCard + factor);
    return [firstCard, lastCard];
  });
  return { factor, used: usedSquares, spans };
}
```

`bucketSpans` fills from the front and lets exactly one square run short: only the **last used**
square may trail blanks, and only its trailing wedges are empty. An earlier design spread the
remainder evenly across squares — the amendment that replaced it exists so blanks cannot look
like scattered unfinished work in the middle of a finished mosaic.

![A 23-card sitting at factor 4: five full squares, one short square with its blank on the right edge, one empty square](/assets/images/ember-mosaic-fill.svg)

Past eight cards per square the wedges stop subdividing: each wedge becomes the *modal* grade of
its share of cards — the grade most of them took, ties going to the worse. Modal, not worst: one
lapse among four good cards should not paint the whole bucket, because the mosaic is the shape of
the work, not a verdict on it. That is ergonomics too — the emotional kind.

### The ruling

The seams are data, one table beside the wedge paths. The two centre diagonals come first —
dashed, the 田字格 guide — and each tier states which of them it draws, plus any solid
axis-aligned seam:

```ts
/** The two centre diagonals, dashed: the copybook's 田字格 guide. */
const DIAGONALS: readonly WedgeBorder[] = [
  { d: 'M0 0L100 100', dashed: true },
  { d: 'M100 0L0 100', dashed: true },
];

/** The internal seams of each tier: axis-aligned solid, diagonals dashed. */
export const WEDGE_BORDERS: Record<2 | 4 | 8, readonly WedgeBorder[]> = {
  2: [{ d: 'M100 0L0 100', dashed: true }], // the one diagonal the halves share
  4: DIAGONALS,                             // quarters meet at the centre
  8: [...DIAGONALS,                         // sectors also show the ruled cross
      { d: 'M50 0L50 100', dashed: false },
      { d: 'M0 50L100 50', dashed: false }],
};
```

![One square per card, then two, four and eight wedges, then modal shares past eight](/assets/images/ember-mosaic-tiers.svg)

Since a later amendment, every square holding two or more cards shows its seams, even when all
its grades agree. The seams say "these are different cards", not "these grades disagreed". Plain
squares are reserved for the honest cases: zero cards, or exactly one.

## Part II — teaching geometry to a text-only apprentice

I built this with AI agents. Not autocomplete — full sessions of planning, implementation and
review delegated to a model that has never seen a screen. The design above took **seven
amendments in six days** to the architecture decision record, and each amendment is a scar from
something the text could not see.

The first failure was arithmetic hiding a visual bug. My agent happily implemented an even
spread of cards across squares — and the math was correct, and every eight-wedge square whose
even shares landed on five cards had three wedges no card would ever come for. Dead wedges,
symmetric, invisible in any log. I saw them on the device and ruled: five shapes only, blanks
gather on the right edge. (Amendments 1 and 4.)

Then the bar "restarted to fill from the middle". On a 100-card resumed session, the factor
followed the grades already issued, so every factor boundary shrank the filled width — thirteen
filled squares at factor 8, then seven at factor 7, then thirteen again. Each snapshot was
correct; the motion was wrong. Motion is the one thing neither the agent nor its tests can
perceive, because a wall of passing assertions renders nothing. The fix froze the factor with
the rest of the plan. (Amendment 5.)

The last class of failure was the platform lying to the browser. `vectorEffect=
"non-scaling-stroke"` — the standard way to keep a hairline a hairline — bakes the element's
transform matrix and resets it on Android; inside a nested SVG group, that stack is not
preserved. On device, every dashed diagonal of the share card stacked at its top-left corner,
and the marker ring drew half a square away from the wedge it should border — while the browser
dump rendered the identical scene perfectly. The fixes are all the same shape: stop trusting
transforms, bake the geometry into the path data itself. (Amendment 7 and two implementation
notes.)

The protocol that emerged is the interesting part. The agent implements exactly what the ADR
says — faithfully, literally, including its mistakes — so the text has to be exact, and every
amendment records its conflicts explicitly ("this clause supersedes that one, nothing else
changes"). That discipline kept seven rulings from tangling the code. The cost is that *I* became
the render loop: every geometry bug of the week was found by my eyes on a real device, reported
in prose, and turned into a ruling the agent could execute. The emulator is a sketch; the device
is the review.

What I take from the week: with text-only agents, the bottleneck is not code generation — it is
the missing feedback channel. The design survived because it was already a metaphor the learner
recognises (the copybook), already a pure function, and already documented as rulings with
recorded conflicts. When a rule can be stated that exactly, a model can build it — but only you
can tell it what the screen did.

## Questions for Joseph (delete before publishing)

1. Figures are generated from the production path data (`WEDGE_PATHS`/`WEDGE_BORDERS`), not
   device screenshots — OK, or do you want real device captures instead?
2. One article with two parts (my choice), or split into a design post and an AI-workflow post?
3. Title "Progress Bar as a Mosaic of Wedged Squares" — final, or another pass?
