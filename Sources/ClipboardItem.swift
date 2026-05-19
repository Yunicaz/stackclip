import Foundation
import AppKit

enum ClipboardContentType: String, Codable {
    case text, image, filePath
}

struct ClipboardItem: Identifiable, Codable {
    let id: UUID
    let type: ClipboardContentType
    let textContent: String?
    let imageData: Data?
    let createdAt: Date
    var isPinned: Bool

    var displayText: String {
        switch type {
        case .text, .filePath: return textContent ?? ""
        case .image: return "[图片]"
        }
    }

    static func text(_ s: String) -> ClipboardItem {
        ClipboardItem(id: UUID(), type: .text, textContent: s, imageData: nil, createdAt: Date(), isPinned: false)
    }

    static func image(_ data: Data) -> ClipboardItem {
        ClipboardItem(id: UUID(), type: .image, textContent: nil, imageData: data, createdAt: Date(), isPinned: false)
    }

    static func filePath(_ path: String) -> ClipboardItem {
        ClipboardItem(id: UUID(), type: .filePath, textContent: path, imageData: nil, createdAt: Date(), isPinned: false)
    }
}
