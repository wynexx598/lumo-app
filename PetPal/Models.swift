import Foundation

enum Species: String, Codable, CaseIterable, Identifiable {
    case cat, dog, sphynx, hamster, gecko, snake
    var id: String { rawValue }
}

enum ItemSlot: String, Codable, CaseIterable {
    case head, face, neck, body

    var title: String {
        switch self {
        case .head: return "Голова"
        case .face: return "Лицо"
        case .neck: return "Шея"
        case .body: return "Тело"
        }
    }
}

struct Pet: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var species: Species
    var colorIndex: Int
    var name: String
    var hunger: Double = 80
    var mood: Double = 80
    var lastUpdate: Date = Date()
    var equipped: [String: String] = [:]
}

struct GameState: Codable {
    var coins: Int = 0
    var streak: Int = 0
    var bestStreak: Int = 0
    var lastVisitDay: Date? = nil
    var pets: [Pet] = []
    var activePetID: UUID? = nil
    var ownedItems: Set<String> = []
    var hasOnboarded: Bool = false
}

func streakWord(_ n: Int) -> String {
    let mod100 = n % 100
    let mod10 = n % 10
    if (11...14).contains(mod100) { return "дней" }
    switch mod10 {
    case 1: return "день"
    case 2, 3, 4: return "дня"
    default: return "дней"
    }
}
