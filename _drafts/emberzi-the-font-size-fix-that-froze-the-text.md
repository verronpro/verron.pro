---
layout: article
title: "Ember字: The Font-Size Fix That Froze the Text"
categories: [ emberzi ]
tags: [ emberzi, android, react-native, testing ]
author: Joseph
description: >
  A live Android font-size change reset Ember and sometimes killed its tab bar.
  The first fix kept the activity alive, then stopped React Native from refreshing
  the font scale it was meant to update.
toc: true
---

Changing Android's font size while Ember was open did two bad things. The app came back on Today, wherever the learner was. In 2 of 6 changes on the Galaxy Tab S9 debug build, the tab bar stopped responding. Each tap threw `The imperative router is unavailable before the first render has finished`. One failure came 84 seconds after the change. Another font change, or a restart, brought the tabs back.

The cause was in the generated `AndroidManifest.xml`. `MainActivity`'s `android:configChanges` did not include `fontScale`, so Android destroyed and recreated the activity. The new tree mounted, and a tap could reach `router.navigate` before expo-router had bound its imperative router.

The 1.2.46 fix added a config plugin that put `fontScale` into `configChanges`. It also narrowed the tab hook's catch to the imperative-router message and rethrew everything else. The recreated activity stopped. On the release build the dead tab bar was gone.

A new symptom took its place. The open screen kept its old text size until a tab switch or a cold start. On the first retest, Today's header stayed one step behind in 8 of 8 live changes.

On 24 December I tried the obvious follow-up: `AppText` subscribed to `useWindowDimensions().fontScale` and re-keyed each `Text` on the value. The release-build recheck still resized Today on 0 of 4 live changes. The component was ready to re-render. The value it read never changed.

## The value refreshes on resume

The cause was in React Native 0.88's `DeviceInfoModule.kt`. It caches `fontScale`, and refreshes that cache and emits `didUpdateDimensions` only in `onHostResume()`.

With `fontScale` in `configChanges`, Android never recreates the activity and never pauses and resumes it. `useWindowDimensions().fontScale` stays at the old value. So does `PixelRatio.getFontScale()`, which delegates to `Dimensions`. By keeping the activity alive, the first fix also stopped React Native from hearing about the font change.

## Track A and Track B

On 25 December there were two ways out.

Track B kept `fontScale` in `configChanges` and added a small native `onConfigurationChanged` bridge that emitted the new dimensions to JavaScript. That meant a new native module. Ember's generated Android tree and ADR-0089 keep native modules out, so Track B would have needed an ADR amendment first.

Track A removed `fontScale` from `configChanges` again and fixed the router race at its boundary. I chose Track A.

The tab hook now checks that its navigation container is ready before calling the router:

```ts
export function useTabNavigation() {
  const navigationRef = useNavigationContainerRef();
  return useCallback(
    (tab: TabKey) => {
      if (!navigationRef.isReady()) return;
      try {
        router.navigate(tabRoutes[tab]);
      } catch (error) {
        rethrowUnexpectedNavigationError(error);
      }
    },
    [navigationRef],
  );
}
```

A tap in the brief unbound window is dropped instead of throwing. The catch stays for the narrower gap between the ref becoming ready and expo-router rebinding the imperative router. Unrelated navigation errors still surface.

The config plugin stays too, with the opposite job. `apps/mobile/android/` is generated and gitignored, so a hand-edit to the manifest is lost on the next prebuild. The plugin now removes `fontScale` from a manifest left behind by an earlier prebuild.

## What is left

The Track A change is commit `c6e4ed9d`. 1.2.46 still carries the `fontScale` entry; the removal is in `develop`. The release-build tablet pass that checks live font changes is still owed before the closed test, and `density` and `locale` are left for a separate change.

A workaround that suppresses Android's lifecycle can hide the race and the refresh hook behind it.
