@testable import CryptoFeatureFeature
import Foundation

struct StubGetCryptoFeature: GetCryptoFeatureUseCase {
    let result: Result<Coin, CoinError>

    func execute(id: Coin.ID, days: Int) async throws(CoinError) -> Coin {
        try result.get()
    }
}

struct StubRepository: CryptoFeatureRepository {
    let result: Result<Coin, CoinError>

    func fetchMarketChart(id: Coin.ID, days: Int) async throws(CoinError) -> Coin {
        try result.get()
    }
}

extension Coin {
    static func fixture(id: String = "bitcoin") -> Coin {
        Coin(id: id, prices: [Price(date: Date(timeIntervalSince1970: 1_779_027_899.041), value: 77953.82550382407)])
    }
}

/// Counts calls, to check that each reload hits the use case again.
actor CountingGetCryptoFeature: GetCryptoFeatureUseCase {
    private(set) var calls = 0

    func execute(id: Coin.ID, days: Int) async throws(CoinError) -> Coin {
        calls += 1
        return .fixture(id: id)
    }
}
