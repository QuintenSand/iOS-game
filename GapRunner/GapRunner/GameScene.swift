import SpriteKit

final class GameScene: SKScene, SKPhysicsContactDelegate {

    // MARK: - Category masks
    private struct Physics {
        static let player:  UInt32 = 0x1 << 0
        static let wall:    UInt32 = 0x1 << 1
        static let score:   UInt32 = 0x1 << 2
    }

    // MARK: - State
    private var player: SKShapeNode!
    private var scoreLabel: SKLabelNode!
    private var score = 0
    private var currentLane = 1 // 0 = top, 1 = middle, 2 = bottom
    private var laneYPositions: [CGFloat] = []
    private var scrollSpeed: CGFloat = GameConfig.initialScrollSpeed
    private var spawnInterval: TimeInterval = GameConfig.wallSpawnInterval
    private var timeSinceLastSpawn: TimeInterval = 0
    private var gameOver = false
    private var lastUpdateTime: TimeInterval = 0
    private var elapsedTime: TimeInterval = 0

    // MARK: - Scene lifecycle

    override func didMove(to view: SKView) {
        backgroundColor = GameConfig.backgroundColor
        physicsWorld.gravity = .zero
        physicsWorld.contactDelegate = self

        calculateLanePositions()
        drawLaneLines()
        createPlayer()
        createScoreLabel()
    }

    // MARK: - Layout helpers

    private func calculateLanePositions() {
        let laneHeight = size.height / CGFloat(GameConfig.laneCount)
        laneYPositions = (0..<GameConfig.laneCount).map { i in
            // Lane 0 = top, lane 2 = bottom
            size.height - laneHeight * CGFloat(i) - laneHeight / 2
        }
    }

    private var laneHeight: CGFloat {
        size.height / CGFloat(GameConfig.laneCount)
    }

    // MARK: - Drawing

    private func drawLaneLines() {
        for i in 1..<GameConfig.laneCount {
            let y = size.height - laneHeight * CGFloat(i)
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: size.width, y: y))

            let line = SKShapeNode(path: path)
            line.strokeColor = GameConfig.laneLineColor
            line.lineWidth = 1.5
            line.zPosition = -1
            addChild(line)
        }
    }

    private func createPlayer() {
        let rect = CGRect(origin: .zero, size: GameConfig.playerSize)
        player = SKShapeNode(rect: rect, cornerRadius: GameConfig.playerCornerRadius)
        player.fillColor = GameConfig.playerColor
        player.strokeColor = .clear
        player.position = CGPoint(
            x: size.width * GameConfig.playerXRatio - GameConfig.playerSize.width / 2,
            y: laneYPositions[currentLane] - GameConfig.playerSize.height / 2
        )
        player.zPosition = 10

        // Physics body for collision
        let body = SKPhysicsBody(rectangleOf: GameConfig.playerSize,
                                 center: CGPoint(x: GameConfig.playerSize.width / 2,
                                                 y: GameConfig.playerSize.height / 2))
        body.isDynamic = true
        body.affectedByGravity = false
        body.categoryBitMask = Physics.player
        body.contactTestBitMask = Physics.wall | Physics.score
        body.collisionBitMask = 0
        player.physicsBody = body

        addChild(player)
    }

    private func createScoreLabel() {
        scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        scoreLabel.text = "0"
        scoreLabel.fontSize = 48
        scoreLabel.fontColor = GameConfig.scoreColor.withAlphaComponent(0.3)
        scoreLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 - 16)
        scoreLabel.zPosition = -2
        scoreLabel.verticalAlignmentMode = .center
        addChild(scoreLabel)
    }

    // MARK: - Touches (lane switching)

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !gameOver, let touch = touches.first else { return }
        let location = touch.location(in: self)

        if location.y > size.height / 2 {
            // Tapped upper half → move up (lower lane index)
            moveLane(by: -1)
        } else {
            // Tapped lower half → move down (higher lane index)
            moveLane(by: 1)
        }
    }

    private func moveLane(by delta: Int) {
        let newLane = currentLane + delta
        guard newLane >= 0, newLane < GameConfig.laneCount else { return }
        currentLane = newLane

        let targetY = laneYPositions[currentLane] - GameConfig.playerSize.height / 2
        let move = SKAction.moveTo(y: targetY, duration: GameConfig.laneSwitchDuration)
        move.timingMode = .easeOut
        player.run(move)
    }

    // MARK: - Wall spawning

    private func spawnWall() {
        let gapLane = Int.random(in: 0..<GameConfig.laneCount)
        let gapHeight = laneHeight * GameConfig.gapHeightMultiplier
        let gapCenterY = laneYPositions[gapLane]

        // Build wall as a pair of rectangles (top part + bottom part)
        let wallNode = SKNode()
        wallNode.position = CGPoint(x: size.width + GameConfig.wallWidth, y: 0)
        wallNode.zPosition = 5

        // Top section (above gap)
        let topHeight = size.height - (gapCenterY + gapHeight / 2)
        if topHeight > 0 {
            let topRect = SKShapeNode(rect: CGRect(x: 0, y: gapCenterY + gapHeight / 2,
                                                    width: GameConfig.wallWidth, height: topHeight),
                                       cornerRadius: 4)
            topRect.fillColor = GameConfig.wallColor
            topRect.strokeColor = .clear

            let topBody = SKPhysicsBody(rectangleOf: CGSize(width: GameConfig.wallWidth, height: topHeight),
                                         center: CGPoint(x: GameConfig.wallWidth / 2,
                                                         y: gapCenterY + gapHeight / 2 + topHeight / 2))
            topBody.isDynamic = false
            topBody.categoryBitMask = Physics.wall
            topBody.contactTestBitMask = Physics.player
            topRect.physicsBody = topBody
            wallNode.addChild(topRect)
        }

        // Bottom section (below gap)
        let bottomHeight = gapCenterY - gapHeight / 2
        if bottomHeight > 0 {
            let bottomRect = SKShapeNode(rect: CGRect(x: 0, y: 0,
                                                       width: GameConfig.wallWidth, height: bottomHeight),
                                          cornerRadius: 4)
            bottomRect.fillColor = GameConfig.wallColor
            bottomRect.strokeColor = .clear

            let bottomBody = SKPhysicsBody(rectangleOf: CGSize(width: GameConfig.wallWidth, height: bottomHeight),
                                            center: CGPoint(x: GameConfig.wallWidth / 2,
                                                            y: bottomHeight / 2))
            bottomBody.isDynamic = false
            bottomBody.categoryBitMask = Physics.wall
            bottomBody.contactTestBitMask = Physics.player
            bottomRect.physicsBody = bottomBody
            wallNode.addChild(bottomRect)
        }

        // Invisible score trigger (placed at the gap)
        let scoreTrigger = SKNode()
        let triggerBody = SKPhysicsBody(rectangleOf: CGSize(width: 2, height: gapHeight),
                                         center: CGPoint(x: GameConfig.wallWidth / 2, y: gapCenterY))
        triggerBody.isDynamic = false
        triggerBody.categoryBitMask = Physics.score
        triggerBody.contactTestBitMask = Physics.player
        scoreTrigger.physicsBody = triggerBody
        wallNode.addChild(scoreTrigger)

        wallNode.name = "wall"
        addChild(wallNode)
    }

    // MARK: - Collision

    func didBegin(_ contact: SKPhysicsContact) {
        let masks = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask

        if masks & Physics.wall != 0 && masks & Physics.player != 0 {
            triggerGameOver()
        } else if masks & Physics.score != 0 && masks & Physics.player != 0 {
            // Remove score trigger so it only fires once
            let scoreBody = (contact.bodyA.categoryBitMask == Physics.score)
                ? contact.bodyA : contact.bodyB
            scoreBody.categoryBitMask = 0
            incrementScore()
        }
    }

    // MARK: - Scoring

    private func incrementScore() {
        score += GameConfig.pointsPerWall
        scoreLabel.text = "\(score)"

        // Quick pop animation
        let scaleUp = SKAction.scale(to: 1.2, duration: 0.08)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.08)
        scoreLabel.run(SKAction.sequence([scaleUp, scaleDown]))
    }

    // MARK: - Game Over

    private func triggerGameOver() {
        guard !gameOver else { return }
        gameOver = true

        // Flash player red
        player.fillColor = SKColor(red: 1.0, green: 0.3, blue: 0.3, alpha: 1.0)

        // Screen shake
        let shake = SKAction.sequence([
            SKAction.moveBy(x: 8, y: 0, duration: 0.03),
            SKAction.moveBy(x: -16, y: 0, duration: 0.03),
            SKAction.moveBy(x: 8, y: 0, duration: 0.03)
        ])
        self.run(SKAction.repeat(shake, count: 3))

        // Pause briefly, then transition
        let wait = SKAction.wait(forDuration: 0.8)
        let transition = SKAction.run { [weak self] in
            guard let self = self else { return }
            let gameOverScene = GameOverScene(size: self.size, finalScore: self.score)
            gameOverScene.scaleMode = .aspectFill
            self.view?.presentScene(gameOverScene, transition: .fade(withDuration: 0.4))
        }
        run(SKAction.sequence([wait, transition]))
    }

    // MARK: - Update loop

    override func update(_ currentTime: TimeInterval) {
        guard !gameOver else { return }

        // Delta time
        if lastUpdateTime == 0 { lastUpdateTime = currentTime }
        let dt = currentTime - lastUpdateTime
        lastUpdateTime = currentTime
        elapsedTime += dt

        // Ramp difficulty
        scrollSpeed = min(
            GameConfig.maxScrollSpeed,
            GameConfig.initialScrollSpeed + GameConfig.speedIncreaseRate * CGFloat(elapsedTime)
        )
        spawnInterval = max(
            GameConfig.minWallSpawnInterval,
            GameConfig.wallSpawnInterval - GameConfig.spawnIntervalDecreaseRate * elapsedTime
        )

        // Move walls
        enumerateChildNodes(withName: "wall") { node, _ in
            node.position.x -= self.scrollSpeed * CGFloat(dt)
            if node.position.x < -GameConfig.wallWidth - 10 {
                node.removeFromParent()
            }
        }

        // Spawn walls
        timeSinceLastSpawn += dt
        if timeSinceLastSpawn >= spawnInterval {
            timeSinceLastSpawn = 0
            spawnWall()
        }
    }
}
