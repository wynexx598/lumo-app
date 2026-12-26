import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: GameStore

    @State private var species: Species = .cat
    @State private var colorIndex: Int = 0
    @State private var name: String = "Мурзик"

    private var starters: [SpeciesInfo] {
        Catalog.speciesList.filter { $0.isStarter }
    }

    private var info: SpeciesInfo { Catalog.info(of: species) }

    private var palette: PetColor {
        let colors = info.colors
        return colors[min(colorIndex, colors.count - 1)]
    }

    var body: some View {
        ZStack {
            LinearGradient.appBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 18) {
                    VStack(spacing: 6) {
                        Text("Заведи питомца")
                            .font(.system(size: 32, weight: .heavy, design: .rounded))
                            .foregroundStyle(Color.ink)
                        Text("Корми его каждый день и покупай наряды за монетки.")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundStyle(Color.inkSoft)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 24)

                    ZStack {
                        Circle().fill(.white.opacity(0.75)).frame(width: 240, height: 240)
                        PetDrawingView(species: species, colorIndex: colorIndex, mood: 0.9, hunger: 0.9)
                            .frame(width: 220, height: 250)
                    }
                    .frame(height: 256)

                    HStack(spacing: 12) {
                        ForEach(starters) { s in
                            Button {
                                species = s.species
                                colorIndex = 0
                                name = s.species == .cat ? "Мурзик" : "Шарик"
                            } label: {
                                Text("\(s.emoji) \(s.name)")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundStyle(species == s.species ? .white : Color.ink)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(RoundedRectangle(cornerRadius: 18).fill(species == s.species ? Color.brand : Color.white))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Цвет")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.ink)
                            Spacer()
                            Text(palette.name)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(Color.inkSoft)
                        }
                        HStack(spacing: 16) {
                            ForEach(Array(info.colors.enumerated()), id: \.offset) { idx, c in
                                Button {
                                    colorIndex = idx
                                } label: {
                                    Circle()
                                        .fill(c.body)
                                        .frame(width: 40, height: 40)
                                        .overlay(
                                            Circle()
                                                .stroke(Color.ink, lineWidth: colorIndex == idx ? 3 : 0)
                                                .padding(-5)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                            Spacer()
                        }
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 22).fill(Color.white))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Имя")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.ink)
                        TextField("Имя питомца", text: $name)
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.ink)
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0xFFF8EE)))
                            .autocorrectionDisabled()
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 22).fill(Color.white))

                    Button {
                        store.adoptStarter(species: species, colorIndex: colorIndex, name: name)
                    } label: {
                        Text("Завести питомца")
                            .font(.system(size: 19, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(RoundedRectangle(cornerRadius: 22).fill(Color.brand))
                            .shadow(color: Color.brand.opacity(0.35), radius: 10, y: 6)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)

                    Text("Каждый день, когда ты заходишь, серия растёт и ты получаешь монетки. Остальных питомцев и одежду можно купить в магазине.")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.inkSoft)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 30)
            }
        }
    }
}
