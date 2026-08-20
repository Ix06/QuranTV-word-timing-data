import Foundation

/// User-selectable azan behavior — mirrors the Android app's setting.
enum AzanAlertMode: String, Codable, CaseIterable, Identifiable {
    case fullAudio       // play the complete azan recording
    case shortAlert      // brief audio chime/alert only
    case silentVisual     // on-screen visual notice only, no sound

    var id: String { rawValue }

    var displayNameKey: String {
        switch self {
        case .fullAudio: return "settings.azan_mode.full_audio"
        case .shortAlert: return "settings.azan_mode.short_alert"
        case .silentVisual: return "settings.azan_mode.silent_visual"
        }
    }
}

struct PrayerSchedule: Identifiable {
    let id = UUID()
    let prayerName: String   // "Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"
    let time: Date
}
