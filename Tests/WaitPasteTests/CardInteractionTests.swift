import Testing
@testable import WaitPasteCore

@Suite("CardPointerState Interaction Tests")
struct CardInteractionTests {
    @Test("Single click selects on mouseUp")
    func singleClickSelects() {
        var state = CardPointerState()
        #expect(state.mouseDown(x: 50, y: 50, timestamp: 1.0, clickCount: 1, doubleClickInterval: 0.5, shiftPressed: false) == .none)
        #expect(state.mouseDragged(x: 53, y: 52) == .none) // within 6pt jitter tolerance
        #expect(state.mouseUp() == .select)
    }

    @Test("Double click via clickCount pastes immediately and suppresses drag/mouseUp")
    func doubleClickViaClickCount() {
        var state = CardPointerState()
        #expect(state.mouseDown(x: 50, y: 50, timestamp: 1.0, clickCount: 1, doubleClickInterval: 0.5, shiftPressed: false) == .none)
        #expect(state.mouseUp() == .select)

        #expect(state.mouseDown(x: 52, y: 51, timestamp: 1.2, clickCount: 2, doubleClickInterval: 0.5, shiftPressed: false) == .paste(plainTextOnly: false))
        #expect(state.mouseDragged(x: 80, y: 80) == .none)
        #expect(state.mouseUp() == .none)
    }

    @Test("Shift + double click pastes as plain text")
    func shiftDoubleClickPastesPlainText() {
        var state = CardPointerState()
        #expect(state.mouseDown(x: 50, y: 50, timestamp: 1.0, clickCount: 2, doubleClickInterval: 0.5, shiftPressed: true) == .paste(plainTextOnly: true))
        #expect(state.mouseUp() == .none)
    }

    @Test("Timed double click still pastes even if AppKit clickCount resets to 1")
    func timedDoubleClickFallback() {
        var state = CardPointerState()
        #expect(state.mouseDown(x: 50, y: 50, timestamp: 10.0, clickCount: 1, doubleClickInterval: 0.5, shiftPressed: false) == .none)
        #expect(state.mouseUp() == .select)

        #expect(state.mouseDown(x: 55, y: 54, timestamp: 10.25, clickCount: 1, doubleClickInterval: 0.5, shiftPressed: false) == .paste(plainTextOnly: false))
        #expect(state.mouseUp() == .none)
    }

    @Test("Slow or distant second click does not trigger paste")
    func slowOrDistantSecondClickDoesNotPaste() {
        var state = CardPointerState()
        #expect(state.mouseDown(x: 50, y: 50, timestamp: 1.0, clickCount: 1, doubleClickInterval: 0.5, shiftPressed: false) == .none)
        #expect(state.mouseUp() == .select)

        // Too slow
        #expect(state.mouseDown(x: 50, y: 50, timestamp: 2.0, clickCount: 1, doubleClickInterval: 0.5, shiftPressed: false) == .none)
        #expect(state.mouseUp() == .select)

        // Too far apart (> 12pt)
        #expect(state.mouseDown(x: 80, y: 80, timestamp: 2.1, clickCount: 1, doubleClickInterval: 0.5, shiftPressed: false) == .none)
        #expect(state.mouseUp() == .select)
    }

    @Test("Dragging past threshold begins drag and suppresses select on mouseUp")
    func dragPastThresholdBeginsDrag() {
        var state = CardPointerState()
        #expect(state.mouseDown(x: 50, y: 50, timestamp: 1.0, clickCount: 1, doubleClickInterval: 0.5, shiftPressed: false) == .none)
        #expect(state.mouseDragged(x: 60, y: 50) == .beginDrag)
        #expect(state.mouseDragged(x: 90, y: 50) == .none) // only fires once
        #expect(state.mouseUp() == .none)
    }
}
