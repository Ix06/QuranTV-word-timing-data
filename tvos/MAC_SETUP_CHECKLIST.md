# Mac / Xcode Setup Checklist

Run through this in order the first time you sit down at the Mac. Nothing
here needs the Mac to prepare in advance — it's already done (see
`RESEARCH_FINDINGS.md` and `ARCHITECTURE.md` in this folder). This checklist
is just the mechanical setup so no time is lost figuring out steps live.

## 1. Machine

- [ ] Confirm the Mac has the current Xcode-compatible macOS version
      (App Store will refuse to install Xcode otherwise — update macOS first
      if needed).
- [ ] Install Xcode from the Mac App Store (large download — start this
      first, do other steps while it downloads).
- [ ] Launch Xcode once, accept license, let it install additional
      components (Command Line Tools, tvOS Simulator runtime).

## 2. Apple Developer Program enrollment

- [ ] Enroll at developer.apple.com — **$99/year**, standard individual tier
      (confirmed sufficient for App Store distribution; do not pick the
      $299 Enterprise tier, that's in-house-only and not what we need).
- [ ] Wait for enrollment confirmation email (can take minutes to ~48h).
- [ ] Sign into the enrolled Apple ID inside Xcode (Xcode → Settings →
      Accounts).

## 3. New project

- [ ] Xcode → File → New → Project → **tvOS → App**.
- [ ] Interface: **SwiftUI**. Language: **Swift**.
- [ ] Bundle identifier: pick something like `com.<yourdomain>.qurantv.tvos`
      — this must be registered under the enrolled Developer account and is
      separate from the Android `com.arab.qurantv` ID (different platform,
      can't reuse).
- [ ] Once created, replace the default folder layout with the structure in
      `ARCHITECTURE.md`.

## 4. Add the prayer-time dependency

- [ ] Xcode → File → Add Package Dependencies → paste
      `https://github.com/batoulapps/adhan-swift` → Add Package.

## 5. Capabilities / Info.plist

- [ ] Add a background mode capability for notifications if prompted (audio
      background mode is a no-op on tvOS per research findings — don't rely
      on it).
- [ ] Request Notification permission at first launch
      (`UNUserNotificationCenter.requestAuthorization`) for the fallback
      azan alert notifications.

## 6. Real device testing

- [ ] Pair a physical Apple TV for testing as soon as possible — the
      Simulator does not reliably reflect real standby/wake/notification
      timing behavior (flagged in the original handoff and confirmed by
      forum reports during research).
- [ ] First real-device experiment: schedule a `UNNotificationRequest`
      calendar trigger a few minutes out, put the Apple TV to sleep, confirm
      whether/how the notification surfaces from real standby. This
      directly tests the conclusion in `RESEARCH_FINDINGS.md`.
- [ ] Install "Athan Pro TV" from the App Store on the same test device and
      observe its actual azan-while-asleep behavior for comparison (see
      research doc's competitive-precedent note).

## 7. App Store Connect (later, once there's something to ship)

- [ ] Create the app record in App Store Connect under the same Developer
      account — same pipeline that'll be reused for the later iOS phone
      phase.
- [ ] Set up TestFlight for tvOS before public release.

## Do not re-derive during Mac time

- Whether tvOS can auto-wake from standby — settled, see
  `RESEARCH_FINDINGS.md` (it cannot, via any public API).
- Overall architecture/folder layout — see `ARCHITECTURE.md`, adjust only if
  something concrete forces a change.
