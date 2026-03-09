import SpriteKit

// MARK: - HarbingerArena (Main Menu Scene)

final class HarbingerArena: SKScene {

    // MARK: - Properties

    private var scaleFactor: CGFloat = 1.0
    private var ambientDrifter: AmbientDrifter?

    // MARK: - Scene Lifecycle

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        scaleFactor = CelestialOrchestrator.ArenaProportion.scaleFactor(forCanvasSize: size)
        backgroundColor = CelestialOrchestrator.Palette.canvasBackground
        assembleMenuCanvas()
    }

    // MARK: - Canvas Assembly

    private func assembleMenuCanvas() {
        fabricateGradientBackdrop()
        fabricateAmbientParticles()
        fabricateGameTitle()
        fabricateMenuButtons()
        fabricateBestScoreDisplay()
        fabricateEnergyDisplay()
        fabricateDecorativeOrb()
        fabricateHowToPlayButton()
    }

    // MARK: - Background

    private func fabricateGradientBackdrop() {
        let bgSize = self.size
        let texture = SKTexture(size: bgSize, gradientFrom: CelestialOrchestrator.Palette.gradientTopColor,
                                 to: CelestialOrchestrator.Palette.gradientBottomColor)
        let bgNode = SKSpriteNode(texture: texture, size: bgSize)
        bgNode.position = CGPoint(x: bgSize.width / 2, y: bgSize.height / 2)
        bgNode.zPosition = CelestialOrchestrator.Stratum.background.rawValue
        addChild(bgNode)
    }

    private func fabricateAmbientParticles() {
        let drifter = AmbientDrifter()
        drifter.populateAmbience(inScene: self, canvasSize: size)
        ambientDrifter = drifter
    }

    // MARK: - Title

    private func fabricateGameTitle() {
        let titleY = size.height * 0.78

        // Main title
        let titleLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.accentFont)
        titleLabel.text = "Rainbow"
        titleLabel.fontSize = 42 * scaleFactor
        titleLabel.fontColor = CelestialOrchestrator.Palette.luminousWhite
        titleLabel.horizontalAlignmentMode = .center
        titleLabel.verticalAlignmentMode = .center
        titleLabel.position = CGPoint(x: size.width / 2, y: titleY)
        titleLabel.zPosition = CelestialOrchestrator.Stratum.hud.rawValue
        addChild(titleLabel)

        // Subtitle
        let subtitleLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.primaryFont)
        subtitleLabel.text = "Absorb"
        subtitleLabel.fontSize = 36 * scaleFactor
        subtitleLabel.fontColor = CelestialOrchestrator.Palette.shimmeringGold
        subtitleLabel.horizontalAlignmentMode = .center
        subtitleLabel.verticalAlignmentMode = .center
        subtitleLabel.position = CGPoint(x: size.width / 2, y: titleY - 45 * scaleFactor)
        subtitleLabel.zPosition = CelestialOrchestrator.Stratum.hud.rawValue
        addChild(subtitleLabel)

        // Rainbow underline
        let rainbowHues = CelestialOrchestrator.SpectrumHue.allCases
        let lineWidth: CGFloat = 200 * scaleFactor
        let segmentWidth = lineWidth / CGFloat(rainbowHues.count)
        let startX = size.width / 2 - lineWidth / 2

        for (i, hue) in rainbowHues.enumerated() {
            let segment = SKShapeNode(rect: CGRect(
                x: startX + CGFloat(i) * segmentWidth,
                y: titleY - 70 * scaleFactor,
                width: segmentWidth,
                height: 3 * scaleFactor
            ))
            segment.fillColor = hue.pigment
            segment.strokeColor = .clear
            segment.glowWidth = 3.0
            segment.zPosition = CelestialOrchestrator.Stratum.hud.rawValue
            addChild(segment)
        }

        // Animate title
        let floatUp = SKAction.moveBy(x: 0, y: 8, duration: 2.0)
        let floatDown = SKAction.moveBy(x: 0, y: -8, duration: 2.0)
        floatUp.timingMode = .easeInEaseOut
        floatDown.timingMode = .easeInEaseOut
        let floatCycle = SKAction.sequence([floatUp, floatDown])
        titleLabel.run(SKAction.repeatForever(floatCycle))
        subtitleLabel.run(SKAction.repeatForever(SKAction.sequence([
            SKAction.wait(forDuration: 0.3),
            floatUp, floatDown
        ])))
    }

    // MARK: - Decorative Orb

    private func fabricateDecorativeOrb() {
        let orbY = size.height * 0.55
        let orbRadius: CGFloat = 45 * scaleFactor

        // Outer glow
        let outerGlow = SKShapeNode(circleOfRadius: orbRadius * 2.5)
        outerGlow.fillColor = CelestialOrchestrator.Palette.etherealGlow.withAlphaComponent(0.08)
        outerGlow.strokeColor = .clear
        outerGlow.position = CGPoint(x: size.width / 2, y: orbY)
        outerGlow.zPosition = CelestialOrchestrator.Stratum.mote.rawValue
        addChild(outerGlow)

        // Main orb
        let orb = SKShapeNode(circleOfRadius: orbRadius)
        orb.fillColor = CelestialOrchestrator.Palette.luminousWhite
        orb.strokeColor = CelestialOrchestrator.Palette.etherealGlow
        orb.lineWidth = 2.0
        orb.glowWidth = 8.0
        orb.position = CGPoint(x: size.width / 2, y: orbY)
        orb.zPosition = CelestialOrchestrator.Stratum.mote.rawValue + 1
        addChild(orb)

        // Inner highlight
        let highlight = SKShapeNode(circleOfRadius: orbRadius * 0.35)
        highlight.fillColor = UIColor.white.withAlphaComponent(0.5)
        highlight.strokeColor = .clear
        highlight.position = CGPoint(x: size.width / 2 - orbRadius * 0.2,
                                      y: orbY + orbRadius * 0.25)
        highlight.zPosition = CelestialOrchestrator.Stratum.mote.rawValue + 2
        addChild(highlight)

        // Orbiting color dots
        let spectrumHues = CelestialOrchestrator.SpectrumHue.allCases
        for (i, hue) in spectrumHues.enumerated() {
            let dotRadius: CGFloat = 6 * scaleFactor
            let dot = SKShapeNode(circleOfRadius: dotRadius)
            dot.fillColor = hue.pigment
            dot.strokeColor = .clear
            dot.glowWidth = 3.0
            dot.zPosition = CelestialOrchestrator.Stratum.mote.rawValue + 3

            let angle = CGFloat(i) * (.pi * 2.0 / CGFloat(spectrumHues.count))
            let orbitRadius = orbRadius * 2.0
            dot.position = CGPoint(
                x: size.width / 2 + cos(angle) * orbitRadius,
                y: orbY + sin(angle) * orbitRadius
            )
            addChild(dot)

            // Orbit animation
            let path = UIBezierPath(arcCenter: CGPoint(x: size.width / 2, y: orbY),
                                     radius: orbitRadius,
                                     startAngle: angle,
                                     endAngle: angle + .pi * 2,
                                     clockwise: true)
            let followPath = SKAction.follow(path.cgPath, asOffset: false, orientToPath: false, duration: 6.0)
            dot.run(SKAction.repeatForever(followPath))
        }

        // Pulse orb
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.08, duration: 1.5),
            SKAction.scale(to: 0.95, duration: 1.5)
        ])
        pulse.timingMode = .easeInEaseOut
        orb.run(SKAction.repeatForever(pulse))

        let glowPulse = SKAction.sequence([
            SKAction.scale(to: 1.15, duration: 2.0),
            SKAction.scale(to: 0.9, duration: 2.0)
        ])
        outerGlow.run(SKAction.repeatForever(glowPulse))
    }

    // MARK: - Menu Buttons

    private func fabricateMenuButtons() {
        let buttonWidth: CGFloat = 220 * scaleFactor
        let buttonHeight: CGFloat = 50 * scaleFactor
        let buttonSpacing: CGFloat = 18 * scaleFactor
        let startY = size.height * 0.32

        // Start Game button
        let startButton = fabricateGradientButton(
            label: "Start Game",
            width: buttonWidth, height: buttonHeight,
            startColor: CelestialOrchestrator.Palette.buttonPrimaryStart,
            endColor: CelestialOrchestrator.Palette.buttonPrimaryEnd,
            name: "harbinger_start"
        )
        startButton.position = CGPoint(x: size.width / 2, y: startY)
        addChild(startButton)

        // Skins button
        let skinsButton = fabricateGradientButton(
            label: "Skins",
            width: buttonWidth, height: buttonHeight,
            startColor: CelestialOrchestrator.Palette.buttonSecondaryStart,
            endColor: CelestialOrchestrator.Palette.buttonSecondaryEnd,
            name: "harbinger_skins"
        )
        skinsButton.position = CGPoint(x: size.width / 2, y: startY - (buttonHeight + buttonSpacing))
        addChild(skinsButton)

        // Settings button
        let settingsButton = fabricateGradientButton(
            label: "Settings",
            width: buttonWidth, height: buttonHeight,
            startColor: UIColor(red: 0.3, green: 0.3, blue: 0.5, alpha: 1.0),
            endColor: UIColor(red: 0.25, green: 0.25, blue: 0.45, alpha: 1.0),
            name: "harbinger_settings"
        )
        settingsButton.position = CGPoint(x: size.width / 2, y: startY - 2 * (buttonHeight + buttonSpacing))
        addChild(settingsButton)

        // Entrance animation
        let buttons = [startButton, skinsButton, settingsButton]
        for (i, button) in buttons.enumerated() {
            button.alpha = 0
            button.setScale(0.8)
            let delay = Double(i) * 0.15 + 0.3
            button.run(SKAction.sequence([
                SKAction.wait(forDuration: delay),
                SKAction.group([
                    SKAction.fadeIn(withDuration: 0.4),
                    SKAction.scale(to: 1.0, duration: 0.4)
                ])
            ]))
        }
    }

    private func fabricateGradientButton(label: String, width: CGFloat, height: CGFloat,
                                          startColor: UIColor, endColor: UIColor, name: String) -> SKNode {
        let container = SKNode()
        container.name = name

        // Button shape
        let rect = CGRect(x: -width / 2, y: -height / 2, width: width, height: height)
        let bg = SKShapeNode(rect: rect, cornerRadius: height / 2)
        bg.fillColor = startColor
        bg.strokeColor = endColor.withAlphaComponent(0.5)
        bg.lineWidth = 1.5
        bg.glowWidth = 3.0
        container.addChild(bg)

        // Shadow
        let shadowRect = CGRect(x: -width / 2 + 2, y: -height / 2 - 3, width: width - 4, height: height)
        let shadow = SKShapeNode(rect: shadowRect, cornerRadius: height / 2)
        shadow.fillColor = UIColor.black.withAlphaComponent(0.3)
        shadow.strokeColor = .clear
        shadow.zPosition = -1
        container.addChild(shadow)

        // Label
        let textLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.primaryFont)
        textLabel.text = label
        textLabel.fontSize = 20 * scaleFactor
        textLabel.fontColor = CelestialOrchestrator.Palette.luminousWhite
        textLabel.horizontalAlignmentMode = .center
        textLabel.verticalAlignmentMode = .center
        textLabel.position = CGPoint(x: 0, y: -1)
        container.addChild(textLabel)

        container.zPosition = CelestialOrchestrator.Stratum.hud.rawValue
        return container
    }

    // MARK: - Best Score & Energy

    private func fabricateBestScoreDisplay() {
        let bestScore = VaultKeeper.nexus.apexTally

        let bestLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.secondaryFont)
        bestLabel.text = "Best Score: \(bestScore)"
        bestLabel.fontSize = 14 * scaleFactor
        bestLabel.fontColor = CelestialOrchestrator.Palette.shimmeringGold.withAlphaComponent(0.8)
        bestLabel.horizontalAlignmentMode = .center
        bestLabel.verticalAlignmentMode = .center
        bestLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.10)
        bestLabel.zPosition = CelestialOrchestrator.Stratum.hud.rawValue
        addChild(bestLabel)
    }

    private func fabricateEnergyDisplay() {
        let energy = VaultKeeper.nexus.accumulatedEssence

        let energyLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.secondaryFont)
        energyLabel.text = "⚡ Energy: \(energy)"
        energyLabel.fontSize = 14 * scaleFactor
        energyLabel.fontColor = CelestialOrchestrator.Palette.etherealGlow.withAlphaComponent(0.8)
        energyLabel.horizontalAlignmentMode = .center
        energyLabel.verticalAlignmentMode = .center
        energyLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.065)
        energyLabel.zPosition = CelestialOrchestrator.Stratum.hud.rawValue
        addChild(energyLabel)
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let touchedNodes = nodes(at: location)

        for node in touchedNodes {
            guard let nodeName = node.name else { continue }
            animateButtonPress(named: nodeName)

            switch nodeName {
            case "harbinger_start":
                transitionToPrismArena()
            case "harbinger_skins":
                transitionToVestmentGallery()
            case "harbinger_settings":
                presentSettingsDialog()
            case "harbinger_howtoplay":
                presentHowToPlayDialog()
            default:
                break
            }
        }
    }

    // MARK: - Button Animation

    private func animateButtonPress(named name: String) {
        enumerateChildNodes(withName: name) { node, _ in
            let scaleDown = SKAction.scale(to: 0.93, duration: 0.08)
            let scaleUp = SKAction.scale(to: 1.0, duration: 0.1)
            scaleDown.timingMode = .easeOut
            scaleUp.timingMode = .easeOut
            node.run(SKAction.sequence([scaleDown, scaleUp]))
        }
    }

    // MARK: - Transitions

    private func transitionToPrismArena() {
        let gameScene = PrismArena(size: self.size)
        gameScene.scaleMode = .aspectFill
        let transition = SKTransition.fade(withDuration: 0.6)
        view?.presentScene(gameScene, transition: transition)
    }

    private func transitionToVestmentGallery() {
        let galleryScene = VestmentGallery(size: self.size)
        galleryScene.scaleMode = .aspectFill
        let transition = SKTransition.push(with: .left, duration: 0.4)
        view?.presentScene(galleryScene, transition: transition)
    }

    private func fabricateHowToPlayButton() {
        let margin: CGFloat = 20 * scaleFactor
        let buttonSize: CGFloat = 36 * scaleFactor

        let container = SKNode()
        container.name = "harbinger_howtoplay"
        container.position = CGPoint(x: size.width - margin - buttonSize / 2,
                                     y: size.height - 50 * scaleFactor)
        container.zPosition = CelestialOrchestrator.Stratum.hud.rawValue

        let bg = SKShapeNode(circleOfRadius: buttonSize / 2)
        bg.fillColor = UIColor.white.withAlphaComponent(0.12)
        bg.strokeColor = UIColor.white.withAlphaComponent(0.3)
        bg.lineWidth = 1.5
        container.addChild(bg)

        let label = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.accentFont)
        label.text = "?"
        label.fontSize = 22 * scaleFactor
        label.fontColor = CelestialOrchestrator.Palette.luminousWhite
        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center
        label.position = CGPoint(x: 0, y: -1)
        container.addChild(label)

        container.alpha = 0
        addChild(container)
        container.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.8),
            SKAction.fadeIn(withDuration: 0.4)
        ]))
    }

    private func presentHowToPlayDialog() {
        let dialog = EphemeralDialog(canvasSize: size)
        dialog.presentGuide(
            headline: "How to Play",
            lines: [
                "Drag to move your orb around.",
                "Absorb colored motes in rainbow order:",
                "  Red > Orange > Yellow > Green > ...",
                "Complete the full spectrum for a",
                "  Rainbow Burst with bonus points!",
                "",
                "Special Motes:",
                "  Rainbow - Completes the spectrum",
                "  Star - Bonus score points",
                "  Lightning - Temporary speed boost",
                "",
                "Wrong color resets your progress.",
                "Score as high as you can in 60s!"
            ],
            onDismiss: { }
        )
        addChild(dialog)
    }

    private func presentSettingsDialog() {
        let dialog = EphemeralDialog(canvasSize: size)

        let soundStatus = VaultKeeper.nexus.acousticEnabled ? "ON" : "OFF"
        dialog.presentConfirmation(
            headline: "Settings",
            subtitle: "Sound: \(soundStatus)\nTap Confirm to toggle sound",
            confirmLabel: "Toggle",
            cancelLabel: "Close",
            onConfirm: { [weak self] in
                VaultKeeper.nexus.acousticEnabled.toggle()
                self?.presentSettingsDialog()
            },
            onCancel: { }
        )
        addChild(dialog)
    }
}

// MARK: - SKTexture Gradient Extension

extension SKTexture {
    convenience init(size: CGSize, gradientFrom startColor: UIColor, to endColor: UIColor) {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            let colors = [startColor.cgColor, endColor.cgColor] as CFArray
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            guard let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 1.0]) else { return }
            context.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: size.width / 2, y: 0),
                end: CGPoint(x: size.width / 2, y: size.height),
                options: []
            )
        }
        self.init(image: image)
    }
}
