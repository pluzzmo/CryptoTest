@testable import CryptoFeatureFeature
import Foundation
import Networking
import Testing

/// Decodes canned JSON the way a real provider would, so DTO decoding and mapping are exercised.
private struct StubNetworkProvider: NetworkProvider {
    var json = "{}"
    var error: NetworkError?

    func request<Response: Decodable & Sendable>(_ endpoint: Endpoint) async throws(NetworkError) -> Response {
        if let error { throw error }
        do {
            return try JSONDecoder().decode(Response.self, from: Data(json.utf8))
        } catch {
            throw .decoding(String(describing: error))
        }
    }
}

private let marketChartJSON = """
{
  "prices": [[1779027899041, 77953.82550382407], [1779028199661, 78052.87543398788]],
  "market_caps": [[1779027899041, 1560631481361.8042], [1779028199661, 1562027330524.267]],
  "total_volumes": [[1779027899041, 18688431751.857048], [1779028199661, 18974828816.446976]]
}
"""

@Suite("CryptoFeatureRepositoryImpl")
struct CryptoFeatureRepositoryImplTests {
    @Test("Maps prices, market caps and volumes to dated points")
    func mapsMarketChart() async throws {
        let repository = CryptoFeatureRepositoryImpl(provider: StubNetworkProvider(json: marketChartJSON))

        let coin = try await repository.fetchMarketChart(id: "bitcoin", days: 30)

        let first = Date(timeIntervalSince1970: 1_779_027_899.041)
        let second = Date(timeIntervalSince1970: 1_779_028_199.661)
        #expect(coin == Coin(
            id: "bitcoin",
            prices: [Price(date: first, value: 77953.82550382407), Price(date: second, value: 78052.87543398788)],
            marketCaps: [Price(date: first, value: 1560631481361.8042), Price(date: second, value: 1562027330524.267)],
            totalVolumes: [Price(date: first, value: 18688431751.857048), Price(date: second, value: 18974828816.446976)]
        ))
    }

    @Test("Maps network errors to domain errors", arguments: [
        (NetworkError.transport(.notConnectedToInternet), CoinError.offline),
        (.transport(.timedOut), .offline),
        (.httpStatus(404), .notFound),
        (.rateLimited, .rateLimited),
        (.httpStatus(500), .unknown),
        (.decoding("bad"), .unknown),
    ])
    func mapsErrors(networkError: NetworkError, expected: CoinError) async {
        let repository = CryptoFeatureRepositoryImpl(provider: StubNetworkProvider(error: networkError))

        await #expect(throws: expected) {
            _ = try await repository.fetchMarketChart(id: "bitcoin", days: 30)
        }
    }

    @Test("Endpoint targets the CoinGecko market chart")
    func endpoint() {
        #expect(CoinEndpoints.marketChart(id: "bitcoin", days: 30) == Endpoint(path: "coins/bitcoin/market_chart", queryItems: [
            URLQueryItem(name: "vs_currency", value: "usd"),
            URLQueryItem(name: "days", value: "30"),
            URLQueryItem(name: "interval", value: "daily"),
            URLQueryItem(name: "precision", value: "2"),
        ]))
    }
}
