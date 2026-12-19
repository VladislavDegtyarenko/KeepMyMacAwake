import SwiftUI

enum SleepStatus: Equatable {
    case off, active, paused(Source), lowBattery(Int), unknown
}

struct SleepMessage: View {
    let status: SleepStatus

    private var message: (icon: String, color: Color, title: LocalizedStringKey, detail: LocalizedStringKey) {
        switch status {
        case .off:
            ("moon.zzz.fill", .indigo, "Your Mac can sleep", "Turn on to keep it awake with the lid closed.")
        case .active:
            ("checkmark.circle.fill", .green, "Keeping your Mac awake", "You can close the lid and keep tasks running.")
        case .paused(let source):
            ("pause.circle.fill", .orange, "Paused", source == .ac
                ? "Plug in your Mac to resume." : "Unplug your Mac to resume.")
        case .lowBattery(let threshold):
            ("battery.25percent", .orange, "Battery limit reached (\(threshold)%)", "Charge your Mac, then turn the switch back on.")
        case .unknown:
            ("exclamationmark.triangle.fill", .orange, "Sleep status unknown", "Check your Mac’s power settings.")
        }
    }

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: message.icon)
                    .foregroundStyle(message.color)
                    .accessibilityHidden(true)
                Text(message.title).font(.headline)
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
