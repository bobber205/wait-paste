import Foundation
import Vision

public enum OCRService {
    /// Extracts recognized text from PNG/TIFF/JPEG image data using macOS Vision on a background thread.
    public static func recognizeText(from imageData: Data) async -> String? {
        await Task.detached(priority: .utility) {
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(data: imageData, options: [:])
            do {
                try handler.perform([request])
                let observations = request.results ?? []
                let lines = observations.compactMap { $0.topCandidates(1).first?.string }
                let joined = lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
                return joined.isEmpty ? nil : joined
            } catch {
                return nil
            }
        }.value
    }
}
