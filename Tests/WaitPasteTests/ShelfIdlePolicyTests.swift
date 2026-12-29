import Foundation
import Testing
@testable import WaitPasteCore

@Suite("ShelfIdlePolicy Tests")
struct ShelfIdlePolicyTests {
    @Test("First open resets to beginning")
    func firstOpenResets() {
        let policy = ShelfIdlePolicy(timeout: 300)
        #expect(policy.shouldResetOnShow(at: Date(timeIntervalSince1970: 1000)))
    }

    @Test("Reopening within 5 minutes preserves position")
    func reopenWithinTimeoutPreservesPosition() {
        var policy = ShelfIdlePolicy(timeout: 300)
        let hidden = Date(timeIntervalSince1970: 1000)
        policy.recordHide(at: hidden)

        #expect(!policy.shouldResetOnShow(at: hidden.addingTimeInterval(30)))
        #expect(!policy.shouldResetOnShow(at: hidden.addingTimeInterval(299)))
    }

    @Test("Reopening after 5 minutes resets to beginning")
    func reopenAfterTimeoutResets() {
        var policy = ShelfIdlePolicy(timeout: 300)
        let hidden = Date(timeIntervalSince1970: 1000)
        policy.recordHide(at: hidden)

        #expect(policy.shouldResetOnShow(at: hidden.addingTimeInterval(300)))
        #expect(policy.shouldResetOnShow(at: hidden.addingTimeInterval(900)))
    }
}
