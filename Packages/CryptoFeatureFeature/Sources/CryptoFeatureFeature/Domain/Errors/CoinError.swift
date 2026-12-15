public enum CoinError: Error, Equatable, Sendable {
    case offline
    case notFound
    /// The server is throttling requests; retrying shortly should work.
    case rateLimited
    case unknown
}
