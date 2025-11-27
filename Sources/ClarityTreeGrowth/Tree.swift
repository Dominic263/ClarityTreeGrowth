import SpriteKit
import UIKit

public final class TreeScene: SKScene {

    // MARK: - Public Callback
    public var onReady: (() -> Void)?

    // MARK: - Root Node
    private var treeRoot = SKNode()

    // MARK: - Config
    private let designCanvasSide: CGFloat = 2000
    public var scaleMultiplier: CGFloat = 1.0 {
        didSet { layoutTree() }
    }

    private let branchLeafCounts: [String: Int] = [
        "branch1": 55,
        "branch2": 55,
        "branch3": 112,
        "branch4": 15
    ]

    // MARK: - Bundle Helper
    internal static var resourceBundle: Bundle {
        #if SWIFT_PACKAGE
        return Bundle.module
        #else
        return Bundle(for: TreeScene.self)
        #endif
    }

    // MARK: - Preloaded Textures
    private static var cachedTextures: [String: SKTexture] = [:]
    private static var didPreload = false

    public static func preloadTextures(completion: @escaping () -> Void) {
        if didPreload {
            completion()
            return
        }

        let bundle = resourceBundle

        DispatchQueue.global(qos: .userInitiated).async {
            var tmp: [String: SKTexture] = [:]

            if let urls = bundle.urls(forResourcesWithExtension: "png", subdirectory: nil) {
                for url in urls {
                    let name = url.deletingPathExtension().lastPathComponent
                    if let img = UIImage(contentsOfFile: url.path) {
                        tmp[name] = SKTexture(image: img)
                    }
                }
            }

            DispatchQueue.main.async {
                cachedTextures = tmp
                didPreload = true
                print("📦 Preloaded \(tmp.count) textures.")
                completion()
            }
        }
    }

    // MARK: - Texture Helpers
    private func texture(named name: String) -> SKTexture? {
        if let t = TreeScene.cachedTextures[name] { return t }

        let bundle = TreeScene.resourceBundle
        guard let img = UIImage(named: name, in: bundle, compatibleWith: nil) else {
            print("❌ Missing texture: \(name)")
            return nil
        }

        let tex = SKTexture(image: img)
        TreeScene.cachedTextures[name] = tex
        return tex
    }

    private func sprite(named name: String) -> SKSpriteNode? {
        guard let tex = texture(named: name) else { return nil }

        let s = SKSpriteNode(texture: tex)
        s.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        s.position = .zero

        // Key performance settings
        s.isPaused = false
        s.isUserInteractionEnabled = false

        return s
    }

    // MARK: - Lifecycle
    public override func didMove(to view: SKView) {
        backgroundColor = .clear

        // Important view-level optimizations
        view.ignoresSiblingOrder = false
        view.shouldCullNonVisibleNodes = true
        view.allowsTransparency = true

        if !TreeScene.didPreload {
            TreeScene.preloadTextures { [weak self] in
                self?.beginBuildingTree()
            }
        } else {
            beginBuildingTree()
        }
    }

    public override func didChangeSize(_ oldSize: CGSize) {
        layoutTree()
    }

    // MARK: - Build Tree (Batched)
    private func beginBuildingTree() {
        removeAllChildren()
        addChild(treeRoot)
        treeRoot.position = CGPoint(x: size.width / 2, y: size.height / 2)

        Task.detached { [weak self] in
            await self?.buildTreeAsync()
        }
    }

    private func buildTreeAsync() async {
        guard !Task.isCancelled else { return }

        var batchNodes: [SKNode] = []

        // 1. Trunk + roots
        ["trunk", "roots"].forEach {
            if let s = sprite(named: $0) {
                s.zPosition = 10
                batchNodes.append(s)
            }
        }

        // 2. Branches
        let branches = ["branch1","branch2","branch3","branch4"]
        for (i, name) in branches.enumerated() {
            if let s = sprite(named: name) {
                s.zPosition = CGFloat(20+i)
                batchNodes.append(s)
            }
        }

        // 3. Leaves
        for (branch, count) in branchLeafCounts {
            for i in 1...count {
                let name = "\(branch)_leaf\(i)"
                if let leaf = sprite(named: name) {
                    leaf.zPosition = 100 + CGFloat(i) * 0.01
                    batchNodes.append(leaf)
                }
            }
        }

        // Add nodes in small batches
        let chunkSize = 12
        for chunk in batchNodes.chunked(into: chunkSize) {
            await MainActor.run {
                chunk.forEach { treeRoot.addChild($0) }
                layoutTree()
            }
            try? await Task.sleep(nanoseconds: 3_000_000)
        }

        await MainActor.run {
            print("🌳 Finished building tree")
            onReady?()
        }
    }

    // MARK: - Layout
    private func layoutTree() {
        let targetSide = min(size.width, size.height) * 0.9
        let baseScale = targetSide / designCanvasSide
        let final = baseScale * scaleMultiplier

        treeRoot.setScale(final)
        treeRoot.position = CGPoint(x: size.width/2, y: size.height/2)
    }
}

// MARK: Helper
private extension Array {
    func chunked(into size: Int) -> [[Element]] {
        guard size > 0 else { return [self] }
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0 ..< Swift.min($0 + size, count)])
        }
    }
}
