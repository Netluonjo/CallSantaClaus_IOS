import Foundation

enum CallType: String, Codable, Identifiable {
    case video = "VIDEO"
    case voice = "VOICE"

    var id: String { rawValue }
}

struct ChildProfile: Codable, Equatable {
    var name: String = "Bé Yêu"
    var behaviorStatus: String = "Bé rất ngoan và chăm học"
    var wishlist: String = "Một món đồ chơi bất ngờ"
    var age: Int = 5
}

struct ChatMessage: Codable, Identifiable, Equatable {
    var id: String = UUID().uuidString
    var sender: String
    var text: String
    var isFromSanta: Bool
    var timestamp: TimeInterval = Date().timeIntervalSince1970 * 1000
}
