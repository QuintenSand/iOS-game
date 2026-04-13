import SpriteKit

final class GameOverScene: SKScene {

    private let finalScore: Int

    init(size: CGSize, finalScore: Int) {
        self.finalScore = finalScore
        super.init(size: size)
        scaleMode = .aspectFill
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        backgroundColor = GameConfig.backgroundColor

        // Load best score
        let bestScore = UserDefaults.standard.integer(forKey: "GapRunnerBestScore")
        let isNewBest = finalScore > bestScore
        if isNewBest {
            UserDefaults.standard.set(finalScore, forKey: "GapRunnerBestScore")
        }

        // Game Over title
        let title = SKLabelNode(fontNamed: "AvenirNext-Bold")
        title.text = "GAME OVER"
        title.fontSize = 40
        title.fontColor = GameConfig.titleColor
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.68)
        addChild(title)

        // Score
        let scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        scoreLabel.text = "\(finalScore)"
        scoreLabel.fontSize = 72
        scoreLabel.fontColor = GameConfig.playerColor
        scoreLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.52)
        addChild(scoreLabel)

        // Best score
        let bestLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        let displayBest = max(bestScore, finalScore)
        bestLabel.text = isNewBest ? "NEW BEST!" : "Best: \(displayBest)"
        bestLabel.fontSize = 20
        bestLabel.fontColor = isNewBest
            ? SKColor(red: 1.0, green: 0.85, blue: 0.25, alpha: 1.0)
            : GameConfig.subtitleColor
        bestLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.45)
        addChild(bestLabel)

        if isNewBest {
            let scaleUp = SKAction.scale(to: 1.15, duration: 0.4)
            let scaleDown = SKAction.scale(to: 1.0, duration: 0.4)
            bestLabel.run(SKAction.repeatForever(SKAction.sequence([scaleUp, scaleDown])))
        }

        // Tap to restart
        let tapLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        tapLabel.text = "Tap to Play Again"
        tapLabel.fontSize = 22
        tapLabel.fontColor = GameConfig.subtitleColor
        tapLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.30)
        addChild(tapLabel)

        let fadeOut = SKAction.fadeAlpha(to: 0.3, duration: 0.8)
        let fadeIn = SKAction.fadeAlpha(to: 1.0, duration: 0.8)
        tapLabel.run(SKAction.repeatForever(SKAction.sequence([fadeOut, fadeIn])))
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        let gameScene = GameScene(size: size)
        gameScene.scaleMode = .aspectFill
        view?.presentScene(gameScene, transition: .fade(withDuration: 0.3))
    }
}
