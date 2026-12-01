import SwiftUI

@main
struct WorldTimingApp: App {
    @StateObject private var store = AppStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                Task { await store.refresh(manual: false) }
                store.scheduleBackgroundRefresh()
            }
        }
    }
}
