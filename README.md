# World Timing

App iOS personnelle qui note un indice MSCI World (EUNL, EUR) de 0 à 100 selon l'étirement du repli, et signale les extrêmes de surachat. **Aucun ordre n'est passé** : l'app indique, tu décides.

## Ce qui est dedans

- Score de repli 0-100 (RSI(2), RSI(14), repli sous le plus haut 20 séances, VIX, filtre MM200)
- Drapeau de vente binaire : RSI(2) > 95 **et** RSI(14) > 70
- Compteur de séances depuis un allègement (le drift coûte ~5 pb par séance)
- Notification locale à chaque changement d'état
- Rafraîchissement au premier plan toutes les 2 minutes + tentative en arrière-plan

## Compiler l'IPA

Aucun Mac n'est requis : la compilation tourne sur un runner macOS GitHub.

1. Pousser sur `main` (ou lancer le workflow à la main dans l'onglet **Actions**).
2. Attendre la fin du job `build`.
3. Télécharger l'artefact **WorldTiming-ipa** en bas de la page du run.
4. Le dézipper : tu obtiens `WorldTiming-unsigned.ipa`.

## Signer et installer

**Téléchargement direct** : https://github.com/qgiard/world-timing/releases/download/v1.1/WorldTiming-unsigned.ipa

L'IPA n'est pas signé, c'est volontaire : tu le signes avec ton propre identifiant Apple.

- **Windows** : [Sideloadly](https://sideloadly.io) → glisser l'IPA → Apple ID → Start.
- **iOS** : [AltStore](https://altstore.io) avec AltServer sur le PC.

À savoir :

- Un identifiant Apple gratuit signe pour **7 jours**. Il faut re-signer chaque semaine. Un compte développeur payant (99 $/an) passe à 1 an.
- L'app exige **iOS 16 ou plus**.
- Si le bundle identifier `com.qgiard.worldtiming` entre en conflit, change `PRODUCT_BUNDLE_IDENTIFIER` dans `project.yml`.
- Les notifications sont **locales** : elles partent à l'ouverture de l'app ou lors d'un réveil en arrière-plan. Une vraie notification push demanderait un serveur et un compte payant.

## Logo\n\n`Brand/make-icon.ps1` redessine l'icone (1024x1024, fond noir, sans alpha) dans `Assets/Assets.xcassets/AppIcon.appiconset/`.\n\n## Structure

```
project.yml                 projet XcodeGen
Resources/Info.plist
Sources/
  Indicators.swift          RSI, MM, calcul du score
  MarketData.swift          Yahoo Finance (EUNL.DE, repli IWDA.AS, VIX)
  AppStore.swift            état, rafraîchissement, tâche de fond
  AlertCenter.swift         notifications locales
  Views/                    Signal, Règles, Réglages
```

## Source des cours

API publique Yahoo Finance, sans clé. Elle peut limiter ou casser sans préavis ; le titre de repli `IWDA.AS` (même fonds, même ISIN) prend le relais.

## Limites assumées

Backtest sur une seule période (2012-2026), très haussière. Le timing seul coûte environ 1 %/an de CAGR contre le buy & hold : c'est un arbitrage rendement → nombre de parts, pas un moteur de performance. Ni les frais réels, ni le spread, ni la fiscalité ne sont modélisés. À réserver au PEA.
