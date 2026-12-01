import SwiftUI

struct RulesView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    SectionCard(
                        title: "Ce que fait l'app",
                        text: "Elle calcule un score de repli sur EUNL (iShares Core MSCI World, EUR) et signale les extrêmes de surachat. Elle ne passe aucun ordre."
                    ) {
                        Bullet("Achat : gradué, de 0 à 100")
                        Bullet("Vente : un seul cas de figure, rare et confirmé")
                        Bullet("Rien d'autre : le cœur du portefeuille ne bouge jamais")
                    }

                    SectionCard(
                        title: "Déclencheurs d'achat",
                        text: "Le score additionne, dans cet ordre de poids :"
                    ) {
                        Rule(weight: "+30", text: "RSI(2) < 5")
                        Rule(weight: "+20", text: "RSI(2) de 5 à 10")
                        Rule(weight: "+10", text: "RSI(2) de 10 à 15")
                        Rule(weight: "+25", text: "Repli ≥ 4 % sous le plus haut 20 séances")
                        Rule(weight: "+15", text: "Repli ≥ 2,5 % sous le plus haut 20 séances")
                        Rule(weight: "+15", text: "RSI(14) < 30")
                        Rule(weight: "+20", text: "VIX ≥ 30")
                        Rule(weight: "+12", text: "VIX ≥ 25")
                        Rule(weight: "+10", text: "Prix au-dessus de la MM200 (tendance intacte)")
                    }

                    SectionCard(
                        title: "Seuils d'action",
                        text: "Le score est plafonné à 100."
                    ) {
                        Bullet("65 et plus : déployer la poche")
                        Bullet("45 à 64 : déployer une fraction")
                        Bullet("25 à 44 : ne rien faire")
                        Bullet("Moins de 25 : zone haute, ne pas renforcer")
                    }

                    SectionCard(
                        title: "Déclencheur de vente",
                        text: "Un seul, et il exige les deux conditions simultanément :"
                    ) {
                        Rule(weight: "RSI(2) > 95", text: "ET RSI(14) > 70")
                        Bullet("Alléger 20 % de la poche, jamais le cœur")
                        Bullet("Rachat conseillé sous 3 séances, sans obligation")
                    }

                    SectionCard(
                        title: "Le RSI(2) seul ne vend pas",
                        text: "Mesuré sur 3 742 séances de MSCI World, RSI(2) > 95 seul donne 51 % de baisse le lendemain : inutilisable. Avec RSI(14) > 70, la fiabilité monte à 63 % (t = −2,5). C'est pour ça que les deux conditions sont obligatoires."
                    ) {}

                    SectionCard(
                        title: "Pourquoi racheter vite",
                        text: "Le sous-jacent gagne +5 points de base par séance en moyenne. Chaque séance hors marché coûte ce drift : l'app affiche donc un compteur dès qu'un allègement est en cours, et signale le dépassement à 3 séances."
                    ) {}

                    SectionCard(
                        title: "Ce que ça vaut réellement",
                        text: "Backtest 15 ans, coûts 5 bp par côté, ETF MSCI World en euros :"
                    ) {
                        Stat(label: "CAGR si l'on ne touche à rien", value: "12,5 %")
                        Stat(label: "CAGR avec 20 % de poche tradée", value: "10,5 %")
                        Stat(label: "Poche tradée contre cash dormant", value: "+0,3 %/an")
                        Stat(label: "Part des rachats réussis", value: "58 %")
                        Stat(label: "Perte au 10e décile", value: "−450 bp")
                        Text("Le timing convertit donc environ 1 %/an de rendement en parts supplémentaires. Ce n'est pas un moteur de performance, c'est un arbitrage.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    SectionCard(
                        title: "Garde-fous",
                        text: nil
                    ) {
                        Bullet("PEA uniquement : en CTO, 30 % sur le résultat net annuel mangent l'edge")
                        Bullet("Ordres limites, jamais au marché")
                        Bullet("Frais visés sous 5 bp par côté")
                        Bullet("Poche de 20 %, cœur intouché")
                        Bullet("Marché haussier = le timing perd ; marché plat ou baissier = il gagne")
                    }

                    SectionCard(
                        title: "Limites de la mesure",
                        text: "Une seule période testée (2012-2026), très haussière et riche en reprises en V. Source des cours : Yahoo Finance, EUNL.DE et IWDA.AS. Aucun frais de courtage réel, aucune fiscalité, aucun spread variable n'est modélisé."
                    ) {}
                }
                .padding(16)
            }
            .background(Color.black.opacity(0.96))
            .navigationTitle("Règles")
        }
    }
}

private struct SectionCard<Content: View>: View {
    let title: String
    let text: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            if let text {
                Text(text)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(alignment: .leading, spacing: 6) {
                content
            }
            .padding(.top, 2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 14))
    }
}

private struct Bullet: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text("•").foregroundStyle(.cyan)
            Text(text)
                .font(.footnote)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct Rule: View {
    let weight: String
    let text: String

    var body: some View {
        HStack(spacing: 8) {
            Text(weight)
                .font(.caption.monospacedDigit().weight(.bold))
                .foregroundStyle(.cyan)
                .frame(minWidth: 52, alignment: .leading)
            Text(text)
                .font(.footnote)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct Stat: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.footnote)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.footnote.monospacedDigit().weight(.semibold))
        }
    }
}
