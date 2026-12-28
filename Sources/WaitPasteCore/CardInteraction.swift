import Foundation

public enum CardPointerAction: Equatable, Sendable {
    case none
    case select
    case paste(plainTextOnly: Bool)
    case beginDrag
}

/// Pure state machine for shelf card mouse interactions (click, double-click, Shift+double-click, and drag).
public struct CardPointerState: Sendable {
    public let dragThreshold: Double
    public let doubleClickRadius: Double

    private var hasMouseDown = false
    private var mouseDownX: Double = 0
    private var mouseDownY: Double = 0
    private var lastClickTime: Double = -.infinity
    private var lastClickX: Double = 0
    private var lastClickY: Double = 0
    private var didStartDrag = false
    private var didHandleDoubleClick = false

    public init(dragThreshold: Double = 6, doubleClickRadius: Double = 12) {
        self.dragThreshold = dragThreshold
        self.doubleClickRadius = doubleClickRadius
    }

    public mutating func mouseDown(
        x: Double,
        y: Double,
        timestamp: Double,
        clickCount: Int,
        doubleClickInterval: Double,
        shiftPressed: Bool
    ) -> CardPointerAction {
        let distFromLast = hypot(x - lastClickX, y - lastClickY)
        let isTimedDoubleClick = (timestamp - lastClickTime) <= doubleClickInterval && distFromLast <= doubleClickRadius

        hasMouseDown = true
        mouseDownX = x
        mouseDownY = y
        didStartDrag = false
        didHandleDoubleClick = false

        if clickCount >= 2 || isTimedDoubleClick {
            didHandleDoubleClick = true
            lastClickTime = -.infinity
            return .paste(plainTextOnly: shiftPressed)
        }

        lastClickTime = timestamp
        lastClickX = x
        lastClickY = y
        return .none
    }

    public mutating func mouseDragged(x: Double, y: Double) -> CardPointerAction {
        guard hasMouseDown, !didHandleDoubleClick, !didStartDrag else { return .none }
        let dist = hypot(x - mouseDownX, y - mouseDownY)
        guard dist > dragThreshold else { return .none }
        didStartDrag = true
        return .beginDrag
    }

    public mutating func mouseUp() -> CardPointerAction {
        let action: CardPointerAction = (hasMouseDown && !didHandleDoubleClick && !didStartDrag) ? .select : .none
        hasMouseDown = false
        didStartDrag = false
        didHandleDoubleClick = false
        return action
    }
}
