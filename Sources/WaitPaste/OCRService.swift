import Foundation

public enum OCRService {
    /// Runs Vision OCR in a short-lived `WaitPasteOCRHelper` subprocess and reaps it
    /// immediately so Vision/CoreML allocations never accumulate in the main app.
    public static func recognizeText(from imageData: Data) async -> String? {
        guard let helperURL = resolveHelperURL() else { return nil }
        return await Task.detached(priority: .utility) {
            let tempURL = FileManager.default.temporaryDirectory
                .appendingPathComponent("waitpaste-ocr-\(UUID().uuidString).img")
            do {
                try imageData.write(to: tempURL, options: .atomic)
            } catch {
                return nil
            }
            defer { try? FileManager.default.removeItem(at: tempURL) }

            let process = Process()
            process.executableURL = helperURL
            process.arguments = [tempURL.path]
            let outPipe = Pipe()
            process.standardOutput = outPipe
            process.standardError = FileHandle.nullDevice

            do {
                try process.run()
            } catch {
                return nil
            }

            let outputData = outPipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            guard process.terminationStatus == 0,
                  let text = String(data: outputData, encoding: .utf8)?
                    .trimmingCharacters(in: .whitespacesAndNewlines),
                  !text.isEmpty else {
                return nil
            }
            return text
        }.value
    }

    private static func resolveHelperURL() -> URL? {
        guard let execURL = Bundle.main.executableURL else { return nil }
        let sibling = execURL.deletingLastPathComponent().appendingPathComponent("WaitPasteOCRHelper")
        if FileManager.default.isExecutableFile(atPath: sibling.path) {
            return sibling
        }
        return nil
    }
}
