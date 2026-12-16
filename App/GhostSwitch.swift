import SwiftUI

struct GhostSwitch: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        GhostSwitchControl(isOn: configuration.$isOn)
            .accessibilityRepresentation {
                Toggle(isOn: configuration.$isOn) { configuration.label }
                    .toggleStyle(.switch)
            }
    }
}

private struct GhostSwitchControl: View {
    @Binding var isOn: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled
    @GestureState private var drag: Drag?

    private let DRAG_THRESHOLD: CGFloat = 4

    private struct Drag {
        let startedOn: Bool
        var translation: CGFloat = 0
        var moved = false
    }

    var body: some View {
        let currentDrag = drag.flatMap { $0.startedOn == isOn ? $0 : nil }
        let progress = currentDrag.map { self.progress(from: $0.startedOn, translation: $0.translation) }
        let settle = reduceMotion || currentDrag != nil ? nil : Animation.spring(duration: 0.56, bounce: 0.22)

        Button {
            isOn.toggle()
        } label: {
            GhostTrack(progress: progress ?? (isOn ? 1 : 0), isPressed: currentDrag != nil)
                .animation(settle, value: isOn)
                .animation(settle, value: currentDrag != nil)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .overlay {
            GeometryReader { geometry in
                Capsule()
                    .fill(.clear)
                    .contentShape(Capsule())
                    .gesture(pointerGesture(in: geometry.size))
                    .accessibilityHidden(true)
            }
            .allowsHitTesting(isEnabled)
        }
    }

    /** Follow the pointer during a drag and commit only on release. */
    private func pointerGesture(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($drag) { value, state, _ in
                var next = state ?? Drag(startedOn: isOn)
                next.translation = value.translation.width
                next.moved = next.moved || moved(value.translation)
                state = next
            }
            .onEnded { value in
                let startedOn = drag?.startedOn ?? isOn
                guard startedOn == isOn else {
                    return
                }

                if drag?.moved == true || moved(value.translation) {
                    let end = progress(from: startedOn, translation: value.predictedEndTranslation.width)
                    let next = end == 0.5 ? startedOn : end > 0.5
                    if next != isOn {
                        isOn = next
                    }
                } else if Capsule().path(in: CGRect(origin: .zero, size: size)).contains(value.location) {
                    isOn.toggle()
                }
            }
    }

    /** Distinguish a deliberate drag from minor pointer jitter. */
    private func moved(_ translation: CGSize) -> Bool {
        max(abs(translation.width), abs(translation.height)) >= DRAG_THRESHOLD
    }

    /** Clamp travel between the two ends of the track. */
    private func progress(from isOn: Bool, translation: CGFloat) -> Double {
        let start = isOn ? 1.0 : 0
        return min(1, max(0, start + Double(translation) / GhostTrack.TRAVEL))
    }
}
