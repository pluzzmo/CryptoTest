@testable import CryptoFeatureFeature
import Testing

@MainActor
@Suite("CryptoCoordinator")
struct CryptoCoordinatorTests {
    @Test("Builds the root screen for the configured coin")
    func buildsRootViewModel() {
        let coordinator = CryptoCoordinator(coinID: "ethereum", getCryptoFeature: StubGetCryptoFeature(result: .success(.fixture())))

        let viewModel = coordinator.rootViewModel

        #expect(viewModel.id == "ethereum")
        #expect(viewModel.state == .idle)
    }
}
