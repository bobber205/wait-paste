import Foundation
import Vision

// Short-lived Vision OCR helper: takes an image file path as argv[1],
// writes recognized UTF-8 text to stdout, and exits so Vision/CoreML
// memory is immediately reclaimed by macOS.
guard CommandLine.arguments.count >= 2 else {
    fputs("Usage: WaitPasteOCRHelper <image-path>\n", stderr)
    exit(2)
}

let imageURL = URL(fileURLWithPath: CommandLine.arguments[1])
guard let data = try? Data(contentsOf: imageURL), !data.isEmpty else {
    exit(1)
}

let request = VNRecognizeTextRequest()
request.recognitionLevel = .accurate
request.usesLanguageCorrection = true

let handler = VNImageRequestHandler(data: data, options: [:])
do {
    try handler.perform([request])
    let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
    let text = lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
    if !text.isEmpty, let out = text.data(using: .utf8) {
        FileHandle.standardOutput.write(out)
    }
    exit(0)
} catch {
    exit(1)
}
