import SpriteKit

// MARK: - EpilogueArena (Game Over Scene)

final class EpilogueArena: SKScene {

    // MARK: - Properties

    private var finalTally: Int = 0
    private var essenceEarned: Int = 0
    private var isNewApex: Bool = false
    private var scaleFactor: CGFloat = 1.0

    // MARK: - Configuration

    func configureFinalResults(finalTally: Int, essenceEarned: Int, isNewApex: Bool) {
        self.finalTally = finalTally
        self.essenceEarned = essenceEarned
        self.isNewApex = isNewApex
    }

    // MARK: - Scene Lifecycle

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        scaleFactor = CelestialOrchestrator.ArenaProportion.scaleFactor(forCanvasSize: size)
        backgroundColor = CelestialOrchestrator.Palette.canvasBackground
        assembleEpilogueCanvas()
    }

    // MARK: - Canvas Assembly

    private func assembleEpilogueCanvas() {
        fabricateGradientBackdrop()
        fabricateAmbientParticles()
        fabricateResultsPanel()
        fabricateActionButtons()
    }

    private func fabricateGradientBackdrop() {
        let texture = SKTexture(size: self.size,
                                 gradientFrom: CelestialOrchestrator.Palette.gradientTopColor,
                                 to: CelestialOrchestrator.Palette.gradientBottomColor)
        let bgNode = SKSpriteNode(texture: texture, size: self.size)
        bgNode.position = CGPoint(x: size.width / 2, y: size.height / 2)
        bgNode.zPosition = CelestialOrchestrator.Stratum.background.rawValue
        addChild(bgNode)
    }

    private func fabricateAmbientParticles() {
        let drifter = AmbientDrifter()
        drifter.populateAmbience(inScene: self, canvasSize: size)
    }

    // MARK: - Results Panel

    private func fabricateResultsPanel() {
        let centerX = size.width / 2
        var currentY = size.height * 0.78

        // "Game Over" or "New Record!" title
        let titleLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.accentFont)
        if isNewApex {
            titleLabel.text = "New Record!"
            titleLabel.fontColor = CelestialOrchestrator.Palette.shimmeringGold
        } else {
            titleLabel.text = "Game Over"
            titleLabel.fontColor = CelestialOrchestrator.Palette.luminousWhite
        }
        titleLabel.fontSize = 36 * scaleFactor
        titleLabel.horizontalAlignmentMode = .center
        titleLabel.verticalAlignmentMode = .center
        titleLabel.position = CGPoint(x: centerX, y: currentY)
        titleLabel.zPosition = CelestialOrchestrator.Stratum.hud.rawValue
        addChild(titleLabel)

        // New record animation
        if isNewApex {
            let pulse = SKAction.sequence([
                SKAction.scale(to: 1.1, duration: 0.5),
                SKAction.scale(to: 1.0, duration: 0.5)
            ])
            titleLabel.run(SKAction.repeatForever(pulse))
        }

        currentY -= 60 * scaleFactor

        // Results card background
        let cardWidth: CGFloat = 280 * scaleFactor
        let cardHeight: CGFloat = 220 * scaleFactor
        let cardRect = CGRect(x: centerX - cardWidth / 2, y: currentY - cardHeight,
                               width: cardWidth, height: cardHeight)
        let card = SKShapeNode(rect: cardRect, cornerRadius: 20 * scaleFactor)
        card.fillColor = CelestialOrchestrator.Palette.obsidianOverlay
        card.strokeColor = UIColor.white.withAlphaComponent(0.1)
        card.lineWidth = 1.5
        card.glowWidth = 2.0
        card.zPosition = CelestialOrchestrator.Stratum.hud.rawValue - 1
        addChild(card)

        currentY -= 35 * scaleFactor

        // Final Score
        let scoreTitle = fabricateResultLabel(text: "Final Score", fontSize: 16, alpha: 0.6,
                                               position: CGPoint(x: centerX, y: currentY))
        addChild(scoreTitle)
        currentY -= 35 * scaleFactor

        let scoreValue = fabricateResultLabel(text: "\(finalTally)", fontSize: 42, alpha: 1.0,
                                               position: CGPoint(x: centerX, y: currentY))
        scoreValue.fontColor = CelestialOrchestrator.Palette.shimmeringGold
        addChild(scoreValue)
        currentY -= 40 * scaleFactor

        // Divider
        let divider = SKShapeNode(rect: CGRect(x: centerX - cardWidth * 0.35, y: currentY,
                                                width: cardWidth * 0.7, height: 1))
        divider.fillColor = UIColor.white.withAlphaComponent(0.1)
        divider.strokeColor = .clear
        divider.zPosition = CelestialOrchestrator.Stratum.hud.rawValue
        addChild(divider)
        currentY -= 30 * scaleFactor

        // Energy earned
        let energyTitle = fabricateResultLabel(text: "Energy Earned", fontSize: 14, alpha: 0.6,
                                                position: CGPoint(x: centerX, y: currentY))
        addChild(energyTitle)
        currentY -= 28 * scaleFactor

        let energyValue = fabricateResultLabel(text: "+\(essenceEarned) ⚡", fontSize: 24, alpha: 1.0,
                                                position: CGPoint(x: centerX, y: currentY))
        energyValue.fontColor = CelestialOrchestrator.Palette.etherealGlow
        addChild(energyValue)
        currentY -= 30 * scaleFactor

        // Best score
        let bestScore = VaultKeeper.nexus.apexTally
        let bestLabel = fabricateResultLabel(text: "Best Score: \(bestScore)", fontSize: 14, alpha: 0.5,
                                              position: CGPoint(x: centerX, y: currentY))
        addChild(bestLabel)

        // Animate results appearing
        let resultNodes: [SKNode] = [scoreTitle, scoreValue, divider, energyTitle, energyValue, bestLabel]
        for (i, node) in resultNodes.enumerated() {
            node.alpha = 0
            node.run(SKAction.sequence([
                SKAction.wait(forDuration: 0.3 + Double(i) * 0.12),
                SKAction.fadeIn(withDuration: 0.35)
            ]))
        }
    }

    private func fabricateResultLabel(text: String, fontSize: CGFloat, alpha: CGFloat, position: CGPoint) -> SKLabelNode {
        let label = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.primaryFont)
        label.text = text
        label.fontSize = fontSize * scaleFactor
        label.fontColor = CelestialOrchestrator.Palette.luminousWhite.withAlphaComponent(alpha)
        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center
        label.position = position
        label.zPosition = CelestialOrchestrator.Stratum.hud.rawValue
        return label
    }

    // MARK: - Action Buttons

    private func fabricateActionButtons() {
        let buttonWidth: CGFloat = 220 * scaleFactor
        let buttonHeight: CGFloat = 50 * scaleFactor
        let spacing: CGFloat = 18 * scaleFactor
        let startY = size.height * 0.18

        // Retry button
        let retryButton = fabricateButton(
            label: "Play Again",
            width: buttonWidth, height: buttonHeight,
            startColor: CelestialOrchestrator.Palette.buttonPrimaryStart,
            endColor: CelestialOrchestrator.Palette.buttonPrimaryEnd,
            name: "epilogue_retry"
        )
        retryButton.position = CGPoint(x: size.width / 2, y: startY)
        addChild(retryButton)

        // Home button
        let homeButton = fabricateButton(
            label: "Home",
            width: buttonWidth, height: buttonHeight,
            startColor: UIColor(red: 0.3, green: 0.3, blue: 0.5, alpha: 1.0),
            endColor: UIColor(red: 0.25, green: 0.25, blue: 0.45, alpha: 1.0),
            name: "epilogue_home"
        )
        homeButton.position = CGPoint(x: size.width / 2, y: startY - buttonHeight - spacing)
        addChild(homeButton)

        // Entrance animation
        for (i, button) in [retryButton, homeButton].enumerated() {
            button.alpha = 0
            button.setScale(0.8)
            button.run(SKAction.sequence([
                SKAction.wait(forDuration: 0.8 + Double(i) * 0.15),
                SKAction.group([
                    SKAction.fadeIn(withDuration: 0.4),
                    SKAction.scale(to: 1.0, duration: 0.4)
                ])
            ]))
        }
    }

    private func fabricateButton(label: String, width: CGFloat, height: CGFloat,
                                  startColor: UIColor, endColor: UIColor, name: String) -> SKNode {
        let container = SKNode()
        container.name = name

        let rect = CGRect(x: -width / 2, y: -height / 2, width: width, height: height)
        let bg = SKShapeNode(rect: rect, cornerRadius: height / 2)
        bg.fillColor = startColor
        bg.strokeColor = endColor.withAlphaComponent(0.5)
        bg.lineWidth = 1.5
        bg.glowWidth = 3.0
        bg.name = name
        container.addChild(bg)

        let shadow = SKShapeNode(rect: CGRect(x: -width / 2 + 2, y: -height / 2 - 3,
                                               width: width - 4, height: height),
                                  cornerRadius: height / 2)
        shadow.fillColor = UIColor.black.withAlphaComponent(0.3)
        shadow.strokeColor = .clear
        shadow.zPosition = -1
        container.addChild(shadow)

        let textLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.primaryFont)
        textLabel.text = label
        textLabel.fontSize = 20 * scaleFactor
        textLabel.fontColor = CelestialOrchestrator.Palette.luminousWhite
        textLabel.horizontalAlignmentMode = .center
        textLabel.verticalAlignmentMode = .center
        textLabel.position = CGPoint(x: 0, y: -1)
        textLabel.name = name
        container.addChild(textLabel)

        container.zPosition = CelestialOrchestrator.Stratum.hud.rawValue
        return container
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let touchedNodes = nodes(at: location)

        for node in touchedNodes {
            guard let name = node.name else { continue }
            animateButtonPress(named: name)

            switch name {
            case "epilogue_retry":
                let gameScene = PrismArena(size: self.size)
                gameScene.scaleMode = .aspectFill
                let transition = SKTransition.fade(withDuration: 0.6)
                view?.presentScene(gameScene, transition: transition)

            case "epilogue_home":
                let menuScene = HarbingerArena(size: self.size)
                menuScene.scaleMode = .aspectFill
                let transition = SKTransition.fade(withDuration: 0.6)
                view?.presentScene(menuScene, transition: transition)

            default:
                break
            }
        }
    }

    private func animateButtonPress(named name: String) {
        enumerateChildNodes(withName: name) { node, _ in
            let scaleDown = SKAction.scale(to: 0.93, duration: 0.08)
            let scaleUp = SKAction.scale(to: 1.0, duration: 0.1)
            node.run(SKAction.sequence([scaleDown, scaleUp]))
        }
    }
}
