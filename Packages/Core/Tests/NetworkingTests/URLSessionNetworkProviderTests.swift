import Foundation
@testable import Networking
import Testing

private struct StubHTTPClient: HTTPClient {
    let handler: @Sendable (URLRequest) throws -> (Data, URLResponse)

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        try handler(request)
    }

    static func responding(status: Int, body: String) -> StubHTTPClient {
        StubHTTPClient { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
            return (Data(body.utf8), response)
        }
    }
}

private struct Item: Decodable, Equatable {
    let id: Int
}

@Suite("URLSessionNetworkProvider")
struct URLSessionNetworkProviderTests {
    private let baseURL = URL(string: "https://api.example.com/api/v3")!

    @Test("Builds the request from base URL, path and query items")
    func buildsRequest() throws {
        let endpoint = Endpoint(path: "coins/bitcoin/market_chart", queryItems: [URLQueryItem(name: "days", value: "1")])

        let request = try endpoint.urlRequest(baseURL: baseURL)

        #expect(request.url?.absoluteString == "https://api.example.com/api/v3/coins/bitcoin/market_chart?days=1")
        #expect(request.httpMethod == "GET")
        #expect(request.value(forHTTPHeaderField: "Accept") == "application/json")
    }

    @Test("Decodes a successful response")
    func decodesSuccess() async throws {
        let provider = URLSessionNetworkProvider(baseURL: baseURL, client: StubHTTPClient.responding(status: 200, body: #"{"id": 7}"#))

        let item: Item = try await provider.request(Endpoint(path: "item"))

        #expect(item == Item(id: 7))
    }

    @Test("Sends the provider's headers with every request")
    func sendsHeaders() async throws {
        let client = StubHTTPClient { request in
            #expect(request.value(forHTTPHeaderField: "x-api-key") == "secret")
            return (Data(#"{"id": 1}"#.utf8), HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!)
        }
        let provider = URLSessionNetworkProvider(baseURL: baseURL, client: client, headers: ["x-api-key": "secret"])

        let _: Item = try await provider.request(Endpoint(path: "item"))
    }

    @Test("Maps non-2xx status codes to httpStatus", arguments: [301, 404, 500])
    func mapsHTTPStatus(status: Int) async {
        let provider = URLSessionNetworkProvider(baseURL: baseURL, client: StubHTTPClient.responding(status: status, body: "{}"))

        await #expect(throws: NetworkError.httpStatus(status)) {
            let _: Item = try await provider.request(Endpoint(path: "item"))
        }
    }

    @Test("HTTP 429 is reported as rateLimited")
    func mapsRateLimit() async {
        let provider = URLSessionNetworkProvider(baseURL: baseURL, client: StubHTTPClient.responding(status: 429, body: ""))

        await #expect(throws: NetworkError.rateLimited) {
            let _: Item = try await provider.request(Endpoint(path: "item"))
        }
    }

    @Test("Maps invalid JSON to a decoding error")
    func mapsDecodingFailure() async {
        let provider = URLSessionNetworkProvider(baseURL: baseURL, client: StubHTTPClient.responding(status: 200, body: "not json"))

        let error = await #expect(throws: NetworkError.self) {
            let _: Item = try await provider.request(Endpoint(path: "item"))
        }
        guard case .decoding = error else {
            Issue.record("Expected .decoding, got \(String(describing: error))")
            return
        }
    }

    @Test("Maps URLError to transport")
    func mapsTransportFailure() async {
        let provider = URLSessionNetworkProvider(baseURL: baseURL, client: StubHTTPClient { _ in throw URLError(.notConnectedToInternet) })

        await #expect(throws: NetworkError.transport(.notConnectedToInternet)) {
            let _: Item = try await provider.request(Endpoint(path: "item"))
        }
    }
}
