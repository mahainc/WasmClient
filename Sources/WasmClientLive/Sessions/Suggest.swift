@preconcurrency import FlowKit
import Foundation
import SwiftProtobuf
import WasmClient

// MARK: - Suggest

extension WasmActor {

    /// Dispatches the Suggest method route with no pinned provider, as
    /// flow-kit-example does; the FlowKit 1.2.68 guest dropped the UUID action.
    func suggest(
        systemPrompt: String,
        imageURL: String?
    ) async throws -> [String] {
        let instance = try await readyEngine()
        var args: [String: Google_Protobuf_Value] = [
            "system_prompt": Google_Protobuf_Value(stringValue: systemPrompt)
        ]
        if let imageURL, !imageURL.isEmpty {
            args["image_url"] = Google_Protobuf_Value(stringValue: imageURL)
        }
        let list: TypesListStrings = try await instance.run(
            method: WasmClient.Chat.Method.suggest.rawValue,
            providerId: "",
            args: args
        )
        logger("Suggest: \(list.values.count) suggestions")
        return list.values
    }
}
