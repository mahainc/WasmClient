@preconcurrency import FlowKit
import Foundation
import SwiftProtobuf
import WasmClient

// MARK: - Blobstore

extension WasmActor {

    func uploadImage(imageData: Data) async throws -> String {
        let filename = "\(UUID().uuidString).jpg"
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try imageData.write(to: tempURL)
        defer { try? FileManager.default.removeItem(at: tempURL) }
        return try await upload(fileURI: tempURL.absoluteString, filename: filename)
    }

    func uploadFile(
        filePath: String,
        filename: String
    ) async throws -> String {
        try await upload(fileURI: filePath, filename: filename)
    }

    // MARK: - Upload Helper

    // The FlowKit 1.2.68 guest no longer registers the legacy UUID upload action;
    // the gRPC method name is the route flow-kit-example uses.
    private static let uploadMethod = "asyncify.blobstore.BlobstoreService/Upload"

    /// Uploads through the blobstore method route and returns the non-empty result
    /// URL, or throws. Both entry points differ only in how they source `fileURI`.
    private func upload(
        fileURI: String,
        filename: String
    ) async throws -> String {
        let instance = try await readyEngine()
        let args: [String: Google_Protobuf_Value] = [
            "file": Google_Protobuf_Value(stringValue: fileURI),
            "filename": Google_Protobuf_Value(stringValue: filename),
        ]
        let result: BlobstoreUploadResult = try await instance.run(
            method: Self.uploadMethod,
            providerId: "",
            args: args
        )
        guard !result.url.isEmpty else {
            throw WasmClient.Error.uploadFailed("Empty URL returned")
        }
        return result.url
    }
}
