import Foundation
import Testing
@testable import WaitPasteCore

@Suite("UpdateChecker Tests")
struct UpdateCheckerTests {
    @Test("Semantic version comparison")
    func versionComparison() {
        #expect(UpdateChecker.isNewer("v0.2.0", than: "0.1.0"))
        #expect(UpdateChecker.isNewer("1.0.0", than: "0.9.9"))
        #expect(!UpdateChecker.isNewer("0.1.0", than: "0.1.0"))
        #expect(!UpdateChecker.isNewer("0.1.0", than: "0.2.0"))
    }

    @Test("Parses GitHub release JSON with DMG asset")
    func parseReleaseJSON() throws {
        let json = """
        {
          "tag_name": "v0.2.0",
          "html_url": "https://github.com/bobber205/wait-paste/releases/tag/v0.2.0",
          "assets": [
            { "name": "WaitPaste.dmg", "browser_download_url": "https://github.com/bobber205/wait-paste/releases/download/v0.2.0/WaitPaste.dmg" }
          ]
        }
        """
        let info = try UpdateChecker.parseGitHubRelease(Data(json.utf8))
        #expect(info.version == "v0.2.0")
        #expect(info.dmgURL?.lastPathComponent == "WaitPaste.dmg")
    }
}
