import SwiftUI
import AppKit
import WaitPasteCore

struct ShelfView: View {
    @ObservedObject var viewModel: ShelfViewModel

    var body: some View {
        VStack(spacing: 10) {
            topBar
            filterRow
            carousel
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            ZStack {
                VisualEffectBackdrop()
                Color.black.opacity(0.28)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.22), Color.white.opacity(0.06)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: .black.opacity(0.45), radius: 22, y: 10)
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 7) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                TextField("Search clipboard, OCR text, apps…", text: $viewModel.searchQuery)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                if !viewModel.searchQuery.isEmpty {
                    Button {
                        viewModel.searchQuery = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).strokeBorder(Color.white.opacity(0.1), lineWidth: 1))
            .frame(maxWidth: 280)

            HStack(spacing: 4) {
                pinboardTab(title: "Clipboard", id: nil)
                ForEach(viewModel.pinboards) { board in
                    pinboardTab(title: board.name, id: board.id)
                }
                Button {
                    viewModel.createPinboard(name: "Board \(viewModel.pinboards.count + 1)")
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.secondary)
                        .frame(width: 22, height: 22)
                        .background(Color.white.opacity(0.07), in: Circle())
                }
                .buttonStyle(.plain)
                .help("New Pinboard")
            }

            Spacer()

            Button {
                viewModel.onTogglePasteStack?()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "square.stack.3d.up.fill")
                        .font(.system(size: 11))
                    Text("Paste Stack")
                        .font(.system(size: 11, weight: .semibold))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    viewModel.isPasteStackActive
                        ? LinearGradient(colors: [.mint.opacity(0.85), .blue.opacity(0.85)], startPoint: .leading, endPoint: .trailing)
                        : LinearGradient(colors: [Color.white.opacity(0.09), Color.white.opacity(0.09)], startPoint: .leading, endPoint: .trailing),
                    in: Capsule()
                )
                .foregroundStyle(viewModel.isPasteStackActive ? .black : .primary)
            }
            .buttonStyle(.plain)

            Picker("", selection: $viewModel.sortMode) {
                Text("Recent").tag(ClipSortMode.recent)
                Text("Grouped").tag(ClipSortMode.groupedByType)
                Text("Most Pasted").tag(ClipSortMode.mostPasted)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(width: 210)
        }
    }

    private var filterRow: some View {
        HStack(spacing: 6) {
            filterPill("All", shortcut: "⌃1", kind: nil)
            filterPill("Code", shortcut: "⌃2", kind: .code)
            filterPill("Text", shortcut: "⌃3", kind: .text)
            filterPill("Screenshots", shortcut: "⌃4", kind: .screenshot)
            Divider().frame(height: 12).padding(.horizontal, 3)
            filterPill("Links", shortcut: nil, kind: .url)
            filterPill("Images", shortcut: nil, kind: .image)
            filterPill("Files", shortcut: nil, kind: .file)
            Spacer()
            Text("\(viewModel.items.count) items · ⏎ Paste · ⇧⏎ Plain · Space Preview · ⌘E Edit")
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        }
    }

    private func pinboardTab(title: String, id: String?) -> some View {
        let isActive = viewModel.activePinboardID == id
        return Button {
            viewModel.activePinboardID = id
        } label: {
            Text(title)
                .font(.system(size: 12, weight: isActive ? .semibold : .medium))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    isActive ? Color.white.opacity(0.16) : Color.clear,
                    in: RoundedRectangle(cornerRadius: 7, style: .continuous)
                )
                .foregroundStyle(isActive ? .primary : .secondary)
        }
        .buttonStyle(.plain)
    }

    private func filterPill(_ title: String, shortcut: String?, kind: ClipKind?) -> some View {
        let isActive = viewModel.activeKind == kind
        return Button {
            viewModel.activeKind = kind
        } label: {
            HStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 11, weight: isActive ? .semibold : .medium))
                if let shortcut {
                    Text(shortcut)
                        .font(.system(size: 9, design: .monospaced))
                        .opacity(0.6)
                }
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 3.5)
            .background(
                isActive ? Color.accentColor.opacity(0.9) : Color.white.opacity(0.07),
                in: Capsule()
            )
            .foregroundStyle(isActive ? .white : .secondary)
        }
        .buttonStyle(.plain)
    }

    private var carousel: some View {
        Group {
            if viewModel.items.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "doc.on.clipboard")
                        .font(.system(size: 28))
                        .foregroundStyle(.secondary)
                    Text(viewModel.searchQuery.isEmpty ? "Copy something to see it here" : "No matching clips")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollViewReader { proxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(spacing: 14) {
                            ForEach(Array(viewModel.items.enumerated()), id: \.element.id) { index, item in
                                ClipCardView(
                                    item: item,
                                    index: index,
                                    isSelected: index == viewModel.selectedIndex,
                                    image: viewModel.imagePreview(for: item)
                                )
                                .id(item.id)
                                .onTapGesture(count: 2) {
                                    viewModel.pasteAt(index, plainTextOnly: false)
                                }
                                .onTapGesture(count: 1) {
                                    viewModel.selectedIndex = index
                                }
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
                        .padding(.vertical, 4)
                    }
                    .onChange(of: viewModel.selectedIndex) { _, newIndex in
                        if viewModel.items.indices.contains(newIndex) {
                            withAnimation(.easeOut(duration: 0.15)) {
                                proxy.scrollTo(viewModel.items[newIndex].id, anchor: .center)
                            }
                        }
                    }
                }
            }
        }
    }
}

private struct VisualEffectBackdrop: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .hudWindow
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}

private struct ClipCardView: View {
    let item: ClipItem
    let index: Int
    let isSelected: Bool
    let image: NSImage?

    private var headerColor: Color {
        switch item.kind {
        case .code: return Color(red: 0.30, green: 0.35, blue: 0.85)
        case .screenshot: return Color(red: 0.10, green: 0.62, blue: 0.58)
        case .image: return Color(red: 0.56, green: 0.32, blue: 0.82)
        case .url: return Color(red: 0.15, green: 0.48, blue: 0.90)
        case .file: return Color(red: 0.86, green: 0.48, blue: 0.15)
        case .text: return Color(red: 0.32, green: 0.36, blue: 0.42)
        }
    }

    private var kindLabel: String {
        switch item.kind {
        case .code: return "Code"
        case .screenshot: return "Screenshot"
        case .image: return "Image"
        case .url: return "Link"
        case .file: return "File"
        case .text: return "Text"
        }
    }

    private var sourceAppIcon: NSImage? {
        guard let bundleID = item.sourceAppBundleID,
              let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else {
            return nil
        }
        return NSWorkspace.shared.icon(forFile: url.path)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Colored Paste-style header band
            HStack(spacing: 7) {
                if let appIcon = sourceAppIcon {
                    Image(nsImage: appIcon)
                        .resizable()
                        .frame(width: 16, height: 16)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                } else {
                    Image(systemName: "doc.on.clipboard")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text(kindLabel)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                    Text(item.sourceAppName ?? "Clipboard")
                        .font(.system(size: 9))
                        .foregroundStyle(.white.opacity(0.78))
                        .lineLimit(1)
                }
                Spacer()
                if item.pinboardID != nil {
                    Image(systemName: "pin.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(.yellow)
                }
                Text(item.updatedAt, style: .relative)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
                    .lineLimit(1)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                LinearGradient(
                    colors: [headerColor, headerColor.opacity(0.82)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

            // Card body
            VStack(alignment: .leading, spacing: 8) {
                Group {
                    if let image {
                        ZStack(alignment: .bottomTrailing) {
                            Image(nsImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(maxWidth: .infinity, maxHeight: 132)
                                .clipped()
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            HStack(spacing: 4) {
                                if let ocr = item.ocrText, !ocr.isEmpty {
                                    Text("OCR")
                                        .font(.system(size: 8, weight: .bold))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 2)
                                        .background(.teal.opacity(0.9), in: Capsule())
                                }
                                Text("\(Int(image.size.width))×\(Int(image.size.height))")
                                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(.black.opacity(0.65), in: Capsule())
                            }
                            .padding(6)
                        }
                    } else if item.kind == .url, let raw = item.plainText, let url = URL(string: raw) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                Image(systemName: "globe")
                                    .foregroundStyle(.blue)
                                Text(url.host ?? raw)
                                    .font(.system(size: 13, weight: .semibold))
                                    .lineLimit(1)
                            }
                            Text(raw)
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                                .lineLimit(5)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    } else if item.kind == .file {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                Image(systemName: "doc.fill")
                                    .foregroundStyle(.orange)
                                Text(item.title ?? "File")
                                    .font(.system(size: 13, weight: .semibold))
                                    .lineLimit(1)
                            }
                            Text(item.plainText ?? "")
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundStyle(.secondary)
                                .lineLimit(5)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    } else if item.kind == .code {
                        Text(item.plainText ?? "")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(Color(red: 0.85, green: 0.90, blue: 1.0))
                            .lineLimit(7)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .padding(8)
                            .background(Color.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    } else {
                        Text(item.plainText ?? item.title ?? "")
                            .font(.system(size: 12.5))
                            .lineLimit(7)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .foregroundStyle(.primary)
                    }
                }

                Spacer(minLength: 0)

                HStack {
                    if let text = item.plainText {
                        Text("\(text.count) chars")
                            .font(.system(size: 10))
                            .foregroundStyle(.tertiary)
                    } else if let image {
                        Text("\(Int(image.size.width))×\(Int(image.size.height)) px")
                            .font(.system(size: 10))
                            .foregroundStyle(.tertiary)
                    }
                    Spacer()
                    if index < 9 {
                        Text("⌘\(index + 1)")
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                    }
                }
            }
            .padding(12)
        }
        .frame(width: 262, height: 222)
        .background(Color(nsColor: .windowBackgroundColor).opacity(0.88))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(
                    isSelected ? Color.accentColor : Color.white.opacity(0.12),
                    lineWidth: isSelected ? 2.5 : 1
                )
        )
        .shadow(
            color: isSelected ? Color.accentColor.opacity(0.35) : .black.opacity(0.22),
            radius: isSelected ? 10 : 5,
            y: isSelected ? 4 : 2
        )
    }
}
