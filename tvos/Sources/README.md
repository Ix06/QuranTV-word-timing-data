# Swift source scaffold — untested draft

These files were written without Xcode or a Mac available (this session
runs on Linux, tvOS/Swift tooling doesn't exist here) — they have **never
been compiled**. Treat them as a fast starting draft matching
`../ARCHITECTURE.md`, not finished code.

To use: create the Xcode tvOS App project first (see
`../MAC_SETUP_CHECKLIST.md`), then copy these files into the matching
group/folder in the project and fix whatever the compiler flags — expect
minor issues (import ordering, exact `Codable` key names once the real
mp3quran.net JSON shape is confirmed, tvOS focus-engine API details).

Marked `// TODO(verify)` wherever an assumption needs checking against a
real API response or real device behavior.
