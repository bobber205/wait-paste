import Foundation
import AppKit

@MainActor
public enum SoundPlayer {
    public static func playConfiguredCopySound() {
        if UserDefaults.standard.bool(forKey: "muteCopySound") { return }
        let name = UserDefaults.standard.string(forKey: "copySound") ?? "04-subtle-chime"
        play(named: name)
    }

    public static func play(named name: String) {
        guard name != "none", !name.isEmpty else { return }
        if let url = Bundle.main.url(forResource: name, withExtension: "wav", subdirectory: "Sounds")
            ?? Bundle.main.url(forResource: name, withExtension: "wav") {
            NSSound(contentsOf: url, byReference: true)?.play()
        }
    }
}
