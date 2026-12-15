public protocol GetCryptoFeatureUseCase: Sendable {
    func execute(id: Coin.ID, days: Int) async throws(CoinError) -> Coin
}

public struct GetCryptoFeatureUseCaseImpl: GetCryptoFeatureUseCase {
    private let repository: any CryptoFeatureRepository

    public init(repository: any CryptoFeatureRepository) {
        self.repository = repository
    }

    public func execute(id: Coin.ID, days: Int) async throws(CoinError) -> Coin {
        try await repository.fetchMarketChart(id: id, days: days)
    }
}
