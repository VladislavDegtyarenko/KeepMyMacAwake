import Foundation

for source in Source.allCases {
    for threshold in [1, 20, 45, 99] {
        let ac = Power(isOnBattery: false, percent: 0)
        let low = Power(isOnBattery: true, percent: threshold)
        let charged = Power(isOnBattery: true, percent: threshold + 1)
        let unknown = Power(isOnBattery: true, percent: nil)

        assert(ac.mode(source: source, threshold: threshold) == (source == .battery ? .paused : .active))
        assert(low.mode(source: source, threshold: threshold) == .low)
        assert(charged.mode(source: source, threshold: threshold) == (source == .ac ? .paused : .active))
        assert(unknown.mode(source: source, threshold: threshold) == .unavailable)
    }
}

print("48 power checks passed")
