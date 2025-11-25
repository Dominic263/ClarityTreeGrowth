// Sources/ClarityTreeGrowth/FlowerSceneFeature.swift
import ComposableArchitecture

@Reducer
public struct FlowerSceneFeature {

    // MARK: - State

    @ObservableState
    public struct State: Equatable {
        /// Controls dark vs light appearance (and firefly intensity).
        public var isDarkMode: Bool = false

        public init(isDarkMode: Bool = false) {
            self.isDarkMode = isDarkMode
        }
    }

    // MARK: - Action

    public enum Action: BindableAction, Equatable {
        /// For `@BindingState` properties.
        case binding(BindingAction<State>)

        /// User tapped the sun/moon button.
        case toggleModeButtonTapped
    }

    public init() {}

    // MARK: - Reducer

    public var body: some ReducerOf<Self> {
        // Handles all `binding` actions for @BindingState.
        BindingReducer()

        Reduce { state, action in
            switch action {
            case .binding:
                // If you ever want side effects when `isDarkMode` changes,
                // you can react here.
                return .none

            case .toggleModeButtonTapped:
                state.isDarkMode.toggle()
                return .none
            }
        }
    }
}
