---
layout: page
title: Projects
permalink: /projects.html
description: Ongoing work across Office-stamper document automation, Ember字 for Chinese vocabulary, the Vermail email client, and the open-source tooling around them.
aside:
  toc: true
---

This page tracks current projects and initiatives I’m actively building, along
with a focused backlog of work in progress. Three product lines dominate my
time right now: **Office-stamper** (document automation, open source),
**Ember** (a Chinese-learning app), and **Vermail** (an email client).

If you want to collaborate on any of these, or if a topic would help your team,
reach out via [Contact]({% link contact.md %}) — LinkedIn, GitHub or email.

## Office‑stamper

**A Java template engine for dynamic DOCX and PPTX generation — secure by default, crafted with care.**

[![GitHub Stars](https://img.shields.io/github/stars/verronpro/office-stamper?style=flat-square&logo=github&label=Stars)](https://github.com/verronpro/office-stamper)
[![GitHub Forks](https://img.shields.io/github/forks/verronpro/office-stamper?style=flat-square&logo=github&label=Forks)](https://github.com/verronpro/office-stamper/network/members)
[![Maven Central](https://img.shields.io/maven-central/v/pro.verron.office-stamper/engine?style=flat-square&logo=apachemaven&label=Maven+Central)](https://central.sonatype.com/artifact/pro.verron.office-stamper/engine)
[![Issues Closed](https://img.shields.io/github/issues-closed/verronpro/office-stamper?style=flat-square&label=Issues+Closed)](https://github.com/verronpro/office-stamper/issues?q=is%3Aissue+is%3Aclosed)

Office‑stamper generates `.docx` and `.pptx` documents from real Word or
PowerPoint templates with any Java object as context. It uses Spring Expression
Language (SpEL) for type-safe expressions and preserves all formatting from the
original template. Generating files that comply with company graphic guidelines
is harder than it looks: Office‑stamper handles nested repeats, conditional
sections, table rows, and image insertion so you don't have to. Maintained since
2022, forked from [docx-stamper](https://github.com/thombergs/docx-stamper).

### Key links

|                       |                                                                                    |
|-----------------------|------------------------------------------------------------------------------------|
| 📦 **Source**         | [github.com/verronpro/office-stamper](https://github.com/verronpro/office-stamper) |
| 📖 **Docs**           | [office-stamper.verron.pro](https://office-stamper.verron.pro/engine)              |
| 🚀 **Latest release** | v4.0 — docx4j-free engine, provider artifacts, portable Windows EXE (December 2026) |
| 🪪 **License**        | MIT                                                                                |

### Quick start

```xml
<dependency>
  <groupId>pro.verron.office-stamper</groupId>
  <artifactId>engine</artifactId>
  <version>4.0</version>
</dependency>
```

```java
void main(){
  var stamper = OfficeStampers.docxStamper();
  try (var template = Files.newInputStream(templatePath);
       var output  = Files.newOutputStream(outputPath)) {
      stamper.stamp(template, context, output);
  }
}
```

### 4.0 architecture

The 4.0 split puts a docx4j-free engine at the centre, with
`officestamper-docx4j11` and `officestamper-docx4j17` providers that each bring
the matching docx4j line, format-aware discovery
(`OfficeStampers.stamper("pptx")`), compatibility shims, a migration guide, and
an auditable API diff on every pull request.

### Stories behind the code

- [The Engine That Stopped Needing docx4j]({% post_url 2026-11-30-office-stamper-the-engine-that-stopped-needing-docx4j %})
- [Shipping a Breaking Release You Can Audit]({% post_url 2026-12-04-office-stamper-shipping-a-breaking-release-you-can-audit %})
- [When a DOCX Round Trip Stops Converging]({% post_url 2026-11-23-when-a-docx-round-trip-stops-converging %})
- [office-stamper 3.8: Shared Headers, Once]({% post_url 2026-11-13-office-stamper-3-8-shared-headers-once %})
- [Expression Safety Patterns with SpEL]({% post_url 2026-05-17-monthly-topic-expression-safety-patterns-with-spel %})
- [The Expression Pivot — Harnessing Spring SpEL]({% post_url 2026-03-01-monthly-topic-the-expression-pivot-harnessing-spring-spel %})
- [Predicting the Unpredictable — the v3 Overhaul]({% post_url 2025-12-15-monthly-topic-predicting-the-unpredictable-v3-overhaul %})

### Status

- **Shipped:** v4.0 (December 2026) — docx4j-free engine, provider artifacts for
  docx4j 11 and 17, weak-reference image pool, section round-trips that converge,
  and a portable Windows EXE shipped with the release.
- **In progress:** 4.1 — hardened by static analysis (Sonar, Qodana) and an
  automated API-diff workflow.
- **Used in:** energy sector document automation in China, where strict schema
  compliance and security are non-negotiable, and by Java teams who let
  business-facing users write the templates.

<span id="trust"></span>
### Adoption evidence

> *"This library saved us weeks of work. The template-based approach is exactly
> what we needed for our standardized specifications document generation
> pipeline."*
> — Oil & Gas enterprise Java team (TotalEnergies, Paris)

> *"The stamping logic is sound, and I had .pptx slides working as expected in a
> few hours. Shame that the engine doesn't support more complex template
> structures."*
> — Energy-sector developer (EDF China)

External developers also leave their mark in the issue tracker. One reporter opened
[issue #775](https://github.com/verronpro/office-stamper/issues/775) with "First of all, thank you
very much for maintaining this project", and another ran a 95-document regression harness across
seven versions before filing [issue #805](https://github.com/verronpro/office-stamper/issues/805).
Those are bug reports, not endorsements, but they show the library is used far enough from my own
machine to be tested that way.

---

## Ember (ember字)

**A Chinese-learning app that treats studying as a daily sitting, not a chore.**

Ember is an Android app for learners of Chinese: spaced repetition with FSRS, graded reader texts,
a CC-CEDICT dictionary of 125,000+ entries, vocabulary and grammar packages organized by level,
and share-your-progress cards you can hand to a friend. Grades are squares that wedge; the study
day starts at 4 a.m.; every design decision has an ADR behind it.

The product is now moving past the free tier: paid levels with accounts, one SKU per level,
Play Billing and a merchant-of-record web checkout, gated CDN downloads, and refunds that
uninstall what you paid for — with "a purchase belongs to the account, not the store" as the
ruling.

### Key links

|                       |                                                                                    |
|-----------------------|------------------------------------------------------------------------------------|
| 🌐 **Website**        | [emberzi.com](https://emberzi.com)                                                 |
| 🤖 **Google Play**    | [Ember字 — com.emberzi.study](https://play.google.com/store/apps/details?id=com.emberzi.study) — live, in open testing |
| 📝 **Design record**  | 90+ ADRs and a 4000-scenario BDD suite, developed in the open on this blog         |

### Stories behind the code

- [The Study Day and Share Cards]({% post_url 2026-11-09-emberzi-the-study-day-and-share-cards %})
- [Slimming the Decks]({% post_url 2026-10-26-emberzi-slimming-the-decks %})
- [Naming the Product and Going Proprietary]({% post_url 2026-09-28-emberzi-naming-the-product-and-going-proprietary %})
- [Testing on Device with Maestro]({% post_url 2026-08-31-emberzi-testing-on-device-with-maestro %})

---

## Vermail

**A conversation-first email client — my solo answer to "just add me on WeChat".**

Vermail is an email client I build alone — a desktop app today, with mobile
planned in due time. Its purpose is simple: keep my exchanges with
contacts outside China flowing over plain email, without pushing them onto
WeChat. It syncs IMAP mailboxes into a local SQLite store and presents mail as
conversations, not lists. It is spec-first: behavior lives in executable Cucumber
features that are written before the kernel that satisfies them. Its design is
driven by measured provider quirks — 163/Coremail refusing mailboxes that don't
announce themselves, reference chains missing from 97% of real mail, CJK
full-text search via character bigrams. In active development.

### Stories behind the code

- [The Sync Engine]({% post_url 2026-11-02-vermail-the-sync-engine %})
- [CJK Search with Character Bigrams]({% post_url 2026-11-09-vermail-cjk-search-character-bigrams %})
- [Decisions Before Code]({% post_url 2026-09-07-vermail-decisions-before-code %})
- [Test Against the Real Server]({% post_url 2026-09-21-vermail-test-against-the-real-server %})

---

## The Office-stamper ecosystem

Office-stamper remains the origin project, but the work around it has become larger than a single
template engine. The surrounding projects address recurring needs that appear when document
automation becomes a real product concern:

- **[asciidoc](https://github.com/verronpro/asciidoc) — textual Word-document representation**:
  representing document structures in AsciiDoc so generated `.docx` files can be tested,
  compared, and discussed like source code. Recently released 4.1.0, with section round-trips
  that converge.
- **[imageio](https://github.com/verronpro/imageio) — vector-image format support**: ImageIO
  plugins and tooling so diagrams, logos, and illustrations stay sharp when embedded in Office
  documents.
- **[maven-skin](https://github.com/verronpro/maven-skin) — Maven-based visual identity**: a
  consistent look for the ecosystem's Maven-generated sites, keeping publishing close to
  standard Maven practice.

---

## Other ongoing projects

### Personal and client sites

- Le cloud familial — https://cloud.verron.pro/
- L'espace de Pascal — https://pascal.verron.pro/
- Les recettes d'Yvette — https://yvette.verron.pro/
- Isabelle Muñoz, Ennoblisseur textile à l'habit en roses — https://habit-en-roses.fr/
- Hugues Malbreil, Sculpteur — https://malbreil.fr/
- Le coin des fantasmes — http://fantas.me
- Best emails — http://isda.best and http://isze.best

### Docs-as-code experiments

- Docs‑as‑Code pipelines for diagrams

## Backlog — product ideas

- Mock screenshot generator for Office apps (Word/PowerPoint)
  - Description: generate images that mimic editor chrome, and a sample document layout from a simple text input.
  - Status: **Prototype phase**. Using JavaFX as the graphical engine and the Office-stamper AsciiDoc module to compile formatted text to a JavaFX Scene. Rendering is functional but still needs refinement for clean, usable outputs.

- Word-processing SaaS on the Office-stamper base
  - Description: a hosted template-stamping service — Office-stamper as the technical base,
    Documentero as the market inspiration.
  - Status: **Idea**. Revisits naturally once the provider model has more production mileage.

- Diagram‑as‑Code cookbook — seeded from Practices & Tools
  - Description: practical snippets for PlantUML, Mermaid, and Graphviz (themes, layout tricks, and export recipes) with copy‑paste ready examples.
  - Output: post series, or a dedicated repo linked from the blog.

- Presentations‑as‑Code starter
  - Description: a thin starter showing Reveal.js or Marp with syntax‑highlighting presets and CI export to PDF.
  - Output: repo and short guide; link from the blog's Practices & Tools.

## How I prioritize

I pick tasks that:

- unblock current users or reduce maintenance toil,
- can be shipped in small, verifiable increments,
- produce reusable checklists, scripts, or examples others can adopt.

If you depend on any of these, tell me — real users trump curiosity.
