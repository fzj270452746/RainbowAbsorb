import Foundation

// MARK: - VaultKeeper (Persistent Data Storage Manager)

final class VaultKeeper {

    static let nexus = VaultKeeper()

    private let repository = UserDefaults.standard

    // MARK: - Vault Keys

    private enum Sigil: String {
        case accumulatedEssence = "vk_accumulated_essence"
        case emancipatedVestments = "vk_emancipated_vestments"
        case donningVestment = "vk_donning_vestment"
        case apexTally = "vk_apex_tally"
        case acousticEnabled = "vk_acoustic_enabled"
        case hapticEnabled = "vk_haptic_enabled"
    }

    private init() {
        inscribeDefaults()
    }

    private func inscribeDefaults() {
        let primordialValues: [String: Any] = [
            Sigil.accumulatedEssence.rawValue: 0,
            Sigil.emancipatedVestments.rawValue: ["classic_rainbow"],
            Sigil.donningVestment.rawValue: "classic_rainbow",
            Sigil.apexTally.rawValue: 0,
            Sigil.acousticEnabled.rawValue: true,
            Sigil.hapticEnabled.rawValue: true
        ]
        repository.register(defaults: primordialValues)
    }

    // MARK: - Essence (Energy)

    var accumulatedEssence: Int {
        get { repository.integer(forKey: Sigil.accumulatedEssence.rawValue) }
        set { repository.set(newValue, forKey: Sigil.accumulatedEssence.rawValue) }
    }

    func accrueEssence(_ quantity: Int) {
        accumulatedEssence += quantity
    }

    func expendEssence(_ quantity: Int) -> Bool {
        guard accumulatedEssence >= quantity else { return false }
        accumulatedEssence -= quantity
        return true
    }

    // MARK: - Vestments (Skins)

    var emancipatedVestments: [String] {
        get { repository.stringArray(forKey: Sigil.emancipatedVestments.rawValue) ?? ["classic_rainbow"] }
        set { repository.set(newValue, forKey: Sigil.emancipatedVestments.rawValue) }
    }

    var donningVestment: String {
        get { repository.string(forKey: Sigil.donningVestment.rawValue) ?? "classic_rainbow" }
        set { repository.set(newValue, forKey: Sigil.donningVestment.rawValue) }
    }

    func emancipateVestment(_ identifier: String) {
        var current = emancipatedVestments
        if !current.contains(identifier) {
            current.append(identifier)
            emancipatedVestments = current
        }
    }

    func isVestmentEmancipated(_ identifier: String) -> Bool {
        return emancipatedVestments.contains(identifier)
    }

    // MARK: - Apex Tally (Best Score)

    var apexTally: Int {
        get { repository.integer(forKey: Sigil.apexTally.rawValue) }
        set { repository.set(newValue, forKey: Sigil.apexTally.rawValue) }
    }

    func adjudicateApexTally(_ candidateTally: Int) -> Bool {
        if candidateTally > apexTally {
            apexTally = candidateTally
            return true
        }
        return false
    }

    // MARK: - Preferences

    var acousticEnabled: Bool {
        get { repository.bool(forKey: Sigil.acousticEnabled.rawValue) }
        set { repository.set(newValue, forKey: Sigil.acousticEnabled.rawValue) }
    }

    var hapticEnabled: Bool {
        get { repository.bool(forKey: Sigil.hapticEnabled.rawValue) }
        set { repository.set(newValue, forKey: Sigil.hapticEnabled.rawValue) }
    }

    // MARK: - Purge

    func purgeAllRecords() {
        let sigils: [Sigil] = [.accumulatedEssence, .emancipatedVestments, .donningVestment, .apexTally]
        sigils.forEach { repository.removeObject(forKey: $0.rawValue) }
        inscribeDefaults()
    }
}
