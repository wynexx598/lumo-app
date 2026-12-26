import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if store.state.hasOnboarded {
                TabView {
                    HomeView()
                        .tabItem { Label("Питомец", systemImage: "pawprint.fill") }
                    ShopView()
                        .tabItem { Label("Магазин", systemImage: "bag.fill") }
                }
                .tint(Color.brand)
                .alert("Новый день!", isPresented: checkInBinding, presenting: store.pendingCheckIn) { _ in
                    Button("Отлично!") { store.pendingCheckIn = nil }
                } message: { check in
                    Text("Серия: \(check.day) \(streakWord(check.day)) подряд.\nНаграда: +\(check.bonus) 🪙")
                }
            } else {
                OnboardingView()
            }
        }
        .fontDesign(.rounded)
        .task { store.start() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                store.handleBecameActive()
            }
        }
    }

    private var checkInBinding: Binding<Bool> {
        Binding(
            get: { store.pendingCheckIn != nil },
            set: { if !$0 { store.pendingCheckIn = nil } }
        )
    }
}
