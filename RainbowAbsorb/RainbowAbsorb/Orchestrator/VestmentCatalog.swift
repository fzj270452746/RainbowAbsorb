import SpriteKit

// MARK: - VestmentCatalog (Skin Data Model)

struct VestmentSpecimen {
    let identifier: String
    let appellation: String
    let synopsis: String
    let essenceCost: Int
    let orbTintPrimary: UIColor
    let orbTintSecondary: UIColor
    let trailPigment: UIColor
    let glowPigment: UIColor
    let particleStyle: VestmentParticleStyle
}

enum VestmentParticleStyle {
    case classicRadiance
    case candiedLuster
    case celestialNebula
    case fulgurantArc
    case infernalNova
}

enum VestmentCatalog {

    static let compendium: [VestmentSpecimen] = [
        VestmentSpecimen(
            identifier: "classic_rainbow",
            appellation: "Classic Rainbow",
            synopsis: "The original prismatic energy orb",
            essenceCost: 0,
            orbTintPrimary: UIColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0),
            orbTintSecondary: UIColor(red: 0.8, green: 0.9, blue: 1.0, alpha: 1.0),
            trailPigment: UIColor(red: 0.7, green: 0.85, blue: 1.0, alpha: 0.8),
            glowPigment: UIColor(red: 0.6, green: 0.8, blue: 1.0, alpha: 0.6),
            particleStyle: .classicRadiance
        ),
        VestmentSpecimen(
            identifier: "candy_ball",
            appellation: "Candy Ball",
            synopsis: "Sweet neon glow effects",
            essenceCost: 50,
            orbTintPrimary: UIColor(red: 1.0, green: 0.4, blue: 0.7, alpha: 1.0),
            orbTintSecondary: UIColor(red: 0.9, green: 0.3, blue: 0.9, alpha: 1.0),
            trailPigment: UIColor(red: 1.0, green: 0.5, blue: 0.8, alpha: 0.8),
            glowPigment: UIColor(red: 1.0, green: 0.3, blue: 0.6, alpha: 0.6),
            particleStyle: .candiedLuster
        ),
        VestmentSpecimen(
            identifier: "galaxy_core",
            appellation: "Galaxy Core",
            synopsis: "Cosmic starfield particles",
            essenceCost: 80,
            orbTintPrimary: UIColor(red: 0.3, green: 0.2, blue: 0.8, alpha: 1.0),
            orbTintSecondary: UIColor(red: 0.5, green: 0.3, blue: 1.0, alpha: 1.0),
            trailPigment: UIColor(red: 0.4, green: 0.2, blue: 0.9, alpha: 0.8),
            glowPigment: UIColor(red: 0.3, green: 0.1, blue: 0.7, alpha: 0.6),
            particleStyle: .celestialNebula
        ),
        VestmentSpecimen(
            identifier: "lightning_orb",
            appellation: "Lightning Orb",
            synopsis: "Electrifying arc effects",
            essenceCost: 120,
            orbTintPrimary: UIColor(red: 0.3, green: 0.9, blue: 1.0, alpha: 1.0),
            orbTintSecondary: UIColor(red: 0.1, green: 0.7, blue: 1.0, alpha: 1.0),
            trailPigment: UIColor(red: 0.2, green: 0.85, blue: 1.0, alpha: 0.8),
            glowPigment: UIColor(red: 0.1, green: 0.8, blue: 1.0, alpha: 0.6),
            particleStyle: .fulgurantArc
        ),
        VestmentSpecimen(
            identifier: "fire_nova",
            appellation: "Fire Nova",
            synopsis: "Blazing flame trail effects",
            essenceCost: 150,
            orbTintPrimary: UIColor(red: 1.0, green: 0.5, blue: 0.1, alpha: 1.0),
            orbTintSecondary: UIColor(red: 1.0, green: 0.3, blue: 0.0, alpha: 1.0),
            trailPigment: UIColor(red: 1.0, green: 0.45, blue: 0.1, alpha: 0.8),
            glowPigment: UIColor(red: 1.0, green: 0.35, blue: 0.0, alpha: 0.6),
            particleStyle: .infernalNova
        ),
    ]

    static func retrieveSpecimen(byIdentifier identifier: String) -> VestmentSpecimen? {
        return compendium.first { $0.identifier == identifier }
    }

    static func currentVestment() -> VestmentSpecimen {
        let equipped = VaultKeeper.nexus.donningVestment
        return retrieveSpecimen(byIdentifier: equipped) ?? compendium[0]
    }
}
