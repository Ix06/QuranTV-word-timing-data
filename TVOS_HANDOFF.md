# QuranTV for Apple TV (tvOS) — Handoff

Paste this file at the start of a new conversation dedicated to the tvOS version. This is the first phase; a separate iOS phone/iPad version is planned later as its own follow-up project — don't scope that in here.

This is a **from-scratch platform port**, not a code migration — treat the existing Android project only as a feature/behavior reference, never as reusable source.

## What the app is (product context)

QuranTV is an Android TV Quran app (`com.arab.qurantv` on the Android side). Core purpose: play Quran recitation with a TV-remote-friendly interface, and — its most distinctive feature — automatically call the azan (Islamic call to prayer) at the correct time for the user's city, **even waking the TV from standby if needed**, then returning it to standby afterward if it wasn't already in use.

Core features to replicate on tvOS (product-level, not code-level):
- Browse/select reciter and surah, play Quran audio, remote-friendly (Siri Remote) navigation.
- Prayer-time-based azan: full audio azan, a short audio alert, or a silent visual-only alert — user-selectable.
- Auto-wake the Apple TV at prayer time and auto-return-to-standby afterward, but **only** if it was already off/idle before — never interrupt active use.
- If another app is playing when azan time hits, it should pause/duck automatically and resume after.
- If Quran was already playing when azan interrupts, resume Quran from where it left off after azan ends; otherwise return to a ready-but-paused state.
- Multi-language UI (8 languages including Arabic, RTL support matters).
- Reciter list and audio streamed live from `https://www.mp3quran.net/api/v3/...` (public API, ~101 reciters, multiple riwayat each) — no bundled audio.
- Playlists with scheduled daily auto-play times.
- On-screen clock overlay with 12/24-hour format option.

## Why this is a from-scratch build, not a port

tvOS apps are built with **Swift/SwiftUI** (or UIKit) via **Xcode** — no code from the existing Kotlin/Jetpack Compose Android app is reusable, only the product behavior/UX as a reference.

## Biggest open technical risk — research this FIRST before writing app code

The whole auto-wake-at-prayer-time feature depends on Android's `AlarmManager` (exact-time background alarms firing even with the app fully closed, plus explicit device-wake). Confirmed via Apple's own docs/forums (2026-08-20 research):

- **tvOS does support local notifications with exact-time triggers** (`UNNotificationRequest` with a calendar trigger) — so an exact-time *alert* is achievable in principle.
- However, a notification firing does **not** automatically launch the app into the foreground or grant it execution time to start playing audio — Apple's background execution model is historically the strictest of any major platform (stricter than Android, and by most accounts stricter than what Tizen allows too). `Background App Refresh`/background fetch intervals are explicitly documented as "advisory only," not exact. Silent push notifications can wake an app briefly but delivery timing isn't guaranteed and can be throttled or dropped by the system (based on usage patterns, battery, Low Power Mode).
- It is **not yet confirmed** whether a tvOS app can autonomously wake an Apple TV out of standby and start audio playback at an exact scheduled time with zero user interaction — this is the single biggest unknown and the thing to prototype/research before committing to the full build. If it turns out not to be reliably possible, the feature may need a fundamentally different design (e.g., the notification just alerts the user, who taps to hear azan, rather than a true unattended auto-play — a real product compromise vs. the Android version).

## Distribution & costs (verified, 2026-08-20)

- **Apple Developer Program**: **$99/year** (standard tier — covers App Store distribution, TestFlight, all needed frameworks). There's also a $299/year Enterprise tier, but that's for in-house-only distribution, not relevant here since the goal is public App Store release.
- Store: **App Store Connect**, same account/pipeline used for iOS apps in general (this is one reason the later iOS-phone phase should be relatively smoother once this account/setup exists).
- **Requires a Mac** — Xcode only runs on macOS, no Windows/Linux path exists for iOS/tvOS development. This is a real practical gap versus the current all-Windows dev setup and needs to be sorted (own a Mac, use a cloud Mac service, etc.) before any coding starts.
- A physical Apple TV device is recommended for realistic testing of background/wake behavior — the Simulator won't reliably reflect real standby/wake behavior.

## Suggested first steps for the new conversation

1. Get access to a Mac (or a cloud Mac build service) and Xcode set up — nothing else can start without this.
2. Prototype/research whether tvOS can wake the Apple TV and start audio playback at an exact scheduled time with the app not running. This determines whether the core feature is viable as designed, or needs a redesigned (notification-then-manual-tap) fallback.
3. If viable at good-enough reliability: scope a minimal MVP (Quran playback + basic azan alert) before attempting full feature parity with the Android app.
4. If not viable: come back and discuss the redesigned approach before investing further build time.

## Reference only (not reusable)

Existing Android project: `C:\Users\SuLTaN\AndroidStudioProjects\QuranTV`, package `com.arab.qurantv`. Useful only to look up exact existing behavior/wording/UX details ("what does the Android version do here") — never copy code into the tvOS project.
