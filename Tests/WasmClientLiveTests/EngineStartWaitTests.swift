import FlowKit
import Foundation
import XCTest

@testable import WasmClientLive

final class EngineStartWaitTests: XCTestCase {

    /// `.running` can arrive from FlowKit's thread at the very moment the start
    /// registers its waiter. Whatever the interleaving, the start must return.
    func testRunningCallbackRacingTheWaiterIsNeverLost() async throws {
        let iterations = 20_000
        let started = Date()
        for _ in 0..<iterations {
            let delegate = WasmDelegate()
            async let callback: Void = Task.detached {
                delegate.stateChanged(state: .running(EngineVersion()))
            }.value
            try await delegate.awaitRunning()
            await callback
        }
        // A lost callback only surfaces through the 30s timeout.
        XCTAssertLessThan(Date().timeIntervalSince(started), 25)
    }

    func testReturnsImmediatelyWhenAlreadyRunning() async throws {
        let delegate = WasmDelegate()
        delegate.stateChanged(state: .running(EngineVersion()))
        try await delegate.awaitRunning()
    }
}
