//import SpriteKit
//import UIKit
//
///// SpriteKit scene that renders your decomposed tree (trunk, roots, 4 branches, and all leaves).
///// Images live as individual PNGs in the package Resources folder.
//public final class TreeScene: SKScene {
//
//    // MARK: - Root & Main Parts
//
//    private var treeRoot: SKNode?
//
//    private var trunkNode: SKSpriteNode?
//    private var rootsNode: SKSpriteNode?
//
//    private var branch1Node: SKSpriteNode?
//    private var branch2Node: SKSpriteNode?
//    private var branch3Node: SKSpriteNode?
//    private var branch4Node: SKSpriteNode?
//
//    // MARK: - Configuration
//
//    /// Logical canvas size you designed the tree on.
//    /// (If your original layout was 2000×2000, keep this; it only affects scaling.)
//    private let designCanvasSide: CGFloat = 2000
//
//    /// Public so outside code can adjust tree size dynamically.
//    public var scaleMultiplier: CGFloat = 1.0 {
//        didSet {
//            guard scaleMultiplier > 0 else {
//                scaleMultiplier = max(scaleMultiplier, 0.01)
//                return
//            }
//            layoutTree()
//        }
//    }
//
//    // MARK: - Leaf Counts
//
//    private let branchLeafCounts: [String: Int] = [
//        "branch1": 55,
//        "branch2": 55,
//        "branch3": 112,
//        "branch4": 15
//    ]
//
//    // MARK: - Bundle Helper
//
//    internal static var resourceBundle: Bundle {
//        #if SWIFT_PACKAGE
//        return Bundle.module
//        #else
//        return Bundle(for: TreeScene.self)
//        #endif
//    }
//
//    // MARK: - Texture Preload Cache
//
//    private static var preloadedTextures: [String: SKTexture] = [:]
//    private static var didPreload: Bool = false
//
//    /// Preload all PNG textures in the package Resources folder.
//    /// Can be called manually, but `didMove` also triggers it the first time.
//    public static func preloadTextures(
//        in bundle: Bundle? = nil,
//        completion: @escaping () -> Void
//    ) {
//        // Already done
//        if didPreload {
//            completion()
//            return
//        }
//
//        let bundle = bundle ?? resourceBundle
//
//        DispatchQueue.global(qos: .userInitiated).async {
//            var cache: [String: SKTexture] = [:]
//
//            // Find all pngs in the bundle (top-level Resources).
//            if let urls = bundle.urls(forResourcesWithExtension: "png", subdirectory: nil) {
//                for url in urls {
//                    let name = url.deletingPathExtension().lastPathComponent
//                    if let image = UIImage(contentsOfFile: url.path) {
//                        let texture = SKTexture(image: image)
//                        cache[name] = texture
//                    }
//                }
//            }
//
//            DispatchQueue.main.async {
//                preloadedTextures = cache
//                didPreload = true
//                print("📦 Preloaded \(cache.count) textures")
//                completion()
//            }
//        }
//    }
//
//    // MARK: - Sprite Factory
//
//    private func createSprite(named name: String) -> SKSpriteNode? {
//        // 1) Try cached texture
//        if let texture = TreeScene.preloadedTextures[name] {
//            let sprite = SKSpriteNode(texture: texture)
//            sprite.anchorPoint = CGPoint(x: 0.5, y: 0.5)
//            sprite.position = .zero
//            sprite.zPosition = 0
//            return sprite
//        }
//
//        // 2) Fallback direct load (also cached)
//        let bundle = TreeScene.resourceBundle
//        guard let image = UIImage(
//            named: name,
//            in: bundle,
//            compatibleWith: nil
//        ) else {
//            print("❌ Failed to load image named '\(name)'")
//            return nil
//        }
//
//        let texture = SKTexture(image: image)
//        TreeScene.preloadedTextures[name] = texture
//
//        let sprite = SKSpriteNode(texture: texture)
//        sprite.anchorPoint = CGPoint(x: 0.5, y: 0.5)
//        sprite.position = .zero
//        sprite.zPosition = 0
//
//        print("✅ Loaded '\(name)' with size \(sprite.size)")
//        return sprite
//    }
//
//    // MARK: - Lifecycle
//
//    public override func didMove(to view: SKView) {
//        super.didMove(to: view)
//        backgroundColor = .clear
//
//        // Ensure textures are preloaded once, then build the tree.
//        if !TreeScene.didPreload {
//            TreeScene.preloadTextures { [weak self] in
//                guard let self else { return }
//                if self.treeRoot == nil {
//                    self.setupTree()
//                }
//                self.layoutTree()
//            }
//        } else {
//            if treeRoot == nil {
//                setupTree()
//            }
//            layoutTree()
//        }
//    }
//
//    public override func didChangeSize(_ oldSize: CGSize) {
//        super.didChangeSize(oldSize)
//        layoutTree()
//    }
//
//    // MARK: - Setup
//
//    private func setupTree() {
//        removeAllChildren()
//
//        let root = SKNode()
//        root.name = "treeRoot"
//
//        // Trunk + Roots
//        if let trunk = createSprite(named: "trunk") {
//            trunkNode = trunk
//            trunk.zPosition = 10
//            root.addChild(trunk)
//        }
//
//        if let roots = createSprite(named: "roots") {
//            rootsNode = roots
//            roots.zPosition = 12
//            root.addChild(roots)
//        }
//
//        // Branches
//        if let b1 = createSprite(named: "branch1") {
//            branch1Node = b1
//            b1.zPosition = 20
//            root.addChild(b1)
//        }
//        if let b2 = createSprite(named: "branch2") {
//            branch2Node = b2
//            b2.zPosition = 21
//            root.addChild(b2)
//        }
//        if let b3 = createSprite(named: "branch3") {
//            branch3Node = b3
//            b3.zPosition = 22
//            root.addChild(b3)
//        }
//        if let b4 = createSprite(named: "branch4") {
//            branch4Node = b4
//            b4.zPosition = 23
//            root.addChild(b4)
//        }
//
//        // Leaves
//        addLeaves(forBranchNamed: "branch1", baseZ: 30, to: root)
//        addLeaves(forBranchNamed: "branch2", baseZ: 40, to: root)
//        addLeaves(forBranchNamed: "branch3", baseZ: 50, to: root)
//        addLeaves(forBranchNamed: "branch4", baseZ: 60, to: root)
//
//        treeRoot = root
//        addChild(root)
//    }
//
//    private func addLeaves(forBranchNamed baseName: String, baseZ: CGFloat, to root: SKNode) {
//        guard let count = branchLeafCounts[baseName] else { return }
//
//        for index in 1...count {
//            let name = "\(baseName)_leaf\(index)"
//            guard let leafSprite = createSprite(named: name) else { continue }
//            leafSprite.zPosition = baseZ + CGFloat(index) * 0.01
//            root.addChild(leafSprite)
//        }
//
//        print("🍃 Added \(count) leaves for \(baseName)")
//    }
//
//    // MARK: - Layout
//
//    private func layoutTree() {
//        guard let root = treeRoot else { return }
//        guard size.width > 0, size.height > 0 else { return }
//
//        let targetSide = min(size.width, size.height) * 0.9
//        let baseScale = targetSide / designCanvasSide
//        let finalScale = baseScale * scaleMultiplier
//
//        root.setScale(finalScale)
//        root.position = CGPoint(x: size.width / 2, y: size.height / 2)
//
//        print("🌳 layoutTree → finalScale: \(finalScale)")
//    }
//}
