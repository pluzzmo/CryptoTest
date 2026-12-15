@testable import CryptoFeatureFeature
import Foundation
import Testing

@MainActor
@Suite("CryptoFeatureViewModel")
struct CryptoFeatureViewModelTests {
    @Test("Loads the coin")
    func loads() async {
        let sut = CryptoFeatureViewModel(id: "bitcoin", getCryptoFeature: StubGetCryptoFeature(result: .success(.fixture())))

        await sut.load()

        #expect(sut.state == .loaded(.fixture()))
    }

    @Test("Shows the domain error on failure")
    func fails() async {
        let sut = CryptoFeatureViewModel(id: "bitcoin", getCryptoFeature: StubGetCryptoFeature(result: .failure(.rateLimited)))

        await sut.load()

        #expect(sut.state == .failed(.rateLimited))
    }

    @Test("Each load fetches fresh data")
    func reloadFetchesAgain() async {
        let useCase = CountingGetCryptoFeature()
        let sut = CryptoFeatureViewModel(id: "bitcoin", getCryptoFeature: useCase)

        await sut.load()
        sut.metric = .volume
        await sut.load()

        #expect(await useCase.calls == 2)
    }

    @Test("Retry changes the load key, so the view restarts its task")
    func retryBumpsAttempt() {
        let sut = CryptoFeatureViewModel(id: "bitcoin", getCryptoFeature: StubGetCryptoFeature(result: .success(.fixture())))

        sut.retry()

        #expect(sut.attempt == 1)
    }

    @Test("Each metric picks its own series")
    func metricSeries() {
        let date = Date(timeIntervalSince1970: 0)
        let coin = Coin(
            id: "bitcoin",
            prices: [Price(date: date, value: 1)],
            marketCaps: [Price(date: date, value: 2)],
            totalVolumes: [Price(date: date, value: 3)]
        )

        #expect(CryptoFeatureViewModel.Metric.price.values(in: coin).map(\.value) == [1])
        #expect(CryptoFeatureViewModel.Metric.marketCap.values(in: coin).map(\.value) == [2])
        #expect(CryptoFeatureViewModel.Metric.volume.values(in: coin).map(\.value) == [3])
    }
}
