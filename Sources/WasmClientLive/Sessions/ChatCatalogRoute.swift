/// The model a chat turn runs and the provider that serves it, read off one ListModels row.
struct ChatCatalogRoute: Equatable, Sendable {
    let modelID: String
    let providerID: String

    var isRoutable: Bool { !providerID.isEmpty }

    func serves(_ model: String) -> Bool { isRoutable && modelID == model }

    /// The row serving `model`, else the first routable row: a guest whose catalog dropped
    /// `model` still answers on a model it serves instead of failing every turn.
    static func pick(
        model: String,
        from rows: [ChatCatalogRoute]
    ) -> ChatCatalogRoute? {
        rows.first { $0.serves(model) } ?? rows.first(where: \.isRoutable)
    }
}
