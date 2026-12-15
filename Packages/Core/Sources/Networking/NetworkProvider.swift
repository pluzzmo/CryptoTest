import Foundation

public enum NetworkError: Error, Equatable {
    case invalidURL
    case transport(URLError.Code)
    case invalidResponse
    case httpStatus(Int)
    /// HTTP 429: too many requests.
    case rateLimited
    case decoding(String)
}

/// The transport seam: `URLSession` in the app, a stub in tests.
public protocol HTTPClient: Sendable {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: HTTPClient {
    public func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        try await data(for: request, delegate: nil)
    }
}

/// Executes endpoints and decodes their responses. Every network call goes through a provider.
public protocol NetworkProvider: Sendable {
    func request<Response: Decodable & Sendable>(_ endpoint: Endpoint) async throws(NetworkError) -> Response
}

public struct URLSessionNetworkProvider: NetworkProvider {
    private let baseURL: URL
    private let client: any HTTPClient
    private let decoder: JSONDecoder
    /// Sent with every request, e.g. an API key header.
    private let headers: [String: String]

    public init(
        baseURL: URL,
        client: any HTTPClient = URLSession.shared,
        decoder: JSONDecoder = JSONDecoder(),
        headers: [String: String] = [:]
    ) {
        self.baseURL = baseURL
        self.client = client
        self.decoder = decoder
        self.headers = headers
    }

    public func request<Response: Decodable & Sendable>(_ endpoint: Endpoint) async throws(NetworkError) -> Response {
        var request = try endpoint.urlRequest(baseURL: baseURL)
        for (field, value) in headers { request.setValue(value, forHTTPHeaderField: field) }
        let (data, response) = try await send(request)
        if response.statusCode == 429 { throw .rateLimited }
        guard (200..<300).contains(response.statusCode) else { throw .httpStatus(response.statusCode) }
        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw .decoding(String(describing: error))
        }
    }

    private func send(_ request: URLRequest) async throws(NetworkError) -> (Data, HTTPURLResponse) {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await client.data(for: request)
        } catch let error as URLError {
            throw .transport(error.code)
        } catch {
            throw .transport(.unknown)
        }
        guard let http = response as? HTTPURLResponse else { throw .invalidResponse }
        return (data, http)
    }
}
