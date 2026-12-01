import Foundation

enum Indicators {

    /// RSI de Wilder. Index aligné sur les clôtures, nil avant la période.
    static func rsi(_ closes: [Double], period: Int) -> [Double?] {
        var out = [Double?](repeating: nil, count: closes.count)
        guard closes.count > period, period > 0 else { return out }

        var gain = 0.0
        var loss = 0.0
        for i in 1...period {
            let delta = closes[i] - closes[i - 1]
            if delta > 0 { gain += delta } else { loss -= delta }
        }
        gain /= Double(period)
        loss /= Double(period)
        out[period] = loss == 0 ? 100 : 100 - 100 / (1 + gain / loss)

        var i = period + 1
        while i < closes.count {
            let delta = closes[i] - closes[i - 1]
            gain = (gain * Double(period - 1) + max(delta, 0)) / Double(period)
            loss = (loss * Double(period - 1) + max(-delta, 0)) / Double(period)
            out[i] = loss == 0 ? 100 : 100 - 100 / (1 + gain / loss)
            i += 1
        }
        return out
    }

    static func movingAverage(_ closes: [Double], period: Int) -> [Double?] {
        var out = [Double?](repeating: nil, count: closes.count)
        guard period > 0, closes.count >= period else { return out }
        var window = 0.0
        for i in 0..<closes.count {
            window += closes[i]
            if i >= period { window -= closes[i - period] }
            if i >= period - 1 { out[i] = window / Double(period) }
        }
        return out
    }

    /// Score d'achat 0-100. Le côté vente est un drapeau binaire séparé (voir `Reading.sellCombo`).
    static func score(rsi2: Double, rsi14: Double, drawdown20: Double, vix: Double?, aboveMA200: Bool) -> Int {
        var s = 0

        switch rsi2 {
        case ..<5:   s += 30
        case ..<10:  s += 20
        case ..<15:  s += 10
        default:     break
        }

        switch drawdown20 {
        case ...(-0.04): s += 25
        case ...(-0.025): s += 15
        default: break
        }

        switch rsi14 {
        case ..<30:  s += 15
        case ..<40:  s += 8
        default:     break
        }

        if let vix {
            if vix >= 30 { s += 20 } else if vix >= 25 { s += 12 }
        }

        if aboveMA200 { s += 10 }

        return min(100, s)
    }

    static func state(score: Int, sellCombo: Bool) -> SignalState {
        if sellCombo { return .trim }
        switch score {
        case 65...: return .strongBuy
        case 45..<65: return .buy
        case 25..<45: return .neutral
        default: return .high
        }
    }

    /// Calcule la lecture complète. Retourne nil si l'historique est trop court.
    static func reading(closes: [Double], vix: Double?) -> Reading? {
        guard closes.count >= 210, let price = closes.last, price > 0 else { return nil }

        let rsi2Series = rsi(closes, period: 2)
        let rsi14Series = rsi(closes, period: 14)
        let ma200Series = movingAverage(closes, period: 200)

        guard let rsi2 = rsi2Series.last ?? nil,
              let rsi14 = rsi14Series.last ?? nil,
              let ma200 = ma200Series.last ?? nil else { return nil }

        let window = closes.suffix(20)
        guard let high20 = window.max(), high20 > 0 else { return nil }
        let drawdown20 = price / high20 - 1
        let distanceMA200 = price / ma200 - 1
        let above = price > ma200

        let score = score(rsi2: rsi2, rsi14: rsi14, drawdown20: drawdown20, vix: vix, aboveMA200: above)
        let combo = rsi2 > 95 && rsi14 > 70

        return Reading(
            price: price,
            rsi2: rsi2,
            rsi14: rsi14,
            drawdown20: drawdown20,
            distanceMA200: distanceMA200,
            ma200: ma200,
            vix: vix,
            score: score,
            state: state(score: score, sellCombo: combo)
        )
    }

    static func rows(for reading: Reading) -> [IndicatorRow] {
        [
            IndicatorRow(
                label: "RSI(2)",
                value: String(format: "%.1f", reading.rsi2),
                target: "< 10 pour acheter · > 95 avec RSI(14) > 70 pour vendre",
                note: "Le RSI(2) seul ne vend jamais. Il faut les deux conditions.",
                active: reading.rsi2 < 10 || reading.rsi2 > 95
            ),
            IndicatorRow(
                label: "RSI(14)",
                value: String(format: "%.1f", reading.rsi14),
                target: "< 30 achat marqué · > 70 étirement",
                note: "Sert de confirmation d'étirement sur le côté vente.",
                active: reading.rsi14 < 30 || reading.rsi14 > 70
            ),
            IndicatorRow(
                label: "Repli depuis le plus haut 20 séances",
                value: String(format: "%.2f %%", reading.drawdown20 * 100),
                target: "≤ -2,5 % fraction · ≤ -4 % poche entière",
                note: "Mesure la dislocation récente, pas une tendance.",
                active: reading.drawdown20 <= -0.025
            ),
            IndicatorRow(
                label: "Écart à la MM200",
                value: String(format: "%.1f %%", reading.distanceMA200 * 100),
                target: "> 0 = tendance de fond intacte",
                note: "Filtre de contexte, jamais un déclencheur.",
                active: reading.distanceMA200 < 0
            ),
            IndicatorRow(
                label: "VIX",
                value: reading.vix.map { String(format: "%.1f", $0) } ?? "n/d",
                target: "≥ 25 tension · ≥ 30 panique",
                note: "La panique est un acheteur, jamais une raison de vendre.",
                active: (reading.vix ?? 0) >= 25
            )
        ]
    }
}
