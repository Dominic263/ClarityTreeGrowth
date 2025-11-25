// Sources/ClarityTreeGrowth/FlowerSceneView.swift
import SwiftUI
import SpriteKit
import ComposableArchitecture

/// SwiftUI wrapper around the SpriteKit `FlowerScene`,
/// driven entirely by a TCA `StoreOf<FlowerSceneFeature>`.
public struct FlowerSceneView: View {
    
    @Bindable public var store: StoreOf<FlowerSceneFeature>
    
    @State private var scene: FlowerScene?
    
    public init(store: StoreOf<FlowerSceneFeature>) {
        self.store = store
    }
    
    public var body: some View {
        ZStack {
            // SwiftUI drives the background color.
            (store.isDarkMode ? Color.black : Color.white)
                .ignoresSafeArea()
            
            GeometryReader { geometry in
                SpriteView(
                    scene: resolvedScene(
                        for: geometry.size,
                        isDarkMode: store.isDarkMode
                    ),
                    options: [.allowsTransparency] // let SwiftUI bg show through
                )
                .ignoresSafeArea()
            }
            
            // Mode toggle at top right
            VStack {
                HStack {
                    Spacer()
                    Button {
                        store.send(.toggleModeButtonTapped)
                    } label: {
                        Image(systemName: store.isDarkMode ? "moon.fill" : "sun.max.fill")
                            .font(.system(size: 24))
                            .foregroundColor(store.isDarkMode ? .white : .orange)
                            .padding(12)
                            .background(
                                Circle()
                                    .fill(store.isDarkMode
                                          ? Color.black.opacity(0.4)
                                          : Color.white.opacity(0.4))
                                    .overlay(
                                        Circle()
                                            .stroke(
                                                store.isDarkMode
                                                ? Color.white.opacity(0.4)
                                                : Color.orange.opacity(0.4),
                                                lineWidth: 1
                                            )
                                    )
                            )
                            .shadow(color: .black.opacity(0.2),
                                    radius: 4, x: 0, y: 2)
                    }
                    .padding(.top, 60)
                    .padding(.trailing, 20)
                }
                Spacer()
            }
        }
        
    }
    
    // Create the scene once and then reuse it, always syncing isDarkMode.
    private func resolvedScene(for size: CGSize, isDarkMode: Bool) -> SKScene {
        if let existing = scene {
            if existing.size != size {
                existing.size = size
            }
            existing.isDarkMode = isDarkMode
            return existing
        } else {
            print("📱 Creating new FlowerScene with size: \(size)")
            let newScene = FlowerScene()
            newScene.size = size
            newScene.scaleMode = .resizeFill
            newScene.isDarkMode = isDarkMode
            scene = newScene
            return newScene
        }
    }
}

// MARK: - Preview

#Preview {
    FlowerSceneView(
        store: Store(
            initialState: FlowerSceneFeature.State()
        ) {
            FlowerSceneFeature()
        }
    )
}
