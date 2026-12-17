import AppKit
import Combine
import Sparkle

@MainActor
final class Updates: NSObject, ObservableObject, SPUUpdaterDelegate {
    let isConfigured = Bundle.main.object(forInfoDictionaryKey: "SUPublicEDKey") != nil
    private weak var session: Session?
    private lazy var controller = SPUStandardUpdaterController(
        startingUpdater: false, updaterDelegate: self, userDriverDelegate: nil
    )

    @Published private(set) var canCheck = false
    @Published private(set) var automatic = false

    func start(session: Session) {
        guard isConfigured, self.session == nil else {
            return
        }

        self.session = session
        controller.startUpdater()
        controller.updater.publisher(for: \.canCheckForUpdates).assign(to: &$canCheck)
        controller.updater.publisher(for: \.automaticallyChecksForUpdates).assign(to: &$automatic)
    }

    func setAutomatic(_ enabled: Bool) {
        controller.updater.automaticallyChecksForUpdates = enabled
    }

    func check() {
        controller.checkForUpdates(nil)
    }

    /** Active and paused sessions both need consent before releasing the sleep service. */
    func updaterShouldRelaunchApplication(_ updater: SPUUpdater) -> Bool {
        guard let session, session.isOn else {
            return true
        }

        let alert = NSAlert()
        alert.messageText = AppLanguage.localized("End this session and update?")
        alert.informativeText = AppLanguage.localized("Your Mac may sleep after the app restarts.")
        alert.addButton(withTitle: AppLanguage.localized("Cancel"))
        alert.addButton(withTitle: AppLanguage.localized("End Session and Update"))
        guard alert.runModal() == .alertSecondButtonReturn else {
            return false
        }

        session.stop()
        return session.status == .off
    }
}
