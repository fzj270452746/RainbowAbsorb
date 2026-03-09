import SpriteKit

// MARK: - ChromaticMote (Color Particle Entity)

final class ChromaticMote: SKNode {

    // MARK: - Properties

    let taxonomy: CelestialOrchestrator.MoteTaxonomy
    private let coreShape: SKShapeNode
    private let auraGlow: SKShapeNode
    private var isConsumed: Bool = false

    // MARK: - Initialization

    init(taxonomy: CelestialOrchestrator.MoteTaxonomy, canvasScale: CGFloat = 1.0) {
        self.taxonomy = taxonomy
        let baseRadius = CelestialOrchestrator.MoteSpawning.moteBaseRadius * canvasScale

        coreShape = SKShapeNode(circleOfRadius: baseRadius)
        auraGlow = SKShapeNode(circleOfRadius: baseRadius * 2.0)

        super.init()

        self.zPosition = CelestialOrchestrator.Stratum.mote.rawValue
        assembleMoteVisuals(radius: baseRadius)
        configurePhysicsEnvelope(radius: baseRadius)
        initiateAmbientDrift()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Visual Assembly

    private func assembleMoteVisuals(radius: CGFloat) {
        let pigment = resolvePigment()

        // Aura glow
        auraGlow.fillColor = pigment.withAlphaComponent(0.15)
        auraGlow.strokeColor = .clear
        auraGlow.zPosition = -1
        addChild(auraGlow)

        // Core shape
        coreShape.fillColor = pigment
        coreShape.strokeColor = pigment.withAlphaComponent(0.6)
        coreShape.lineWidth = 1.5
        coreShape.glowWidth = 3.0
        coreShape.zPosition = 0
        addChild(coreShape)

        // Inner highlight
        let highlightRadius = radius * 0.35
        let highlight = SKShapeNode(circleOfRadius: highlightRadius)
        highlight.fillColor = UIColor.white.withAlphaComponent(0.5)
        highlight.strokeColor = .clear
        highlight.position = CGPoint(x: -radius * 0.2, y: radius * 0.2)
        highlight.zPosition = 1
        addChild(highlight)

        // Special mote indicator
        switch taxonomy {
        case .prismatic:
            appendPrismaticIndicator(radius: radius)
        case .stellar:
            appendStellarIndicator(radius: radius)
        case .voltaic:
            appendVoltaicIndicator(radius: radius)
        case .chromatic:
            break
        }
    }

    private func appendPrismaticIndicator(radius: CGFloat) {
        let label = SKLabelNode(text: "🌈")
        label.fontSize = radius * 1.8
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.zPosition = 2
        addChild(label)

        let rainbowPulse = SKAction.sequence([
            SKAction.scale(to: 1.3, duration: 0.5),
            SKAction.scale(to: 0.9, duration: 0.5)
        ])
        coreShape.run(SKAction.repeatForever(rainbowPulse))
    }

    private func appendStellarIndicator(radius: CGFloat) {
        let label = SKLabelNode(text: "⭐")
        label.fontSize = radius * 1.5
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.zPosition = 2
        addChild(label)
    }

    private func appendVoltaicIndicator(radius: CGFloat) {
        let label = SKLabelNode(text: "⚡")
        label.fontSize = radius * 1.5
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.zPosition = 2
        addChild(label)
    }

    // MARK: - Pigment Resolution

    private func resolvePigment() -> UIColor {
        switch taxonomy {
        case .chromatic(let hue):
            return hue.pigment
        case .prismatic:
            return UIColor.white
        case .stellar:
            return CelestialOrchestrator.Palette.shimmeringGold
        case .voltaic:
            return CelestialOrchestrator.Palette.etherealGlow
        }
    }

    // MARK: - Physics

    private func configurePhysicsEnvelope(radius: CGFloat) {
        let physicsBody = SKPhysicsBody(circleOfRadius: radius)
        physicsBody.isDynamic = true
        physicsBody.affectedByGravity = false
        physicsBody.linearDamping = 2.0
        physicsBody.categoryBitMask = CelestialOrchestrator.CollisionMask.mote
        physicsBody.contactTestBitMask = CelestialOrchestrator.CollisionMask.orb
        physicsBody.collisionBitMask = 0
        self.physicsBody = physicsBody
    }

    // MARK: - Ambient Drift

    private func initiateAmbientDrift() {
        let driftAngle = CGFloat.random(in: 0...(CGFloat.pi * 2))
        let driftSpeed = CelestialOrchestrator.MoteSpawning.moteDriftSpeed
        let driftVector = CGVector(
            dx: cos(driftAngle) * driftSpeed,
            dy: sin(driftAngle) * driftSpeed
        )
        self.physicsBody?.velocity = driftVector

        // Gentle pulsation
        let pulseUp = SKAction.scale(to: 1.1, duration: CGFloat.random(in: 0.8...1.5))
        let pulseDown = SKAction.scale(to: 0.9, duration: CGFloat.random(in: 0.8...1.5))
        pulseUp.timingMode = .easeInEaseOut
        pulseDown.timingMode = .easeInEaseOut
        run(SKAction.repeatForever(SKAction.sequence([pulseUp, pulseDown])))

        // Aura fade in/out
        let fadeIn = SKAction.fadeAlpha(to: 0.2, duration: 1.0)
        let fadeOut = SKAction.fadeAlpha(to: 0.08, duration: 1.0)
        auraGlow.run(SKAction.repeatForever(SKAction.sequence([fadeIn, fadeOut])))
    }

    // MARK: - Absorption

    func consumeMote() -> Bool {
        guard !isConsumed else { return false }
        isConsumed = true
        animateConsumption()
        return true
    }

    private func animateConsumption() {
        let expandAndFade = SKAction.group([
            SKAction.scale(to: 1.8, duration: 0.2),
            SKAction.fadeOut(withDuration: 0.2)
        ])
        expandAndFade.timingMode = .easeOut
        run(SKAction.sequence([expandAndFade, SKAction.removeFromParent()]))
    }

    func wasConsumed() -> Bool {
        return isConsumed
    }

    // MARK: - Utility

    func extractSpectrumHue() -> CelestialOrchestrator.SpectrumHue? {
        switch taxonomy {
        case .chromatic(let hue): return hue
        default: return nil
        }
    }
}
