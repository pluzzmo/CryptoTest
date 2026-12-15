import Observation

@MainActor
@Observable
final class CryptoFeatureViewModel {
    enum State: Equatable {
        case idle
        case loading
        case loaded(Coin)
        case failed(CoinError)
    }

    /// The series shown in the chart.
    enum Metric: String, CaseIterable, Identifiable {
        case price = "Price"
        case marketCap = "Market cap"
        case volume = "Volume"

        var id: Self { self }

        func values(in coin: Coin) -> [Price] {
            switch self {
            case .price: coin.prices
            case .marketCap: coin.marketCaps
            case .volume: coin.totalVolumes
            }
        }
    }

    private(set) var state: State = .idle
    /// Changing it reloads the data (the view keys its `.task` on it).
    var metric: Metric = .price
    /// Bumped by `retry()`; part of the view's `.task` key, so a retry cancels any load in flight.
    private(set) var attempt = 0

    let id: Coin.ID
    let days: Int
    private let getCryptoFeature: any GetCryptoFeatureUseCase

    init(id: Coin.ID, days: Int = 30, getCryptoFeature: any GetCryptoFeatureUseCase) {
        self.id = id
        self.days = days
        self.getCryptoFeature = getCryptoFeature
    }

    func retry() {
        attempt += 1
    }

    func load() async {
        state = .loading
        do {
            state = .loaded(try await getCryptoFeature.execute(id: id, days: days))
        } catch {
            // A newer load replaced this one; leave the state to it.
            guard !Task.isCancelled else { return }
            state = .failed(error)
        }
    }
}
