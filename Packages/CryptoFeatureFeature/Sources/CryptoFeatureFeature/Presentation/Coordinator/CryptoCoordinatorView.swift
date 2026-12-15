import SwiftUI

/// Root view of the feature: hosts the NavigationStack and the root screen.
public struct CryptoCoordinatorView: View {
    let coordinator: CryptoCoordinator

    public init(coordinator: CryptoCoordinator) {
        self.coordinator = coordinator
    }

    public var body: some View {
        NavigationStack {
            CryptoFeatureView(viewModel: coordinator.rootViewModel)
        }
    }
}
