import Foundation

public struct Coin: Identifiable, Equatable, Sendable {
    public let id: String
    public var prices: [Price]
    public var marketCaps: [Price]
    public var totalVolumes: [Price]

    public init(id: String, prices: [Price], marketCaps: [Price] = [], totalVolumes: [Price] = []) {
        self.id = id
        self.prices = prices
        self.marketCaps = marketCaps
        self.totalVolumes = totalVolumes
    }
}
