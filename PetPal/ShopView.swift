import SwiftUI

struct ShopView: View {
    enum ShopTab: String, CaseIterable, Identifiable {
        case pets = "Животные"
        case clothes = "Одежда"
        var id: String { rawValue }
    }

    @EnvironmentObject private var store: GameStore
    @State private var section: ShopTab = .pets

    var body: some View {
        ZStack {
            LinearGradient.appBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    HeaderBar()
                    Picker("Раздел магазина", selection: $section) {
                        ForEach(ShopTab.allCases) { s in
                            Text(s.rawValue).tag(s)
                        }
                    }
                    .pickerStyle(.segmented)

                    if section == .pets {
                        petsGrid
                    } else {
                        VStack(spacing: 10) {
                            Text("Одежда и наряды надеваются на активного питомца.")
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundStyle(Color.inkSoft)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            ForEach(Catalog.items) { item in
                                itemRow(item)
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
        }
    }

    private var petsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            ForEach(Catalog.speciesList) { info in
                PetShopCard(info: info)
            }
        }
    }

    private func itemRow(_ item: ShopItem) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 16).fill(item.tint.opacity(0.18))
                Text(item.emoji).font(.system(size: 26))
            }
            .frame(width: 54, height: 54)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.ink)
                Text(item.slot.title)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.inkSoft)
            }
            Spacer(minLength: 6)
            itemButton(item)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white)
                .shadow(color: Color(hex: 0xE8B98A).opacity(0.22), radius: 10, x: 0, y: 5)
        )
    }

    @ViewBuilder private func itemButton(_ item: ShopItem) -> some View {
        if store.ownsItem(item) {
            let equipped = store.isEquipped(item)
            Button {
                store.toggleEquip(item)
            } label: {
                Text(equipped ? "Снять" : "Надеть")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .foregroundStyle(equipped ? Color.brandDark : .white)
                    .background(Capsule().fill(equipped ? Color(hex: 0xFFE3CC) : Color.brand))
            }
            .buttonStyle(.plain)
        } else {
            let canBuy = store.state.coins >= item.price
            Button {
                store.buyItem(item)
            } label: {
                Text("\(item.price) 🪙")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .foregroundStyle(canBuy ? .white : Color.inkSoft)
                    .background(Capsule().fill(canBuy ? Color.brand : Color(hex: 0xEFE7DB)))
            }
            .buttonStyle(.plain)
            .disabled(!canBuy)
        }
    }
}

struct PetShopCard: View {
    let info: SpeciesInfo
    @EnvironmentObject private var store: GameStore

    var body: some View {
        let ownedPet = store.pet(for: info.species)
        let isActive = ownedPet != nil && ownedPet?.id == store.activePet?.id

        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 20).fill(Color(hex: 0xFFF3E2))
                PetDrawingView(
                    species: info.species,
                    colorIndex: 0,
                    mood: 0.9,
                    hunger: 0.9,
                    equipped: ownedPet?.equipped ?? [:]
                )
                .frame(width: 110, height: 125)
            }
            .frame(height: 130)
            .frame(maxWidth: .infinity)

            Text(info.name)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(Color.ink)

            Text(info.blurb)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(Color.inkSoft)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(height: 28, alignment: .top)

            actionButton(owned: ownedPet != nil, active: isActive)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 26)
                .fill(Color.white)
                .shadow(color: Color(hex: 0xE8B98A).opacity(0.22), radius: 10, x: 0, y: 5)
        )
    }

    @ViewBuilder private func actionButton(owned: Bool, active: Bool) -> some View {
        if active {
            Text("Активный")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(Color.brandDark)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(Capsule().fill(Color(hex: 0xFFE3CC)))
        } else if owned {
            Button {
                if let pet = store.pet(for: info.species) {
                    store.selectPet(id: pet.id)
                }
            } label: {
                Text("Выбрать")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(Capsule().fill(Color.brand))
            }
            .buttonStyle(.plain)
        } else {
            let canBuy = store.state.coins >= info.price
            Button {
                store.buyPet(info)
            } label: {
                Text("\(info.price) 🪙")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(canBuy ? .white : Color.inkSoft)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(Capsule().fill(canBuy ? Color.brand : Color(hex: 0xEFE7DB)))
            }
            .buttonStyle(.plain)
            .disabled(!canBuy)
        }
    }
}
