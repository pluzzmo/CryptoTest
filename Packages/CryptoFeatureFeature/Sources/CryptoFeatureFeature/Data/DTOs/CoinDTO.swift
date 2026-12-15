import Foundation

/// Market chart response. The JSON carries no coin id: it comes from the request.
struct CoinDTO: Decodable, Sendable {
    let prices: [PriceDTO]
    let marketCaps: [PriceDTO]
    let totalVolumes: [PriceDTO]

    private enum CodingKeys: String, CodingKey {
        case prices
        case marketCaps = "market_caps"
        case totalVolumes = "total_volumes"
    }
}

extension CoinDTO {
    func toDomain(id: Coin.ID) -> Coin {
        Coin(
            id: id,
            prices: prices.map { $0.toDomain() },
            marketCaps: marketCaps.map { $0.toDomain() },
            totalVolumes: totalVolumes.map { $0.toDomain() }
        )
    }
}
