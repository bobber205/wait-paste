import SwiftUI
import AppKit
import WaitPasteCore

struct ShelfView: View {
    @ObservedObject var viewModel: ShelfViewModel

    var body: some View {
        VStack(spacing: 8) {
            pinboardTabBar
            headerBar
            carousel
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
    }

    private var pinboardTabBar: some View {
        HStack(spacing: 6) {
            pinboardTab(title: "Clipboard", id: nil)
            ForEach(viewModel.pinboards) { board in
                pinboardTab(title: board.name, id: board.id)
            }
            Button {
                viewModel.createPinboard(name: "Board \(viewModel.pinboards.count + 1)")
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 11, weight: .semibold))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .background(Color.primary.opacity(0.06), in: Capsule())
            }
            .buttonStyle(.plain)
            .help("New Pinboard")
            Spacer()
            Text("⌘[ / ⌘] Tabs · ⌘P Pin")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
    }

    private func pinboardTab(title: String, id: String?) -> some View {
        let isActive = viewModel.activePinboardID == id
        return Button {
            viewModel.activePinboardID = id
        } label: {
            Text(title)
                .font(.system(size: 12, weight: isActive ? .semibold : .regular))
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(
                    isActive ? Color.primary.opacity(0.16) : Color.clear,
                    in: RoundedRectangle(cornerRadius: 6)
                )
        }
        .buttonStyle(.plain)
    }

    private var headerBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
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
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
            .frame(maxWidth: 260)

            filterBar

            Spacer()

            Picker("", selection: $viewModel.sortMode) {
                Text("Recent").tag(ClipSortMode.recent)
                Text("Grouped").tag(ClipSortMode.groupedByType)
                Text("Most Pasted").tag(ClipSortMode.mostPasted)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(width: 220)

            Text("\(viewModel.items.count)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }

    private var filterBar: some View {
        HStack(spacing: 5) {
            filterPill("All", shortcut: "⌃1", kind: nil)
            filterPill("Code", shortcut: "⌃2", kind: .code)
            filterPill("Text", shortcut: "⌃3", kind: .text)
            filterPill("Screenshots", shortcut: "⌃4", kind: .screenshot)
            Divider().frame(height: 14).padding(.horizontal, 2)
            filterPill("Links", shortcut: nil, kind: .url)
            filterPill("Images", shortcut: nil, kind: .image)
            filterPill("Files", shortcut: nil, kind: .file)
        }
    }

    private func filterPill(_ title: String, shortcut: String?, kind: ClipKind?) -> some View {
        let isActive = viewModel.activeKind == kind
        return Button {
            viewModel.activeKind = kind
        } label: {
            HStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 11, weight: isActive ? .semibold : .regular))
                if let shortcut {
                    Text(shortcut)
                        .font(.system(size: 9, design: .monospaced))
                        .opacity(0.65)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                isActive ? Color.accentColor : Color.primary.opacity(0.07),
                in: Capsule()
            )
            .foregroundStyle(isActive ? .white : .primary)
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
                        LazyHStack(spacing: 12) {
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

private struct ClipCardView: View {
    let item: ClipItem
    let index: Int
    let isSelected: Bool
    let image: NSImage?

    private var accentColor: Color {
        switch item.kind {
        case .code: return .indigo
        case .screenshot: return .teal
        case .image: return .purple
        case .url: return .blue
        case .file: return .orange
        case .text: return .gray
        }
    }

    private var kindLabel: String {
        switch item.kind {
        case .code: return "CODE"
        case .screenshot: return "SCREENSHOT"
        case .image: return "IMAGE"
        case .url: return "LINK"
        case .file: return "FILE"
        case .text: return "TEXT"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text(kindLabel)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(accentColor, in: Capsule())
                Text(item.sourceAppName ?? "Clipboard")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer()
                if item.pinboardID != nil {
                    Image(systemName: "pin.fill")
                        .font(.system(size: 9))
                        .foregroundStyle(.orange)
                }
                Text(item.updatedAt, style: .relative)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }

            Group {
                if let image {
                    ZStack(alignment: .bottomTrailing) {
                        Image(nsImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(maxWidth: .infinity, maxHeight: 130)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                        HStack(spacing: 4) {
                            if let ocr = item.ocrText, !ocr.isEmpty {
                                Text("OCR")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 2)
                                    .background(.teal.opacity(0.85), in: RoundedRectangle(cornerRadius: 4))
                            }
                            Text("\(Int(image.size.width))×\(Int(image.size.height))")
                                .font(.system(size: 9, weight: .medium, design: .monospaced))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 4))
                        }
                        .padding(4)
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
                            .lineLimit(4)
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
                            .lineLimit(4)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                } else if item.kind == .code {
                    Text(item.plainText ?? "")
                        .font(.system(size: 11, design: .monospaced))
                        .lineLimit(7)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .padding(6)
                        .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 6))
                } else {
                    Text(item.plainText ?? item.title ?? "")
                        .font(.system(size: 12))
                        .lineLimit(7)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .foregroundStyle(.primary)
                }
            }

            Spacer(minLength: 0)

            HStack {
                if let text = item.plainText {
                    Text("\(text.count) chars")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                Spacer()
                if index < 9 {
                    Text("⌘\(index + 1)")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(Color.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 4))
                }
            }
        }
        .padding(12)
        .frame(width: 240, height: 210)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.92), in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(isSelected ? Color.accentColor : Color.primary.opacity(0.12), lineWidth: isSelected ? 2.5 : 1)
        )
        .shadow(color: .black.opacity(isSelected ? 0.25 : 0.1), radius: isSelected ? 8 : 3, y: 2)
    }
}
