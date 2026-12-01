import Foundation
import Combine
import BackgroundTasks

@MainActor
final class AppStore: ObservableObject {

    static let taskID = "com.qgiard.worldtiming.refresh"

    @Published var bars: [Bar] = []
    @Published var reading: Reading?
    @Published var snapshot: Snapshot?
    @Published var lastUpdate: Date?
    @Published var errorText: String?
    @Published var isLoading = false
    @Published var ticker: String = MarketData.primaryTicker
    @Published var sellSince: Date?
    @Published var alertsOn: Bool {
        didSet { UserDefaults.standard.set(alertsOn, forKey: "alertsOn") }
    }

    init() {
        alertsOn = UserDefaults.standard.object(forKey: "alertsOn") as? Bool ?? true
        sellSince = UserDefaults.standard.object(forKey: "sellSince") as? Date

        BGTaskScheduler.shared.register(forTaskWithIdentifier: Self.taskID, using: nil) { [weak self] task in
            guard let self else { return }
            Task { @MainActor in
                self.scheduleBackgroundRefresh()
                await self.refresh(manual: false)
                (task as? BGAppRefreshTask)?.setTaskCompleted(success: true)
            }
        }
        AlertCenter.shared.requestAuthorization()
    }

    func refresh(manual: Bool) async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let (bars, ticker) = try await MarketData.series()
            let vix = await MarketData.vixLevel()
            guard let reading = Indicators.reading(closes: bars.map(\.close), vix: vix) else {
                throw MarketError.tooShort
            }

            self.bars = bars
            self.ticker = ticker
            self.reading = reading
            self.lastUpdate = Date()
            self.errorText = nil

            if let live = try? await MarketData.liveSnapshot(ticker: ticker) {
                self.snapshot = live
            }

            trackSellState(reading.state)
            if alertsOn {
                AlertCenter.shared.notifyIfNeeded(state: reading.state, score: reading.score)
            }
        } catch {
            if manual || reading == nil {
                errorText = error.localizedDescription
            }
        }
    }

    private func trackSellState(_ state: SignalState) {
        if state == .trim {
            if sellSince == nil {
                sellSince = latestBarDate ?? Date()
                UserDefaults.standard.set(sellSince, forKey: "sellSince")
            }
        } else if sellSince != nil {
            sellSince = nil
            UserDefaults.standard.removeObject(forKey: "sellSince")
        }
    }

    var latestBarDate: Date? { bars.last?.date }

    /// Nombre de séances écoulées depuis le signal d'allègement.
    var sessionsSinceSell: Int? {
        guard let sellSince else { return nil }
        return bars.filter { $0.date > sellSince }.count
    }

    func scheduleBackgroundRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: Self.taskID)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 20 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }
}
