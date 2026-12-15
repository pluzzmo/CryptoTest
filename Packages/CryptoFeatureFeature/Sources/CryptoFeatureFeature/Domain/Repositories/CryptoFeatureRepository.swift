public protocol CryptoFeatureRepository: Sendable {
    func fetchMarketChart(id: Coin.ID, days: Int) async throws(CoinError) -> Coin
}
