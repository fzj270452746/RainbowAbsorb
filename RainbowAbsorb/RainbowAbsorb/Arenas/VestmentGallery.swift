import SpriteKit

// MARK: - VestmentGallery (Skin Shop Scene)

final class VestmentGallery: SKScene {

    // MARK: - Properties

    private var scaleFactor: CGFloat = 1.0
    private var scrollContainer: SKNode!
    private var cardNodes: [(node: SKNode, specimen: VestmentSpecimen)] = []
    private var scrollOffset: CGFloat = 0
    private var lastTouchY: CGFloat = 0
    private var isDraggingScroll: Bool = false
    private var contentHeight: CGFloat = 0

    // MARK: - Scene Lifecycle

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        scaleFactor = CelestialOrchestrator.ArenaProportion.scaleFactor(forCanvasSize: size)
        backgroundColor = CelestialOrchestrator.Palette.canvasBackground
        assembleGalleryCanvas()
    }

    // MARK: - Canvas Assembly

    private func assembleGalleryCanvas() {
        fabricateGradientBackdrop()
        fabricateHeader()
        fabricateScrollableContent()
        fabricateBackButton()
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

    // MARK: - Header

    private func fabricateHeader() {
        let headerY = size.height - 70 * scaleFactor

        // Title
        let titleLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.accentFont)
        titleLabel.text = "Skins"
        titleLabel.fontSize = 28 * scaleFactor
        titleLabel.fontColor = CelestialOrchestrator.Palette.luminousWhite
        titleLabel.horizontalAlignmentMode = .center
        titleLabel.verticalAlignmentMode = .center
        titleLabel.position = CGPoint(x: size.width / 2, y: headerY)
        titleLabel.zPosition = CelestialOrchestrator.Stratum.hud.rawValue
        addChild(titleLabel)

        // Energy display
        let energyLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.secondaryFont)
        energyLabel.text = "⚡ \(VaultKeeper.nexus.accumulatedEssence)"
        energyLabel.fontSize = 18 * scaleFactor
        energyLabel.fontColor = CelestialOrchestrator.Palette.shimmeringGold
        energyLabel.horizontalAlignmentMode = .center
        energyLabel.verticalAlignmentMode = .center
        energyLabel.position = CGPoint(x: size.width / 2, y: headerY - 30 * scaleFactor)
        energyLabel.zPosition = CelestialOrchestrator.Stratum.hud.rawValue
        energyLabel.name = "gallery_energy_label"
        addChild(energyLabel)
    }

    // MARK: - Scrollable Content

    private func fabricateScrollableContent() {
        scrollContainer = SKNode()
        scrollContainer.zPosition = CelestialOrchestrator.Stratum.hud.rawValue - 5

        // Clip area
        let clipY = 50 * scaleFactor
        let clipHeight = size.height - 150 * scaleFactor
        let cropNode = SKCropNode()
        let maskNode = SKShapeNode(rect: CGRect(x: 0, y: clipY, width: size.width, height: clipHeight))
        maskNode.fillColor = .white
        cropNode.maskNode = maskNode
        cropNode.addChild(scrollContainer)
        cropNode.zPosition = CelestialOrchestrator.Stratum.hud.rawValue - 5
        addChild(cropNode)

        // Fabricate skin cards
        let compendium = VestmentCatalog.compendium
        let cardWidth: CGFloat = 260 * scaleFactor
        let cardHeight: CGFloat = 100 * scaleFactor
        let spacing: CGFloat = 15 * scaleFactor
        let startY = clipY + clipHeight - cardHeight / 2 - 20 * scaleFactor

        for (i, specimen) in compendium.enumerated() {
            let cardY = startY - CGFloat(i) * (cardHeight + spacing)
            let card = fabricateSkinCard(specimen: specimen, width: cardWidth, height: cardHeight)
            card.position = CGPoint(x: size.width / 2, y: cardY)
            scrollContainer.addChild(card)
            cardNodes.append((node: card, specimen: specimen))
        }

        contentHeight = CGFloat(compendium.count) * (cardHeight + spacing)
    }

    private func fabricateSkinCard(specimen: VestmentSpecimen, width: CGFloat, height: CGFloat) -> SKNode {
        let container = SKNode()
        container.name = "vestment_card_\(specimen.identifier)"

        let isUnlocked = VaultKeeper.nexus.isVestmentEmancipated(specimen.identifier)
        let isEquipped = VaultKeeper.nexus.donningVestment == specimen.identifier

        // Card background
        let rect = CGRect(x: -width / 2, y: -height / 2, width: width, height: height)
        let bg = SKShapeNode(rect: rect, cornerRadius: 16 * scaleFactor)

        if isEquipped {
            bg.fillColor = specimen.orbTintPrimary.withAlphaComponent(0.15)
            bg.strokeColor = specimen.orbTintPrimary.withAlphaComponent(0.6)
            bg.lineWidth = 2.0
            bg.glowWidth = 3.0
        } else if isUnlocked {
            bg.fillColor = CelestialOrchestrator.Palette.obsidianOverlay
            bg.strokeColor = UIColor.white.withAlphaComponent(0.15)
            bg.lineWidth = 1.0
        } else {
            bg.fillColor = UIColor(red: 0.08, green: 0.08, blue: 0.15, alpha: 0.9)
            bg.strokeColor = UIColor.white.withAlphaComponent(0.08)
            bg.lineWidth = 1.0
        }
        bg.name = container.name
        container.addChild(bg)

        // Preview orb — left side
        let orbRadius: CGFloat = 20 * scaleFactor
        let orbX: CGFloat = -width / 2 + 40 * scaleFactor
        let orb = SKShapeNode(circleOfRadius: orbRadius)
        orb.fillColor = specimen.orbTintPrimary
        orb.strokeColor = specimen.orbTintSecondary
        orb.lineWidth = 1.5
        orb.glowWidth = 3.0
        orb.position = CGPoint(x: orbX, y: 0)
        orb.name = container.name
        container.addChild(orb)

        // Badge / cost — right-aligned
        let badgeRightEdge: CGFloat = width / 2 - 12 * scaleFactor

        if isEquipped {
            let badge = fabricateStatusBadge(text: "Equipped", color: specimen.orbTintPrimary)
            badge.position = CGPoint(x: badgeRightEdge - 35 * scaleFactor, y: 0)
            badge.zPosition = 2
            badge.name = container.name
            container.addChild(badge)
        } else if isUnlocked {
            let badge = fabricateStatusBadge(text: "Equip", color: CelestialOrchestrator.Palette.etherealGlow)
            badge.position = CGPoint(x: badgeRightEdge - 30 * scaleFactor, y: 0)
            badge.zPosition = 2
            badge.name = container.name
            container.addChild(badge)
        } else {
            let costLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.primaryFont)
            costLabel.text = "⚡\(specimen.essenceCost)"
            costLabel.fontSize = 14 * scaleFactor
            costLabel.fontColor = CelestialOrchestrator.Palette.shimmeringGold
            costLabel.horizontalAlignmentMode = .right
            costLabel.verticalAlignmentMode = .center
            costLabel.position = CGPoint(x: badgeRightEdge, y: 0)
            costLabel.zPosition = 2
            costLabel.name = container.name
            container.addChild(costLabel)
        }

        // Text area — clipped to not overlap with badge
        let textStartX = orbX + orbRadius + 15 * scaleFactor
        let textEndX = badgeRightEdge - 80 * scaleFactor
        let textClipWidth = textEndX - textStartX

        // Use a crop node to clip text that would overflow into badge area
        let textCrop = SKCropNode()
        let maskRect = CGRect(x: textStartX, y: -height / 2, width: max(textClipWidth, 50), height: height)
        let maskShape = SKShapeNode(rect: maskRect)
        maskShape.fillColor = .white
        textCrop.maskNode = maskShape
        textCrop.zPosition = 1
        textCrop.name = container.name
        container.addChild(textCrop)

        // Name
        let nameLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.primaryFont)
        nameLabel.text = specimen.appellation
        nameLabel.fontSize = 16 * scaleFactor
        nameLabel.fontColor = CelestialOrchestrator.Palette.luminousWhite
        nameLabel.horizontalAlignmentMode = .left
        nameLabel.verticalAlignmentMode = .center
        nameLabel.position = CGPoint(x: textStartX, y: 12 * scaleFactor)
        nameLabel.name = container.name
        textCrop.addChild(nameLabel)

        // Synopsis
        let synopsisLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.secondaryFont)
        synopsisLabel.text = specimen.synopsis
        synopsisLabel.fontSize = 11 * scaleFactor
        synopsisLabel.fontColor = CelestialOrchestrator.Palette.luminousWhite.withAlphaComponent(0.5)
        synopsisLabel.horizontalAlignmentMode = .left
        synopsisLabel.verticalAlignmentMode = .center
        synopsisLabel.position = CGPoint(x: textStartX, y: -8 * scaleFactor)
        synopsisLabel.name = container.name
        textCrop.addChild(synopsisLabel)

        return container
    }

    private func fabricateStatusBadge(text: String, color: UIColor) -> SKNode {
        let badge = SKNode()
        let width: CGFloat = 65 * scaleFactor
        let height: CGFloat = 26 * scaleFactor

        let bg = SKShapeNode(rect: CGRect(x: -width / 2, y: -height / 2, width: width, height: height),
                              cornerRadius: height / 2)
        bg.fillColor = color.withAlphaComponent(0.2)
        bg.strokeColor = color.withAlphaComponent(0.5)
        bg.lineWidth = 1.0
        badge.addChild(bg)

        let label = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.secondaryFont)
        label.text = text
        label.fontSize = 11 * scaleFactor
        label.fontColor = color
        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center
        badge.addChild(label)

        return badge
    }

    // MARK: - Back Button

    private func fabricateBackButton() {
        let backButton = SKNode()
        backButton.name = "gallery_back"

        let bgSize: CGFloat = 40 * scaleFactor
        let bg = SKShapeNode(circleOfRadius: bgSize / 2)
        bg.fillColor = UIColor.white.withAlphaComponent(0.1)
        bg.strokeColor = UIColor.white.withAlphaComponent(0.2)
        bg.lineWidth = 1.0
        bg.name = "gallery_back"
        backButton.addChild(bg)

        let arrow = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.primaryFont)
        arrow.text = "←"
        arrow.fontSize = 22 * scaleFactor
        arrow.fontColor = CelestialOrchestrator.Palette.luminousWhite
        arrow.horizontalAlignmentMode = .center
        arrow.verticalAlignmentMode = .center
        arrow.name = "gallery_back"
        backButton.addChild(arrow)

        backButton.position = CGPoint(x: 35 * scaleFactor, y: size.height - 68 * scaleFactor)
        backButton.zPosition = CelestialOrchestrator.Stratum.hud.rawValue
        addChild(backButton)
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        lastTouchY = location.y
        isDraggingScroll = false

        let touchedNodes = nodes(at: location)
        for node in touchedNodes {
            if node.name == "gallery_back" {
                navigateToMenu()
                return
            }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let deltaY = location.y - lastTouchY

        if abs(deltaY) > 5 {
            isDraggingScroll = true
        }

        if isDraggingScroll {
            scrollOffset += deltaY
            scrollOffset = max(0, min(scrollOffset, max(0, contentHeight - size.height * 0.5)))
            scrollContainer.position.y = scrollOffset
            lastTouchY = location.y
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !isDraggingScroll, let touch = touches.first else {
            isDraggingScroll = false
            return
        }

        let location = touch.location(in: self)
        let touchedNodes = nodes(at: location)

        for node in touchedNodes {
            guard let name = node.name, name.hasPrefix("vestment_card_") else { continue }
            let identifier = String(name.dropFirst("vestment_card_".count))
            handleSkinCardTap(identifier: identifier)
            break
        }

        isDraggingScroll = false
    }

    // MARK: - Skin Card Interaction

    private func handleSkinCardTap(identifier: String) {
        guard let specimen = VestmentCatalog.retrieveSpecimen(byIdentifier: identifier) else { return }

        let isUnlocked = VaultKeeper.nexus.isVestmentEmancipated(identifier)
        let isEquipped = VaultKeeper.nexus.donningVestment == identifier

        if isEquipped {
            // Already equipped, do nothing
            return
        }

        if isUnlocked {
            // Equip the skin
            VaultKeeper.nexus.donningVestment = identifier
            refreshCardDisplays()
            return
        }

        // Attempt purchase
        let cost = specimen.essenceCost
        let currentEssence = VaultKeeper.nexus.accumulatedEssence

        if currentEssence >= cost {
            let dialog = EphemeralDialog(canvasSize: size)
            dialog.presentConfirmation(
                headline: "Unlock Skin",
                subtitle: "Unlock \(specimen.appellation) for \(cost) Energy?",
                confirmLabel: "Unlock",
                cancelLabel: "Cancel",
                onConfirm: { [weak self] in
                    if VaultKeeper.nexus.expendEssence(cost) {
                        VaultKeeper.nexus.emancipateVestment(identifier)
                        VaultKeeper.nexus.donningVestment = identifier
                        self?.refreshCardDisplays()
                        self?.refreshEnergyLabel()
                    }
                },
                onCancel: { }
            )
            addChild(dialog)
        } else {
            let dialog = EphemeralDialog(canvasSize: size)
            dialog.presentNotification(
                headline: "Not Enough Energy",
                subtitle: "You need \(cost - currentEssence) more Energy",
                dismissLabel: "OK",
                onDismiss: { }
            )
            addChild(dialog)
        }
    }

    private func refreshCardDisplays() {
        // Remove old cards and recreate
        for (node, _) in cardNodes {
            node.removeFromParent()
        }
        cardNodes.removeAll()

        let compendium = VestmentCatalog.compendium
        let cardWidth: CGFloat = 260 * scaleFactor
        let cardHeight: CGFloat = 100 * scaleFactor
        let spacing: CGFloat = 15 * scaleFactor
        let clipY = 50 * scaleFactor
        let clipHeight = size.height - 150 * scaleFactor
        let startY = clipY + clipHeight - cardHeight / 2 - 20 * scaleFactor

        for (i, specimen) in compendium.enumerated() {
            let cardY = startY - CGFloat(i) * (cardHeight + spacing)
            let card = fabricateSkinCard(specimen: specimen, width: cardWidth, height: cardHeight)
            card.position = CGPoint(x: size.width / 2, y: cardY)
            scrollContainer.addChild(card)
            cardNodes.append((node: card, specimen: specimen))
        }
    }

    private func refreshEnergyLabel() {
        if let label = childNode(withName: "gallery_energy_label") as? SKLabelNode {
            label.text = "⚡ \(VaultKeeper.nexus.accumulatedEssence)"
        }
    }

    // MARK: - Navigation

    private func navigateToMenu() {
        let menuScene = HarbingerArena(size: self.size)
        menuScene.scaleMode = .aspectFill
        let transition = SKTransition.push(with: .right, duration: 0.4)
        view?.presentScene(menuScene, transition: transition)
    }
}
