import AudioToolbox
import UIKit

// MARK: - AcousticResonator (Sound & Haptic Manager)

final class AcousticResonator {

    static let nexus = AcousticResonator()

    private init() {}

    // MARK: - Sound Effects (using system sounds)

    func emitAbsorptionChime() {
        guard VaultKeeper.nexus.acousticEnabled else { return }
        AudioServicesPlaySystemSound(1104) // Pop sound
    }

    func emitComboChime() {
        guard VaultKeeper.nexus.acousticEnabled else { return }
        AudioServicesPlaySystemSound(1025)
    }

    func emitBurstFanfare() {
        guard VaultKeeper.nexus.acousticEnabled else { return }
        AudioServicesPlaySystemSound(1335)
    }

    func emitErrorTone() {
        guard VaultKeeper.nexus.acousticEnabled else { return }
        AudioServicesPlaySystemSound(1073)
    }

    func emitButtonTap() {
        guard VaultKeeper.nexus.acousticEnabled else { return }
        AudioServicesPlaySystemSound(1105)
    }

    // MARK: - Haptic Feedback

    func triggerLightImpact() {
        guard VaultKeeper.nexus.hapticEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    func triggerMediumImpact() {
        guard VaultKeeper.nexus.hapticEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    func triggerHeavyImpact() {
        guard VaultKeeper.nexus.hapticEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }

    func triggerSuccessNotification() {
        guard VaultKeeper.nexus.hapticEnabled else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    func triggerWarningNotification() {
        guard VaultKeeper.nexus.hapticEnabled else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }
}
