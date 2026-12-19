import SwiftUI

struct MenuPanel: View {
    @ObservedObject var session: Session
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        VStack(spacing: 12) {
            AwakeControls(session: session)
            Divider()
            HStack {
                Button {
                    NSApp.activate()
                    openSettings()
                } label: {
                    Label("Settings", systemImage: "gearshape")
                }
                Spacer()
                Button("Quit") { NSApp.terminate(nil) }
            }
            .padding(.horizontal, 12)
        }
        .frame(width: 336)
        .padding(.top, 20)
        .padding(.bottom, 12)
    }
}
