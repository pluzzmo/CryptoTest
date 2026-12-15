import Networking

public struct CryptoFeatureRepositoryImpl: CryptoFeatureRepository {
    private let provider: any NetworkProvider

    public init(provider: any NetworkProvider) {
        self.provider = provider
    }

    public func fetchMarketChart(id: Coin.ID, days: Int) async throws(CoinError) -> Coin {
        do {
            let dto: CoinDTO = try await provider.request(CoinEndpoints.marketChart(id: id, days: days))
            return dto.toDomain(id: id)
        } catch {
            throw CoinError(error)
        }
    }
}

extension CoinError {
    init(_ error: NetworkError) {
        switch error {
        case .transport(.notConnectedToInternet), .transport(.networkConnectionLost), .transport(.timedOut):
            self = .offline
        case .httpStatus(404):
            self = .notFound
        case .rateLimited:
            self = .rateLimited
        default:
            self = .unknown
        }
    }
}
