import Observation

/// Owns navigation state and builds each screen's view model.
@MainActor
@Observable
public final class CryptoCoordinator {
    // Single screen for now: add Route cases and a `path` when a second screen exists.

    let rootViewModel: CryptoFeatureViewModel

    public init(coinID: Coin.ID, getCryptoFeature: any GetCryptoFeatureUseCase) {
        rootViewModel = CryptoFeatureViewModel(id: coinID, getCryptoFeature: getCryptoFeature)
    }
}
