import Foundation

enum Installer {
    static let LABEL = "local.keepmymacawake"
    static let PLIST = "/Library/LaunchDaemons/\(LABEL).plist"

    /** Authorize only initial setup. Verify the copied executable before installing it. */
    static func install() throws {
        guard let helper = Bundle.main.url(forResource: "SleepService", withExtension: nil) else {
            throw Failure(AppLanguage.localized("The system service is missing from the app."))
        }

        let staging = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.copyItem(at: helper, to: staging)
        defer { try? FileManager.default.removeItem(at: staging) }

        let binary = "/Library/PrivilegedHelperTools/\(LABEL)"
        let script = """
        set -eu
        umask 022
        test ! -e '\(PLIST)'
        /bin/mkdir -p /Library/PrivilegedHelperTools
        dir=$(/usr/bin/mktemp -d /private/var/root/awake.XXXXXXXX)
        trap '/bin/rm -f "$dir/service" "$dir/job.plist" && /bin/rmdir "$dir"' EXIT
        /bin/cp '\(staging.path.replacingOccurrences(of: "'", with: "'\\''"))' "$dir/service"
        cd "$dir"
        echo '\(SERVICE_HASH)  service' | /usr/bin/shasum -a 256 -c -
        /bin/cat > job.plist <<'PLIST'
        <?xml version="1.0" encoding="UTF-8"?>
        <plist version="1.0"><dict>
        <key>Label</key><string>\(LABEL)</string>
        <key>ProgramArguments</key><array><string>\(binary)</string><string>\(getuid())</string></array>
        <key>KeepAlive</key><true/>
        </dict></plist>
        PLIST
        /usr/bin/install -o root -g wheel -m 755 service '\(binary)'
        /usr/bin/install -o root -g wheel -m 644 job.plist '\(PLIST)'
        if ! /bin/launchctl bootstrap system '\(PLIST)'; then
            /bin/rm -f '\(PLIST)' '\(binary)'
            exit 1
        fi
        """

        let escaped = script.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
        let command = "do shell script \"\(escaped)\" with administrator privileges"
        guard let appleScript = NSAppleScript(source: command) else {
            throw Failure(AppLanguage.localized("Could not prepare the installation."))
        }

        var error: NSDictionary?
        appleScript.executeAndReturnError(&error)
        if let error {
            throw Failure(error[NSAppleScript.errorMessage] as? String ?? AppLanguage.localized("Could not install the system service."))
        }
    }
}

struct Failure: LocalizedError {
    let errorDescription: String?

    init(_ message: String) {
        errorDescription = message
    }
}
