import Foundation
import AppKit

public enum AutoUpdater {
    public static func downloadAndInstall(from dmgURL: URL) async throws {
        let (tempFile, response) = try await URLSession.shared.download(from: dmgURL)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        let dmgPath = FileManager.default.temporaryDirectory
            .appendingPathComponent("WaitPaste-update-\(UUID().uuidString).dmg")
        try FileManager.default.moveItem(at: tempFile, to: dmgPath)

        let targetApp: String
        if Bundle.main.bundlePath.hasSuffix(".app") {
            targetApp = Bundle.main.bundlePath
        } else {
            targetApp = "/Applications/WaitPaste.app"
        }

        let pid = ProcessInfo.processInfo.processIdentifier
        let script = """
        #!/bin/sh
        set -e
        DMG="$1"
        TARGET="$2"
        OLD_PID="$3"
        MNT="$(mktemp -d /tmp/waitpaste-update-XXXXXX)"
        hdiutil attach -nobrowse -quiet -mountpoint "$MNT" "$DMG"
        while kill -0 "$OLD_PID" 2>/dev/null; do sleep 0.2; done
        rm -rf "$TARGET"
        cp -R "$MNT/WaitPaste.app" "$TARGET"
        hdiutil detach "$MNT" -force -quiet || true
        rm -rf "$MNT" "$DMG"
        open "$TARGET"
        """

        let scriptPath = FileManager.default.temporaryDirectory
            .appendingPathComponent("waitpaste-updater-\(UUID().uuidString).sh")
        try script.write(to: scriptPath, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: scriptPath.path)

        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/bin/sh")
        proc.arguments = [scriptPath.path, dmgPath.path, targetApp, "\(pid)"]
        try proc.run()

        await MainActor.run {
            NSApplication.shared.terminate(nil)
        }
    }
}
