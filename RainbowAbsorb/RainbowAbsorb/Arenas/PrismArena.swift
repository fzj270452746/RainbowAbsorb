import SpriteKit

// MARK: - PrismArena (Main Gameplay Scene)

final class PrismArena: SKScene, SKPhysicsContactDelegate {

    // MARK: - State

    private var luminousOrb: LuminousOrb!
    private var radiantOverlay: RadiantOverlay!
    private var ambientDrifter: AmbientDrifter?

    private var accumulatedTally: Int = 0
    private var accumulatedEssence: Int = 0
    private var remainingChrono: TimeInterval = CelestialOrchestrator.TemporalConfig.matchDuration
    private var chronoAccumulator: TimeInterval = 0
    private var spawnAccumulator: TimeInterval = 0
    private var currentMoteCount: Int = 0
    private var isMatchActive: Bool = false
    private var isMatchSuspended: Bool = false
    private var isDragging: Bool = false
    private var dragTargetPosition: CGPoint = .zero

    private var scaleFactor: CGFloat = 1.0
    private var playableArea: CGRect = .zero

    private var suspensionOverlay: SKNode?

    // MARK: - Scene Lifecycle

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        scaleFactor = CelestialOrchestrator.ArenaProportion.scaleFactor(forCanvasSize: size)

        backgroundColor = CelestialOrchestrator.Palette.canvasBackground
        physicsWorld.contactDelegate = self
        physicsWorld.gravity = CGVector.zero

        assembleArenaCanvas()
        commenceMatch()
    }

    // MARK: - Setup

    private func computePlayableArea() {
        let hudFloorY = radiantOverlay.hudFloorY
        let bottomMargin: CGFloat = 30 * scaleFactor
        let sideMargin: CGFloat = 10.0
        playableArea = CGRect(
            x: sideMargin,
            y: bottomMargin,
            width: size.width - sideMargin * 2,
            height: hudFloorY - bottomMargin
        )
    }

    private func assembleArenaCanvas() {
        fabricateGradientBackdrop()
        fabricateAmbientParticles()
        fabricateHUD()
        computePlayableArea()
        fabricatePlayerOrb()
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
        ambientDrifter = drifter
    }

    private func fabricatePlayerOrb() {
        luminousOrb = LuminousOrb()
        let startY = playableArea.minY + playableArea.height * 0.35
        luminousOrb.position = CGPoint(x: size.width / 2, y: startY)
        addChild(luminousOrb)
        luminousOrb.anchoreTrailToScene(self)
    }

    private func fabricateHUD() {
        radiantOverlay = RadiantOverlay(canvasSize: size)
        addChild(radiantOverlay)
        radiantOverlay.refreshTally(0)
        radiantOverlay.refreshChrono(Int(remainingChrono))
        radiantOverlay.refreshEchelon(1)
        radiantOverlay.refreshEssence(0)
        radiantOverlay.refreshSpectrumProgress(0)
    }

    // MARK: - Match Flow

    private func commenceMatch() {
        isMatchActive = true
        remainingChrono = CelestialOrchestrator.TemporalConfig.matchDuration

        for _ in 0..<CelestialOrchestrator.MoteSpawning.initialPopulation {
            spawnRandomMote()
        }
    }

    // MARK: - Update Loop

    override func update(_ currentTime: TimeInterval) {
        guard isMatchActive, !isMatchSuspended else { return }

        let deltaTime: TimeInterval = 1.0 / 60.0

        // Update chrono
        chronoAccumulator += deltaTime
        if chronoAccumulator >= 1.0 {
            chronoAccumulator -= 1.0
            remainingChrono -= 1.0
            radiantOverlay.refreshChrono(Int(max(remainingChrono, 0)))

            if remainingChrono <= 0 {
                concludeMatch()
                return
            }
        }

        // Spawn motes
        spawnAccumulator += deltaTime
        if spawnAccumulator >= CelestialOrchestrator.MoteSpawning.spawnInterval {
            spawnAccumulator = 0
            let targetPopulation = computeTargetPopulation()
            if currentMoteCount < targetPopulation {
                spawnRandomMote()
            }
        }

        // Move orb toward drag target
        if isDragging {
            luminousOrb.propelToward(targetPosition: dragTargetPosition)
        }

        constrainOrbToPlayableArea()
        constrainMotesToPlayableArea()
    }

    private func computeTargetPopulation() -> Int {
        let elapsed = CelestialOrchestrator.TemporalConfig.matchDuration - remainingChrono
        let progress = elapsed / CelestialOrchestrator.TemporalConfig.matchDuration

        if progress < 0.33 {
            return CelestialOrchestrator.MoteSpawning.initialPopulation
        } else if progress < 0.66 {
            return CelestialOrchestrator.MoteSpawning.midPopulation
        } else {
            return CelestialOrchestrator.MoteSpawning.latePopulation
        }
    }

    private func constrainOrbToPlayableArea() {
        let pos = luminousOrb.position
        let radius = luminousOrb.orbRadius
        let minX = playableArea.minX + radius
        let maxX = playableArea.maxX - radius
        let minY = playableArea.minY + radius
        let maxY = playableArea.maxY - radius

        var clamped = pos
        clamped.x = max(minX, min(maxX, clamped.x))
        clamped.y = max(minY, min(maxY, clamped.y))
        luminousOrb.position = clamped
    }

    private func constrainMotesToPlayableArea() {
        let margin: CGFloat = 30.0
        let topBound = playableArea.maxY + margin
        let bottomBound = playableArea.minY - margin
        let leftBound: CGFloat = -margin
        let rightBound = size.width + margin

        enumerateChildNodes(withName: "ChromaticMote") { node, _ in
            // Wrap horizontally
            if node.position.x < leftBound {
                node.position.x = self.size.width + 10
            } else if node.position.x > rightBound {
                node.position.x = -10
            }
            // Clamp vertically — bounce back into playable area
            if node.position.y > topBound {
                node.position.y = topBound - 5
                node.physicsBody?.velocity.dy = -(node.physicsBody?.velocity.dy ?? 0)
            } else if node.position.y < bottomBound {
                node.position.y = bottomBound + 5
                node.physicsBody?.velocity.dy = -(node.physicsBody?.velocity.dy ?? 0)
            }
        }
    }

    // MARK: - Mote Spawning

    private func spawnRandomMote() {
        let taxonomy = determineMoteTaxonomy()
        let mote = ChromaticMote(taxonomy: taxonomy, canvasScale: scaleFactor)
        mote.name = "ChromaticMote"

        var position: CGPoint
        var attempts = 0
        repeat {
            position = CGPoint(
                x: CGFloat.random(in: playableArea.minX...playableArea.maxX),
                y: CGFloat.random(in: playableArea.minY...playableArea.maxY)
            )
            attempts += 1
        } while distanceBetween(position, luminousOrb.position) < 80 && attempts < 20

        mote.position = position
        addChild(mote)
        currentMoteCount += 1

        mote.alpha = 0
        mote.setScale(0.3)
        mote.run(SKAction.group([
            SKAction.fadeIn(withDuration: 0.3),
            SKAction.scale(to: 1.0, duration: 0.3)
        ]))
    }

    private func determineMoteTaxonomy() -> CelestialOrchestrator.MoteTaxonomy {
        let roll = Double.random(in: 0...1)

        if roll < CelestialOrchestrator.MoteSpawning.prismaticChance {
            return .prismatic
        } else if roll < CelestialOrchestrator.MoteSpawning.prismaticChance + CelestialOrchestrator.MoteSpawning.stellarChance {
            return .stellar
        } else if roll < CelestialOrchestrator.MoteSpawning.prismaticChance + CelestialOrchestrator.MoteSpawning.stellarChance + CelestialOrchestrator.MoteSpawning.voltaicChance {
            return .voltaic
        } else {
            let randomHue = CelestialOrchestrator.SpectrumHue.allCases.randomElement()!
            return .chromatic(randomHue)
        }
    }

    // MARK: - Physics Contact

    func didBegin(_ contact: SKPhysicsContact) {
        guard !isMatchSuspended else { return }

        let nodeA = contact.bodyA.node
        let nodeB = contact.bodyB.node

        var moteNode: ChromaticMote?

        if nodeA is LuminousOrb, let mote = nodeB as? ChromaticMote {
            moteNode = mote
        } else if nodeB is LuminousOrb, let mote = nodeA as? ChromaticMote {
            moteNode = mote
        }

        guard let mote = moteNode, !mote.wasConsumed() else { return }

        processMoteAbsorption(mote)
    }

    // MARK: - Absorption Logic

    private func processMoteAbsorption(_ mote: ChromaticMote) {
        switch mote.taxonomy {
        case .chromatic(let hue):
            processSpectrumAbsorption(mote: mote, hue: hue)

        case .prismatic:
            processPrismaticAbsorption(mote: mote)

        case .stellar:
            processStellarAbsorption(mote: mote)

        case .voltaic:
            processVoltaicAbsorption(mote: mote)
        }
    }

    private func processSpectrumAbsorption(mote: ChromaticMote, hue: CelestialOrchestrator.SpectrumHue) {
        let expectedHue = luminousOrb.currentExpectedHue()

        if hue == expectedHue {
            guard mote.consumeMote() else { return }
            currentMoteCount -= 1

            let basePoints = CelestialOrchestrator.TallyConfig.correctAbsorption
            let multiplier = luminousOrb.fetchTallyMultiplier()
            let pointsEarned = Int(CGFloat(basePoints) * multiplier)
            accumulatedTally += pointsEarned

            luminousOrb.advanceSpectrum()
            radiantOverlay.refreshTally(accumulatedTally)
            radiantOverlay.refreshSpectrumProgress(luminousOrb.spectrumAdvancement)

            AcousticResonator.nexus.emitAbsorptionChime()
            AcousticResonator.nexus.triggerLightImpact()

            FloatingTallyIndicator.manifest(
                text: "+\(pointsEarned)",
                pigment: hue.pigment,
                atPosition: mote.position,
                inScene: self
            )

            if luminousOrb.completeSpectrumCycle() {
                triggerPrismBurst()
            }
        } else {
            guard mote.consumeMote() else { return }
            currentMoteCount -= 1
            luminousOrb.resetSpectrum()
            radiantOverlay.refreshSpectrumProgress(0)

            AcousticResonator.nexus.emitErrorTone()
            AcousticResonator.nexus.triggerWarningNotification()

            FloatingTallyIndicator.manifest(
                text: "Miss!",
                pigment: CelestialOrchestrator.Palette.warningCrimson,
                atPosition: mote.position,
                inScene: self
            )
        }
    }

    private func processPrismaticAbsorption(mote: ChromaticMote) {
        guard mote.consumeMote() else { return }
        currentMoteCount -= 1

        luminousOrb.fulfillRemainingSpectrum()
        radiantOverlay.refreshSpectrumProgress(CelestialOrchestrator.SpectrumHue.allCases.count)

        FloatingTallyIndicator.manifest(
            text: "🌈 Rainbow!",
            pigment: CelestialOrchestrator.Palette.shimmeringGold,
            atPosition: mote.position,
            inScene: self
        )

        triggerPrismBurst()
    }

    private func processStellarAbsorption(mote: ChromaticMote) {
        guard mote.consumeMote() else { return }
        currentMoteCount -= 1

        let bonus = CelestialOrchestrator.TallyConfig.stellarBonus
        accumulatedTally += bonus
        radiantOverlay.refreshTally(accumulatedTally)

        FloatingTallyIndicator.manifest(
            text: "+\(bonus) ⭐",
            pigment: CelestialOrchestrator.Palette.shimmeringGold,
            atPosition: mote.position,
            inScene: self
        )
    }

    private func processVoltaicAbsorption(mote: ChromaticMote) {
        guard mote.consumeMote() else { return }
        currentMoteCount -= 1

        luminousOrb.engageVoltaicBoost()

        FloatingTallyIndicator.manifest(
            text: "⚡ Speed!",
            pigment: CelestialOrchestrator.Palette.etherealGlow,
            atPosition: mote.position,
            inScene: self
        )
    }

    // MARK: - Prism Burst

    private func triggerPrismBurst() {
        let burstBonus = CelestialOrchestrator.TallyConfig.burstBonus
        accumulatedTally += burstBonus
        radiantOverlay.refreshTally(accumulatedTally)

        let essenceGain = CelestialOrchestrator.EssenceConfig.burstEssence(forEchelon: luminousOrb.echelon)
        accumulatedEssence += essenceGain

        let consecutiveBonus = CelestialOrchestrator.EssenceConfig.consecutiveRewards[luminousOrb.consecutiveBursts] ?? 0
        accumulatedEssence += consecutiveBonus

        radiantOverlay.refreshEssence(accumulatedEssence)

        luminousOrb.fulfillSpectrumCycle()
        radiantOverlay.refreshEchelon(luminousOrb.echelon)
        radiantOverlay.refreshSpectrumProgress(0)
        radiantOverlay.animateBurstCelebration()

        PrismBurstEffect.manifestBurst(atPosition: luminousOrb.position, inScene: self)

        AcousticResonator.nexus.emitBurstFanfare()
        AcousticResonator.nexus.triggerHeavyImpact()

        clearMotesInRadius(CelestialOrchestrator.BurstConfig.clearanceRadius, from: luminousOrb.position)

        let flashNode = SKShapeNode(rect: CGRect(origin: .zero, size: self.size))
        flashNode.fillColor = UIColor.white.withAlphaComponent(0.3)
        flashNode.strokeColor = .clear
        flashNode.zPosition = CelestialOrchestrator.Stratum.effect.rawValue + 5
        addChild(flashNode)
        flashNode.run(SKAction.fadeOut(withDuration: 0.4)) {
            flashNode.removeFromParent()
        }

        FloatingTallyIndicator.manifest(
            text: "🌈 BURST! +\(burstBonus)",
            pigment: CelestialOrchestrator.Palette.shimmeringGold,
            atPosition: CGPoint(x: luminousOrb.position.x, y: luminousOrb.position.y + 40),
            inScene: self
        )
    }

    private func clearMotesInRadius(_ radius: CGFloat, from center: CGPoint) {
        var motesToClear: [ChromaticMote] = []
        enumerateChildNodes(withName: "ChromaticMote") { node, _ in
            guard let mote = node as? ChromaticMote, !mote.wasConsumed() else { return }
            let dist = self.distanceBetween(mote.position, center)
            if dist <= radius {
                motesToClear.append(mote)
            }
        }

        for mote in motesToClear {
            if mote.consumeMote() {
                currentMoteCount -= 1
            }
        }
    }

    // MARK: - Suspension (Pause) System

    private func engageSuspension() {
        guard isMatchActive, !isMatchSuspended else { return }
        isMatchSuspended = true
        isDragging = false
        luminousOrb.ceaseMovement()

        AcousticResonator.nexus.emitButtonTap()

        presentSuspensionOverlay()
    }

    private func disengageSuspension() {
        guard isMatchSuspended else { return }

        dismissSuspensionOverlay {
            self.isMatchSuspended = false
        }
    }

    private func presentSuspensionOverlay() {
        let overlay = SKNode()
        overlay.zPosition = CelestialOrchestrator.Stratum.overlay.rawValue
        overlay.name = "suspension_overlay_root"

        // Dimming curtain
        let curtain = SKShapeNode(rect: CGRect(origin: .zero, size: size))
        curtain.fillColor = UIColor.black.withAlphaComponent(0.65)
        curtain.strokeColor = .clear
        curtain.name = "suspension_curtain"
        overlay.addChild(curtain)

        // Paused title
        let titleLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.accentFont)
        titleLabel.text = "Paused"
        titleLabel.fontSize = 34 * scaleFactor
        titleLabel.fontColor = CelestialOrchestrator.Palette.luminousWhite
        titleLabel.horizontalAlignmentMode = .center
        titleLabel.verticalAlignmentMode = .center
        titleLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.62)
        overlay.addChild(titleLabel)

        // Score summary
        let scoreInfo = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.secondaryFont)
        scoreInfo.text = "Score: \(accumulatedTally)  •  Lv.\(luminousOrb.echelon)"
        scoreInfo.fontSize = 16 * scaleFactor
        scoreInfo.fontColor = CelestialOrchestrator.Palette.luminousWhite.withAlphaComponent(0.6)
        scoreInfo.horizontalAlignmentMode = .center
        scoreInfo.verticalAlignmentMode = .center
        scoreInfo.position = CGPoint(x: size.width / 2, y: size.height * 0.56)
        overlay.addChild(scoreInfo)

        let buttonWidth: CGFloat = 220 * scaleFactor
        let buttonHeight: CGFloat = 50 * scaleFactor
        let buttonSpacing: CGFloat = 18 * scaleFactor
        let centerY = size.height * 0.42

        // Resume button
        let resumeButton = fabricateSuspensionButton(
            label: "Resume",
            width: buttonWidth, height: buttonHeight,
            startColor: CelestialOrchestrator.Palette.buttonPrimaryStart,
            endColor: CelestialOrchestrator.Palette.buttonPrimaryEnd,
            name: "suspend_resume"
        )
        resumeButton.position = CGPoint(x: size.width / 2, y: centerY)
        overlay.addChild(resumeButton)

        // Home button
        let homeButton = fabricateSuspensionButton(
            label: "Home",
            width: buttonWidth, height: buttonHeight,
            startColor: UIColor(red: 0.3, green: 0.3, blue: 0.5, alpha: 1.0),
            endColor: UIColor(red: 0.25, green: 0.25, blue: 0.45, alpha: 1.0),
            name: "suspend_home"
        )
        homeButton.position = CGPoint(x: size.width / 2, y: centerY - buttonHeight - buttonSpacing)
        overlay.addChild(homeButton)

        // Entrance animation
        overlay.alpha = 0
        addChild(overlay)
        overlay.run(SKAction.fadeIn(withDuration: 0.25))

        self.suspensionOverlay = overlay
    }

    private func dismissSuspensionOverlay(completion: @escaping () -> Void) {
        guard let overlay = suspensionOverlay else {
            completion()
            return
        }
        overlay.run(SKAction.fadeOut(withDuration: 0.2)) {
            overlay.removeFromParent()
            self.suspensionOverlay = nil
            completion()
        }
    }

    private func fabricateSuspensionButton(label: String, width: CGFloat, height: CGFloat,
                                            startColor: UIColor, endColor: UIColor, name: String) -> SKNode {
        let container = SKNode()
        container.name = name

        let rect = CGRect(x: -width / 2, y: -height / 2, width: width, height: height)
        let bg = SKShapeNode(rect: rect, cornerRadius: height / 2)
        bg.fillColor = startColor
        bg.strokeColor = endColor.withAlphaComponent(0.5)
        bg.lineWidth = 1.5
        bg.glowWidth = 3.0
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
        container.addChild(textLabel)

        return container
    }

    private func navigateToHarbinger() {
        let menuScene = HarbingerArena(size: self.size)
        menuScene.scaleMode = .aspectFill
        let transition = SKTransition.fade(withDuration: 0.6)
        self.isPaused = false
        view?.presentScene(menuScene, transition: transition)
    }

    // MARK: - Match Conclusion

    private func concludeMatch() {
        isMatchActive = false
        luminousOrb.ceaseMovement()

        let settlementEssence = CelestialOrchestrator.EssenceConfig.settlementEssence(forTally: accumulatedTally)
        accumulatedEssence += settlementEssence

        VaultKeeper.nexus.accrueEssence(accumulatedEssence)
        let isNewBest = VaultKeeper.nexus.adjudicateApexTally(accumulatedTally)

        let waitAction = SKAction.wait(forDuration: 1.0)
        run(waitAction) { [weak self] in
            self?.transitionToEpilogue(isNewBest: isNewBest)
        }
    }

    private func transitionToEpilogue(isNewBest: Bool) {
        let epilogue = EpilogueArena(size: self.size)
        epilogue.scaleMode = .aspectFill
        epilogue.configureFinalResults(
            finalTally: accumulatedTally,
            essenceEarned: accumulatedEssence,
            isNewApex: isNewBest
        )
        let transition = SKTransition.fade(withDuration: 0.8)
        view?.presentScene(epilogue, transition: transition)
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let touchedNodes = nodes(at: location)

        // Check pause button tap
        for node in touchedNodes {
            if node.name == "hud_suspend_trigger" {
                engageSuspension()
                return
            }
        }

        // Check suspension overlay buttons
        if isMatchSuspended {
            for node in touchedNodes {
                guard let name = node.name else { continue }
                switch name {
                case "suspend_resume":
                    AcousticResonator.nexus.emitButtonTap()
                    disengageSuspension()
                    return
                case "suspend_home":
                    AcousticResonator.nexus.emitButtonTap()
                    navigateToHarbinger()
                    return
                default:
                    break
                }
            }
            return
        }

        guard isMatchActive else { return }
        isDragging = true
        dragTargetPosition = location
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isMatchActive, !isMatchSuspended, let touch = touches.first else { return }
        dragTargetPosition = touch.location(in: self)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        isDragging = false
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        isDragging = false
    }

    // MARK: - Utility

    private func distanceBetween(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        let dx = a.x - b.x
        let dy = a.y - b.y
        return sqrt(dx * dx + dy * dy)
    }
}
