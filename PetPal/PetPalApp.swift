import SwiftUI

@main
struct PetPalApp: App {
    @StateObject private var store = GameStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .tint(Color.brand)
        }
    }
}
