import XCTest
@testable import NetworkKit

final class URLSessionHTTPClientTests: XCTestCase {

    override func tearDown() {
        URLProtocolStub.stub = nil
        super.tearDown()
    }

    func test_send_deliversDataOn200() async throws {
        let expected = Data(#"[{"name":"Test"}]"#.utf8)
        URLProtocolStub.stub = .init(data: expected, statusCode: 200, error: nil)

        let (data, response) = try await makeClient().send(anyEndpoint())

        XCTAssertEqual(data, expected)
        XCTAssertEqual(response.statusCode, 200)
    }

    func test_send_throwsOnNon2xxStatus() async {
        URLProtocolStub.stub = .init(data: Data(), statusCode: 500, error: nil)

        do {
            _ = try await makeClient().send(anyEndpoint())
            XCTFail("Expected unacceptableStatus error")
        } catch let error as NetworkError {
            XCTAssertEqual(error, .unacceptableStatus(code: 500))
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    func test_send_throwsTransportErrorOnConnectionFailure() async {
        URLProtocolStub.stub = .init(
            data: nil,
            statusCode: nil,
            error: URLError(.notConnectedToInternet)
        )

        do {
            _ = try await makeClient().send(anyEndpoint())
            XCTFail("Expected transport error")
        } catch let error as NetworkError {
            guard case .transport = error else {
                return XCTFail("Expected .transport, got \(error)")
            }
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    func test_sendDecoding_throwsDecodingErrorOnMalformedJSON() async {
        URLProtocolStub.stub = .init(data: Data("not json".utf8), statusCode: 200, error: nil)

        do {
            _ = try await makeClient().send(anyEndpoint(), decodingTo: [String].self)
            XCTFail("Expected decoding error")
        } catch let error as NetworkError {
            guard case .decoding = error else {
                return XCTFail("Expected .decoding, got \(error)")
            }
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    // MARK: - Helpers

    private func makeClient() -> URLSessionHTTPClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [URLProtocolStub.self]
        return URLSessionHTTPClient(session: URLSession(configuration: configuration))
    }

    private func anyEndpoint() -> Endpoint {
        Endpoint(baseURL: URL(string: "https://example.com")!, path: "search")
    }
}

// MARK: - URLProtocolStub

private final class URLProtocolStub: URLProtocol {

    struct Stub {
        let data: Data?
        let statusCode: Int?
        let error: Error?
    }

    static var stub: Stub?

    override class func canInit(with request: URLRequest) -> Bool { true }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let stub = Self.stub else {
            client?.urlProtocolDidFinishLoading(self)
            return
        }

        if let error = stub.error {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }

        if let statusCode = stub.statusCode, let url = request.url {
            let response = HTTPURLResponse(
                url: url,
                statusCode: statusCode,
                httpVersion: nil,
                headerFields: nil
            )!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        }

        if let data = stub.data {
            client?.urlProtocol(self, didLoad: data)
        }

        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
