import Foundation
import UserNotifications

/// Two-tier azan scheduling per RESEARCH_FINDINGS.md:
///  1. Foreground timer -> real playback via AudioPlayerService (does the
///     actual work; see PlayerViewModel for where this gets driven).
///  2. Background fallback -> local notification, best-effort only, cannot
///     wake the Apple TV from real standby.
struct AzanSchedulerService {
    func requestNotificationAuthorization() async throws -> Bool {
        try await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound])
    }

    /// Schedules one calendar-triggered notification per upcoming prayer.
    /// Call once a day (e.g. at midnight or app-foreground) after computing
    /// the day's schedule from PrayerTimeService.
    func scheduleFallbackNotifications(for schedule: [PrayerSchedule]) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        for prayer in schedule {
            let content = UNMutableNotificationContent()
            content.title = prayer.prayerName
            // TODO(verify): localize this string via LocalizationService
            content.body = "It's time for \(prayer.prayerName) prayer"
            content.sound = .default

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute, .second],
                from: prayer.time
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(
                identifier: "azan-\(prayer.prayerName)-\(prayer.time.timeIntervalSince1970)",
                content: content,
                trigger: trigger
            )
            center.add(request)
        }
    }
}
