import SwiftUI

struct PetColor: Identifiable, Hashable {
    let name: String
    let body: Color
    let dark: Color
    let belly: Color
    var id: String { name }
}

struct SpeciesInfo: Identifiable {
    let species: Species
    let name: String
    let emoji: String
    let price: Int
    let blurb: String
    let colors: [PetColor]
    var id: Species { species }
    var isStarter: Bool { price == 0 }
}

struct ShopItem: Identifiable, Hashable {
    let id: String
    let name: String
    let slot: ItemSlot
    let price: Int
    let emoji: String
    let tint: Color
}

enum Catalog {
    static let speciesList: [SpeciesInfo] = [
        SpeciesInfo(
            species: .cat, name: "Кот", emoji: "🐱", price: 0,
            blurb: "Мурчит, любит спать и вкусно кушать.",
            colors: [
                PetColor(name: "Рыжий", body: Color(hex: 0xF4A259), dark: Color(hex: 0xD97B29), belly: Color(hex: 0xFDE7CF)),
                PetColor(name: "Серый", body: Color(hex: 0xA3ADBA), dark: Color(hex: 0x77828F), belly: Color(hex: 0xE6EAF0)),
                PetColor(name: "Белый", body: Color(hex: 0xF4EFE6), dark: Color(hex: 0xD9CFC1), belly: Color(hex: 0xFFFFFF)),
                PetColor(name: "Чёрный", body: Color(hex: 0x504B5C), dark: Color(hex: 0x35313F), belly: Color(hex: 0x8A8496)),
            ]
        ),
        SpeciesInfo(
            species: .dog, name: "Собака", emoji: "🐶", price: 0,
            blurb: "Весёлый друг и любит гулять.",
            colors: [
                PetColor(name: "Коричневый", body: Color(hex: 0xB9825A), dark: Color(hex: 0x8E5F3F), belly: Color(hex: 0xECD6C0)),
                PetColor(name: "Белый", body: Color(hex: 0xF5EFE6), dark: Color(hex: 0xD8CDBE), belly: Color(hex: 0xFFFFFF)),
                PetColor(name: "Чёрный", body: Color(hex: 0x4B4653), dark: Color(hex: 0x322D39), belly: Color(hex: 0x8C8494)),
            ]
        ),
        SpeciesInfo(
            species: .sphynx, name: "Сфинкс", emoji: "🐈", price: 150,
            blurb: "Лысый, тёплый и бархатный.",
            colors: [
                PetColor(name: "Розовый", body: Color(hex: 0xEAB6A8), dark: Color(hex: 0xD18E7D), belly: Color(hex: 0xF7DAD0)),
                PetColor(name: "Серый", body: Color(hex: 0xBDB2AC), dark: Color(hex: 0x978B85), belly: Color(hex: 0xDED7D2)),
                PetColor(name: "Персиковый", body: Color(hex: 0xF0C3A0), dark: Color(hex: 0xD49B72), belly: Color(hex: 0xFBE2CC)),
            ]
        ),
        SpeciesInfo(
            species: .hamster, name: "Хомяк", emoji: "🐹", price: 100,
            blurb: "Маленький, пухлый и запасливый.",
            colors: [
                PetColor(name: "Золотистый", body: Color(hex: 0xE9B160), dark: Color(hex: 0xC98B3B), belly: Color(hex: 0xFCECC9)),
                PetColor(name: "Белый", body: Color(hex: 0xF5F0E8), dark: Color(hex: 0xD9CFC2), belly: Color(hex: 0xFFFFFF)),
                PetColor(name: "Серый", body: Color(hex: 0xABA59F), dark: Color(hex: 0x837C77), belly: Color(hex: 0xDED9D4)),
            ]
        ),
        SpeciesInfo(
            species: .gecko, name: "Геккон", emoji: "🦎", price: 130,
            blurb: "Улыбчивый, цепкий и спокойный.",
            colors: [
                PetColor(name: "Зелёный", body: Color(hex: 0x8CCB6E), dark: Color(hex: 0x5FA347), belly: Color(hex: 0xDBEFC6)),
                PetColor(name: "Жёлтый", body: Color(hex: 0xF2CE62), dark: Color(hex: 0xD0A63A), belly: Color(hex: 0xFBEBBA)),
                PetColor(name: "Голубой", body: Color(hex: 0x7FC5DB), dark: Color(hex: 0x5494AE), belly: Color(hex: 0xD0EEF6)),
            ]
        ),
        SpeciesInfo(
            species: .snake, name: "Змейка", emoji: "🐍", price: 180,
            blurb: "Тёплая, тихая и очень милая.",
            colors: [
                PetColor(name: "Зелёная", body: Color(hex: 0x7DC47A), dark: Color(hex: 0x4E9854), belly: Color(hex: 0xD8EFD0)),
                PetColor(name: "Жёлтая", body: Color(hex: 0xF0C85A), dark: Color(hex: 0xC99C36), belly: Color(hex: 0xFAE9B5)),
                PetColor(name: "Сиреневая", body: Color(hex: 0xB497D6), dark: Color(hex: 0x866CB0), belly: Color(hex: 0xE4D7F4)),
            ]
        ),
    ]

    static let items: [ShopItem] = [
        ShopItem(id: "hat", name: "Шапка с помпоном", slot: .head, price: 90, emoji: "🧶", tint: Color(hex: 0xE4586B)),
        ShopItem(id: "cap", name: "Кепка", slot: .head, price: 80, emoji: "🧢", tint: Color(hex: 0x4D8DF7)),
        ShopItem(id: "headphones", name: "Наушники", slot: .head, price: 120, emoji: "🎧", tint: Color(hex: 0x5B5F7A)),
        ShopItem(id: "crown", name: "Корона", slot: .head, price: 300, emoji: "👑", tint: Color(hex: 0xFFC93D)),
        ShopItem(id: "glasses", name: "Очки", slot: .face, price: 70, emoji: "🕶️", tint: Color(hex: 0x6C7A93)),
        ShopItem(id: "scarf", name: "Шарфик", slot: .neck, price: 90, emoji: "🧣", tint: Color(hex: 0xD95858)),
        ShopItem(id: "bow", name: "Бантик", slot: .neck, price: 60, emoji: "🎀", tint: Color(hex: 0xF26B9A)),
        ShopItem(id: "sweater", name: "Свитер", slot: .body, price: 110, emoji: "🧥", tint: Color(hex: 0x5B8DEF)),
    ]

    static func info(of species: Species) -> SpeciesInfo {
        speciesList.first { $0.species == species } ?? speciesList[0]
    }

    static func item(_ id: String) -> ShopItem? {
        items.first { $0.id == id }
    }
}
