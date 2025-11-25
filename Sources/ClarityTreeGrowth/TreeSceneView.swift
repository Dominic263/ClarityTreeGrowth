//
//  TreeSceneView.swift
//  ClarityTreeGrowth
//
//  Created by ChatGPT on 11/25/25.
//

import SwiftUI
import SpriteKit

public struct TreeSceneView: View {

    /// Controls how big the tree is rendered.
    /// 1.0 = natural fit, 1.3 = 30% larger, etc.
    public var scaleMultiplier: CGFloat

    @State private var scene: TreeScene?

    public init(scaleMultiplier: CGFloat = 1.0) {
        self.scaleMultiplier = scaleMultiplier
    }

    public var body: some View {
        GeometryReader { geometry in
            SpriteView(
                scene: resolvedScene(for: geometry.size),
                options: [.allowsTransparency]
            )
            .ignoresSafeArea()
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
    TreeSceneView(scaleMultiplier: 1.5)
}
