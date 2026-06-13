import XCTest
@testable import NetworkKit

final class EndpointTests: XCTestCase {

    func test_urlRequest_buildsExpectedURL() throws {
        let endpoint = Endpoint(
            baseURL: URL(string: "http://universities.hipolabs.com")!,
            path: "search",
            queryItems: [URLQueryItem(name: "country", value: "United Arab Emirates")]
        )

        let request = try endpoint.urlRequest()

        XCTAssertEqual(
            request.url?.absoluteString,
            "http://universities.hipolabs.com/search?country=United%20Arab%20Emirates"
        )
        XCTAssertEqual(request.httpMethod, "GET")
    }

    func test_urlRequest_withoutQueryItems_omitsQuestionMark() throws {
        let endpoint = Endpoint(
            baseURL: URL(string: "https://example.com")!,
            path: "search"
        )

        let request = try endpoint.urlRequest()

        XCTAssertEqual(request.url?.absoluteString, "https://example.com/search")
    }

    func test_urlRequest_setsHeaders() throws {
        let endpoint = Endpoint(
            baseURL: URL(string: "https://example.com")!,
            path: "search",
            headers: ["Accept": "application/json"]
        )

        let request = try endpoint.urlRequest()

        XCTAssertEqual(request.value(forHTTPHeaderField: "Accept"), "application/json")
    }
}
