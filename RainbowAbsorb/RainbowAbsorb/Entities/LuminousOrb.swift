import SpriteKit

// MARK: - LuminousOrb (Player Entity)

final class LuminousOrb: SKNode {

    // MARK: - Intrinsic Properties

    private(set) var echelon: Int = 1
    private(set) var orbRadius: CGFloat = CelestialOrchestrator.OrbAttribute.baseRadius
    private(set) var spectrumAdvancement: Int = 0
    private(set) var consecutiveBursts: Int = 0

    private var vestmentSpec: VestmentSpecimen
    private var isVoltaicBoosted: Bool = false
    private var voltaicTimer: Timer?

    // MARK: - Visual Components

    private let coreGlobe: SKShapeNode
    private let peripheralHalo: SKShapeNode
    private let innerLuminance: SKShapeNode
    private var trailEmitter: SKEmitterNode?

    // MARK: - Initialization

    init(vestmentIdentifier: String = VaultKeeper.nexus.donningVestment) {
        self.vestmentSpec = VestmentCatalog.retrieveSpecimen(byIdentifier: vestmentIdentifier)
            ?? VestmentCatalog.compendium[0]

        coreGlobe = SKShapeNode(circleOfRadius: CelestialOrchestrator.OrbAttribute.baseRadius)
        peripheralHalo = SKShapeNode(circleOfRadius: CelestialOrchestrator.OrbAttribute.baseRadius * 1.8)
        innerLuminance = SKShapeNode(circleOfRadius: CelestialOrchestrator.OrbAttribute.baseRadius * 0.5)

        super.init()

        self.zPosition = CelestialOrchestrator.Stratum.playerOrb.rawValue
        assembleVisualHierarchy()
        configurePhysicsEnvelope()
        initiateAmbientAnimation()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Assembly

    private func assembleVisualHierarchy() {
        // Peripheral halo (outer glow)
        peripheralHalo.fillColor = vestmentSpec.glowPigment
        peripheralHalo.strokeColor = .clear
        peripheralHalo.alpha = 0.3
        peripheralHalo.zPosition = -2
        addChild(peripheralHalo)

        // Core globe
        coreGlobe.fillColor = vestmentSpec.orbTintPrimary
        coreGlobe.strokeColor = vestmentSpec.orbTintSecondary
        coreGlobe.lineWidth = 2.0
        coreGlobe.glowWidth = 4.0
        coreGlobe.zPosition = 0
        addChild(coreGlobe)

        // Inner luminance (highlight)
        innerLuminance.fillColor = UIColor.white.withAlphaComponent(0.5)
        innerLuminance.strokeColor = .clear
        innerLuminance.position = CGPoint(x: -orbRadius * 0.2, y: orbRadius * 0.25)
        innerLuminance.zPosition = 1
        addChild(innerLuminance)

        fabricateTrailEmitter()
    }

    private func fabricateTrailEmitter() {
        let emitter = SKEmitterNode()
        emitter.particleBirthRate = 40
        emitter.particleLifetime = 0.6
        emitter.particleLifetimeRange = 0.2
        emitter.particleAlpha = 0.6
        emitter.particleAlphaRange = 0.2
        emitter.particleAlphaSpeed = -1.0
        emitter.particleScale = 0.15
        emitter.particleScaleRange = 0.08
        emitter.particleScaleSpeed = -0.2
        emitter.particleColor = vestmentSpec.trailPigment
        emitter.particleColorBlendFactor = 1.0
        emitter.particleSpeed = 5
        emitter.particleSpeedRange = 10
        emitter.emissionAngleRange = .pi * 2
        emitter.particleBlendMode = .add
        emitter.zPosition = -1
        emitter.targetNode = self.scene

        let texture = fabricateCircularTexture(radius: 6)
        emitter.particleTexture = texture

        self.trailEmitter = emitter
        addChild(emitter)
    }

    private func fabricateCircularTexture(radius: CGFloat) -> SKTexture {
        let diameter = radius * 2
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: diameter, height: diameter))
        let image = renderer.image { context in
            let rect = CGRect(origin: .zero, size: CGSize(width: diameter, height: diameter))
            context.cgContext.setFillColor(UIColor.white.cgColor)
            context.cgContext.fillEllipse(in: rect)
        }
        return SKTexture(image: image)
    }

    private func configurePhysicsEnvelope() {
        let physicsBody = SKPhysicsBody(circleOfRadius: orbRadius)
        physicsBody.isDynamic = true
        physicsBody.affectedByGravity = false
        physicsBody.linearDamping = 3.0
        physicsBody.categoryBitMask = CelestialOrchestrator.CollisionMask.orb
        physicsBody.contactTestBitMask = CelestialOrchestrator.CollisionMask.mote
        physicsBody.collisionBitMask = 0
        self.physicsBody = physicsBody
    }

    // MARK: - Ambient Animation

    private func initiateAmbientAnimation() {
        let pulseExpand = SKAction.scale(to: 1.15, duration: 1.2)
        let pulseContract = SKAction.scale(to: 0.9, duration: 1.2)
        pulseExpand.timingMode = .easeInEaseOut
        pulseContract.timingMode = .easeInEaseOut
        let pulseCycle = SKAction.sequence([pulseExpand, pulseContract])
        peripheralHalo.run(SKAction.repeatForever(pulseCycle))

        let rotateAction = SKAction.rotate(byAngle: .pi * 2, duration: 8.0)
        innerLuminance.run(SKAction.repeatForever(rotateAction))
    }

    // MARK: - Propulsion

    func propelToward(targetPosition: CGPoint) {
        let echelonSpec = CelestialOrchestrator.specForEchelon(echelon)
        var velocity = CelestialOrchestrator.OrbAttribute.baseVelocity + echelonSpec.velocityBonus
        if isVoltaicBoosted {
            velocity *= CelestialOrchestrator.TemporalConfig.voltaicSpeedMultiplier
        }

        let displacement = CGVector(
            dx: targetPosition.x - position.x,
            dy: targetPosition.y - position.y
        )
        let magnitude = sqrt(displacement.dx * displacement.dx + displacement.dy * displacement.dy)
        guard magnitude > 1.0 else { return }

        let normalizedVelocity = CGVector(
            dx: displacement.dx / magnitude * velocity,
            dy: displacement.dy / magnitude * velocity
        )
        self.physicsBody?.velocity = normalizedVelocity
    }

    func ceaseMovement() {
        self.physicsBody?.velocity = CGVector.zero
    }

    // MARK: - Spectrum Progression

    func currentExpectedHue() -> CelestialOrchestrator.SpectrumHue {
        return CelestialOrchestrator.SpectrumHue(rawValue: spectrumAdvancement)
            ?? .vermilion
    }

    func advanceSpectrum() {
        spectrumAdvancement += 1
        animateAbsorptionPulse()
    }

    func resetSpectrum() {
        spectrumAdvancement = 0
        consecutiveBursts = 0
        animateResetShudder()
    }

    func completeSpectrumCycle() -> Bool {
        return spectrumAdvancement >= CelestialOrchestrator.SpectrumHue.allCases.count
    }

    func fulfillSpectrumCycle() {
        spectrumAdvancement = 0
        consecutiveBursts += 1
        ascendEchelon()
    }

    // MARK: - Echelon Management

    func ascendEchelon() {
        echelon = min(echelon + 1, CelestialOrchestrator.echelonProgression.count)
        let newRadius = orbRadius * CelestialOrchestrator.BurstConfig.sizeGrowthFactor
        orbRadius = newRadius

        let scaleAction = SKAction.scale(to: newRadius / CelestialOrchestrator.OrbAttribute.baseRadius, duration: 0.3)
        scaleAction.timingMode = .easeOut
        coreGlobe.run(scaleAction)
        peripheralHalo.run(scaleAction)
        innerLuminance.run(scaleAction)

        recalibratePhysicsEnvelope()
    }

    private func recalibratePhysicsEnvelope() {
        let echelonSpec = CelestialOrchestrator.specForEchelon(echelon)
        let physicsBody = SKPhysicsBody(circleOfRadius: echelonSpec.absorptionRadius)
        physicsBody.isDynamic = true
        physicsBody.affectedByGravity = false
        physicsBody.linearDamping = 3.0
        physicsBody.categoryBitMask = CelestialOrchestrator.CollisionMask.orb
        physicsBody.contactTestBitMask = CelestialOrchestrator.CollisionMask.mote
        physicsBody.collisionBitMask = 0
        self.physicsBody = physicsBody
    }

    // MARK: - Voltaic Boost

    func engageVoltaicBoost() {
        isVoltaicBoosted = true
        voltaicTimer?.invalidate()

        let voltaicColor = UIColor(red: 0.3, green: 0.9, blue: 1.0, alpha: 1.0)
        let flashOn = SKAction.run { [weak self] in
            self?.coreGlobe.fillColor = voltaicColor
            self?.coreGlobe.glowWidth = 8.0
        }
        let flashOff = SKAction.run { [weak self] in
            guard let self = self else { return }
            self.coreGlobe.fillColor = self.vestmentSpec.orbTintPrimary
            self.coreGlobe.glowWidth = 4.0
        }
        let flashSequence = SKAction.sequence([
            flashOn, SKAction.wait(forDuration: 0.2),
            flashOff, SKAction.wait(forDuration: 0.2)
        ])
        coreGlobe.run(SKAction.repeatForever(flashSequence), withKey: "voltaicFlash")

        voltaicTimer = Timer.scheduledTimer(withTimeInterval: CelestialOrchestrator.TemporalConfig.voltaicBoostDuration, repeats: false) { [weak self] _ in
            self?.disengageVoltaicBoost()
        }
    }

    private func disengageVoltaicBoost() {
        isVoltaicBoosted = false
        coreGlobe.removeAction(forKey: "voltaicFlash")
        coreGlobe.fillColor = vestmentSpec.orbTintPrimary
    }

    // MARK: - Animations

    private func animateAbsorptionPulse() {
        let expandAction = SKAction.group([
            SKAction.scale(to: 1.2, duration: 0.1),
            SKAction.fadeAlpha(to: 0.7, duration: 0.1)
        ])
        let contractAction = SKAction.group([
            SKAction.scale(to: 1.0, duration: 0.15),
            SKAction.fadeAlpha(to: 0.3, duration: 0.15)
        ])
        peripheralHalo.run(SKAction.sequence([expandAction, contractAction]))
    }

    private func animateResetShudder() {
        let shakeRight = SKAction.moveBy(x: 5, y: 0, duration: 0.05)
        let shakeLeft = SKAction.moveBy(x: -10, y: 0, duration: 0.05)
        let center = SKAction.moveBy(x: 5, y: 0, duration: 0.05)
        let shake = SKAction.sequence([shakeRight, shakeLeft, center, shakeRight, shakeLeft, center])
        self.run(shake)

        let originalColor = vestmentSpec.orbTintPrimary
        let flashRed = SKAction.run { [weak self] in
            self?.coreGlobe.fillColor = CelestialOrchestrator.Palette.warningCrimson
        }
        let flashBack = SKAction.run { [weak self] in
            self?.coreGlobe.fillColor = originalColor
        }
        coreGlobe.run(SKAction.sequence([flashRed, SKAction.wait(forDuration: 0.15), flashBack]))
    }

    // MARK: - Prismatic Completion (for rainbow particle)

    func fulfillRemainingSpectrum() {
        spectrumAdvancement = CelestialOrchestrator.SpectrumHue.allCases.count
    }

    // MARK: - Accessors

    func fetchAbsorptionRadius() -> CGFloat {
        let echelonSpec = CelestialOrchestrator.specForEchelon(echelon)
        return echelonSpec.absorptionRadius
    }

    func fetchTallyMultiplier() -> CGFloat {
        let echelonSpec = CelestialOrchestrator.specForEchelon(echelon)
        return echelonSpec.tallyMultiplier
    }

    // MARK: - Update Trail Target

    func anchoreTrailToScene(_ scene: SKScene) {
        trailEmitter?.targetNode = scene
    }

    // MARK: - Cleanup

    func dismantleOrb() {
        voltaicTimer?.invalidate()
        voltaicTimer = nil
        removeAllActions()
        removeAllChildren()
        removeFromParent()
    }
}
