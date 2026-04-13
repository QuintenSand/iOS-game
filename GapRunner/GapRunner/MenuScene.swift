import SpriteKit

final class MenuScene: SKScene {

    override func didMove(to view: SKView) {
        backgroundColor = GameConfig.backgroundColor
        scaleMode = .aspectFill

        // Title
        let title = SKLabelNode(fontNamed: "AvenirNext-Bold")
        title.text = "GAP RUNNER"
        title.fontSize = 44
        title.fontColor = GameConfig.titleColor
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.62)
        addChild(title)

        // Decorative player preview
        let preview = SKShapeNode(rect: CGRect(origin: .zero, size: GameConfig.playerSize),
                                   cornerRadius: GameConfig.playerCornerRadius)
        preview.fillColor = GameConfig.playerColor
        preview.strokeColor = .clear
        preview.position = CGPoint(x: size.width / 2 - GameConfig.playerSize.width / 2,
                                    y: size.height * 0.50)
        addChild(preview)

        // Pulse animation on preview
        let scaleUp = SKAction.scale(to: 1.15, duration: 0.6)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.6)
        scaleUp.timingMode = .easeInEaseOut
        scaleDown.timingMode = .easeInEaseOut
        preview.run(SKAction.repeatForever(SKAction.sequence([scaleUp, scaleDown])))

        // Tap to play
        let tapLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        tapLabel.text = "Tap to Play"
        tapLabel.fontSize = 22
        tapLabel.fontColor = GameConfig.subtitleColor
        tapLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.35)
        addChild(tapLabel)

        // Fade in/out on tap label
        let fadeOut = SKAction.fadeAlpha(to: 0.3, duration: 0.8)
        let fadeIn = SKAction.fadeAlpha(to: 1.0, duration: 0.8)
        tapLabel.run(SKAction.repeatForever(SKAction.sequence([fadeOut, fadeIn])))

        // Instructions
        let instructionLabel = SKLabelNode(fontNamed: "AvenirNext-Regular")
        instructionLabel.text = "Tap top half ↑  or  bottom half ↓"
        instructionLabel.fontSize = 15
        instructionLabel.fontColor = GameConfig.subtitleColor.withAlphaComponent(0.6)
        instructionLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.25)
        addChild(instructionLabel)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        let gameScene = GameScene(size: size)
        gameScene.scaleMode = .aspectFill
        view?.presentScene(gameScene, transition: .fade(withDuration: 0.3))
    }
}
