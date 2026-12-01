import Foundation

enum MarketError: LocalizedError {
    case badStatus(Int)
    case noData
    case tooShort

    var errorDescription: String? {
        switch self {
        case .badStatus(let c): return "Réponse \(c) du fournisseur de cours."
        case .noData:           return "Aucune donnée renvoyée."
        case .tooShort:         return "Historique insuffisant pour calculer les indicateurs."
        }
    }
}

private struct ChartMeta: Decodable {
    let currency: String?
    let regularMarketPrice: Double?
    let regularMarketTime: TimeInterval?
    let symbol: String?
}

private struct QuoteSeries: Decodable {
    let close: [Double?]?
}

private struct ChartIndicators: Decodable {
    let quote: [QuoteSeries]?
}

private struct ChartResult: Decodable {
    let meta: ChartMeta?
    let timestamp: [TimeInterval]?
    let indicators: ChartIndicators?
}

private struct ChartBody: Decodable {
    let result: [ChartResult]?
}

private struct ChartEnvelope: Decodable {
    let chart: ChartBody
}

enum MarketData {

    static let primaryTicker = "EUNL.DE"
    static let fallbackTickers = ["IWDA.AS"]
    static let vixTicker = "^VIX"

    private static let userAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15"

    private static func load(ticker: String, range: String, interval: String) async throws -> ChartResult {
        var comps = URLComponents()
        comps.scheme = "https"
        comps.host = "query1.finance.yahoo.com"
        comps.path = "/v8/finance/chart/\(ticker)"
        comps.query = "range=\(range)&interval=\(interval)&events=div"
        guard let url = comps.url else { throw MarketError.noData }

        var request = URLRequest(url: url)
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 20

        let (data, response) = try await URLSession.shared.data(for: request)
        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            throw MarketError.badStatus(http.statusCode)
        }
        guard let envelope = try? JSONDecoder().decode(ChartEnvelope.self, from: data),
              let result = envelope.chart.result?.first else {
            throw MarketError.noData
        }
        return result
    }

    /// Série quotidienne ajustée sur deux ans.
    static func dailyBars(ticker: String) async throws -> [Bar] {
        let result = try await load(ticker: ticker, range: "2y", interval: "1d")
        guard let stamps = result.timestamp,
              let closes = result.indicators?.quote?.first?.close else {
            throw MarketError.noData
        }
        var bars: [Bar] = []
        bars.reserveCapacity(stamps.count)
        for (index, stamp) in stamps.enumerated() where index < closes.count {
            guard let close = closes[index], close > 0 else { continue }
            bars.append(Bar(date: Date(timeIntervalSince1970: stamp), close: close))
        }
        return bars
    }

    static func liveSnapshot(ticker: String) async throws -> Snapshot {
        let result = try await load(ticker: ticker, range: "1d", interval: "5m")
        guard let meta = result.meta,
              let price = meta.regularMarketPrice, price > 0 else {
            throw MarketError.noData
        }
        let time = meta.regularMarketTime.map(Date.init(timeIntervalSince1970:)) ?? Date()
        return Snapshot(price: price, marketTime: time, ticker: meta.symbol ?? ticker)
    }

    static func vixLevel() async -> Double? {
        guard let result = try? await load(ticker: vixTicker, range: "5d", interval: "1d"),
              let closes = result.indicators?.quote?.first?.close else { return nil }
        return closes.compactMap { $0 }.last
    }

    /// Essaie le titre principal puis le repli.
    static func series() async throws -> (bars: [Bar], ticker: String) {
        var lastError: Error = MarketError.noData
        for ticker in [primaryTicker] + fallbackTickers {
            do {
                let bars = try await dailyBars(ticker: ticker)
                if bars.count >= 210 { return (bars, ticker) }
                lastError = MarketError.tooShort
            } catch {
                lastError = error
            }
        }
        throw lastError
    }
}
