import Foundation

struct Bar: Identifiable, Equatable {
    let date: Date
    let close: Double
    var id: Date { date }
}

struct Snapshot: Equatable {
    let price: Double
    let marketTime: Date
    let ticker: String
}

enum SignalState: String, Codable {
    case strongBuy
    case buy
    case neutral
    case high
    case trim

    var title: String {
        switch self {
        case .strongBuy: return "DÉPLOYER LA POCHE"
        case .buy:      return "ACHETER UNE FRACTION"
        case .neutral:  return "NEUTRE — NE RIEN FAIRE"
        case .high:     return "ZONE HAUTE — NE PAS RENFORCER"
        case .trim:     return "ALLÉGER LA POCHE"
        }
    }

    var subtitle: String {
        switch self {
        case .strongBuy: return "Conditions de repli réunies. C'est le moment d'investir le cash de la poche."
        case .buy:      return "Repli partiel. Déploie une fraction de la poche, pas la totalité."
        case .neutral:  return "Aucun signal net. Toute action ici est du bruit."
        case .high:     return "Prix étiré. Ne renforce pas, garde le cash disponible."
        case .trim:     return "Surachat confirmé. Allège 20 % de la poche, sans toucher au cœur."
        }
    }

    var icon: String {
        switch self {
        case .strongBuy: return "arrow.down.circle.fill"
        case .buy:      return "arrow.down.right.circle.fill"
        case .neutral:  return "equal.circle.fill"
        case .high:     return "arrow.up.right.circle.fill"
        case .trim:     return "arrow.up.circle.fill"
        }
    }
}

struct Reading {
    let price: Double
    let rsi2: Double
    let rsi14: Double
    let drawdown20: Double
    let distanceMA200: Double
    let ma200: Double
    let vix: Double?
    let score: Int
    let state: SignalState

    var sellCombo: Bool { rsi2 > 95 && rsi14 > 70 }
}

struct IndicatorRow: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let target: String
    let note: String
    let active: Bool
}
