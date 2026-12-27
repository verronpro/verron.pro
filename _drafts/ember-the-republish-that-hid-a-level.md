---
layout: article
title: "Ember: The Republish That Hid an Owned Level"
date: 2026-12-23
categories: [ emberzi ]
tags: [ emberzi, react-native, content, cdn, testing ]
author: Joseph
description: >
  A CDN republish changed one grammar file and Read treated an installed level as missing. A
  withdrawn package stayed on the device, and a cancelled export claimed a backup that never
  happened. The fixes all start by asking what the app can actually confirm.
toc: true
---

On 19 December the CDN republished the Level 4 packages. The tablet had held them since 11 December. Read showed LV 4 with the download icon, "NOT ON THIS DEVICE YET" and "Download LV 4", and offered none of its first-party texts.

All the Level 4 files were on the tablet. Only the grammar package had a newer version. Library showed the same state correctly, and tapping Update there fixed Read. Every republish did this to anyone with a changed level installed.

## Installed is not readable

`buildCatalog` in `packages/srs-core/src/data/delivery/manifest.ts` sets a level's `installed` flag only when every package matches the manifest version. Library accepted `installed || updateable`. The reader, the fallback hook and the restore screen read `installed` alone.

The fix adds a Read-specific signal. A level is readable when its text package is on the device, whatever its version:

```typescript
function isReadableTextPackage(pkg: PackageDelivery): boolean {
  return pkg.kind === 'texts' && (pkg.status === 'installed' || pkg.status === 'updateable');
}
```

A partly downloaded level is not readable. A level with two text packs, paid and free, is readable when either pack is installed or updateable. The update is offered beside the shelf, not in its place. Library's `installed` flag stays untouched.

## The package the manifest forgot

The same retest found the other side of subtraction. After the update, `reader-texts-free-L4.json.gz` was still on the tablet with its 11 December date, and the tender notice was still on LV 4's "Already read" shelf. The other Level 4 files had been replaced.

`installLevel` and `uninstallLevel` walked the ids the manifest listed for a level. A package the manifest no longer named was out of reach of both. Wiring a prune was easy. Trusting the response that drives it was the actual work.

The engine now validates the manifest before touching installed content. `validateManifest` accepts format 1 with a non-empty package list, unique ids, non-empty id, file, label, version and sha256, positive byte counts, and levels that reference only offered packages. A malformed or truncated response keeps installed content and records the error. Only a valid manifest reaches `pruneWithdrawnPackages`, which removes CDN records the manifest no longer lists. Sideloaded records carry `source: 'local'` and are never pruned; legacy records without a stamp count as CDN installs.

The prune runs once per distinct manifest and reloads content when it removes something. "Already read" drops an id whose text is gone without crashing. Level 3 and Level 5 free text packages were withdrawn on the same day.

## The same rule at export

The retest's third finding was the same mistake on a different screen. Export progress, passphrase, Android share sheet opens, Back. Nothing was saved anywhere. Ember said "Progress exported." and `LAST EXPORT Today, 22:12`. `exportBackup.ts` called `recordLastBackup` as soon as `Sharing.shareAsync` resolved, and a cancelled share resolves too.

ADR-0029 Amendment 4 moves the hand-off to a folder the learner picks through `expo-file-system`'s `Directory.pickDirectoryAsync`, with no new native module. `deliverExport` returns `empty`, `prepared` or `exported`. A dismissed picker returns `prepared`, the screen says "Backup file prepared", and the reminder is not reset. `recordLastBackup` runs only after the write to the chosen folder succeeds, under its own `ember-last-backup` key so a restore never claims an export on a phone that never made one. Stale prepared files are swept at the start of the next export, never immediately after the hand-off, because a target app may still be reading the file.

All three fixes landed in commit `eaa58479`. The plan had one rule for the next upload: T1 and T2 before any new CDN publish.
