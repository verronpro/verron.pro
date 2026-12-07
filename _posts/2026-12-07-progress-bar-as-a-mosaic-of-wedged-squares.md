---
layout: article
title: "Progress Bar as a Mosaic of Wedged Squares"
date: 2026-12-07 09:00:00
categories: [ emberzi ]
tags: [ emberzi, react-native, svg, design, ai ]
author: Joseph
description: >
  A progress bar for a Chinese-learning app, ruled like the copybook grid that teaches
  characters, and the six days it took to build through rulings exchanged with text-only
  AI agents that have never seen a screen.
toc: true
---

The brief sounded trivial: draw progress as squares. Ember's review surfaces (the session bar,
the done board, the Today page, the Today share card) mark your graded cards one square each.
Then the numbers arrive. At 401 cards, one square per card is a sheet three screens long. At 100
cards squeezed into one row, each cell is 0.8 dp wide, thinner than a pixel, so the mosaic
disappears rather than shrinks. The frame never grows; only the grain falls.

I built the answer with AI agents. Whole sessions of planning, implementation and review went to
a model that has never seen a screen, and the design took seven amendments in six days to the
architecture decision record. Every amendment is a scar from something the text could not see.
This post is that week.

## Day zero: a metaphor to rule by

![A tianzige practice square holding 田, beside an eight-wedge grade square ruled the same way](/assets/images/ember-mosaic-tianzige.svg)

Before any geometry, I picked a metaphor the learner already owns. Children in China learn to
write on 田字格, a square ruled with dashed centre lines, so every stroke knows where it lives.
Ember's review cards sit on that grid and its Today page is ruled like 稿纸 manuscript paper, so
the progress marks inherit it: a square is a square, and when it must hold more than one card it
subdivides the way the practice grid does, along lines ruled solid or dashed on the diagonal.
The seams are cut in the surface behind the square, so they read as the page showing through
rather than another border.

Two cell families carry the metaphor. A progress mark (the session bar) is flat, one size for
every session: 18 dp, so legibility comes from size and never from capping a tier. A manuscript
cell (Home's page, the done board, the share card) has the ruled edge and no rounding. Same
geometry, two materials, one brand.

I wrote the counting down as a ruling and handed it over: when the cards outnumber the squares,
every full square takes the same power-of-two number of cards (2, 4, 8, 16). One factor for the
whole mosaic, never a mix. The agent implemented exactly what I wrote, and that was the problem.

## First scar: correct math, dead wedges

The agent's first build spread the cards evenly across squares. The math was correct. Every
eight-wedge square whose even shares landed on five cards had three wedges no card would ever
come for: dead wedges, symmetric, invisible in any log or test. I saw them on the device and
ruled: five shapes only, blanks gather on the right edge. (Amendments 1 and 4.)

The function that came out of that ruling is a pure function in `packages/ui`, shared by all
four surfaces. Here is its whole shape, lightly renamed for the page:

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

/** The card range one square holds: [first, last), or the empty span past the end. */
function squareSpan(
  square: number,
  usedSquares: number,
  total: number,
  factor: number,
): readonly [number, number] {
  if (square >= usedSquares) return [total, total];
  const firstCard = square * factor;
  const lastCard = Math.min(total, firstCard + factor);
  return [firstCard, lastCard];
}

export function bucketSpans(
  total: number,
  cells: number,
  factor = bucketFactor(total, cells),
): BucketSpans {
  const usedSquares = total <= 0 ? 0 : Math.min(cells, Math.ceil(total / factor));
  const spans = Array.from({ length: cells }, (_, square) =>
    squareSpan(square, usedSquares, total, factor),
  );
  return { factor, used: usedSquares, spans };
}
```

`bucketSpans` fills from the front and lets exactly one square run short. Only the last used
square may trail blanks, and only its trailing wedges are empty. The even spread it replaced
rested on a premise I had never written down, that unfinished work must read as unfinished.
Blanks scattered mid-mosaic look like abandon. Blanks on the right edge look like a page still
being written.

![A 23-card sitting at factor 4: five full squares, one short square with its blank on the right edge, one empty square](/assets/images/ember-mosaic-fill.svg)

Past eight cards per square the wedges stop subdividing. Each wedge becomes the modal grade of
its share of cards, the grade most of them took, ties going to the worse. Modal, rather than
worst: one lapse among four good cards should not paint the whole bucket, because the mosaic
shows the shape of the work, not a verdict on it. That is ergonomics of the emotional kind.

## The seams are data

The ruled lines are data, one table beside the wedge paths. The two centre diagonals come first,
dashed like the 田字格 guide, and each tier states which of them it draws, plus any solid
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

A later amendment made every square holding two or more cards show its seams, even when all its
grades agree. The seams say "these are different cards", not "these grades disagreed". Plain
squares are reserved for the honest cases: zero cards, or exactly one.

## Second scar: motion the tests cannot see

Then the bar "restarted to fill from the middle". On a 100-card resumed session, the factor
followed the grades already issued, so every factor boundary shrank the filled width: thirteen
filled squares at factor 8, then seven at factor 7, then thirteen again. Each snapshot was
correct and the motion was wrong. Motion is the one thing neither the agent nor its tests can
perceive, because a wall of passing assertions renders nothing. The fix froze the factor with
the rest of the plan. (Amendment 5.)

## Third scar: the platform lied

The last class of failure was the browser being told lies about geometry. `vectorEffect=
"non-scaling-stroke"` is the standard way to keep a hairline a hairline. It bakes the element's
transform matrix and resets it on Android, and inside a nested SVG group that stack isn't
preserved. On device, every dashed diagonal of the share card stacked at its top-left corner,
and the marker ring drew half a square away from the wedge it should border, while the browser
dump rendered the identical scene perfectly. The fixes are all the same shape: stop trusting
transforms, bake the geometry into the path data itself. (Amendment 7 and two implementation
notes.)

## The protocol that survived the week

What held it together was plain discipline rather than clever prompting. The agent implements
exactly what the ADR says, faithfully, literally, including its mistakes, so the text has to be
exact. Every amendment records its conflicts explicitly ("this clause supersedes that one,
nothing else changes"), which kept seven rulings from tangling the code.

The cost is that I became the render loop. Every geometry bug of the week was found by my eyes
on a real device, reported in prose, and turned into a ruling the agent could execute. The
emulator gives you a sketch; the device gives you a review.

What I take from the week: globally, the bottleneck isn't code generation, it's the missing
feedback channel. The design survived because it was already a pure function, already a metaphor
the learner recognises, and already documented as rulings with recorded conflicts. When a rule
can be stated that exactly, a model can build it. Telling the model what the screen did stayed
my job for all six days, and it's the one part I haven't found a good way to delegate yet.
