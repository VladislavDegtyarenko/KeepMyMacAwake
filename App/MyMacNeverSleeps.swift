import SwiftUI

@main
struct MyMacNeverSleeps: App {
    @StateObject private var session = Session()

    var body: some Scene {
        Window("MyMacNeverSleeps", id: "main") {
            VStack(spacing: 16) {
                Toggle("Keep Mac awake", isOn: Binding(get: { session.isOn }, set: session.toggle))
                    .toggleStyle(GhostSwitch())

                SleepMessage(status: session.status)
            }
            .frame(width: 336, height: 224)
            .toolbar {
                SettingsLink {
                    Label("Settings", systemImage: "gearshape")
                }
                .help("Settings")
            }
            .alert("MyMacNeverSleeps", isPresented: Binding(get: { session.error != nil }, set: { _ in session.error = nil })) {
                Button("OK") { session.error = nil }
            } message: {
                Text(session.error ?? "")
            }
        }
        .windowResizability(.contentSize)

        Settings {
            Preferences(session: session)
        }
    }
}
