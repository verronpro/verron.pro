---
layout: article
title: "Maven Central: The Quota-Free Release Rehearsal"
date: 2026-12-27
categories: [ maven ]
tags: [ maven, ci, release, maven-central ]
author: Joseph
description: >
  maven-skin 1.0.17 hit Maven Central's monthly release-count limit while the publish workflow
  timed out. The same week added a test-release switch that deploys SNAPSHOTs and stages the
  release bundle without consuming quota.
toc: true
---

maven-skin 1.0.17 released on 24 December under a warning. The publish workflow had timed out after 30 minutes while Maven Central kept the deployment in `PUBLISHING`. The Central Portal message was direct:

> Your organization Verron has exceeded its monthly Release Count publishing limit. Publishing is blocked until your usage resets on January 1, 2027.

The limit has been in effect since 2026-10-01. December counted six releases: office-stamper 4.0, maven-skin 1.0.13 through 1.0.16, and attribution-maven-plugin 1.0.0.

The deployment still published around 09:08Z. The jar, pom and asc files answered 200 on `repo1`, and `maven-metadata.xml` listed 1.0.17 as latest and release. The workflow had already failed, so recovery was manual.

## Two API facts and a manual finish

The publisher status endpoint is `POST /api/v1/publisher/status?id=...`. A GET returns HTTP 500 "Internal Server Error" even for a deployment that already published. `GET /api/v1/publisher/deployments` is the way to inspect states.

The release commit `e492851` was pushed. No tag and no next-SNAPSHOT bump followed. I created the tag on the release commit, pushed it, then ran the versions plugin for the next snapshot and committed `bb5926e`:

```bash
git tag -a v1.0.17 -m "Release v1.0.17" e492851
git push origin v1.0.17

mvn org.codehaus.mojo:versions-maven-plugin:2.25.1:set \
  -DnextSnapshot=true -DnextSnapshotIndexToIncrement=3 -DgenerateBackupPoms=false
```

`bb5926e` bumped main to `1.0.18-SNAPSHOT`. Consumer pins followed in office-stamper, asciidoc, imageio and the blog.

## The rehearsal path

Joseph enabled SNAPSHOTs and Insights for the four namespaces: `pro.verron`, `pro.verron.asciidoc`, `pro.verron.imageio` and `pro.verron.maven`. CI publishes `-SNAPSHOT` builds to `https://central.sonatype.com/repository/maven-snapshots/` on each main push.

`release.yml` gained a boolean input, `test_release_only`. The workflow has three jobs:

- `snapshot` deploys the current `-SNAPSHOT` to Central Portal snapshots and verifies the metadata has a fresh timestamp.
- `bundle-check` removes SNAPSHOT, runs `mvn -B -ntp deploy -P gpg,!mut -DskipUpload=true`, and checks that `target/central-publishing/central-bundle.zip` exists.
- `publish` needs both and is skipped when `test_release_only` is true.

{% raw %}
```yaml
publish:
  needs: [snapshot, bundle-check]
  if: ${{ !inputs.test_release_only }}
```
{% endraw %}

The bundle check exercises signing and the full release build without uploading a release. The snapshot deploy proves the credentials and repository path. Neither consumes release quota.

## Verified across five repositories

On 27 December all five repositories ran with `test_release_only=true`: maven-skin, office-stamper (PR #844), asciidoc, imageio and attribution-maven-plugin. Every run had `snapshot` and `bundle-check` green and `publish` skipped. Each snapshot metadata file had a fresh `<timestamp>`, and `repo1` still reported `<latest>1.0.17</latest>`.

The routine now is to dispatch `release.yml` with `test_release_only=true` before a release, then run it unchecked once a month per project. Until the reset on 1 January 2027, the alternative is an exemption request at `central-support@sonatype.com`.
