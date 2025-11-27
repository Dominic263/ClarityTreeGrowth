//  TreeSceneView.swift
//  ClarityTreeGrowth

import SwiftUI
import SpriteKit

public struct TreeSceneView: View {

    /// 1.0 = natural fit, 1.3 = 30% larger, etc.
    public var scaleMultiplier: CGFloat

    @State private var scene: TreeScene?
    @State private var isPreloaded = false

    public init(scaleMultiplier: CGFloat = 1.0) {
        self.scaleMultiplier = scaleMultiplier
    }

    public var body: some View {
        ZStack {
            GeometryReader { geometry in
                if isPreloaded {
                    SpriteView(
                        scene: resolvedScene(for: geometry.size),
                        options: [.allowsTransparency]
                    )
                    .ignoresSafeArea()
                } else {
                    // Placeholder behind the spinner
                    Color.clear.ignoresSafeArea()
                }
            }

            if !isPreloaded {
                ProgressView("Growing your tree 😊 ")
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.ultraThinMaterial)
                    )
            }
        }
        .onAppear {
            // Preload once. This uses the static helper in TreeScene.
            guard !isPreloaded else { return }

            TreeScene.preloadTextures {
                DispatchQueue.main.async {
                    isPreloaded = true
                }
            }
        }
    }

    private func resolvedScene(for size: CGSize) -> SKScene {
        if let existing = scene {
            if existing.size != size {
                existing.size = size
            }
            existing.scaleMultiplier = scaleMultiplier
            return existing
        } else {
            let newScene = TreeScene()
            newScene.size = size
            newScene.scaleMode = .resizeFill
            newScene.scaleMultiplier = scaleMultiplier
            scene = newScene
            return newScene
        }
    }
}

// MARK: - Preview

#Preview {
    TreeSceneView(scaleMultiplier: 1.4)
}
