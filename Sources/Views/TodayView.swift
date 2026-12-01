import SwiftUI
import Combine

struct TodayView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showDetail = false

    private let timer = Timer.publish(every: 120, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    header

                    if let reading = store.reading {
                        ScoreRing(score: reading.score, state: reading.state)
                        ActionCard(state: reading.state)
                        if let sessions = store.sessionsSinceSell {
                            SellTimer(sessions: sessions)
                        }
                        Sparkline(bars: store.bars, ma200: reading.ma200)
                        IndicatorList(rows: Indicators.rows(for: reading))
                        Disclaimer()
                    } else if store.isLoading {
                        ProgressView("Chargement des cours…")
                            .padding(.top, 60)
                    } else {
                        EmptyCard(message: store.errorText ?? "Aucune donnée pour le moment.")
                    }

                    if let error = store.errorText, store.reading != nil {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.orange)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
            .background(Color.black.opacity(0.96))
            .refreshable { await store.refresh(manual: true) }
            .navigationTitle("World Timing")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task { await store.refresh(manual: true) }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(store.isLoading)
                }
            }
        }
        .onReceive(timer) { _ in
            Task { await store.refresh(manual: false) }
        }
        .task {
            if store.reading == nil { await store.refresh(manual: false) }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text(store.ticker)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(store.snapshot?.price ?? store.reading?.price ?? 0, format: .number.precision(.fractionLength(2)))
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .contentTransition(.numericText())
            Text(marketLine)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 8)
    }

    private var marketLine: String {
        guard let time = store.snapshot?.marketTime ?? store.lastUpdate else { return "En attente" }
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM à HH:mm"
        return "Cours au \(formatter.string(from: time)) · EUNL en EUR"
    }
}

private struct ScoreRing: View {
    let score: Int
    let state: SignalState

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.08), lineWidth: 16)
            Circle()
                .trim(from: 0, to: CGFloat(score) / 100)
                .stroke(color, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.6), value: score)
            VStack(spacing: 2) {
                Text("\(score)")
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .foregroundStyle(color)
                Text("score de repli /100")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 190, height: 190)
        .padding(.vertical, 6)
    }

    private var color: Color {
        switch state {
        case .strongBuy: return .green
        case .buy: return .mint
        case .neutral: return .gray
        case .high: return .orange
        case .trim: return .red
        }
    }
}

private struct ActionCard: View {
    let state: SignalState

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: state.icon)
                .font(.title2)
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 4) {
                Text(state.title)
                    .font(.headline)
                    .foregroundStyle(color)
                Text(state.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.35), lineWidth: 1))
    }

    private var color: Color {
        switch state {
        case .strongBuy: return .green
        case .buy: return .mint
        case .neutral: return .gray
        case .high: return .orange
        case .trim: return .red
        }
    }
}

private struct SellTimer: View {
    let sessions: Int

    var body: some View {
        let overdue = sessions >= 3
        HStack(spacing: 10) {
            Image(systemName: overdue ? "exclamationmark.triangle.fill" : "clock")
                .foregroundStyle(overdue ? .yellow : .secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(overdue ? "Délai de rachat dépassé" : "Allègement en cours")
                    .font(.footnote.weight(.semibold))
                Text("\(sessions) séance\(sessions > 1 ? "s" : "") depuis le signal. Le drift coûte environ 5 pb par séance.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(Color.yellow.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct Sparkline: View {
    let bars: [Bar]
    let ma200: Double

    var body: some View {
        let slice = Array(bars.suffix(60))
        GeometryReader { geo in
            let values = slice.map(\.close)
            let minV = (values.min() ?? 0) * 0.995
            let maxV = (values.max() ?? 1) * 1.005
            let span = max(maxV - minV, 0.0001)
            Path { path in
                for (index, bar) in slice.enumerated() {
                    let x = geo.size.width * CGFloat(index) / CGFloat(max(slice.count - 1, 1))
                    let y = geo.size.height * (1 - CGFloat((bar.close - minV) / span))
                    if index == 0 { path.move(to: CGPoint(x: x, y: y)) }
                    else { path.addLine(to: CGPoint(x: x, y: y)) }
                }
            }
            .stroke(Color.cyan.opacity(0.9), style: StrokeStyle(lineWidth: 2, lineJoin: .round))
        }
        .frame(height: 90)
        .padding(12)
        .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct IndicatorList: View {
    let rows: [IndicatorRow]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(rows) { row in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(row.label)
                            .font(.subheadline.weight(.medium))
                        Spacer()
                        Text(row.value)
                            .font(.subheadline.monospacedDigit().weight(.bold))
                            .foregroundStyle(row.active ? .yellow : .primary)
                    }
                    Text(row.target)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(row.note)
                        .font(.caption2)
                        .foregroundStyle(.secondary.opacity(0.75))
                }
                .padding(.vertical, 10)
                if row.id != rows.last?.id {
                    Divider().opacity(0.3)
                }
            }
        }
        .padding(.horizontal, 12)
        .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct Disclaimer: View {
    var body: some View {
        Text("Aucun ordre n'est passé par l'app. Les frais, le spread et la fiscalité ne sont pas modélisés : le timing seul coûte environ 1 %/an contre le buy & hold. À faire en PEA, jamais en CTO.")
            .font(.caption2)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 4)
    }
}

private struct EmptyCard: View {
    let message: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "wifi.exclamationmark")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text(message)
                .font(.footnote)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Réessayer") {
                // relance via le parent
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(24)
    }
}
