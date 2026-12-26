import SwiftUI

struct HeaderBar: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 6) {
                Text("🪙").font(.system(size: 18))
                Text("\(store.state.coins)")
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.ink)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(Capsule().fill(Color.white))
            .shadow(color: Color(hex: 0xE8B98A).opacity(0.25), radius: 8, y: 4)

            HStack(spacing: 6) {
                Text("🔥").font(.system(size: 18))
                Text("\(store.state.streak)")
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.ink)
                Text(streakWord(store.state.streak))
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.inkSoft)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(Capsule().fill(Color.white))
            .shadow(color: Color(hex: 0xE8B98A).opacity(0.25), radius: 8, y: 4)

            Spacer()
        }
    }
}

struct HomeView: View {
    @EnvironmentObject private var store: GameStore

    @State private var bounce = false
    @State private var floatEmoji: String?
    @State private var floatUp = false
    @State private var floatID = 0

    private var cooldown: TimeInterval { store.petCooldown }

    var body: some View {
        ZStack {
            LinearGradient.appBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    HeaderBar()
                    if let pet = store.activePet {
                        petCard(pet)
                        statsCard(pet)
                        actions
                        if store.state.pets.count > 1 { petSwitcher }
                    } else {
                        Text("Нет питомца")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.inkSoft)
                            .padding(.top, 40)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
        }
    }

    // MARK: - Pet card

    private func petCard(_ pet: Pet) -> some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color(hex: 0xFFF1DC))
                    .frame(width: 250, height: 250)
                    .offset(y: 6)
                PetDrawingView(
                    species: pet.species,
                    colorIndex: pet.colorIndex,
                    mood: pet.mood / 100,
                    hunger: pet.hunger / 100,
                    equipped: pet.equipped
                )
                .frame(width: 250, height: 283)
                .scaleEffect(bounce ? 1.05 : 1, anchor: .bottom)
                .offset(y: 6)
                if let emoji = floatEmoji {
                    Text(emoji)
                        .font(.system(size: 46))
                        .offset(y: floatUp ? -110 : -20)
                        .opacity(floatUp ? 0 : 1)
                        .allowsHitTesting(false)
                }
            }
            .frame(height: 292)
            .frame(maxWidth: .infinity)

            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(pet.name)
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color.ink)
                    Text(Catalog.info(of: pet.species).name)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.inkSoft)
                }
                Spacer(minLength: 8)
                Text(speechText(pet))
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.ink)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color(hex: 0xFFF1DC)))
            }
            .padding(.horizontal, 4)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 34)
                .fill(Color.white)
                .shadow(color: Color(hex: 0xE8B98A).opacity(0.35), radius: 18, x: 0, y: 10)
        )
    }

    private func speechText(_ pet: Pet) -> String {
        if pet.hunger < 30 { return "Я голодный… 🥺" }
        if pet.mood < 30 { return "Мне грустно…" }
        if pet.mood >= 75 && pet.hunger >= 70 { return "Как хорошо! 💛" }
        return "Я в порядке 🙂"
    }

    // MARK: - Stats

    private func statsCard(_ pet: Pet) -> some View {
        VStack(spacing: 14) {
            StatRow(title: "Сытость", emoji: "🍖", value: pet.hunger, tint: Color(hex: 0xFFA63D))
            StatRow(title: "Настроение", emoji: "😊", value: pet.mood, tint: Color(hex: 0xF26B9A))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 26)
                .fill(Color.white)
                .shadow(color: Color(hex: 0xE8B98A).opacity(0.25), radius: 12, x: 0, y: 6)
        )
    }

    // MARK: - Actions

    private var actions: some View {
        HStack(spacing: 12) {
            Button {
                feed()
            } label: {
                VStack(spacing: 2) {
                    Text("Покормить")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                    Text("\(store.feedCost) 🪙")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .opacity(0.9)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(store.canFeed ? Color.brand : Color(hex: 0xD9CFC2))
                )
                .shadow(color: Color.brand.opacity(store.canFeed ? 0.3 : 0), radius: 8, y: 5)
            }
            .buttonStyle(.plain)
            .disabled(!store.canFeed)

            Button {
                petIt()
            } label: {
                VStack(spacing: 2) {
                    Text("Погладить")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                    Text(cooldown > 0 ? "Через \(Int(ceil(cooldown))) с" : "Бесплатно")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .opacity(0.85)
                }
                .foregroundStyle(cooldown > 0 ? Color.inkSoft : Color.brandDark)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(cooldown > 0 ? Color(hex: 0xE5DCCF) : Color.brand.opacity(0.6), lineWidth: 2)
                        )
                )
            }
            .buttonStyle(.plain)
            .disabled(cooldown > 0)
        }
    }

    private func feed() {
        if store.feedActive() {
            animate(emoji: "🍖")
        }
    }

    private func petIt() {
        if store.petActive() {
            animate(emoji: "❤️")
        }
    }

    private func animate(emoji: String) {
        floatID += 1
        let id = floatID
        floatEmoji = emoji
        floatUp = false
        withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { bounce = true }
        withAnimation(.easeOut(duration: 1.0).delay(0.1)) { floatUp = true }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 500_000_000)
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { bounce = false }
            try? await Task.sleep(nanoseconds: 800_000_000)
            if floatID == id { floatEmoji = nil }
        }
    }

    // MARK: - Pet switcher

    private var petSwitcher: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Мои питомцы")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(Color.ink)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(store.state.pets) { pet in
                        let active = pet.id == store.activePet?.id
                        Button {
                            store.selectPet(id: pet.id)
                        } label: {
                            HStack(spacing: 8) {
                                Text(Catalog.info(of: pet.species).emoji)
                                    .font(.system(size: 26))
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(pet.name)
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundStyle(Color.ink)
                                    Text(Catalog.info(of: pet.species).name)
                                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                                        .foregroundStyle(Color.inkSoft)
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(RoundedRectangle(cornerRadius: 18).fill(Color.white))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .stroke(active ? Color.brand : Color.clear, lineWidth: 2.5)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }
}

struct StatRow: View {
    let title: String
    let emoji: String
    let value: Double
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 7) {
                Text(emoji).font(.system(size: 16))
                Text(title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.ink)
                Spacer()
                Text("\(Int(value.rounded()))%")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundStyle(tint)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(hex: 0xF3ECE2))
                    Capsule()
                        .fill(tint)
                        .frame(width: geo.size.width * min(100, max(0, value)) / 100)
                }
            }
            .frame(height: 14)
        }
        .animation(.easeOut(duration: 0.4), value: value)
    }
}
