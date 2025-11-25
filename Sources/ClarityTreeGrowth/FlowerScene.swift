// Sources/ClarityTreeGrowth/FlowerScene.swift
import SpriteKit

/// SpriteKit scene that renders the animated flower + fireflies.
/// Dark/light behavior is controlled externally via `isDarkMode`.
public class FlowerScene: SKScene {

    // MARK: - Nodes

    private var groundNode: SKSpriteNode!
    private var flowerRoot: SKNode!  // Container for all flower parts
    private var stemNode: SKSpriteNode!
    private var petal1Node: SKSpriteNode!
    private var petal2Node: SKSpriteNode!
    private var bud1Node: SKSpriteNode!
    private var bud2Node: SKSpriteNode!

    // Particle emitters
    private var leftFirefliesEmitter: SKEmitterNode!
    private var rightFirefliesEmitter: SKEmitterNode!

    // Active trait bubble
    private var activeTraitBubble: SKNode?

    // MARK: - Configuration

    /// Overall scale for the flower elements
    private let flowerScale: CGFloat = 0.15
    /// Overall scale for the ground patch
    private let groundScale: CGFloat = 0.08
    /// Downward adjustment to visually eliminate the ground gap
    private let flowerOverlapPoints: CGFloat = 16

    /// Dark mode state – used only for firefly intensity now
    public var isDarkMode: Bool = false {
        didSet {
            if oldValue != isDarkMode {
                print("🌓 Mode changed to: \(isDarkMode ? "DARK" : "LIGHT")")
                applyModeToFireflies()
            }
        }
    }

    // MARK: - Bundle Helper

    private static var resourceBundle: Bundle {
        #if SWIFT_PACKAGE
        return Bundle.module
        #else
        return Bundle(for: FlowerScene.self)
        #endif
    }

    private func createSprite(named name: String, scale: CGFloat) -> SKSpriteNode? {
        guard let image = UIImage(named: name, in: Self.resourceBundle, compatibleWith: nil) else {
            print("❌ Failed to load: \(name)")
            return nil
        }

        let texture = SKTexture(image: image)
        let sprite = SKSpriteNode(texture: texture)
        sprite.setScale(scale)

        print("✅ Loaded: \(name) - Size: \(sprite.size)")
        return sprite
    }

    // MARK: - Setup

    public override func didMove(to view: SKView) {
        super.didMove(to: view)

        // Let SwiftUI provide the background color via .allowsTransparency
        backgroundColor = .clear

        print("🌸 FlowerScene setup - Scene size: \(size)")

        setupGroundAndFlower()
        setupFireflies()
        startSwaying()
        applyModeToFireflies()

        print("🌸 Setup complete!")
    }

    // MARK: - Ground + Flower Setup

    private func setupGroundAndFlower() {

        // Shared baseline (where flower & ground visually meet)
        let baselineY: CGFloat = size.height * 0.23

        // --------------------------
        // Ground (extended full width, same thickness)
        // --------------------------
        guard let groundSprite = createSprite(named: "ground_patch", scale: groundScale) else {
            return
        }

        groundNode = groundSprite
        groundNode.anchorPoint = CGPoint(x: 0.5, y: 0.0)
        groundNode.position = CGPoint(x: frame.midX, y: baselineY)

        // Extend ONLY horizontally, keep height as-is
        let currentWidth  = groundNode.size.width          // after groundScale
        let targetWidth   = size.width * 1.1               // a bit wider than screen
        let extraXScale   = targetWidth / currentWidth

        groundNode.xScale *= extraXScale                   // stretch in X only

        addChild(groundNode)

        print("🌱 Extended ground width from \(currentWidth) → \(groundNode.size.width)")
        print("✅ Ground at: \(groundNode.position), size: \(groundNode.size)")

        // --------------------------
        // Flower root container
        // --------------------------
        flowerRoot = SKNode()
        flowerRoot.name = "flowerRoot"
        flowerRoot.position = CGPoint(x: frame.midX, y: baselineY)
        addChild(flowerRoot)

        print("✅ Flower root initial at: \(flowerRoot.position)")

        // --------------------------
        // Stem
        // --------------------------
        if let sprite = createSprite(named: "flower_stems", scale: flowerScale) {
            stemNode = sprite
            stemNode.anchorPoint = CGPoint(x: 0.5, y: 0.0)
            stemNode.position = .zero
            stemNode.zPosition = 1
            flowerRoot.addChild(stemNode)
        }

        // --------------------------
        // Petal 1
        // --------------------------
        if let sprite = createSprite(named: "flower_petal1", scale: flowerScale) {
            petal1Node = sprite
            petal1Node.anchorPoint = CGPoint(x: 0.5, y: 0.0)
            petal1Node.position = .zero
            petal1Node.zPosition = 2
            flowerRoot.addChild(petal1Node)
        }

        // --------------------------
        // Petal 2
        // --------------------------
        if let sprite = createSprite(named: "flower_petal2", scale: flowerScale) {
            petal2Node = sprite
            petal2Node.anchorPoint = CGPoint(x: 0.5, y: 0.0)
            petal2Node.position = .zero
            petal2Node.zPosition = 2
            flowerRoot.addChild(petal2Node)
        }

        // --------------------------
        // Bud 1
        // --------------------------
        if let sprite = createSprite(named: "flower_bud1", scale: flowerScale) {
            bud1Node = sprite
            bud1Node.anchorPoint = CGPoint(x: 0.5, y: 0.0)
            bud1Node.position = .zero
            bud1Node.zPosition = 3
            flowerRoot.addChild(bud1Node)
        }

        // --------------------------
        // Bud 2
        // --------------------------
        if let sprite = createSprite(named: "flower_bud2", scale: flowerScale) {
            bud2Node = sprite
            bud2Node.anchorPoint = CGPoint(x: 0.5, y: 0.0)
            bud2Node.position = .zero
            bud2Node.zPosition = 3
            flowerRoot.addChild(bud2Node)
        }

        print("🌸 Flower parts added at flowerRoot origin")

        // Sink flower slightly into the ground patch
        flowerRoot.position.y -= flowerOverlapPoints
        print("🔧 Sinking flower by \(flowerOverlapPoints) points → \(flowerRoot.position)")
    }


    // MARK: - Fireflies Setup

    private func setupFireflies() {
        print("🐝 Setting up fireflies...")

        let stemHeight = stemNode?.size.height ?? 200
        let flowerCenterY = flowerRoot.position.y + stemHeight * 0.5

        print("   Flower center Y: \(flowerCenterY)")
        print("   Scene size: \(size)")

        // LEFT FIREFLIES
        let leftEmitter = SKEmitterNode()
        leftEmitter.particleTexture = Self.createSimpleCircleTexture()
        leftEmitter.particleBirthRate = 5
        leftEmitter.particleLifetime = 5
        leftEmitter.particleLifetimeRange = 2
        leftEmitter.position = CGPoint(x: 50, y: flowerCenterY)
        leftEmitter.particlePositionRange = CGVector(dx: 0, dy: 200)
        leftEmitter.particleSpeed = 30
        leftEmitter.particleSpeedRange = 20
        leftEmitter.emissionAngle = 0
        leftEmitter.emissionAngleRange = .pi / 8
        leftEmitter.particleScale = 0.08
        leftEmitter.particleScaleRange = 0.1
        leftEmitter.particleScaleSpeed = 0
        leftEmitter.particleColor = .yellow
        leftEmitter.particleColorBlendFactor = 1.0
        leftEmitter.particleAlpha = 1.0
        leftEmitter.particleAlphaRange = 0.0
        leftEmitter.particleAlphaSpeed = 0
        leftEmitter.zPosition = 100
        leftEmitter.targetNode = self
        leftEmitter.name = "leftFireflies"

        addChild(leftEmitter)
        leftFirefliesEmitter = leftEmitter

        print("✨ Left fireflies at: \(leftEmitter.position)")

        // RIGHT FIREFLIES
        let rightEmitter = SKEmitterNode()
        rightEmitter.particleTexture = Self.createSimpleCircleTexture()
        rightEmitter.particleBirthRate = 5
        rightEmitter.particleLifetime = 5
        rightEmitter.particleLifetimeRange = 2
        rightEmitter.position = CGPoint(x: size.width - 50, y: flowerCenterY)
        rightEmitter.particlePositionRange = CGVector(dx: 0, dy: 200)
        rightEmitter.particleSpeed = 30
        rightEmitter.particleSpeedRange = 20
        rightEmitter.emissionAngle = .pi
        rightEmitter.emissionAngleRange = .pi / 8
        rightEmitter.particleScale = 0.08
        rightEmitter.particleScaleRange = 0.1
        rightEmitter.particleScaleSpeed = 0
        rightEmitter.particleColor = .yellow
        rightEmitter.particleColorBlendFactor = 1.0
        rightEmitter.particleAlpha = 1.0
        rightEmitter.particleAlphaRange = 0.0
        rightEmitter.particleAlphaSpeed = 0
        rightEmitter.zPosition = 100
        rightEmitter.targetNode = self
        rightEmitter.name = "rightFireflies"

        addChild(rightEmitter)
        rightFirefliesEmitter = rightEmitter

        print("✨ Right fireflies at: \(rightEmitter.position)")
    }

    // MARK: - Mode application (only fireflies now)

    private func applyModeToFireflies() {
        let alpha: CGFloat = isDarkMode ? 1.0 : 0.6
        let birthRate: CGFloat = isDarkMode ? 8.0 : 5.0

        leftFirefliesEmitter?.particleAlpha = alpha
        rightFirefliesEmitter?.particleAlpha = alpha
        leftFirefliesEmitter?.particleBirthRate = birthRate
        rightFirefliesEmitter?.particleBirthRate = birthRate

        print("   🐝 Fireflies updated for \(isDarkMode ? "NIGHT" : "DAY") mode")
    }

    // MARK: - Firefly Helpers

    /// Creates a simple solid circle texture for fireflies
    private static func createSimpleCircleTexture() -> SKTexture {
        let size = CGSize(width: 64, height: 64)

        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        guard let context = UIGraphicsGetCurrentContext() else {
            UIGraphicsEndImageContext()
            return SKTexture()
        }

        context.setFillColor(UIColor.white.cgColor)
        let rect = CGRect(origin: .zero, size: size)
        context.fillEllipse(in: rect)

        let image = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        UIGraphicsEndImageContext()

        return SKTexture(image: image)
    }

    // MARK: - Animation

    private func startSwaying() {
        guard flowerRoot != nil else { return }

        let swayAngle: CGFloat = 0.035
        let swayDuration: TimeInterval = 2.5

        let swayLeft = SKAction.rotate(toAngle: -swayAngle, duration: swayDuration)
        swayLeft.timingMode = .easeInEaseOut

        let swayRight = SKAction.rotate(toAngle: swayAngle, duration: swayDuration)
        swayRight.timingMode = .easeInEaseOut

        flowerRoot.run(.repeatForever(.sequence([swayLeft, swayRight])),
                       withKey: "swaying")

        let breatheOut = SKAction.scale(to: 1.02, duration: 2.8)
        let breatheIn = SKAction.scale(to: 0.98, duration: 2.8)

        breatheOut.timingMode = .easeInEaseOut
        breatheIn.timingMode = .easeInEaseOut

        flowerRoot.run(.repeatForever(.sequence([breatheOut, breatheIn])),
                       withKey: "breathing")
    }

    // MARK: - Interaction helpers

    /// Represents a logical "part" of the flower in flowerRoot coordinates.
    private struct TraitHitArea {
        let name: String
        let center: CGPoint   // in flowerRoot space
        let radius: CGFloat   // hit radius
        let trait: String
    }

    /// Build hit areas after we know the stem size.
    private func traitHitAreas() -> [TraitHitArea] {
        guard let stem = stemNode else { return [] }

        // Use stem height to scale our layout
        let h = stem.size.height

        // These positions are hand-tuned to roughly match your artwork.
        return [
            // Top left petal
            TraitHitArea(
                name: "petal1",
                center: CGPoint(x: -0.10 * h, y: 0.80 * h),
                radius: 0.25 * h,
                trait: "Resilience"
            ),
            // Top right petal
            TraitHitArea(
                name: "petal2",
                center: CGPoint(x: 0.15 * h, y: 0.72 * h),
                radius: 0.25 * h,
                trait: "Joy"
            ),
            // Left bud
            TraitHitArea(
                name: "bud1",
                center: CGPoint(x: -0.22 * h, y: 0.50 * h),
                radius: 0.20 * h,
                trait: "Potential"
            ),
            // Right bud
            TraitHitArea(
                name: "bud2",
                center: CGPoint(x: 0.28 * h, y: 0.48 * h),
                radius: 0.20 * h,
                trait: "Growth"
            ),
            // Stem (lower part)
            TraitHitArea(
                name: "stem",
                center: CGPoint(x: 0.0, y: 0.30 * h),
                radius: 0.18 * h,
                trait: "Stability"
            )
        ]
    }

    // MARK: - Touch handling

    public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }

        // Location in the whole scene
        let sceneLocation = touch.location(in: self)

        // Convert into flowerRoot coordinates to test against our hit areas.
        let localInFlower = convert(sceneLocation, to: flowerRoot)

        let areas = traitHitAreas()
        guard !areas.isEmpty else { return }

        // Find the closest hit area within its radius
        var bestArea: TraitHitArea?
        var bestDistanceSq = CGFloat.greatestFiniteMagnitude

        for area in areas {
            let dx = localInFlower.x - area.center.x
            let dy = localInFlower.y - area.center.y
            let d2 = dx * dx + dy * dy
            if d2 < area.radius * area.radius, d2 < bestDistanceSq {
                bestDistanceSq = d2
                bestArea = area
            }
        }

        guard let hit = bestArea else { return }

        // Convert the area's center back into scene coordinates
        let anchorInScene = flowerRoot.convert(hit.center, to: self)
        showTraitBubble(text: hit.trait, at: anchorInScene)
    }

    /// Shows a small rounded "popover" bubble above the given scene-space position.
    private func showTraitBubble(text: String, at anchor: CGPoint) {
        // Remove old bubble if it exists
        if let existing = activeTraitBubble {
            existing.removeAllActions()
            existing.removeFromParent()
        }

        // Bubble node (rounded rect) – smaller than before
        let bubbleSize = CGSize(width: 90, height: 26)
        let bubble = SKShapeNode(rectOf: bubbleSize, cornerRadius: 13)
        bubble.fillColor = UIColor(white: 1.0, alpha: 0.95)
        bubble.strokeColor = UIColor(white: 0.0, alpha: 0.15)
        bubble.lineWidth = 1
        bubble.zPosition = 200

        // Position slightly above the anchor
        let offsetY: CGFloat = 40
        bubble.position = CGPoint(
            x: anchor.x,
            y: anchor.y + offsetY
        )

        // Label (smaller font)
        let label = SKLabelNode(text: text)
        label.fontName = "HelveticaNeue-Medium"
        label.fontSize = 12
        label.fontColor = UIColor.black
        label.verticalAlignmentMode = .center
        label.zPosition = 201

        bubble.addChild(label)
        addChild(bubble)
        activeTraitBubble = bubble

        // Animate: pop in, wait, fade out, then remove
        bubble.alpha = 0.0
        bubble.setScale(0.8)

        let appear = SKAction.group([
            SKAction.scale(to: 1.0, duration: 0.18),
            SKAction.fadeAlpha(to: 1.0, duration: 0.18)
        ])
        appear.timingMode = .easeOut

        let wait = SKAction.wait(forDuration: 1.6)

        let disappear = SKAction.group([
            SKAction.fadeOut(withDuration: 0.25),
            SKAction.scale(to: 0.9, duration: 0.25)
        ])
        disappear.timingMode = .easeIn

        let cleanup = SKAction.run { [weak self, weak bubble] in
            bubble?.removeFromParent()
            if let self, self.activeTraitBubble === bubble {
                self.activeTraitBubble = nil
            }
        }

        bubble.run(.sequence([appear, wait, disappear, cleanup]))
    }
}
