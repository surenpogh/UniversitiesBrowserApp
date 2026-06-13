import XCTest
import DomainKit
import NetworkKit
@testable import PersistenceKit

final class DefaultUniversityRepositoryTests: XCTestCase {

    private let country = "United Arab Emirates"

    func test_load_onNetworkSuccess_returnsNetworkOriginAndUpdatesCache() async throws {
        let store = StoreSpy()
        let repository = makeRepository(
            client: HTTPClientStub(result: .success(sampleJSON())),
            store: store
        )

        let result = try await repository.loadUniversities(country: country)

        XCTAssertEqual(result.origin, .network)
        XCTAssertEqual(result.universities.map(\.name), ["United Arab Emirates University"])
        let replaced = await store.replacedUniversities
        XCTAssertEqual(replaced?.map(\.name), ["United Arab Emirates University"])
    }

    func test_load_onNetworkFailure_fallsBackToCache() async throws {
        let cached = [makeUniversity(name: "Cached University")]
        let store = StoreSpy(stubbedUniversities: cached)
        let repository = makeRepository(
            client: HTTPClientStub(result: .failure(NetworkError.transport("offline"))),
            store: store
        )

        let result = try await repository.loadUniversities(country: country)

        XCTAssertEqual(result.origin, .cache)
        XCTAssertEqual(result.universities, cached)
    }

    func test_load_onNetworkFailureAndEmptyCache_throwsNetworkError() async {
        let repository = makeRepository(
            client: HTTPClientStub(result: .failure(NetworkError.transport("offline"))),
            store: StoreSpy()
        )

        do {
            _ = try await repository.loadUniversities(country: country)
            XCTFail("Expected the network error to propagate")
        } catch let error as NetworkError {
            guard case .transport = error else {
                return XCTFail("Expected .transport, got \(error)")
            }
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    func test_refresh_onNetworkFailure_throwsWithoutCacheFallback() async {
        let store = StoreSpy(stubbedUniversities: [makeUniversity(name: "Cached University")])
        let repository = makeRepository(
            client: HTTPClientStub(result: .failure(NetworkError.transport("offline"))),
            store: store
        )

        do {
            _ = try await repository.refreshUniversities(country: country)
            XCTFail("Refresh must not fall back to the cache")
        } catch {}
    }

    func test_load_succeedsEvenIfCacheWriteFails() async throws {
        let store = StoreSpy(replaceError: NSError(domain: "test", code: 1))
        let repository = makeRepository(
            client: HTTPClientStub(result: .success(sampleJSON())),
            store: store
        )

        let result = try await repository.loadUniversities(country: country)

        XCTAssertEqual(result.origin, .network)
        XCTAssertEqual(result.universities.count, 1)
    }

    // MARK: - Helpers

    private func makeRepository(client: HTTPClient, store: UniversityStoring) -> DefaultUniversityRepository {
        DefaultUniversityRepository(
            httpClient: client,
            store: store,
            baseURL: URL(string: "http://universities.hipolabs.com")!
        )
    }

    private func sampleJSON() -> Data {
        Data("""
        [
            {
                "name": "United Arab Emirates University",
                "country": "United Arab Emirates",
                "alpha_two_code": "AE",
                "state-province": null,
                "domains": ["uaeu.ac.ae"],
                "web_pages": ["http://www.uaeu.ac.ae/"]
            }
        ]
        """.utf8)
    }

    private func makeUniversity(name: String) -> University {
        University(
            name: name,
            country: country,
            alphaTwoCode: "AE",
            stateProvince: nil,
            domains: [],
            webPages: []
        )
    }
}

// MARK: - Test doubles

private struct HTTPClientStub: HTTPClient {

    let result: Result<Data, Error>

    func send(_ endpoint: Endpoint) async throws -> (data: Data, response: HTTPURLResponse) {
        let data = try result.get()
        let response = HTTPURLResponse(
            url: URL(string: "http://universities.hipolabs.com/search")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!
        return (data, response)
    }
}

private actor StoreSpy: UniversityStoring {

    private let stubbedUniversities: [University]
    private let replaceError: Error?
    private(set) var replacedUniversities: [University]?

    init(stubbedUniversities: [University] = [], replaceError: Error? = nil) {
        self.stubbedUniversities = stubbedUniversities
        self.replaceError = replaceError
    }

    func universities(country: String) async throws -> [University] {
        stubbedUniversities
    }

    func replace(with universities: [University], country: String) async throws {
        if let replaceError {
            throw replaceError
        }
        replacedUniversities = universities
    }
}
