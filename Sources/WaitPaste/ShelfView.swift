import SwiftUI
import AppKit
import WaitPasteCore

struct ShelfView: View {
    @ObservedObject var viewModel: ShelfViewModel

    var body: some View {
        VStack(spacing: 10) {
            headerBar
            carousel
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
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
            .frame(maxWidth: 320)

            Spacer()

            Text("\(viewModel.items.count) items")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text("⏎ Paste · ⇧⏎ Plain · ⌘1–9 · Esc")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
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
                Text(item.updatedAt, style: .relative)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }

            Group {
                if let image {
                    Image(nsImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(maxWidth: .infinity, maxHeight: 130)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                } else {
                    Text(item.plainText ?? item.title ?? "")
                        .font(item.kind == .code ? .system(size: 11, design: .monospaced) : .system(size: 12))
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
