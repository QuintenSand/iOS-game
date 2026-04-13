import SpriteKit

/// Central configuration for Gap Runner.
/// Tweak these values to tune difficulty, visuals, and layout.
struct GameConfig {

    // MARK: - Lanes
    static let laneCount = 3

    // MARK: - Player
    static let playerSize = CGSize(width: 36, height: 36)
    static let playerCornerRadius: CGFloat = 8
    static let playerColor = SKColor(red: 0.30, green: 0.85, blue: 0.65, alpha: 1.0) // mint green
    static let laneSwitchDuration: TimeInterval = 0.1

    // MARK: - Walls
    static let wallColor = SKColor(red: 0.25, green: 0.25, blue: 0.35, alpha: 1.0)
    static let gapHeightMultiplier: CGFloat = 1.15 // gap = lane height * this
    static let wallSpawnInterval: TimeInterval = 1.6 // seconds between walls (initial)
    static let minWallSpawnInterval: TimeInterval = 0.7
    static let wallWidth: CGFloat = 40

    // MARK: - Speed & Difficulty
    static let initialScrollSpeed: CGFloat = 220  // points per second
    static let maxScrollSpeed: CGFloat = 550
    static let speedIncreaseRate: CGFloat = 4.0    // points/sec gained per second of play
    static let spawnIntervalDecreaseRate: Double = 0.015 // seconds less per second of play

    // MARK: - Scoring
    static let pointsPerWall = 1

    // MARK: - Colors
    static let backgroundColor = SKColor(red: 0.10, green: 0.10, blue: 0.16, alpha: 1.0) // dark navy
    static let laneLineColor = SKColor(red: 0.20, green: 0.20, blue: 0.28, alpha: 1.0)
    static let scoreColor = SKColor.white
    static let titleColor = SKColor.white
    static let subtitleColor = SKColor(red: 0.6, green: 0.6, blue: 0.7, alpha: 1.0)

    // MARK: - Layout
    static let playerXRatio: CGFloat = 0.15 // how far from left edge (fraction of width)
}
