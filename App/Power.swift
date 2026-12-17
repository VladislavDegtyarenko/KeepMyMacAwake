import Foundation
import IOKit.ps

enum Source: String, CaseIterable {
    case both = "both"
    case ac = "ac"
    case battery = "battery"

    var title: String {
        switch self {
        case .both: AppLanguage.localized("Battery & Power Adapter")
        case .ac: AppLanguage.localized("Power Adapter Only")
        case .battery: AppLanguage.localized("Battery Only")
        }
    }
}

enum Mode: Equatable {
    case active, paused, low, unavailable
}

struct Power {
    let isOnBattery: Bool
    let percent: Int?

    /** Read the internal battery, excluding UPS devices and accessories. */
    static func read() -> Power? {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let list = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] else {
            return nil
        }

        for item in list {
            guard let details = IOPSGetPowerSourceDescription(info, item)?.takeUnretainedValue() as? [String: Any],
                  details[kIOPSTypeKey] as? String == kIOPSInternalBatteryType,
                  let state = details[kIOPSPowerSourceStateKey] as? String,
                  [kIOPSACPowerValue, kIOPSBatteryPowerValue].contains(state) else {
                continue
            }

            var percent: Int?
            if let current = details[kIOPSCurrentCapacityKey] as? Int,
               let maximum = details[kIOPSMaxCapacityKey] as? Int, maximum > 0, (0...maximum).contains(current) {
                percent = current * 100 / maximum
            }

            return Power(isOnBattery: state == kIOPSBatteryPowerValue, percent: percent)
        }

        return nil
    }

    /** Low charge ends the session even when the source would otherwise pause it. */
    func mode(source: Source, threshold: Int) -> Mode {
        if isOnBattery {
            guard let percent else {
                return .unavailable
            }

            if percent <= threshold {
                return .low
            }
        }

        return source == .both || source == (isOnBattery ? .battery : .ac) ? .active : .paused
    }
}
