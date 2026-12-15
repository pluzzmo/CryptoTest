@testable import CryptoFeatureFeature
import Testing

@Suite("GetCryptoFeatureUseCase")
struct GetCryptoFeatureUseCaseTests {
    @Test("Returns the repository's coin")
    func returnsCoin() async throws {
        let sut = GetCryptoFeatureUseCaseImpl(repository: StubRepository(result: .success(.fixture())))

        #expect(try await sut.execute(id: "bitcoin", days: 30) == .fixture())
    }

    @Test("Forwards repository errors")
    func forwardsError() async {
        let sut = GetCryptoFeatureUseCaseImpl(repository: StubRepository(result: .failure(.offline)))

        await #expect(throws: CoinError.offline) {
            _ = try await sut.execute(id: "bitcoin", days: 30)
        }
    }
}
