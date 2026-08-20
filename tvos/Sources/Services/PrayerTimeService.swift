import Foundation
// import Adhan   // TODO: add via SPM first — see MAC_SETUP_CHECKLIST.md

/// Wraps the Adhan-swift package. Kept as a thin adapter so the rest of the
/// app depends on our own `PrayerSchedule` type, not the library's types
/// directly — makes it cheap to swap calculation libraries later if needed.
struct PrayerTimeService {
    struct Location {
        let latitude: Double
        let longitude: Double
        let timeZoneIdentifier: String
    }

    /// TODO(verify): once Adhan-swift is added, replace this stub with the
    /// real `Coordinates` + `PrayerTimes` calls. Sketch (per Adhan-swift's
    /// README, unverified against the actual package API surface):
    ///
    ///   let coordinates = Coordinates(latitude: location.latitude,
    ///                                  longitude: location.longitude)
    ///   var params = CalculationMethod.muslimWorldLeague.params
    ///   let prayers = PrayerTimes(coordinates: coordinates,
    ///                             date: DateComponents(...),
    ///                             calculationParameters: params)
    ///   // then map prayers.fajr / .dhuhr / .asr / .maghrib / .isha to
    ///   // [PrayerSchedule].
    func todaySchedule(for location: Location, on date: Date = Date()) -> [PrayerSchedule] {
        []
    }

    func nextPrayer(after date: Date, schedule: [PrayerSchedule]) -> PrayerSchedule? {
        schedule
            .filter { $0.time > date }
            .sorted { $0.time < $1.time }
            .first
    }
}
