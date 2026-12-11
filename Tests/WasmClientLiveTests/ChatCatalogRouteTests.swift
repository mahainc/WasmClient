import XCTest

@testable import WasmClientLive

/// Which ListModels row a chat turn is routed onto.
final class ChatCatalogRouteTests: XCTestCase {
    private let requested = "gpt-4o-mini"

    func testPicksTheRowServingTheRequestedModel() {
        let served = ChatCatalogRoute(modelID: requested, providerID: "vtn")
        let rows = [ChatCatalogRoute(modelID: "other", providerID: "cai"), served]
        XCTAssertEqual(ChatCatalogRoute.pick(model: requested, from: rows), served)
    }

    func testSubstitutesTheFirstRoutableRowWhenTheModelIsMissing() {
        let first = ChatCatalogRoute(modelID: "claude", providerID: "vtn")
        let rows = [first, ChatCatalogRoute(modelID: "gemini", providerID: "goo")]
        XCTAssertEqual(ChatCatalogRoute.pick(model: requested, from: rows), first)
    }

    func testSkipsRowsWithoutAProvider() {
        let routable = ChatCatalogRoute(modelID: "claude", providerID: "vtn")
        let rows = [ChatCatalogRoute(modelID: requested, providerID: ""), routable]
        XCTAssertEqual(ChatCatalogRoute.pick(model: requested, from: rows), routable)
    }

    func testFindsNothingInACatalogWithoutProviders() {
        let rows = [ChatCatalogRoute(modelID: requested, providerID: "")]
        XCTAssertNil(ChatCatalogRoute.pick(model: requested, from: rows))
        XCTAssertNil(ChatCatalogRoute.pick(model: requested, from: []))
    }
}
