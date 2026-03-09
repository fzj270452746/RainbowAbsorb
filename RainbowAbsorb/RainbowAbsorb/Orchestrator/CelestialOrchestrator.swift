import SpriteKit

// MARK: - CelestialOrchestrator (Global Configuration & Constants)

enum CelestialOrchestrator {

    // MARK: - Chromatic Spectrum

    enum SpectrumHue: Int, CaseIterable {
        case vermilion = 0   // Red
        case tangerine = 1   // Orange
        case aurulent = 2    // Yellow
        case viridian = 3    // Green
        case cerulean = 4    // Blue
        case amethyst = 5    // Purple

        var pigment: UIColor {
            switch self {
            case .vermilion: return UIColor(red: 1.0, green: 0.22, blue: 0.22, alpha: 1.0)
            case .tangerine: return UIColor(red: 1.0, green: 0.58, blue: 0.0, alpha: 1.0)
            case .aurulent:  return UIColor(red: 1.0, green: 0.87, blue: 0.0, alpha: 1.0)
            case .viridian:  return UIColor(red: 0.18, green: 0.84, blue: 0.45, alpha: 1.0)
            case .cerulean:  return UIColor(red: 0.20, green: 0.50, blue: 1.0, alpha: 1.0)
            case .amethyst:  return UIColor(red: 0.65, green: 0.25, blue: 0.95, alpha: 1.0)
            }
        }

        var glyphIcon: String {
            switch self {
            case .vermilion: return "🔴"
            case .tangerine: return "🟠"
            case .aurulent:  return "🟡"
            case .viridian:  return "🟢"
            case .cerulean:  return "🔵"
            case .amethyst:  return "🟣"
            }
        }

        var designation: String {
            switch self {
            case .vermilion: return "Red"
            case .tangerine: return "Orange"
            case .aurulent:  return "Yellow"
            case .viridian:  return "Green"
            case .cerulean:  return "Blue"
            case .amethyst:  return "Purple"
            }
        }
    }

    // MARK: - Special Mote Taxonomy

    enum MoteTaxonomy {
        case chromatic(SpectrumHue)
        case prismatic       // Rainbow particle
        case stellar         // Score particle
        case voltaic         // Speed particle
    }

    // MARK: - Arena Dimensions

    enum ArenaProportion {
        static let referenceWidth: CGFloat = 375.0
        static let referenceHeight: CGFloat = 812.0

        static func scaleFactor(forCanvasSize canvasSize: CGSize) -> CGFloat {
            let widthRatio = canvasSize.width / referenceWidth
            let heightRatio = canvasSize.height / referenceHeight
            return min(widthRatio, heightRatio)
        }
    }

    // MARK: - Orb Attributes

    enum OrbAttribute {
        static let baseRadius: CGFloat = 22.0
        static let baseVelocity: CGFloat = 420.0
        static let inertiaDecay: CGFloat = 0.92
        static let absorptionBaseRadius: CGFloat = 40.0
    }

    // MARK: - Echelon (Level) Growth

    struct EchelonSpec {
        let echelon: Int
        let absorptionRadius: CGFloat
        let tallyMultiplier: CGFloat
        let velocityBonus: CGFloat
    }

    static let echelonProgression: [EchelonSpec] = [
        EchelonSpec(echelon: 1, absorptionRadius: 40, tallyMultiplier: 1.0, velocityBonus: 0),
        EchelonSpec(echelon: 2, absorptionRadius: 45, tallyMultiplier: 1.1, velocityBonus: 10),
        EchelonSpec(echelon: 3, absorptionRadius: 50, tallyMultiplier: 1.2, velocityBonus: 20),
        EchelonSpec(echelon: 4, absorptionRadius: 55, tallyMultiplier: 1.3, velocityBonus: 30),
        EchelonSpec(echelon: 5, absorptionRadius: 60, tallyMultiplier: 1.5, velocityBonus: 40),
    ]

    static func specForEchelon(_ echelon: Int) -> EchelonSpec {
        let clamped = min(max(echelon, 1), echelonProgression.count)
        return echelonProgression[clamped - 1]
    }

    // MARK: - Tally (Score) Configuration

    enum TallyConfig {
        static let correctAbsorption: Int = 10
        static let burstBonus: Int = 200
        static let stellarBonus: Int = 50
    }

    // MARK: - Essence (Energy) Configuration

    enum EssenceConfig {
        static func burstEssence(forEchelon echelon: Int) -> Int {
            return min(echelon, 5)
        }

        static let consecutiveRewards: [Int: Int] = [
            2: 2, 3: 4, 4: 6, 5: 10
        ]

        static func settlementEssence(forTally tally: Int) -> Int {
            if tally >= 4000 { return 5 }
            if tally >= 2000 { return 3 }
            if tally >= 1000 { return 2 }
            if tally >= 500  { return 1 }
            return 0
        }
    }

    // MARK: - Temporal Configuration

    enum TemporalConfig {
        static let matchDuration: TimeInterval = 60.0
        static let burstEffectDuration: TimeInterval = 3.0
        static let voltaicBoostDuration: TimeInterval = 5.0
        static let voltaicSpeedMultiplier: CGFloat = 1.5
    }

    // MARK: - Mote Spawning

    enum MoteSpawning {
        static let initialPopulation: Int = 30
        static let midPopulation: Int = 50
        static let latePopulation: Int = 80
        static let spawnInterval: TimeInterval = 0.8
        static let prismaticChance: Double = 0.03
        static let stellarChance: Double = 0.05
        static let voltaicChance: Double = 0.04
        static let moteBaseRadius: CGFloat = 12.0
        static let moteDriftSpeed: CGFloat = 15.0
    }

    // MARK: - Burst Configuration

    enum BurstConfig {
        static let clearanceRadius: CGFloat = 200.0
        static let sizeGrowthFactor: CGFloat = 1.1
    }

    // MARK: - Typography

    enum Typeface {
        static let primaryFont = "AvenirNext-Bold"
        static let secondaryFont = "AvenirNext-Medium"
        static let accentFont = "AvenirNext-Heavy"
        static let monoFont = "Menlo-Bold"
    }

    // MARK: - Palette

    enum Palette {
        static let canvasBackground = UIColor(red: 0.06, green: 0.06, blue: 0.14, alpha: 1.0)
        static let obsidianOverlay = UIColor(red: 0.08, green: 0.08, blue: 0.18, alpha: 0.85)
        static let luminousWhite = UIColor(red: 0.95, green: 0.95, blue: 1.0, alpha: 1.0)
        static let shimmeringGold = UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        static let etherealGlow = UIColor(red: 0.4, green: 0.8, blue: 1.0, alpha: 1.0)
        static let warningCrimson = UIColor(red: 1.0, green: 0.3, blue: 0.35, alpha: 1.0)

        static let gradientTopColor = UIColor(red: 0.05, green: 0.02, blue: 0.15, alpha: 1.0)
        static let gradientBottomColor = UIColor(red: 0.02, green: 0.05, blue: 0.12, alpha: 1.0)

        static let buttonPrimaryStart = UIColor(red: 0.95, green: 0.35, blue: 0.55, alpha: 1.0)
        static let buttonPrimaryEnd = UIColor(red: 0.75, green: 0.20, blue: 0.85, alpha: 1.0)

        static let buttonSecondaryStart = UIColor(red: 0.20, green: 0.70, blue: 1.0, alpha: 1.0)
        static let buttonSecondaryEnd = UIColor(red: 0.40, green: 0.30, blue: 0.95, alpha: 1.0)
    }

    // MARK: - Z-Ordering

    enum Stratum: CGFloat {
        case background = -10
        case ambientParticle = -5
        case mote = 0
        case playerOrb = 10
        case effect = 20
        case hud = 50
        case overlay = 100
        case dialog = 200
    }

    // MARK: - Physics Categories

    enum CollisionMask {
        static let orb: UInt32      = 0x1 << 0
        static let mote: UInt32     = 0x1 << 1
        static let boundary: UInt32 = 0x1 << 2
    }
}
