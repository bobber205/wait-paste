import SwiftUI
import AppKit
import WaitPasteCore

@MainActor
final class QuickLookState: ObservableObject {
    @Published var item: ClipItem
    @Published var draftText: String
    @Published var isEditing: Bool
    let image: NSImage?

    init(item: ClipItem, image: NSImage?, startEditing: Bool) {
        self.item = item
        self.draftText = item.plainText ?? ""
        self.isEditing = startEditing && item.plainText != nil
        self.image = image
    }
}

struct QuickLookView: View {
    @ObservedObject var state: QuickLookState
    let onSave: (String) -> Void
    let onPaste: (String?, Bool) -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(state.item.kind.rawValue.uppercased())
                    .font(.caption.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.accentColor.opacity(0.2), in: Capsule())
                Text(state.item.sourceAppName ?? "Clipboard")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                if state.item.plainText != nil {
                    Button(state.isEditing ? "Preview" : "Edit (⌘E)") {
                        state.isEditing.toggle()
                    }
                    .controlSize(.small)
                }
                Button("Close") { onClose() }
                    .keyboardShortcut(.escape, modifiers: [])
                    .controlSize(.small)
            }

            Divider()

            Group {
                if let image = state.image {
                    ScrollView([.horizontal, .vertical]) {
                        Image(nsImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxWidth: 680, maxHeight: 420)
                    }
                    if let ocr = state.item.ocrText, !ocr.isEmpty {
                        Text("OCR: \(ocr)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(3)
                    }
                } else if state.isEditing {
                    TextEditor(text: $state.draftText)
                        .font(state.item.kind == .code ? .system(size: 13, design: .monospaced) : .system(size: 13))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(6)
                        .background(Color(nsColor: .textBackgroundColor), in: RoundedRectangle(cornerRadius: 8))
                } else {
                    ScrollView {
                        Text(state.draftText)
                            .font(state.item.kind == .code ? .system(size: 13, design: .monospaced) : .system(size: 13))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(8)
                    }
                    .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 8))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack {
                if let image = state.image {
                    Text("\(Int(image.size.width))×\(Int(image.size.height)) px")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("\(state.draftText.count) characters")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if state.isEditing {
                    Button("Save") {
                        onSave(state.draftText)
                        state.isEditing = false
                    }
                    .keyboardShortcut("s", modifiers: .command)
                    Button("Save & Paste") {
                        onSave(state.draftText)
                        onPaste(state.draftText, false)
                    }
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut(.return, modifiers: .command)
                } else {
                    Button("Paste Plain") { onPaste(nil, true) }
                    Button("Paste") { onPaste(nil, false) }
                        .buttonStyle(.borderedProminent)
                        .keyboardShortcut(.return, modifiers: [])
                }
            }
        }
        .padding(16)
        .frame(width: 640, height: 460)
        .background(.ultraThinMaterial)
    }
}

@MainActor
public final class QuickLookPanelController {
    private var panel: NSPanel?

    public var isVisible: Bool { panel?.isVisible ?? false }

    public func show(
        item: ClipItem,
        image: NSImage?,
        startEditing: Bool,
        onSave: @escaping (String) -> Void,
        onPaste: @escaping (String?, Bool) -> Void
    ) {
        close()
        let state = QuickLookState(item: item, image: image, startEditing: startEditing)
        let view = QuickLookView(
            state: state,
            onSave: onSave,
            onPaste: { [weak self] edited, plain in
                self?.close()
                onPaste(edited, plain)
            },
            onClose: { [weak self] in self?.close() }
        )
        let p = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 640, height: 460),
            styleMask: [.titled, .closable, .resizable, .utilityWindow],
            backing: .buffered,
            defer: false
        )
        p.title = startEditing ? "Edit Clip" : "Quick Look"
        p.level = .floating
        p.isFloatingPanel = true
        p.contentView = NSHostingView(rootView: view)
        p.center()
        p.makeKeyAndOrderFront(nil)
        self.panel = p
    }

    public func close() {
        panel?.orderOut(nil)
        panel = nil
    }
}
