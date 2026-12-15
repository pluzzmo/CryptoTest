import Foundation
import Networking

enum CoinEndpoints {
    /// CoinGecko `GET /coins/{id}/market_chart`: one USD point per day over the last `days` days.
    /// https://docs.coingecko.com/demo/reference/coins-id-market-chart
    static func marketChart(id: Coin.ID, days: Int) -> Endpoint {
        Endpoint(path: "coins/\(id)/market_chart", queryItems: [
            URLQueryItem(name: "vs_currency", value: "usd"),
            URLQueryItem(name: "days", value: String(days)),
            URLQueryItem(name: "interval", value: "daily"),
            URLQueryItem(name: "precision", value: "2"),
        ])
    }
}
