import SwiftUI
import AppKit
import Combine
import WaitPasteCore

@MainActor
public final class PasteStackController: ObservableObject {
    @Published public var stack = PasteStack()
    @Published public var isActive = false
    @Published public var isPaused = false

    private var panel: NSPanel?
    public var onPasteItem: ((ClipItem) -> Void)?

    public func toggleActive() {
        isActive.toggle()
        if isActive {
            showHUD()
        } else {
            hideHUD()
        }
    }

    public func enqueue(_ item: ClipItem) {
        guard isActive, !isPaused else { return }
        stack.enqueue(item)
        showHUD()
    }

    public func loadGroup(_ items: [ClipItem]) {
        stack.clear()
        stack.order = .fifo
        stack.enqueueAll(items)
        isActive = true
        isPaused = false
        showHUD()
    }

    public func pasteNext() {
        guard let next = stack.popNext() else { return }
        onPasteItem?(next)
        if stack.isEmpty {
            hideHUD()
            isActive = false
        }
    }

    public func paste(item: ClipItem) {
        stack.remove(id: item.id)
        onPasteItem?(item)
        if stack.isEmpty {
            hideHUD()
            isActive = false
        }
    }

    public func clear() {
        stack.clear()
    }

    public func showHUD() {
        let screen = NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? NSScreen.main ?? NSScreen.screens.first
        let visible = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1200, height: 800)
        let width: CGFloat = 280
        let height: CGFloat = 320
        let frame = NSRect(
            x: visible.maxX - width - 20,
            y: visible.midY - height / 2,
            width: width,
            height: height
        )

        if panel == nil {
            let p = NSPanel(
                contentRect: frame,
                styleMask: [.borderless, .nonactivatingPanel],
                backing: .buffered,
                defer: false
            )
            p.isFloatingPanel = true
            p.level = .floating
            p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
            p.isOpaque = false
            p.backgroundColor = .clear
            p.hasShadow = true
            p.contentView = NSHostingView(rootView: PasteStackHUDView(controller: self))
            self.panel = p
        }
        panel?.setFrame(frame, display: true)
        panel?.orderFront(nil)
    }

    public func hideHUD() {
        panel?.orderOut(nil)
    }
}

struct PasteStackHUDView: View {
    @ObservedObject var controller: PasteStackController

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Paste Stack", systemImage: "square.stack.3d.up.fill")
                    .font(.system(size: 13, weight: .bold))
                Spacer()
                Button(controller.stack.order.rawValue) {
                    controller.stack.order = controller.stack.order == .fifo ? .lifo : .fifo
                }
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.accentColor.opacity(0.2), in: Capsule())
                .buttonStyle(.plain)

                Text("\(controller.stack.count)")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            if controller.stack.isEmpty {
                VStack(spacing: 4) {
                    Text("Stack is empty")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    Text("Copy items to queue them here")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 6) {
                        ForEach(Array(controller.stack.orderedItems.enumerated()), id: \.element.id) { idx, item in
                            HStack(spacing: 8) {
                                Text("\(idx + 1)")
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundStyle(idx == 0 ? .white : .secondary)
                                    .frame(width: 18, height: 18)
                                    .background(idx == 0 ? Color.accentColor : Color.primary.opacity(0.1), in: Circle())
                                Text(item.plainText ?? item.title ?? item.kind.rawValue)
                                    .font(.system(size: 11))
                                    .lineLimit(1)
                                Spacer()
                                if idx == 0 {
                                    Text("NEXT · ⌘V")
                                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                                        .foregroundStyle(.mint)
                                }
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .background(
                                idx == 0 ? Color.accentColor.opacity(0.18) : Color.primary.opacity(0.05),
                                in: RoundedRectangle(cornerRadius: 8)
                            )
                            .contentShape(Rectangle())
                            .onTapGesture {
                                controller.paste(item: item)
                            }
                        }
                    }
                }
            }

            Divider()

            HStack {
                Button("Paste Next") { controller.pasteNext() }
                    .controlSize(.small)
                    .buttonStyle(.borderedProminent)
                    .disabled(controller.stack.isEmpty)
                Spacer()
                Button {
                    controller.isPaused.toggle()
                } label: {
                    Image(systemName: controller.isPaused ? "play.fill" : "pause.fill")
                }
                .buttonStyle(.plain)
                .help(controller.isPaused ? "Resume Stack" : "Pause Stack")

                Button {
                    controller.clear()
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.plain)
                .disabled(controller.stack.isEmpty)
                .help("Clear Stack")

                Button {
                    controller.toggleActive()
                } label: {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.plain)
                .help("Close Stack")
            }
        }
        .padding(14)
        .frame(width: 280, height: 320)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(Color.primary.opacity(0.15), lineWidth: 1)
        )
    }
}
