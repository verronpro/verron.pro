---
layout: page
title: About
author: Joseph
description: Joseph Verron — IT Manager and CISO in China's energy sector, software craftsman, Office-stamper maintainer, writing about Java, security, and AI.
---

<div style="display:flex; align-items:center; gap:2rem; flex-wrap:wrap; margin-bottom:2rem;">
  <img src="/assets/images/joseph-verron.jpg"
       alt="Joseph Verron — IT Manager, CISO, and software craftsman"
       style="width:160px; height:160px; border-radius:50%; object-fit:cover; flex-shrink:0;">
  <div>
    <h2 style="margin:0 0 .25rem;">Joseph Verron</h2>
    <p style="margin:0; font-size:1.1rem; font-weight:600;">CISO &amp; IT Manager — EDF China, Beijing</p>
    <p style="margin:.5rem 0 0; color:var(--cc-muted);">Caring Coder · Java Craftsman · Secure AI Document Automation</p>
  </div>
</div>

*Dated roles, scope and career intent live on the [Career]({% link career/index.md %}) page.
Last updated 2026-12-08.*

I'm Joseph Verron. I help software teams build reliable systems and clear
documentation. My work sits at the intersection of software craftsmanship,
document automation, security, and docs‑as‑code: practical techniques,
repeatable pipelines, and small improvements that compound over time.

Today, I serve as the **CISO and IT Manager** at EDF China in Beijing, leading a
team of eight and owning the IT budget, cybersecurity and group IT coordination.
Before moving to China I worked at the TotalEnergies Digital Factory in Paris,
coaching more than 200 engineers. While my daily focus is on IT leadership and
security, I remain a passionate software craftsman. I maintain
**Office-stamper** as the origin project of a broader open-source ecosystem
around document generation, testing, publishing, and project presentation. I
also partner with fellow self-entrepreneurs in China on small-scale,
software-oriented projects.

---

## Professional Philosophy

> Caring about the craft is not nostalgia — it is the only sustainable answer to
> complexity. Security, reliability, and clear documentation are not
> constraints; they are necessary for a successful product. In an age where AI
> can scaffold anything in seconds, the differentiator is the engineer who
> understands *why* it works, *what* is about to break, and *how* to keep the product
> trustworthy.

---

## Trust & Proof

{:#trust}

### Office-stamper ecosystem — Open-Source Document Automation

[![GitHub Stars](https://img.shields.io/github/stars/verronpro/office-stamper?style=flat-square&logo=github&label=Stars)](https://github.com/verronpro/office-stamper)
[![GitHub Forks](https://img.shields.io/github/forks/verronpro/office-stamper?style=flat-square&logo=github&label=Forks)](https://github.com/verronpro/office-stamper/network/members)
[![Maven Central](https://img.shields.io/maven-central/v/pro.verron.office-stamper/engine?style=flat-square&logo=apachemaven&label=Maven+Central)](https://central.sonatype.com/artifact/pro.verron.office-stamper/engine)
[![Issues Closed](https://img.shields.io/github/issues-closed/verronpro/office-stamper?style=flat-square&label=Issues+Closed)](https://github.com/verronpro/office-stamper/issues?q=is%3Aissue+is%3Aclosed)

Office-stamper is a Java library for generating `.docx` and `.pptx` documents
from real Word/PowerPoint templates using flexible data sources — safely and
testably, while harnessing the full power of a programming language to express
complex templates. It is used in energy-sector document automation and by Java
teams who need to let business-facing users write the templates.

What started as Office-stamper is now growing into a small ecosystem of related
tools:

- **document templating**, with Office-stamper as the origin project;
- **vector-image format support**, to improve rendering and embedding workflows
  around office documents;
- **textual representations of Word documents**, to make examples, tests, and
  document structures easier to review;
- **Maven-based project publishing**, to give related project sites a coherent
  visual identity.

The goal is product-oriented but open-source friendly: build practical tools
that solve real document-automation problems, while keeping the work reusable,
documented, and inspectable. Beyond open source, I build two products:
**Ember** (ember字), a Chinese-learning Android app developed with a partner,
and **Vermail**, a solo-built conversation-first email client that keeps my
exchanges with contacts outside China flowing over plain email — without
pushing them onto WeChat. Both are chronicled on this blog as they grow.


### What users say

> *"This library saved us weeks of work. The template-based approach is exactly
what we needed for our standardized specifications document generation
pipeline."*
> — Oil & Gas enterprise Java team (TotalEnergies, Paris)

> *"The stamping logic is sound, and I had .pptx slides working as expected in a
few hours. Shame that the engine doesn't support more complex template
structures."*
> — Energy-sector developer (EDF China)

External developers also leave their mark in the issue tracker. One reporter opened
[issue #775](https://github.com/verronpro/office-stamper/issues/775) with "First of all, thank you
very much for maintaining this project", and another ran a 95-document regression harness across
seven versions before filing [issue #805](https://github.com/verronpro/office-stamper/issues/805).
Those are bug reports, not endorsements, but they show the library is used far enough from my own
machine to be tested that way.

### Certifications & Publications

- Maintainer of [office-stamper](https://github.com/verronpro/office-stamper) —
  actively maintained since 2022. Forked
  from [docx-stamper](https://github.com/thombergs/docx-stamper).
- Contributor to the Java craftsmanship community via [verron.pro]({{ site.base_url }}).
- CISO & IT Manager with hands-on experience securing enterprise infrastructure
  in the energy sector.
- [Career]({% link career/index.md %}) — full dated history and career intent.

---

## Interests

- **Document automation** around Word, PowerPoint, templates, and generated
  deliverables.
- **Docs‑as‑Code** pipelines and governance.
- **Open-source product development**: turning reusable project needs into
  maintained, documented libraries and tools.
- **Virtual Team & Automated Bots**: Using tools like SonarQube and PIT to
  enforce quality as a solo maintainer.
- **GenAI for rapid scaffolding**: Leveraging AI to accelerate the initial
  phases of lean tool development.
- **Developer Experience (DevX)**, automation, and CI/CD.

If you're curious about what I'm working on, the [Projects]({% link
projects.md %}) page highlights recent work; the full list of posts is in
the [Archive]({% link archive.md %}).

---

## Operating Model — Influences and Practices

{:#operating-model}

This section organizes the ideas, practices, and sources that shape my work. My
influences are deliberate, complementary, and operational. They translate into
repeatable ways of working that reduce delivery risk, make quality observable,
and keep documentation, code, and architecture aligned.

### Core motivations

- Make complex work visible early and often. If we can see it, we can steer it.
- Prefer small, safe steps that ship value continuously.
- Treat docs, code, and diagrams as one artifact set. Reduce drift by generating
  and validating where possible.
- Leave teams with tools and habits they can sustain without me.

### Influences I stand on

- **Team Topologies** — structure teams for fast flow and clear
  responsibilities.
- **Virtual Team (SonarQube, PIT)** — as a solo maintainer, I rely on automated
  gatekeepers to catch what a human reviewer would.
- **GenAI Integration** — leveraging AI for rapid scaffolding and lean tool
  development.
- **Docs‑as‑Code and Diagram‑as‑Code** — text, versioned, reviewable, automated.
- **BDD and example‑guided development** — make intent executable.
- **Conventional Commits and lightweight governance** — predictable history,
  easier automation.

### Practices I bring to projects

1. **Docs‑as‑Code foundation**: Your documentation, run‑books, and decisions
   live with your code in Markdown, with CI checks.
2. **Template and document automation**: I maintain **Office‑stamper**, used to
   generate .docx/.pptx/.xlsx from real templates safely and testably.
3. **Testing as infrastructure**: Characterization tests make legacy safer to
   change; CI pipelines validate deliverables, docs and diagrams.
4. **Developer experience**: Git hygiene, commit conventions, and helpful
   automation.

---

## Practices & Tools

{:#tools}

I maintain a curated catalog of tools, references, and inspirations that I use
in my work. You can find the full list on the
standalone [Practices & Tools]({% link tools.md %}) page.
