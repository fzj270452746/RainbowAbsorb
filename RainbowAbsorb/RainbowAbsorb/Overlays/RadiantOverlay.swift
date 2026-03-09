import SpriteKit

// MARK: - RadiantOverlay (Game HUD)

final class RadiantOverlay: SKNode {

    // MARK: - Components

    private let tallyLabel: SKLabelNode
    private let chronoLabel: SKLabelNode
    private let echelonLabel: SKLabelNode
    private var spectrumIndicators: [SKShapeNode] = []
    private var spectrumGlyphs: [SKLabelNode] = []
    private let essenceLabel: SKLabelNode

    private(set) var canvasSize: CGSize
    private let scaleFactor: CGFloat

    /// The Y coordinate of the bottom edge of the HUD panel (motes should stay below this)
    private(set) var hudFloorY: CGFloat = 0

    // MARK: - Initialization

    init(canvasSize: CGSize) {
        self.canvasSize = canvasSize
        self.scaleFactor = CelestialOrchestrator.ArenaProportion.scaleFactor(forCanvasSize: canvasSize)

        tallyLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.primaryFont)
        chronoLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.monoFont)
        echelonLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.secondaryFont)
        essenceLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.secondaryFont)

        super.init()

        self.zPosition = CelestialOrchestrator.Stratum.hud.rawValue
        assembleOverlayElements()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Assembly

    private func assembleOverlayElements() {
        let safeTopInset: CGFloat = 50 * scaleFactor
        let horizontalMargin: CGFloat = 20 * scaleFactor

        // Calculate HUD bottom edge (spectrum indicators are the lowest element)
        let indicatorBottomY = canvasSize.height - safeTopInset - 76 * scaleFactor - 11 * scaleFactor
        hudFloorY = indicatorBottomY - 10 * scaleFactor

        // Background panel at top — extends to cover all HUD elements
        let panelBottomY = hudFloorY
        let panel = SKShapeNode(rect: CGRect(x: 0, y: panelBottomY,
                                              width: canvasSize.width,
                                              height: canvasSize.height - panelBottomY),
                                 cornerRadius: 0)
        panel.fillColor = UIColor.black.withAlphaComponent(0.4)
        panel.strokeColor = .clear
        panel.zPosition = -1
        addChild(panel)

        // Bottom divider line for HUD
        let divider = SKShapeNode(rect: CGRect(x: 0, y: panelBottomY, width: canvasSize.width, height: 1))
        divider.fillColor = UIColor.white.withAlphaComponent(0.08)
        divider.strokeColor = .clear
        divider.zPosition = 0
        addChild(divider)

        // Score label - top left
        tallyLabel.text = "Score: 0"
        tallyLabel.fontSize = 20 * scaleFactor
        tallyLabel.fontColor = CelestialOrchestrator.Palette.luminousWhite
        tallyLabel.horizontalAlignmentMode = .left
        tallyLabel.verticalAlignmentMode = .top
        tallyLabel.position = CGPoint(x: horizontalMargin, y: canvasSize.height - safeTopInset - 5)
        addChild(tallyLabel)

        // Time label - top right
        chronoLabel.text = "60"
        chronoLabel.fontSize = 22 * scaleFactor
        chronoLabel.fontColor = CelestialOrchestrator.Palette.shimmeringGold
        chronoLabel.horizontalAlignmentMode = .right
        chronoLabel.verticalAlignmentMode = .top
        chronoLabel.position = CGPoint(x: canvasSize.width - horizontalMargin, y: canvasSize.height - safeTopInset - 5)
        addChild(chronoLabel)

        // Time icon
        let clockIcon = SKLabelNode(text: "⏱")
        clockIcon.fontSize = 18 * scaleFactor
        clockIcon.horizontalAlignmentMode = .right
        clockIcon.verticalAlignmentMode = .top
        clockIcon.position = CGPoint(x: canvasSize.width - horizontalMargin - 35 * scaleFactor, y: canvasSize.height - safeTopInset - 3)
        addChild(clockIcon)

        // Level label
        echelonLabel.text = "Lv.1"
        echelonLabel.fontSize = 16 * scaleFactor
        echelonLabel.fontColor = CelestialOrchestrator.Palette.etherealGlow
        echelonLabel.horizontalAlignmentMode = .left
        echelonLabel.verticalAlignmentMode = .top
        echelonLabel.position = CGPoint(x: horizontalMargin, y: canvasSize.height - safeTopInset - 30 * scaleFactor)
        addChild(echelonLabel)

        // Energy label
        essenceLabel.text = "Energy: 0"
        essenceLabel.fontSize = 14 * scaleFactor
        essenceLabel.fontColor = CelestialOrchestrator.Palette.shimmeringGold
        essenceLabel.horizontalAlignmentMode = .right
        essenceLabel.verticalAlignmentMode = .top
        essenceLabel.position = CGPoint(x: canvasSize.width - horizontalMargin, y: canvasSize.height - safeTopInset - 30 * scaleFactor)
        addChild(essenceLabel)

        // Pause button - centered between score and time
        fabricateSuspendButton()

        // Spectrum progress indicators
        fabricateSpectrumIndicators()
    }

    // MARK: - Pause Button

    private func fabricateSuspendButton() {
        let safeTopInset: CGFloat = 50 * scaleFactor
        let buttonSize: CGFloat = 32 * scaleFactor

        let suspendContainer = SKNode()
        suspendContainer.name = "hud_suspend_trigger"
        suspendContainer.position = CGPoint(x: canvasSize.width / 2, y: canvasSize.height - safeTopInset - 14 * scaleFactor)
        suspendContainer.zPosition = 5

        let bg = SKShapeNode(circleOfRadius: buttonSize / 2)
        bg.fillColor = UIColor.white.withAlphaComponent(0.1)
        bg.strokeColor = UIColor.white.withAlphaComponent(0.25)
        bg.lineWidth = 1.5
        suspendContainer.addChild(bg)

        // Pause icon (two bars)
        let barWidth: CGFloat = 3.5 * scaleFactor
        let barHeight: CGFloat = 12 * scaleFactor
        let barSpacing: CGFloat = 4 * scaleFactor

        let leftBar = SKShapeNode(rect: CGRect(x: -barSpacing / 2 - barWidth, y: -barHeight / 2,
                                                width: barWidth, height: barHeight),
                                   cornerRadius: 1.5)
        leftBar.fillColor = CelestialOrchestrator.Palette.luminousWhite
        leftBar.strokeColor = .clear
        suspendContainer.addChild(leftBar)

        let rightBar = SKShapeNode(rect: CGRect(x: barSpacing / 2, y: -barHeight / 2,
                                                 width: barWidth, height: barHeight),
                                    cornerRadius: 1.5)
        rightBar.fillColor = CelestialOrchestrator.Palette.luminousWhite
        rightBar.strokeColor = .clear
        suspendContainer.addChild(rightBar)

        addChild(suspendContainer)
    }

    private func fabricateSpectrumIndicators() {
        let safeTopInset: CGFloat = 50 * scaleFactor
        let totalHues = CelestialOrchestrator.SpectrumHue.allCases.count
        let indicatorSize: CGFloat = 22 * scaleFactor
        let spacing: CGFloat = 8 * scaleFactor
        let totalWidth = CGFloat(totalHues) * indicatorSize + CGFloat(totalHues - 1) * spacing
        let startX = (canvasSize.width - totalWidth) / 2.0

        // "Progress:" label
        let progressLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.secondaryFont)
        progressLabel.text = "Progress"
        progressLabel.fontSize = 12 * scaleFactor
        progressLabel.fontColor = CelestialOrchestrator.Palette.luminousWhite.withAlphaComponent(0.6)
        progressLabel.horizontalAlignmentMode = .center
        progressLabel.verticalAlignmentMode = .top
        progressLabel.position = CGPoint(x: canvasSize.width / 2,
                                          y: canvasSize.height - safeTopInset - 52 * scaleFactor)
        addChild(progressLabel)

        let indicatorY = canvasSize.height - safeTopInset - 76 * scaleFactor

        for i in 0..<totalHues {
            let hue = CelestialOrchestrator.SpectrumHue(rawValue: i)!

            // Background circle
            let indicator = SKShapeNode(circleOfRadius: indicatorSize / 2)
            indicator.fillColor = UIColor.white.withAlphaComponent(0.1)
            indicator.strokeColor = hue.pigment.withAlphaComponent(0.3)
            indicator.lineWidth = 1.5
            indicator.position = CGPoint(x: startX + CGFloat(i) * (indicatorSize + spacing) + indicatorSize / 2,
                                          y: indicatorY)
            addChild(indicator)
            spectrumIndicators.append(indicator)

            // Glyph label
            let glyph = SKLabelNode(text: "⬜")
            glyph.fontSize = indicatorSize * 0.8
            glyph.verticalAlignmentMode = .center
            glyph.horizontalAlignmentMode = .center
            glyph.position = indicator.position
            addChild(glyph)
            spectrumGlyphs.append(glyph)
        }
    }

    // MARK: - Updates

    func refreshTally(_ tally: Int) {
        tallyLabel.text = "Score: \(tally)"
        let scaleUp = SKAction.scale(to: 1.15, duration: 0.1)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.1)
        tallyLabel.run(SKAction.sequence([scaleUp, scaleDown]))
    }

    func refreshChrono(_ remainingSeconds: Int) {
        chronoLabel.text = "\(remainingSeconds)"
        if remainingSeconds <= 10 {
            chronoLabel.fontColor = CelestialOrchestrator.Palette.warningCrimson
            let pulse = SKAction.sequence([
                SKAction.scale(to: 1.2, duration: 0.2),
                SKAction.scale(to: 1.0, duration: 0.2)
            ])
            chronoLabel.run(pulse)
        } else {
            chronoLabel.fontColor = CelestialOrchestrator.Palette.shimmeringGold
        }
    }

    func refreshSpectrumProgress(_ advancement: Int) {
        for i in 0..<spectrumGlyphs.count {
            let hue = CelestialOrchestrator.SpectrumHue(rawValue: i)!
            if i < advancement {
                spectrumGlyphs[i].text = hue.glyphIcon
                spectrumIndicators[i].fillColor = hue.pigment.withAlphaComponent(0.3)
                spectrumIndicators[i].strokeColor = hue.pigment
            } else {
                spectrumGlyphs[i].text = "⬜"
                spectrumIndicators[i].fillColor = UIColor.white.withAlphaComponent(0.1)
                spectrumIndicators[i].strokeColor = hue.pigment.withAlphaComponent(0.3)
            }
        }
    }

    func refreshEchelon(_ echelon: Int) {
        echelonLabel.text = "Lv.\(echelon)"
    }

    func refreshEssence(_ essence: Int) {
        essenceLabel.text = "Energy: \(essence)"
    }

    func animateBurstCelebration() {
        let spectrumColors = CelestialOrchestrator.SpectrumHue.allCases
        for (i, indicator) in spectrumIndicators.enumerated() {
            let delay = Double(i) * 0.08
            let color = spectrumColors[i].pigment
            indicator.run(SKAction.sequence([
                SKAction.wait(forDuration: delay),
                SKAction.group([
                    SKAction.scale(to: 1.5, duration: 0.2),
                    SKAction.run { indicator.fillColor = color }
                ]),
                SKAction.scale(to: 1.0, duration: 0.2)
            ]))
        }
    }
}
