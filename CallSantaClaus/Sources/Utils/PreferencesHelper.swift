import Foundation

final class PreferencesHelper {
    static let shared = PreferencesHelper()
    private let defaults = UserDefaults.standard

    private enum Keys {
        static let childProfile = "child_profile"
        static let callTheme = "call_theme"
        static let chatHistory = "chat_history"
    }

    private init() {}

    func getChildProfile() -> ChildProfile {
        guard let data = defaults.data(forKey: Keys.childProfile),
              let profile = try? JSONDecoder().decode(ChildProfile.self, from: data) else {
            return ChildProfile()
        }
        return profile
    }

    func saveChildProfile(_ profile: ChildProfile) {
        if let data = try? JSONEncoder().encode(profile) {
            defaults.set(data, forKey: Keys.childProfile)
        }
    }

    func getCallTheme() -> String {
        defaults.string(forKey: Keys.callTheme) ?? "north_pole"
    }

    func setCallTheme(_ theme: String) {
        defaults.set(theme, forKey: Keys.callTheme)
    }

    func getChatMessages() -> [ChatMessage] {
        guard let data = defaults.data(forKey: Keys.chatHistory),
              let messages = try? JSONDecoder().decode([ChatMessage].self, from: data) else {
            return []
        }
        return messages
    }

    func saveChatMessages(_ messages: [ChatMessage]) {
        if let data = try? JSONEncoder().encode(messages) {
            defaults.set(data, forKey: Keys.chatHistory)
        }
    }

    func clearChatHistory() {
        defaults.removeObject(forKey: Keys.chatHistory)
    }
}
