import SwiftUI

struct Preferences: View {
    @ObservedObject var session: Session

    var body: some View {
        Form {
            Picker("Power source", selection: $session.source) {
                ForEach(Source.allCases, id: \.self) { source in
                    Text(source.title).tag(source)
                }
            }

            Section {
                Stepper("Turn off at \(session.threshold)%", value: $session.threshold, in: 1...99)
            } footer: {
                Text("On battery, the switch turns off at this level. Plugging in won’t turn it back on.")
            }
        }
        .formStyle(.grouped)
        .frame(width: 424, height: 212)
    }
}
