# QuranTV tvOS — Architecture Plan (pre-Mac draft)

Written before any Xcode project exists, so the first Mac session can start
building instead of designing. Nothing here has been compiled or run —
verify assumptions once Xcode is available (flagged below where relevant).

## Stack

- **SwiftUI** (declarative, remote-friendly focus engine works out of the box
  on tvOS) — not UIKit. Minimum target: tvOS 17 (covers current-gen Apple TV
  HW; revisit if we need a lower floor for older boxes still in the wild).
- **Swift Concurrency** (`async/await`) for networking, not Combine/callbacks.
- **MVVM**: `View` (SwiftUI) → `ViewModel` (`@Observable` / `ObservableObject`)
  → `Service` (networking, prayer-time calc, audio, persistence).
- No third-party UI framework — tvOS's built-in focus engine and SwiftUI
  handle remote navigation; adding one would fight the platform.

## Third-party dependency

- **Adhan-swift** (`https://github.com/batoulapps/adhan-swift`, MIT) via
  Swift Package Manager — prayer time calculation (Fajr/Dhuhr/Asr/Maghrib/
  Isha) from lat/long + calculation method. Well-established, matches what
  most Islamic apps use. Add via Xcode → File → Add Package Dependencies.

## Data source

- `https://www.mp3quran.net/api/v3/reciters?language=<lang>` — reciter list.
  ~101 reciters, each with one or more `moshaf` (riwayah) entries carrying a
  `server` base URL and a `surah_list`. **Not verified in this session** —
  outbound fetch to mp3quran.net was blocked by this sandbox's network
  policy. First thing to do on the Mac: hit this endpoint directly and
  confirm exact field names before writing `Codable` structs against it
  (the shapes in `Models/ReciterModels.swift` below are best-effort from
  general knowledge of this well-known public API, not a verified sample).
- `https://www.mp3quran.net/api/v3/suwar?language=<lang>` — surah metadata
  (name, ayah count, Meccan/Medinan).
- This repo's own word-timing JSON files (`/abdul_basit_.../`, `/husary/`,
  etc.) are **word-by-word timing data**, a different concern from reciter
  streaming — only relevant if/when we add karaoke-style word highlighting
  as a feature. Not needed for MVP; don't wire this in until playback +
  azan are solid.

## Folder structure (create in Xcode after "New tvOS App" scaffolds the target)

```
QuranTV-tvOS/
  App/
    QuranTVApp.swift            entry point, sets up root scene
    AppDelegate.swift           only if needed for notification delegate wiring
  Models/
    Reciter.swift
    Moshaf.swift
    Surah.swift
    PrayerSchedule.swift
    AzanAlertMode.swift          enum: full audio / short alert / silent visual
  Services/
    ReciterAPIService.swift      networking against mp3quran.net
    PrayerTimeService.swift      wraps Adhan-swift, produces next-prayer schedule
    AzanSchedulerService.swift   schedules UNNotificationRequest calendar triggers
    AudioPlayerService.swift     AVPlayer wrapper: play/pause/duck/resume, remembers
                                  Quran playback position across azan interruption
    LocationService.swift        city selection -> lat/long (manual picker, not
                                  GPS — Apple TV has no GPS; see UX note below)
    LocalizationService.swift    8-language string loading, RTL handling
  ViewModels/
    ReciterListViewModel.swift
    PlayerViewModel.swift
    SettingsViewModel.swift
    PlaylistViewModel.swift
  Views/
    RootTabView.swift
    ReciterListView.swift
    SurahListView.swift
    PlayerView.swift
    ClockOverlayView.swift       12/24h on-screen clock
    SettingsView.swift           language, azan alert mode, calculation method
    PlaylistView.swift           scheduled daily auto-play times
  Resources/
    Localizable.xcstrings (or per-language .lproj)  8 languages incl. Arabic RTL
    Assets.xcassets                app icon (tvOS layered icon), Top Shelf image
  Info.plist
```

## Key design points to carry into the Mac session

1. **City/location input is manual, not GPS.** Apple TV has no location
   hardware. Replicate Android's city picker UX (searchable list or
   country→city drill-down), store lat/long for the Adhan-swift calculation
   input.
2. **Azan scheduling is two-tier**, per `RESEARCH_FINDINGS.md`:
   - Foreground timer (app open, TV awake): drives real playback, ducking,
     and Quran-resume — this is where `AzanSchedulerService` +
     `AudioPlayerService` do the real work, using a repeating check (e.g. a
     `Timer` or `DispatchSourceTimer` comparing now against the next
     `PrayerSchedule` entry) while the app is active.
   - Background fallback: `UNNotificationRequest` with a calendar trigger
     per upcoming prayer, rescheduled daily. This is best-effort only — see
     research doc for why it can't replace true auto-wake.
3. **Resume-state model**: `AudioPlayerService` needs a small state machine:
   `idle` → `playingQuran` → `azanInterrupting(resumeQuranAfter: Bool)` →
   back to `playingQuran` or `idle`. Persist the interrupted position
   (surah/ayah timestamp) so resume is exact even if azan runs long.
4. **RTL**: SwiftUI handles most RTL automatically via
   `layoutDirection(.rightToLeft)` when the Arabic locale is active — test
   this explicitly once the Mac is up, tvOS focus-engine RTL behavior is
   less battle-tested than iOS's.

## Explicitly deferred (do not build in v1)

- Word-by-word karaoke highlighting using this repo's timing JSON.
- True unattended standby wake (see research doc — not currently possible).
- iOS phone/iPad app — separate future phase, own project.
