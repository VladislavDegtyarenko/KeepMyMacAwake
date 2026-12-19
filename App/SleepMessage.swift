import SwiftUI

enum SleepStatus: Equatable {
    case off, active, paused(Source), lowBattery(Int), unknown

    var title: LocalizedStringKey {
        switch self {
        case .off: "Your Mac can sleep"
        case .active: "Keeping your Mac awake"
        case .paused: "Paused"
        case .lowBattery(let threshold): "Battery limit reached (\(threshold)%)"
        case .unknown: "Sleep status unknown"
        }
    }
}

struct SleepMessage: View {
    let status: SleepStatus

    private var message: (icon: String, color: Color, detail: LocalizedStringKey) {
        switch status {
        case .off:
            ("moon.zzz.fill", .indigo, "Turn on to keep it awake with the lid closed.")
        case .active:
            ("checkmark.circle.fill", .green, "You can close the lid and keep tasks running.")
        case .paused(let source):
            ("pause.circle.fill", .orange, source == .ac
                ? "Plug in your Mac to resume." : "Unplug your Mac to resume.")
        case .lowBattery:
            ("battery.25percent", .orange, "Charge your Mac, then turn the switch back on.")
        case .unknown:
            ("exclamationmark.triangle.fill", .orange, "Check your Mac’s power settings.")
        }
    }

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: message.icon)
                    .foregroundStyle(message.color)
                    .accessibilityHidden(true)
                Text(status.title).font(.headline)
            }
            Text(message.detail)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(width: 312, height: 54)
        .accessibilityElement(children: .combine)
    }
}
