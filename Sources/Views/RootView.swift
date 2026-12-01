import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Signal", systemImage: "chart.line.uptrend.xyaxis") }

            RulesView()
                .tabItem { Label("Règles", systemImage: "text.book.closed") }

            SettingsView()
                .tabItem { Label("Réglages", systemImage: "gearshape") }
        }
        .tint(.cyan)
    }
}

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            Form {
                Section("Notifications") {
                    Toggle("Alerter sur changement d'état", isOn: $store.alertsOn)
                }
                Section("Données") {
                    LabeledContent("Titre suivi", value: "EUNL.DE (iShares Core MSCI World, EUR)")
                    LabeledContent("Repli", value: "IWDA.AS")
                    if let update = store.lastUpdate {
                        LabeledContent("Dernier calcul", value: update.formatted(date: .abbreviated, time: .shortened))
                    }
                }
                Section {
                    Text("Le fonds IE00B4L5Y983 est éligible PEA. Garde le cœur de portefeuille hors de ce mécanisme : seule une poche de 20 % doit bouger.")
                        .font(.footnote)
                }
            }
            .navigationTitle("Réglages")
        }
    }
}
