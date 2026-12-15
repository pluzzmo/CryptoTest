import Foundation

/// One `[timestamp_ms, value]` pair from the market chart response.
struct PriceDTO: Decodable, Sendable {
    let timestamp: Double
    let value: Double

    init(from decoder: any Decoder) throws {
        var container = try decoder.unkeyedContainer()
        timestamp = try container.decode(Double.self)
        value = try container.decode(Double.self)
    }
}

extension PriceDTO {
    func toDomain() -> Price {
        Price(date: Date(timeIntervalSince1970: timestamp / 1000), value: value)
    }
}
