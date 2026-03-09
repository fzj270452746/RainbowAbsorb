import SpriteKit

// MARK: - PrismBurstEffect (Rainbow Burst Visual Effect)

final class PrismBurstEffect: SKNode {

    // MARK: - Fabrication

    static func manifestBurst(atPosition origin: CGPoint, inScene scene: SKScene) {
        let burstNode = PrismBurstEffect()
        burstNode.position = origin
        burstNode.zPosition = CelestialOrchestrator.Stratum.effect.rawValue
        scene.addChild(burstNode)
        burstNode.executeDetonation()
    }

    private func executeDetonation() {
        emitShockwaveRing()
        emitRadialParticles()
        emitRainbowFlash()
        scheduleAutoRemoval()
    }

    // MARK: - Shockwave Ring

    private func emitShockwaveRing() {
        let ring = SKShapeNode(circleOfRadius: 10)
        ring.strokeColor = UIColor.white
        ring.lineWidth = 3.0
        ring.fillColor = .clear
        ring.glowWidth = 5.0
        ring.alpha = 0.9
        addChild(ring)

        let expandAction = SKAction.scale(to: CelestialOrchestrator.BurstConfig.clearanceRadius / 10.0, duration: 0.6)
        let fadeAction = SKAction.fadeOut(withDuration: 0.6)
        expandAction.timingMode = .easeOut
        ring.run(SKAction.group([expandAction, fadeAction])) {
            ring.removeFromParent()
        }

        // Secondary colored ring
        let colorRing = SKShapeNode(circleOfRadius: 10)
        colorRing.strokeColor = CelestialOrchestrator.Palette.shimmeringGold
        colorRing.lineWidth = 2.0
        colorRing.fillColor = .clear
        colorRing.glowWidth = 8.0
        colorRing.alpha = 0.7
        addChild(colorRing)

        let delayAction = SKAction.wait(forDuration: 0.1)
        let expandAction2 = SKAction.scale(to: CelestialOrchestrator.BurstConfig.clearanceRadius / 12.0, duration: 0.7)
        let fadeAction2 = SKAction.fadeOut(withDuration: 0.7)
        expandAction2.timingMode = .easeOut
        colorRing.run(SKAction.sequence([delayAction, SKAction.group([expandAction2, fadeAction2])])) {
            colorRing.removeFromParent()
        }
    }

    // MARK: - Radial Particles

    private func emitRadialParticles() {
        let spectrumHues = CelestialOrchestrator.SpectrumHue.allCases
        let totalParticles = 36

        for i in 0..<totalParticles {
            let angle = CGFloat(i) * (.pi * 2.0 / CGFloat(totalParticles))
            let hue = spectrumHues[i % spectrumHues.count]

            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 3...6))
            particle.fillColor = hue.pigment
            particle.strokeColor = .clear
            particle.glowWidth = 3.0
            particle.alpha = 0.9
            addChild(particle)

            let distance = CGFloat.random(in: 80...200)
            let duration = Double.random(in: 0.4...0.8)

            let moveAction = SKAction.move(
                to: CGPoint(x: cos(angle) * distance, y: sin(angle) * distance),
                duration: duration
            )
            moveAction.timingMode = .easeOut

            let fadeAction = SKAction.fadeOut(withDuration: duration)
            let scaleAction = SKAction.scale(to: 0.3, duration: duration)

            particle.run(SKAction.group([moveAction, fadeAction, scaleAction])) {
                particle.removeFromParent()
            }
        }
    }

    // MARK: - Rainbow Flash

    private func emitRainbowFlash() {
        let flashNode = SKShapeNode(circleOfRadius: 30)
        flashNode.fillColor = UIColor.white
        flashNode.strokeColor = .clear
        flashNode.alpha = 0.8
        flashNode.blendMode = .add
        addChild(flashNode)

        let expandAction = SKAction.scale(to: 5.0, duration: 0.3)
        let fadeAction = SKAction.fadeOut(withDuration: 0.3)
        expandAction.timingMode = .easeOut

        flashNode.run(SKAction.group([expandAction, fadeAction])) {
            flashNode.removeFromParent()
        }
    }

    // MARK: - Cleanup

    private func scheduleAutoRemoval() {
        let waitAction = SKAction.wait(forDuration: 1.5)
        run(SKAction.sequence([waitAction, SKAction.removeFromParent()]))
    }
}

// MARK: - AmbientDrifter (Background Particle Effect)

final class AmbientDrifter: SKNode {

    private var canvasSize: CGSize = .zero

    func populateAmbience(inScene scene: SKScene, canvasSize: CGSize) {
        self.canvasSize = canvasSize
        self.zPosition = CelestialOrchestrator.Stratum.ambientParticle.rawValue
        scene.addChild(self)

        for _ in 0..<25 {
            spawnDrifterParticle(randomizePosition: true)
        }

        let spawnAction = SKAction.run { [weak self] in
            self?.spawnDrifterParticle(randomizePosition: false)
        }
        let waitAction = SKAction.wait(forDuration: 1.5)
        run(SKAction.repeatForever(SKAction.sequence([waitAction, spawnAction])))
    }

    private func spawnDrifterParticle(randomizePosition: Bool) {
        let radius = CGFloat.random(in: 1.0...3.0)
        let particle = SKShapeNode(circleOfRadius: radius)
        let alpha = CGFloat.random(in: 0.05...0.2)
        particle.fillColor = UIColor.white.withAlphaComponent(alpha)
        particle.strokeColor = .clear
        particle.glowWidth = 1.0

        if randomizePosition {
            particle.position = CGPoint(
                x: CGFloat.random(in: 0...canvasSize.width),
                y: CGFloat.random(in: 0...canvasSize.height)
            )
        } else {
            particle.position = CGPoint(
                x: CGFloat.random(in: 0...canvasSize.width),
                y: -10
            )
        }

        addChild(particle)

        let duration = Double.random(in: 8...15)
        let targetY = canvasSize.height + 20
        let driftX = CGFloat.random(in: -30...30)

        let moveAction = SKAction.move(
            to: CGPoint(x: particle.position.x + driftX, y: targetY),
            duration: duration
        )
        let fadeAction = SKAction.sequence([
            SKAction.fadeAlpha(to: alpha * 1.5, duration: duration * 0.3),
            SKAction.fadeAlpha(to: 0, duration: duration * 0.7)
        ])

        particle.run(SKAction.group([moveAction, fadeAction])) {
            particle.removeFromParent()
        }
    }
}

// MARK: - FloatingScoreIndicator (Score Popup)

final class FloatingTallyIndicator: SKNode {

    static func manifest(text: String, pigment: UIColor, atPosition position: CGPoint, inScene scene: SKScene) {
        let label = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.primaryFont)
        label.text = text
        label.fontSize = 18
        label.fontColor = pigment
        label.position = position
        label.zPosition = CelestialOrchestrator.Stratum.effect.rawValue

        scene.addChild(label)

        let moveUp = SKAction.moveBy(x: 0, y: 50, duration: 0.8)
        let fadeOut = SKAction.fadeOut(withDuration: 0.8)
        let scaleUp = SKAction.scale(to: 1.3, duration: 0.3)
        let scaleDown = SKAction.scale(to: 0.8, duration: 0.5)
        moveUp.timingMode = .easeOut

        label.run(SKAction.group([
            moveUp,
            fadeOut,
            SKAction.sequence([scaleUp, scaleDown])
        ])) {
            label.removeFromParent()
        }
    }
}
