import SwiftUI

struct Preferences: View {
    @ObservedObject var session: Session
    @ObservedObject var updates: Updates
    @Binding var language: AppLanguage

    var body: some View {
        Form {
            Picker("Language", selection: $language) {
                ForEach(AppLanguage.allCases, id: \.self) { option in
                    Text(verbatim: option.nativeName).tag(option)
                }
            }
            .pickerStyle(.menu)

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

            if updates.isConfigured {
                Section {
                    Toggle("Automatically check for updates", isOn: Binding(
                        get: { updates.automatic }, set: updates.setAutomatic
                    ))
                    .toggleStyle(.checkbox)

                    Button("Check for Updates…", action: updates.check)
                        .disabled(!updates.canCheck)
                }
            }
        }
        .formStyle(.grouped)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Link(destination: URL(string: "https://www.vd-developer.online/")!) {
                        HStack(spacing: 4) {
                            Text("Made by Vladyslav Dihtiarenko")
                            Image(systemName: "arrow.up.right.square")
                                .accessibilityHidden(true)
                        }
                    }
                    .help("www.vd-developer.online")

                    Link(destination: URL(string: "https://monobase.com.ua/77PRpdwKEegT3p")!) {
                        Label("Support the developer", systemImage: "heart")
                    }
                    .help("monobase.com.ua")
                }
                .foregroundStyle(Color(nsColor: .linkColor))

                Spacer()
                if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
                    Text("Version \(version)")
                        .foregroundStyle(.secondary)
                }
            }
            .font(.caption)
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
        .frame(width: 424, height: updates.isConfigured ? 444 : 340)
    }
}
