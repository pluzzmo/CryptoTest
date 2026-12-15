import CryptoFeatureFeature
import Foundation
import Networking

/// The only place that knows every layer: wires concrete implementations together.
@MainActor
enum CompositionRoot {
    static func makeCryptoCoordinator(bundle: Bundle = .main) -> CryptoCoordinator {
        let provider = URLSessionNetworkProvider(baseURL: apiBaseURL(from: bundle), headers: apiKeyHeader(from: bundle))
        let repository = CryptoFeatureRepositoryImpl(provider: provider)
        return CryptoCoordinator(coinID: "bitcoin", getCryptoFeature: GetCryptoFeatureUseCaseImpl(repository: repository))
    }

    /// Read from Info.plist, which takes it from `API_BASE_URL` in Config/*.xcconfig.
    private static func apiBaseURL(from bundle: Bundle) -> URL {
        guard let value = bundle.object(forInfoDictionaryKey: "APIBaseURL") as? String,
              let url = URL(string: value), url.scheme == "https" else {
            preconditionFailure("APIBaseURL is missing or invalid. Check API_BASE_URL in Config/*.xcconfig.")
        }
        return url
    }

    /// CoinGecko demo key, from `COINGECKO_API_KEY` in Config/Secrets.xcconfig (not committed).
    /// Without it the API still answers, but with a stricter rate limit.
    private static func apiKeyHeader(from bundle: Bundle) -> [String: String] {
        guard let key = bundle.object(forInfoDictionaryKey: "CoinGeckoAPIKey") as? String, !key.isEmpty else { return [:] }
        return ["x-cg-demo-api-key": key]
    }
}
