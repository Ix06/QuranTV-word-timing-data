# tvOS Auto-Wake / Background-Azan Research — Findings (2026-08-20)

This resolves the "biggest open technical risk" flagged in `TVOS_HANDOFF.md`.
Confirmed via web research (Apple Developer Forums, Apple Support docs,
community reports) before any app code is written, per the handoff's
suggested first step #2.

## Verdict: the Android-style "true unattended auto-wake" design is NOT possible on tvOS

Three independent findings converge on this:

1. **No public API to wake Apple TV from sleep.** HomeKit has never exposed a
   sleep/wake command for Apple TV (confirmed still true in 2026 — Apple Home's
   prior automation engine retired Feb 10, 2026 without adding it). Apple can
   wake the Apple TV via Siri/Shortcuts internally but does not expose that
   capability to third-party code. The only community workarounds
   (Homebridge/Home Assistant plugins simulating HDMI-CEC or accessory
   triggers) are described as "flaky" and "keep breaking when tvOS updates" —
   not viable for a shipped product.

2. **The iOS "audio background mode" that lets an app keep playing while
   backgrounded has no effect on tvOS.** Apple Developer Forum threads
   (`Playing Audio When tvOS App Backgrounded`, `Audio cues not working when
   app is in the background`) confirm the `Info.plist` "app plays audio"
   background key that works on iPhone/iPad is a no-op on tvOS. A tvOS app
   that isn't in the foreground effectively cannot start or continue audio
   on its own.

3. **`UNNotificationRequest` calendar triggers can fire an exact-time local
   notification, but a notification firing does not launch the app or grant
   it execution time.** This was already known from the handoff's initial
   research and nothing found here contradicts it — it's consistent with
   Apple's documented "advisory only" background execution model on tvOS,
   which multiple forum threads describe as the strictest of any Apple
   platform.

## Competitive precedent

"Athan Pro TV" and "Athan Pro" already ship on the Apple TV App Store
(tvOS 9.0+ / 13.0+) and advertise azan playback. This is useful evidence
that *a* prayer-times tvOS app is viable and approved by Apple — but nothing
found confirms they achieve unattended auto-wake-from-standby; it's more
likely they play azan only while the app is already open/foregrounded, or
rely on the user having the Apple TV already on. **Action for later**: once
we have a Mac, install/test Athan Pro TV on a real Apple TV to observe
whether it wakes the device from real standby unattended, before assuming
our design needs to diverge further.

## Recommended product redesign (decided now, so Mac time isn't spent re-deriving this)

Drop "true unattended auto-wake" as a v1 goal. Replace with:

- **While the Quran/azan app is in the foreground** (TV already on, app
  open): full behavior parity with Android — exact-time azan playback,
  duck/pause other audio, resume Quran after, on-screen clock, etc. This
  part has no platform blocker.
- **While the Apple TV is asleep or the app isn't open**: schedule a local
  notification (`UNNotificationRequest` + calendar trigger) at each prayer
  time as the fallback. It surfaces as a TV notification banner if the box
  is awake and something is being watched; it cannot itself wake a fully
  asleep box or play audio unattended. This is a real, disclosed product
  compromise versus Android — call it out to the user in-app (e.g. an
  onboarding note: "For azan to play automatically, keep Apple TV on and
  this app open, or leave it on the Home Screen").
- **Investigate later, not a v1 blocker**: a companion iPhone app (phase 2,
  already planned separately) could send a rich/critical-alert push at
  prayer time and use `AVRoutePickerView`/AirPlay to push audio to the
  Apple TV — this sidesteps the tvOS background limit entirely by driving
  playback from a device that *does* support background audio. Worth a
  spike once the iOS phase starts, not before.

## What no longer needs re-research on the Mac

Do not re-spend Mac time re-investigating "can tvOS wake from standby" —
treat it as settled: no. Time on the Mac should go straight to confirming
`UNNotificationRequest` calendar-trigger delivery reliability on a real
device (banner appears at the right second even from Home Screen) and to
building the foreground-azan flow.
