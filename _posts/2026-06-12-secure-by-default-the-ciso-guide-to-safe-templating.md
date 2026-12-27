---
layout: article
title: "Secure Document Automation: Safe Templating by Default"
date: 2026-06-12
categories: [ security ]
tags: [ ciso, security, spel, office-stamper ]
author: Joseph
description: Why permissive SpEL templating is a security risk, and how office-stamper's restricted mode gives secure document automation a safe default.
toc: true
---

I've seen too many systems where "extensibility" is a euphemism for "security
vulnerability." When document templates let users run arbitrary expressions,
that's a disaster waiting to happen.

## Why permissive templating breaks secure document automation

Templating engines often use expression languages like SpEL. Left in permissive
mode, an expression can reach into the JVM's classpath, instantiate objects, or
pull off an XXE attack through embedded SVG.

This isn't theoretical. I can reproduce it in a test, and it was a user who
raised it with me, someone who had clearly worried about the same thing in his
own context.

## The restricted baseline for SpEL and SVG

In `office-stamper`, [`SecurityMode.RESTRICTED`](https://office-stamper.verron.pro/features.html)
is the default for both SpEL and SVG. That means:

1. No `T()` type access — you can't reach into the classpath.
2. No constructor access — you can't instantiate new objects.
3. A hardened SVG parser — DTDs and external entities are blocked.

## Governance in practice

The rule I recommend is simple: only allow `PERMISSIVE` mode for templates that
have been cryptographically signed or audited by a security team. "Governance as
code" is just that rule made explicit in the build, instead of left to whoever
writes the template next.

## Related

For the concrete expression patterns behind that baseline, read
[expression safety patterns with Spring SpEL]({% post_url 2026-05-17-monthly-topic-expression-safety-patterns-with-spel %}).
To see where restricted templating fits in an AI pipeline, read
[compliant AI document generation with Java templates]({% post_url 2026-06-03-beyond-the-prompt-securing-enterprise-document-automation %}).
When a template still fails after you lock the mode down,
[debugging Java DOCX templates with the CLI]({% post_url 2026-06-15-how-to-diagnosing-docx-templates-with-the-new-cli-tooling %})
walks through `--dry-run` and the traceability report.
