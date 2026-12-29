import SwiftUI
import AppKit
import UniformTypeIdentifiers
import WaitPasteCore

struct ShelfView: View {
    @ObservedObject var viewModel: ShelfViewModel
    @AppStorage("shelfEdge") private var shelfEdgeRaw = ShelfEdge.bottom.rawValue

    private var isVertical: Bool {
        let edge = ShelfEdge(rawValue: shelfEdgeRaw) ?? .bottom
        return edge == .left || edge == .right
    }

    private var chibiAlignment: Alignment {
        let edge = ShelfEdge(rawValue: shelfEdgeRaw) ?? .bottom
        switch edge {
        case .top: return .top
        case .bottom: return .bottom
        case .left: return .leading
        case .right: return .trailing
        }
    }

    var body: some View {
        ZStack(alignment: chibiAlignment) {
            fullShelf
                .opacity(viewModel.isDragging ? 0 : 1)
                .allowsHitTesting(!viewModel.isDragging)
            if viewModel.isDragging {
                chibiDragBar
            }
        }
        .preferredColorScheme(.dark)
    }

    private var brandGlyph: some View {
        Group {
            if let img = MenuBarIconLoader.load(named: "menubar-glass-stack") {
                Image(nsImage: img)
                    .resizable()
                    .renderingMode(.template)
                    .aspectRatio(contentMode: .fit)
                    .foregroundStyle(.white.opacity(0.95))
            } else {
                Image(systemName: "rectangle.stack.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.95))
            }
        }
    }

    private var chibiDragBar: some View {
        HStack(spacing: 8) {
            brandGlyph
                .frame(width: 18, height: 18)
            Text("PasteDeck")
                .font(.system(size: 12.5, weight: .bold))
                .foregroundStyle(.white)
            Text("· Drop anywhere")
                .font(.system(size: 11.5))
                .foregroundStyle(.white.opacity(0.65))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(
            ZStack {
                VisualEffectView(material: .hudWindow)
                Color(red: 0.11, green: 0.13, blue: 0.16).opacity(0.88)
            }
        )
        .clipShape(Capsule())
        .overlay(Capsule().strokeBorder(Color.white.opacity(0.18), lineWidth: 1))
        .shadow(color: .black.opacity(0.35), radius: 12, y: 6)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: chibiAlignment)
        .padding(8)
    }

    private var fullShelf: some View {
        VStack(spacing: 12) {
            if isVertical {
                verticalTopBar
            } else {
                topBar
            }
            carousel
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            ZStack {
                VisualEffectView(material: .hudWindow)
                Color(red: 0.11, green: 0.13, blue: 0.16).opacity(0.86)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.5), radius: 24, y: 12)
    }

    private var verticalTopBar: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                brandGlyph
                    .frame(width: 20, height: 20)
                Text("PasteDeck")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                Spacer()
                pasteStackButton
                preferencesButton
            }
            searchField
            ScrollView(.horizontal, showsIndicators: false) {
                tabPillBar
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 7) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.45))
            TextField("Search clipboard, OCR text, apps…", text: $viewModel.searchQuery)
                .textFieldStyle(.plain)
                .font(.system(size: 12.5))
                .foregroundStyle(.white)
            if !viewModel.searchQuery.isEmpty {
                Button {
                    viewModel.searchQuery = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.white.opacity(0.45))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(Color.white.opacity(0.1), lineWidth: 1))
    }

    private var tabPillBar: some View {
        HStack(spacing: 2) {
            tabPill(title: "Clipboard", isActive: viewModel.activePinboardID == nil && viewModel.activeKind == nil) {
                viewModel.selectTab(pinboardID: nil, kind: nil)
            }
            tabPill(title: "Code", isActive: viewModel.activeKind == .code) {
                viewModel.selectTab(pinboardID: nil, kind: .code)
            }
            tabPill(title: "Text", isActive: viewModel.activeKind == .text) {
                viewModel.selectTab(pinboardID: nil, kind: .text)
            }
            tabPill(title: "Screenshots", isActive: viewModel.activeKind == .screenshot) {
                viewModel.selectTab(pinboardID: nil, kind: .screenshot)
            }
            ForEach(viewModel.pinboards) { board in
                tabPill(title: board.name, isActive: viewModel.activePinboardID == board.id) {
                    viewModel.selectTab(pinboardID: board.id, kind: nil)
                }
            }
        }
        .padding(3)
        .background(Color.black.opacity(0.28), in: Capsule())
        .overlay(Capsule().strokeBorder(Color.white.opacity(0.08), lineWidth: 1))
    }

    private var pasteStackButton: some View {
        Button {
            viewModel.onTogglePasteStack?()
        } label: {
            HStack(spacing: 8) {
                Text("Paste Stack")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))
                Capsule()
                    .fill(viewModel.isPasteStackActive ? Color.teal : Color.white.opacity(0.2))
                    .frame(width: 28, height: 16)
                    .overlay(
                        Circle()
                            .fill(.white)
                            .frame(width: 12, height: 12)
                            .offset(x: viewModel.isPasteStackActive ? 6 : -6),
                        alignment: .center
                    )
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(Color.white.opacity(0.1), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var preferencesButton: some View {
        Button {
            viewModel.onOpenPreferences?()
        } label: {
            Image(systemName: "gearshape")
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.75))
                .frame(width: 28, height: 28)
                .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(Color.white.opacity(0.1), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .help("Preferences (⌘,)")
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                brandGlyph
                    .frame(width: 20, height: 20)
                Text("PasteDeck")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
            }
            searchField.frame(maxWidth: 250)
            Spacer(minLength: 8)
            tabPillBar
            Spacer(minLength: 8)
            pasteStackButton
            preferencesButton
        }
    }

    private func tabPill(title: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11.5, weight: isActive ? .semibold : .medium))
                .padding(.horizontal, 11)
                .padding(.vertical, 5)
                .background(
                    isActive ? Color.white.opacity(0.16) : Color.clear,
                    in: Capsule()
                )
                .foregroundStyle(isActive ? .white : .white.opacity(0.62))
        }
        .buttonStyle(.plain)
    }

    private var carousel: some View {
        Group {
            if viewModel.items.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "doc.on.clipboard")
                        .font(.system(size: 26))
                        .foregroundStyle(.white.opacity(0.35))
                    Text(viewModel.searchQuery.isEmpty ? "Copy something to see it here" : "No matching clips")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.5))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollViewReader { proxy in
                    ScrollView(isVertical ? .vertical : .horizontal, showsIndicators: false) {
                        Group {
                            if isVertical {
                                LazyVStack(spacing: 12) {
                                    cardList
                                }
                                .padding(.vertical, 4)
                            } else {
                                LazyHStack(spacing: 14) {
                                    cardList
                                }
                                .padding(.horizontal, 4)
                                .padding(.vertical, 2)
                            }
                        }
                    }
                    .onChange(of: viewModel.scrollToSelectionToken) { _ in
                        if viewModel.items.indices.contains(viewModel.selectedIndex) {
                            let anchor: UnitPoint = viewModel.selectedIndex == 0
                                ? (isVertical ? .top : .leading)
                                : .center
                            proxy.scrollTo(viewModel.items[viewModel.selectedIndex].id, anchor: anchor)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var cardList: some View {
        ForEach(Array(viewModel.items.enumerated()), id: \.element.id) { index, item in
            ClipCardView(
                item: item,
                index: index,
                isSelected: index == viewModel.selectedIndex,
                cachedImage: viewModel.cachedImagePreview(for: item),
                loadImage: { await viewModel.loadImagePreview(for: item) },
                cardWidth: isVertical ? 314 : 266
            )
            .id(item.id)
            .overlay(
                CardDragOverlay(
                    item: item,
                    store: viewModel.store,
                    onClick: { viewModel.selectedIndex = index },
                    onDoubleClick: { plainTextOnly in viewModel.pasteAt(index, plainTextOnly: plainTextOnly) },
                    onDragBegin: { viewModel.beginDrag() },
                    onDragEnd: { viewModel.endDrag() }
                )
            )
            .contextMenu {
                Button("Paste") { viewModel.pasteAt(index, plainTextOnly: false) }
                Button("Paste as Plain Text") { viewModel.pasteAt(index, plainTextOnly: true) }
                if item.plainText != nil {
                    Menu("Transform & Paste (⌥⏎)") {
                        ForEach(PasteTransform.allCases) { transform in
                            Button(transform.rawValue) {
                                viewModel.selectedIndex = index
                                viewModel.pasteSelected(transform: transform)
                            }
                        }
                    }
                }
                Button("Jump to Context (⌘J)") {
                    viewModel.selectedIndex = index
                    viewModel.jumpToContext()
                }
                Button("Quick Look (Space)") {
                    viewModel.selectedIndex = index
                    viewModel.openQuickLook(editing: false)
                }
                if item.plainText != nil {
                    Button("Edit (⌘E)") {
                        viewModel.selectedIndex = index
                        viewModel.openQuickLook(editing: true)
                    }
                }
                if item.kind == .url, let raw = item.plainText, let url = URL(string: raw) {
                    Button("Open in Browser") { NSWorkspace.shared.open(url) }
                }
                Divider()
                Menu("Pin to Board") {
                    ForEach(viewModel.pinboards) { board in
                        Button(board.name) {
                            viewModel.assignPinboard(itemID: item.id, pinboardID: board.id)
                        }
                    }
                    if item.pinboardID != nil {
                        Divider()
                        Button("Unpin") {
                            viewModel.assignPinboard(itemID: item.id, pinboardID: nil)
                        }
                    }
                }
                Divider()
                Button("Delete", role: .destructive) {
                    viewModel.selectedIndex = index
                    viewModel.deleteSelected()
                }
            }
        }
    }
}

private struct CardDragOverlay: NSViewRepresentable {
    let item: ClipItem
    let store: ClipboardStore
    let onClick: () -> Void
    let onDoubleClick: (Bool) -> Void
    let onDragBegin: () -> Void
    let onDragEnd: () -> Void

    func makeNSView(context: Context) -> CardDragNSView {
        let view = CardDragNSView()
        view.update(item: item, store: store, onClick: onClick, onDoubleClick: onDoubleClick, onDragBegin: onDragBegin, onDragEnd: onDragEnd)
        return view
    }

    func updateNSView(_ nsView: CardDragNSView, context: Context) {
        nsView.update(item: item, store: store, onClick: onClick, onDoubleClick: onDoubleClick, onDragBegin: onDragBegin, onDragEnd: onDragEnd)
    }
}

private final class CardDragNSView: NSView, NSDraggingSource {
    private var item: ClipItem?
    private var store: ClipboardStore?
    private var onClick: (() -> Void)?
    private var onDoubleClick: ((Bool) -> Void)?
    private var onDragBegin: (() -> Void)?
    private var onDragEnd: (() -> Void)?
    private var mouseDownEvent: NSEvent?
    private var pointerState = CardPointerState()

    func update(
        item: ClipItem,
        store: ClipboardStore,
        onClick: @escaping () -> Void,
        onDoubleClick: @escaping (Bool) -> Void,
        onDragBegin: @escaping () -> Void,
        onDragEnd: @escaping () -> Void
    ) {
        self.item = item
        self.store = store
        self.onClick = onClick
        self.onDoubleClick = onDoubleClick
        self.onDragBegin = onDragBegin
        self.onDragEnd = onDragEnd
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        mouseDownEvent = event
        let action = pointerState.mouseDown(
            x: point.x,
            y: point.y,
            timestamp: event.timestamp,
            clickCount: event.clickCount,
            doubleClickInterval: NSEvent.doubleClickInterval,
            shiftPressed: event.modifierFlags.contains(.shift)
        )
        if case .paste(let plainTextOnly) = action {
            onDoubleClick?(plainTextOnly)
        }
    }

    override func mouseDragged(with event: NSEvent) {
        guard let item, let store, let downEvent = mouseDownEvent else { return }
        let cur = convert(event.locationInWindow, from: nil)
        guard pointerState.mouseDragged(x: cur.x, y: cur.y) == .beginDrag else { return }

        let draggingItems = makeDraggingItems(for: item, store: store)
        guard !draggingItems.isEmpty else { return }
        beginDraggingSession(with: draggingItems, event: downEvent, source: self)
    }

    override func mouseUp(with event: NSEvent) {
        if pointerState.mouseUp() == .select {
            onClick?()
        }
        mouseDownEvent = nil
    }

    // Pass right-clicks through so SwiftUI .contextMenu still opens
    override func rightMouseDown(with event: NSEvent) {
        nextResponder?.rightMouseDown(with: event)
    }

    func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        return .copy
    }

    func draggingSession(_ session: NSDraggingSession, willBeginAt screenPoint: NSPoint) {
        onDragBegin?()
    }

    func draggingSession(_ session: NSDraggingSession, endedAt screenPoint: NSPoint, operation: NSDragOperation) {
        onDragEnd?()
    }

    private static func textPasteboardItem(_ text: String, extra: ((NSPasteboardItem) -> Void)? = nil) -> NSPasteboardItem {
        let pbItem = NSPasteboardItem()
        pbItem.setString(text, forType: .string)
        extra?(pbItem)
        return pbItem
    }

    private func makeDraggingItems(for item: ClipItem, store: ClipboardStore) -> [NSDraggingItem] {
        let previewFrame = NSRect(x: bounds.midX - 60, y: bounds.midY - 38, width: 120, height: 76)
        let pbWriter: NSPasteboardWriting
        let fallbackText = item.plainText ?? item.title ?? ""

        if item.kind == .file, let paths = item.plainText {
            let first = paths.split(separator: "\n").first.map(String.init) ?? paths
            pbWriter = URL(fileURLWithPath: first) as NSURL
        } else if let blobHash = item.blobHash, let data = try? store.blobs.read(blobHash) {
            if item.blobUTI == "public.png" || item.blobUTI == "public.tiff" {
                let pngData: Data = {
                    if item.blobUTI == "public.png" { return data }
                    if let rep = NSBitmapImageRep(data: data),
                       let converted = rep.representation(using: .png, properties: [:]) {
                        return converted
                    }
                    return data
                }()
                let shortHash = String(blobHash.prefix(10))
                let tempURL = FileManager.default.temporaryDirectory
                    .appendingPathComponent("PasteDeck-\(shortHash).png")
                try? pngData.write(to: tempURL, options: .atomic)

                let pbItem = NSPasteboardItem()
                pbItem.setString(tempURL.absoluteString, forType: .fileURL)
                pbItem.setData(pngData, forType: .png)
                let di = NSDraggingItem(pasteboardWriter: pbItem)
                if let img = NSImage(data: pngData) {
                    di.setDraggingFrame(previewFrame, contents: img)
                }
                return [di]
            } else if item.blobUTI == "public.html" {
                pbWriter = Self.textPasteboardItem(fallbackText) { $0.setData(data, forType: .html) }
            } else if item.blobUTI == "public.rtf" {
                pbWriter = Self.textPasteboardItem(fallbackText) { $0.setData(data, forType: .rtf) }
            } else {
                pbWriter = Self.textPasteboardItem(fallbackText)
            }
        } else if item.kind == .url, let raw = item.plainText, let url = URL(string: raw) {
            pbWriter = Self.textPasteboardItem(raw) { $0.setString(url.absoluteString, forType: .URL) }
        } else {
            pbWriter = Self.textPasteboardItem(fallbackText)
        }

        let di = NSDraggingItem(pasteboardWriter: pbWriter)
        let previewText = (item.plainText ?? item.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if !previewText.isEmpty, let ghost = Self.makeTextDragGhost(text: previewText) {
            di.setDraggingFrame(NSRect(x: bounds.midX - ghost.size.width / 2, y: bounds.midY - ghost.size.height / 2, width: ghost.size.width, height: ghost.size.height), contents: ghost)
        } else {
            let iconImg = NSApp.applicationIconImage
            di.setDraggingFrame(NSRect(x: bounds.midX - 24, y: bounds.midY - 24, width: 48, height: 48), contents: iconImg)
        }
        return [di]
    }

    private static func makeTextDragGhost(text: String) -> NSImage? {
        let size = NSSize(width: 210, height: 54)
        let img = NSImage(size: size)
        img.lockFocus()
        let rect = NSRect(origin: .zero, size: size)
        let path = NSBezierPath(roundedRect: rect.insetBy(dx: 1, dy: 1), xRadius: 10, yRadius: 10)
        NSColor(red: 0.14, green: 0.16, blue: 0.21, alpha: 0.94).setFill()
        path.fill()
        NSColor.white.withAlphaComponent(0.22).setStroke()
        path.lineWidth = 1
        path.stroke()

        let snippet = String(text.prefix(64)).replacingOccurrences(of: "\n", with: " ")
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 11.5, weight: .medium),
            .foregroundColor: NSColor.white.withAlphaComponent(0.92)
        ]
        (snippet as NSString).draw(in: rect.insetBy(dx: 12, dy: 10), withAttributes: attrs)
        img.unlockFocus()
        return img
    }
}

@MainActor
private enum AppIconCache {
    private static var cache: [String: NSImage] = [:]

    static func icon(forBundleID bundleID: String?) -> NSImage? {
        guard let bundleID else { return nil }
        if let cached = cache[bundleID] { return cached }
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else {
            return nil
        }
        let img = NSWorkspace.shared.icon(forFile: url.path)
        cache[bundleID] = img
        return img
    }
}

private struct ClipCardView: View {
    let item: ClipItem
    let index: Int
    let isSelected: Bool
    let cachedImage: NSImage?
    let loadImage: () async -> NSImage?
    let cardWidth: CGFloat

    @State private var loadedImage: NSImage?

    private var hasImageBlob: Bool {
        (item.blobUTI == "public.png" || item.blobUTI == "public.tiff") && item.blobHash != nil
    }

    private var displayImage: NSImage? {
        cachedImage ?? loadedImage
    }

    private var headerTitle: String {
        if item.kind == .screenshot { return "Screenshot" }
        return item.sourceAppName ?? item.kind.rawValue.capitalized
    }

    private var sourceAppIcon: NSImage? {
        AppIconCache.icon(forBundleID: item.sourceAppBundleID)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Clean dark header: [App Icon] Name · 2m ago
            HStack(spacing: 7) {
                if let appIcon = sourceAppIcon {
                    Image(nsImage: appIcon)
                        .resizable()
                        .frame(width: 18, height: 18)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                } else {
                    Image(systemName: item.kind == .screenshot ? "camera.viewfinder" : "doc.on.clipboard")
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.8))
                }
                Text(headerTitle)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text("·")
                    .foregroundStyle(.white.opacity(0.4))
                Text(RelativeTimeFormatter.short(from: item.updatedAt))
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.5))
                    .lineLimit(1)
                Spacer(minLength: 4)
                if item.pinboardID != nil {
                    Image(systemName: "pin.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(.yellow)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)

            // Edge-to-edge dark recessed content band
            Group {
                if hasImageBlob {
                    ZStack(alignment: .bottomTrailing) {
                        if let image = displayImage {
                            Image(nsImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: cardWidth, height: 134)
                                .clipped()
                        } else {
                            Color(red: 0.12, green: 0.13, blue: 0.17)
                                .frame(width: cardWidth, height: 134)
                        }
                        if let ocr = item.ocrText, !ocr.isEmpty {
                            Text("OCR")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.black.opacity(0.65), in: RoundedRectangle(cornerRadius: 5))
                                .padding(8)
                        }
                    }
                    .frame(width: cardWidth, height: 134)
                    .clipped()
                    .task(id: item.blobHash) {
                        if cachedImage == nil && loadedImage == nil {
                            loadedImage = await loadImage()
                        }
                    }
                } else if item.kind == .url, let raw = item.plainText, let url = URL(string: raw) {
                    VStack(alignment: .leading, spacing: 5) {
                        HStack(spacing: 5) {
                            Image(systemName: "globe")
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.55))
                            Text(url.host ?? raw)
                                .font(.system(size: 11.5))
                                .foregroundStyle(.white.opacity(0.6))
                                .lineLimit(1)
                        }
                        Text(raw)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(4)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                } else if item.kind == .code {
                    Text(item.plainText ?? "")
                        .font(.system(size: 11.5, design: .monospaced))
                        .foregroundStyle(Color(red: 0.86, green: 0.90, blue: 0.98))
                        .lineLimit(6)
                        .padding(12)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                } else {
                    Text(item.plainText ?? item.title ?? "")
                        .font(.system(size: 12.5))
                        .foregroundStyle(.white.opacity(0.92))
                        .lineLimit(6)
                        .padding(12)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
            }
            .frame(width: cardWidth, height: 134)
            .clipped()
            .background(Color(red: 0.10, green: 0.11, blue: 0.14))

            // Centered ⌘1–⌘9 keycap footer
            HStack {
                Spacer()
                if index < 9 {
                    Text("⌘\(index + 1)")
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.85))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(Color.white.opacity(0.11), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                } else {
                    Text("\(index + 1)")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.35))
                }
                Spacer()
            }
            .padding(.vertical, 9)
        }
        .frame(width: cardWidth, height: 224)
        .background(Color(red: 0.17, green: 0.19, blue: 0.23))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(
                    isSelected ? Color.accentColor : Color.white.opacity(0.12),
                    lineWidth: isSelected ? 2 : 1
                )
        )
        .shadow(color: isSelected ? .black.opacity(0.35) : .clear, radius: isSelected ? 10 : 0, y: isSelected ? 2 : 0)
    }
}
