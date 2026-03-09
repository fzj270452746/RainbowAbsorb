import SpriteKit

// MARK: - EphemeralDialog (Custom Dialog Overlay)

final class EphemeralDialog: SKNode {

    // MARK: - Callback Aliases

    typealias DialogDismissalHandler = () -> Void
    typealias DialogOptionHandler = (Int) -> Void

    // MARK: - Properties

    private let canvasSize: CGSize
    private let scaleFactor: CGFloat
    private let curtain: SKShapeNode
    private let dialogContainer: SKNode

    // MARK: - Initialization

    init(canvasSize: CGSize) {
        self.canvasSize = canvasSize
        self.scaleFactor = CelestialOrchestrator.ArenaProportion.scaleFactor(forCanvasSize: canvasSize)
        self.curtain = SKShapeNode(rect: CGRect(origin: .zero, size: canvasSize))
        self.dialogContainer = SKNode()
        super.init()

        self.zPosition = CelestialOrchestrator.Stratum.dialog.rawValue
        self.isUserInteractionEnabled = true
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Presentation

    func presentConfirmation(
        headline: String,
        subtitle: String,
        confirmLabel: String = "Confirm",
        cancelLabel: String = "Cancel",
        onConfirm: @escaping DialogDismissalHandler,
        onCancel: @escaping DialogDismissalHandler
    ) {
        assembleCurtain()

        let dialogWidth: CGFloat = 280 * scaleFactor
        let dialogHeight: CGFloat = 200 * scaleFactor
        let cornerRadius: CGFloat = 20 * scaleFactor

        // Dialog background
        let dialogBG = fabricateDialogBackground(width: dialogWidth, height: dialogHeight, cornerRadius: cornerRadius)
        dialogContainer.addChild(dialogBG)

        // Headline
        let headlineLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.accentFont)
        headlineLabel.text = headline
        headlineLabel.fontSize = 22 * scaleFactor
        headlineLabel.fontColor = CelestialOrchestrator.Palette.luminousWhite
        headlineLabel.horizontalAlignmentMode = .center
        headlineLabel.verticalAlignmentMode = .center
        headlineLabel.position = CGPoint(x: 0, y: dialogHeight * 0.25)
        dialogContainer.addChild(headlineLabel)

        // Subtitle
        let subtitleLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.secondaryFont)
        subtitleLabel.text = subtitle
        subtitleLabel.fontSize = 15 * scaleFactor
        subtitleLabel.fontColor = CelestialOrchestrator.Palette.luminousWhite.withAlphaComponent(0.7)
        subtitleLabel.horizontalAlignmentMode = .center
        subtitleLabel.verticalAlignmentMode = .center
        subtitleLabel.position = CGPoint(x: 0, y: dialogHeight * 0.05)
        subtitleLabel.preferredMaxLayoutWidth = dialogWidth * 0.8
        subtitleLabel.numberOfLines = 2
        dialogContainer.addChild(subtitleLabel)

        // Buttons
        let buttonWidth: CGFloat = 110 * scaleFactor
        let buttonHeight: CGFloat = 40 * scaleFactor
        let buttonY: CGFloat = -dialogHeight * 0.25

        let cancelButton = fabricateButton(
            label: cancelLabel,
            width: buttonWidth, height: buttonHeight,
            startColor: UIColor.gray.withAlphaComponent(0.4),
            endColor: UIColor.gray.withAlphaComponent(0.6),
            name: "dialog_cancel"
        )
        cancelButton.position = CGPoint(x: -buttonWidth * 0.6, y: buttonY)
        dialogContainer.addChild(cancelButton)

        let confirmButton = fabricateButton(
            label: confirmLabel,
            width: buttonWidth, height: buttonHeight,
            startColor: CelestialOrchestrator.Palette.buttonPrimaryStart,
            endColor: CelestialOrchestrator.Palette.buttonPrimaryEnd,
            name: "dialog_confirm"
        )
        confirmButton.position = CGPoint(x: buttonWidth * 0.6, y: buttonY)
        dialogContainer.addChild(confirmButton)

        dialogContainer.position = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
        addChild(dialogContainer)

        // Store callbacks
        self.userData = NSMutableDictionary()
        self.userData?["onConfirm"] = onConfirm
        self.userData?["onCancel"] = onCancel

        animateEntrance()
    }

    func presentNotification(
        headline: String,
        subtitle: String,
        dismissLabel: String = "OK",
        onDismiss: @escaping DialogDismissalHandler
    ) {
        assembleCurtain()

        let dialogWidth: CGFloat = 280 * scaleFactor
        let dialogHeight: CGFloat = 180 * scaleFactor
        let cornerRadius: CGFloat = 20 * scaleFactor

        let dialogBG = fabricateDialogBackground(width: dialogWidth, height: dialogHeight, cornerRadius: cornerRadius)
        dialogContainer.addChild(dialogBG)

        let headlineLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.accentFont)
        headlineLabel.text = headline
        headlineLabel.fontSize = 22 * scaleFactor
        headlineLabel.fontColor = CelestialOrchestrator.Palette.luminousWhite
        headlineLabel.horizontalAlignmentMode = .center
        headlineLabel.verticalAlignmentMode = .center
        headlineLabel.position = CGPoint(x: 0, y: dialogHeight * 0.2)
        dialogContainer.addChild(headlineLabel)

        let subtitleLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.secondaryFont)
        subtitleLabel.text = subtitle
        subtitleLabel.fontSize = 15 * scaleFactor
        subtitleLabel.fontColor = CelestialOrchestrator.Palette.luminousWhite.withAlphaComponent(0.7)
        subtitleLabel.horizontalAlignmentMode = .center
        subtitleLabel.verticalAlignmentMode = .center
        subtitleLabel.position = CGPoint(x: 0, y: -dialogHeight * 0.05)
        subtitleLabel.preferredMaxLayoutWidth = dialogWidth * 0.8
        subtitleLabel.numberOfLines = 2
        dialogContainer.addChild(subtitleLabel)

        let buttonWidth: CGFloat = 140 * scaleFactor
        let buttonHeight: CGFloat = 40 * scaleFactor

        let okButton = fabricateButton(
            label: dismissLabel,
            width: buttonWidth, height: buttonHeight,
            startColor: CelestialOrchestrator.Palette.buttonSecondaryStart,
            endColor: CelestialOrchestrator.Palette.buttonSecondaryEnd,
            name: "dialog_dismiss"
        )
        okButton.position = CGPoint(x: 0, y: -dialogHeight * 0.3)
        dialogContainer.addChild(okButton)

        dialogContainer.position = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
        addChild(dialogContainer)

        self.userData = NSMutableDictionary()
        self.userData?["onDismiss"] = onDismiss

        animateEntrance()
    }

    func presentGuide(
        headline: String,
        lines: [String],
        dismissLabel: String = "Got it!",
        onDismiss: @escaping DialogDismissalHandler
    ) {
        assembleCurtain()

        let dialogWidth: CGFloat = 300 * scaleFactor
        let lineHeight: CGFloat = 22 * scaleFactor
        let topPadding: CGFloat = 50 * scaleFactor
        let bottomPadding: CGFloat = 60 * scaleFactor
        let dialogHeight: CGFloat = topPadding + CGFloat(lines.count) * lineHeight + bottomPadding
        let cornerRadius: CGFloat = 20 * scaleFactor

        let dialogBG = fabricateDialogBackground(width: dialogWidth, height: dialogHeight, cornerRadius: cornerRadius)
        dialogContainer.addChild(dialogBG)

        // Headline
        let headlineLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.accentFont)
        headlineLabel.text = headline
        headlineLabel.fontSize = 20 * scaleFactor
        headlineLabel.fontColor = CelestialOrchestrator.Palette.shimmeringGold
        headlineLabel.horizontalAlignmentMode = .center
        headlineLabel.verticalAlignmentMode = .center
        headlineLabel.position = CGPoint(x: 0, y: dialogHeight / 2 - 30 * scaleFactor)
        dialogContainer.addChild(headlineLabel)

        // Content lines
        let contentTopY = dialogHeight / 2 - topPadding
        for (i, line) in lines.enumerated() {
            let label = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.secondaryFont)
            label.text = line
            label.fontSize = 13 * scaleFactor
            label.fontColor = CelestialOrchestrator.Palette.luminousWhite.withAlphaComponent(0.85)
            label.horizontalAlignmentMode = .left
            label.verticalAlignmentMode = .center
            label.position = CGPoint(x: -dialogWidth * 0.42, y: contentTopY - CGFloat(i) * lineHeight)
            dialogContainer.addChild(label)
        }

        // Dismiss button
        let buttonWidth: CGFloat = 140 * scaleFactor
        let buttonHeight: CGFloat = 38 * scaleFactor

        let dismissButton = fabricateButton(
            label: dismissLabel,
            width: buttonWidth, height: buttonHeight,
            startColor: CelestialOrchestrator.Palette.buttonPrimaryStart,
            endColor: CelestialOrchestrator.Palette.buttonPrimaryEnd,
            name: "dialog_dismiss"
        )
        dismissButton.position = CGPoint(x: 0, y: -dialogHeight / 2 + 30 * scaleFactor)
        dialogContainer.addChild(dismissButton)

        dialogContainer.position = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
        addChild(dialogContainer)

        self.userData = NSMutableDictionary()
        self.userData?["onDismiss"] = onDismiss

        animateEntrance()
    }

    // MARK: - Visual Fabrication

    private func assembleCurtain() {
        curtain.fillColor = UIColor.black.withAlphaComponent(0.6)
        curtain.strokeColor = .clear
        curtain.zPosition = -1
        addChild(curtain)
    }

    private func fabricateDialogBackground(width: CGFloat, height: CGFloat, cornerRadius: CGFloat) -> SKShapeNode {
        let rect = CGRect(x: -width / 2, y: -height / 2, width: width, height: height)
        let bg = SKShapeNode(rect: rect, cornerRadius: cornerRadius)
        bg.fillColor = CelestialOrchestrator.Palette.obsidianOverlay
        bg.strokeColor = UIColor.white.withAlphaComponent(0.15)
        bg.lineWidth = 1.5
        bg.glowWidth = 2.0
        bg.zPosition = 0

        // Inner border glow
        let innerRect = CGRect(x: -width / 2 + 2, y: -height / 2 + 2, width: width - 4, height: height - 4)
        let innerBorder = SKShapeNode(rect: innerRect, cornerRadius: cornerRadius - 2)
        innerBorder.fillColor = .clear
        innerBorder.strokeColor = CelestialOrchestrator.Palette.etherealGlow.withAlphaComponent(0.1)
        innerBorder.lineWidth = 1.0
        bg.addChild(innerBorder)

        return bg
    }

    private func fabricateButton(label: String, width: CGFloat, height: CGFloat,
                                  startColor: UIColor, endColor: UIColor, name: String) -> SKNode {
        let buttonNode = SKNode()
        buttonNode.name = name

        let bg = SKShapeNode(rect: CGRect(x: -width / 2, y: -height / 2, width: width, height: height),
                              cornerRadius: height / 2)
        bg.fillColor = startColor
        bg.strokeColor = endColor.withAlphaComponent(0.5)
        bg.lineWidth = 1.0
        bg.glowWidth = 2.0
        buttonNode.addChild(bg)

        let textLabel = SKLabelNode(fontNamed: CelestialOrchestrator.Typeface.primaryFont)
        textLabel.text = label
        textLabel.fontSize = 16 * scaleFactor
        textLabel.fontColor = CelestialOrchestrator.Palette.luminousWhite
        textLabel.horizontalAlignmentMode = .center
        textLabel.verticalAlignmentMode = .center
        buttonNode.addChild(textLabel)

        return buttonNode
    }

    // MARK: - Animation

    private func animateEntrance() {
        dialogContainer.setScale(0.5)
        dialogContainer.alpha = 0
        curtain.alpha = 0

        let scaleIn = SKAction.scale(to: 1.0, duration: 0.3)
        let fadeIn = SKAction.fadeIn(withDuration: 0.3)
        scaleIn.timingMode = .easeOut

        dialogContainer.run(SKAction.group([scaleIn, fadeIn]))
        curtain.run(SKAction.fadeIn(withDuration: 0.2))
    }

    private func animateExitAndRemove() {
        let scaleOut = SKAction.scale(to: 0.8, duration: 0.2)
        let fadeOut = SKAction.fadeOut(withDuration: 0.2)
        scaleOut.timingMode = .easeIn

        dialogContainer.run(SKAction.group([scaleOut, fadeOut]))
        curtain.run(SKAction.fadeOut(withDuration: 0.2)) { [weak self] in
            self?.removeFromParent()
        }
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let touchedNodes = nodes(at: location)

        for node in touchedNodes {
            guard let nodeName = node.name else { continue }

            switch nodeName {
            case "dialog_confirm":
                if let handler = self.userData?["onConfirm"] as? DialogDismissalHandler {
                    handler()
                }
                animateExitAndRemove()
                return

            case "dialog_cancel":
                if let handler = self.userData?["onCancel"] as? DialogDismissalHandler {
                    handler()
                }
                animateExitAndRemove()
                return

            case "dialog_dismiss":
                if let handler = self.userData?["onDismiss"] as? DialogDismissalHandler {
                    handler()
                }
                animateExitAndRemove()
                return

            default:
                break
            }
        }
    }
}
