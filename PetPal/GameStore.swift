import SwiftUI
import Combine

@MainActor
final class GameStore: ObservableObject {
    struct CheckIn: Identifiable {
        let id = UUID()
        let day: Int
        let bonus: Int
    }

    @Published private(set) var state: GameState
    @Published private(set) var now: Date = Date()
    @Published var pendingCheckIn: CheckIn?

    let feedCost = 10
    let feedAmount: Double = 30
    let petMoodGain: Double = 12
    let petCooldownLength: TimeInterval = 12

    private var timer: Timer?
    private var nextPetTime: Date = .distantPast
    private var lastSave = Date()
    private let calendar = Calendar.current
    private let saveKey = "petpal.state.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode(GameState.self, from: data) {
            state = decoded
        } else {
            state = GameState()
        }
    }

    // MARK: - Derived values

    var activePet: Pet? {
        guard let id = state.activePetID else { return state.pets.first }
        return state.pets.first { $0.id == id } ?? state.pets.first
    }

    private var activeIndex: Int? {
        guard let pet = activePet else { return nil }
        return state.pets.firstIndex { $0.id == pet.id }
    }

    var canFeed: Bool {
        guard let i = activeIndex else { return false }
        return state.coins >= feedCost && state.pets[i].hunger < 99
    }

    var petCooldown: TimeInterval {
        max(0, nextPetTime.timeIntervalSince(now))
    }

    private func clamp(_ v: Double) -> Double {
        min(100, max(0, v))
    }

    private func dailyBonus(for day: Int) -> Int {
        20 + min(max(day - 1, 0), 10) * 2
    }

    // MARK: - Lifecycle

    func start() {
        now = Date()
        applyDecay()
        registerVisitIfNeeded()
        startTimer()
        save()
    }

    func handleBecameActive() {
        now = Date()
        applyDecay()
        registerVisitIfNeeded()
        startTimer()
        save()
    }

    private func startTimer() {
        guard timer == nil else { return }
        let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func tick() {
        now = Date()
        applyDecay()
        if now.timeIntervalSince(lastSave) > 20 {
            save()
        }
    }

    private func registerVisitIfNeeded() {
        let today = calendar.startOfDay(for: Date())
        if let last = state.lastVisitDay, calendar.isDate(last, inSameDayAs: today) { return }

        let isFirstVisit = state.lastVisitDay == nil
        var newStreak = 1
        if let last = state.lastVisitDay {
            let yesterday = calendar.date(byAdding: .day, value: -1, to: today) ?? today
            newStreak = calendar.isDate(last, inSameDayAs: yesterday) ? state.streak + 1 : 1
        }
        state.streak = newStreak
        state.bestStreak = max(state.bestStreak, newStreak)
        state.lastVisitDay = today

        let bonus = dailyBonus(for: newStreak)
        state.coins += bonus

        if !isFirstVisit && state.hasOnboarded {
            pendingCheckIn = CheckIn(day: newStreak, bonus: bonus)
        }
    }

    private func applyDecay() {
        let date = now
        for i in state.pets.indices {
            let hours = date.timeIntervalSince(state.pets[i].lastUpdate) / 3600
            guard hours > 0.0001 else { continue }
            let hungerBefore = state.pets[i].hunger
            state.pets[i].hunger = clamp(hungerBefore - 2.0 * hours)
            let extra = hungerBefore < 30 ? 1.5 : 0
            state.pets[i].mood = clamp(state.pets[i].mood - (1.2 + extra) * hours)
            state.pets[i].lastUpdate = date
        }
    }

    // MARK: - Pets

    func owns(_ species: Species) -> Bool {
        state.pets.contains { $0.species == species }
    }

    func pet(for species: Species) -> Pet? {
        state.pets.first { $0.species == species }
    }

    func adoptStarter(species: Species, colorIndex: Int, name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let pet = Pet(
            species: species,
            colorIndex: colorIndex,
            name: trimmed.isEmpty ? Catalog.info(of: species).name : trimmed
        )
        state.pets.append(pet)
        state.activePetID = pet.id
        state.hasOnboarded = true
        save()
    }

    func buyPet(_ info: SpeciesInfo) {
        guard !owns(info.species), state.coins >= info.price else { return }
        state.coins -= info.price
        let pet = Pet(species: info.species, colorIndex: 0, name: info.name)
        state.pets.append(pet)
        state.activePetID = pet.id
        save()
    }

    func selectPet(id: UUID) {
        guard state.pets.contains(where: { $0.id == id }) else { return }
        state.activePetID = id
        save()
    }

    @discardableResult
    func feedActive() -> Bool {
        guard let i = activeIndex, state.coins >= feedCost, state.pets[i].hunger < 99 else { return false }
        state.coins -= feedCost
        state.pets[i].hunger = clamp(state.pets[i].hunger + feedAmount)
        state.pets[i].mood = clamp(state.pets[i].mood + 6)
        state.pets[i].lastUpdate = now
        save()
        return true
    }

    @discardableResult
    func petActive() -> Bool {
        guard let i = activeIndex, petCooldown <= 0 else { return false }
        state.pets[i].mood = clamp(state.pets[i].mood + petMoodGain)
        nextPetTime = now.addingTimeInterval(petCooldownLength)
        save()
        return true
    }

    // MARK: - Shop

    func ownsItem(_ item: ShopItem) -> Bool {
        state.ownedItems.contains(item.id)
    }

    func isEquipped(_ item: ShopItem) -> Bool {
        guard let pet = activePet else { return false }
        return pet.equipped[item.slot.rawValue] == item.id
    }

    func buyItem(_ item: ShopItem) {
        guard !ownsItem(item), state.coins >= item.price else { return }
        state.coins -= item.price
        state.ownedItems.insert(item.id)
        if let i = activeIndex {
            state.pets[i].equipped[item.slot.rawValue] = item.id
        }
        save()
    }

    func toggleEquip(_ item: ShopItem) {
        guard ownsItem(item), let i = activeIndex else { return }
        if state.pets[i].equipped[item.slot.rawValue] == item.id {
            state.pets[i].equipped.removeValue(forKey: item.slot.rawValue)
        } else {
            state.pets[i].equipped[item.slot.rawValue] = item.id
        }
        save()
    }

    // MARK: - Persistence

    private func save() {
        lastSave = Date()
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: saveKey)
        }
    }
}
