import SwiftUI

/// On-screen clock overlay, 12/24-hour format driven by a user setting.
/// TODO: read the format preference from SettingsViewModel instead of the
/// hardcoded `use24Hour` once that ViewModel exists.
struct ClockOverlayView: View {
    @State private var now = Date()
    var use24Hour: Bool = true

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        Text(now, formatter: formatter)
            .onReceive(timer) { now = $0 }
    }

    private var formatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = use24Hour ? "HH:mm" : "h:mm a"
        return f
    }
}
