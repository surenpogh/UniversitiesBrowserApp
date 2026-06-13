import Foundation

public protocol HTTPClient: Sendable {
    func send(_ endpoint: Endpoint) async throws -> (data: Data, response: HTTPURLResponse)
}

public extension HTTPClient {

    func send<T: Decodable>(
        _ endpoint: Endpoint,
        decodingTo type: T.Type,
        decoder: JSONDecoder = JSONDecoder()
    ) async throws -> T {
        let (data, _) = try await send(endpoint)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decoding(String(describing: error))
        }
    }
}

public final class URLSessionHTTPClient: HTTPClient, @unchecked Sendable {

    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func send(_ endpoint: Endpoint) async throws -> (data: Data, response: HTTPURLResponse) {
        let request = try endpoint.urlRequest()

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw NetworkError.transport(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw NetworkError.unacceptableStatus(code: httpResponse.statusCode)
        }
        return (data, httpResponse)
    }
}
