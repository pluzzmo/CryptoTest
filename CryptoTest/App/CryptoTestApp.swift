import CryptoFeatureFeature
import SwiftUI

@main
struct CryptoTestApp: App {
    @State private var coordinator = CompositionRoot.makeCryptoCoordinator()

    var body: some Scene {
        WindowGroup {
            CryptoCoordinatorView(coordinator: coordinator)
        }
    }
}
