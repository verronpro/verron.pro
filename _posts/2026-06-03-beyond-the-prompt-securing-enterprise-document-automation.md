---
layout: article
title: "Compliant AI Document Generation with Java Templates"
date: 2026-06-03
categories: [ security ]
tags: [ ai, security, ciso, governance, office-stamper ]
author: Joseph
description: "How to keep AI-generated document content compliant: let the LLM emit JSON, then stamp a validated Word template with deterministic Java."
toc: true
---

Can an LLM generate a perfect `.docx`? Not yet, and not in a way that satisfies a
CISO in a high-stakes sector like energy or finance. AI is good at synthesizing
text. The structure and compliance requirements of enterprise documents are
unforgiving.

## The compliance gap in AI-generated DOCX

I've watched an LLM drift from its own example. You give it a template to
follow, and the longer the conversation runs, the less it respects the original.
But the real issue is compliance, not generation. When a company changes a
template, every document has to follow; what the AI was told a few prompts ago
doesn't matter.

Prompt an AI to "write a contract" and you get a wall of text. An enterprise
contract needs specific styles, metadata, and a structure that won't break when
opened in Word, plus someone to vouch that the document says what it should and
nothing else. That someone is the deterministic template, not the model.

## Compliant AI document generation: AI content, Java stamping

The pattern I keep coming back to has two steps:

1. **AI synthesis** — the LLM produces structured data (JSON), not the final
   document.
2. **Deterministic stamping** — that JSON goes into
   [office-stamper](https://office-stamper.verron.pro/) against a pre-validated,
   secure template.

The content is intelligent; the format and the security are guaranteed by code
you control. The LLM never touches the document structure, so there's nothing for
it to hallucinate into the wrong shape.

That separation is the whole point: let the model do what it's good at, and keep
the parts that must be deterministic out of its hands.

## Where to go next

The policy side is in [secure document automation with safe templating]({% post_url 2026-06-12-secure-by-default-the-ciso-guide-to-safe-templating %}),
which explains why `SecurityMode.RESTRICTED` is the default. For the expression
rules themselves, see [expression safety patterns with Spring SpEL]({% post_url 2026-05-17-monthly-topic-expression-safety-patterns-with-spel %}).
Before you put generated JSON into production, run the checks in
[debugging Java DOCX templates with the CLI]({% post_url 2026-06-15-how-to-diagnosing-docx-templates-with-the-new-cli-tooling %}).
