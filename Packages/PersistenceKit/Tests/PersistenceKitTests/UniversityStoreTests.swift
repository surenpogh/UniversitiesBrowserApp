import XCTest
import DomainKit
@testable import PersistenceKit

final class UniversityStoreTests: XCTestCase {

    func test_replaceAndFetch_roundTripsUniversities() async throws {
        let store = makeStore()
        let universities = [
            makeUniversity(name: "B University"),
            makeUniversity(name: "A University", stateProvince: "Dubai")
        ]

        try await store.replace(with: universities, country: "United Arab Emirates")
        let fetched = try await store.universities(country: "United Arab Emirates")

        XCTAssertEqual(fetched, universities)
    }

    func test_replace_overwritesPreviousCache() async throws {
        let store = makeStore()

        try await store.replace(
            with: [makeUniversity(name: "Old University")],
            country: "United Arab Emirates"
        )
        try await store.replace(
            with: [makeUniversity(name: "New University")],
            country: "United Arab Emirates"
        )

        let fetched = try await store.universities(country: "United Arab Emirates")
        XCTAssertEqual(fetched.map(\.name), ["New University"])
    }

    func test_fetch_isScopedToCountry() async throws {
        let store = makeStore()

        try await store.replace(
            with: [makeUniversity(name: "UAE University", country: "United Arab Emirates")],
            country: "United Arab Emirates"
        )
        try await store.replace(
            with: [makeUniversity(name: "Yerevan State University", country: "Armenia")],
            country: "Armenia"
        )

        let fetched = try await store.universities(country: "Armenia")
        XCTAssertEqual(fetched.map(\.name), ["Yerevan State University"])
    }

    func test_fetch_returnsEmptyArrayWhenCacheIsEmpty() async throws {
        let store = makeStore()

        let fetched = try await store.universities(country: "United Arab Emirates")

        XCTAssertTrue(fetched.isEmpty)
    }

    // MARK: - Helpers

    private func makeStore() -> UniversityStore {
        UniversityStore(stack: CoreDataStack(inMemory: true))
    }

    private func makeUniversity(
        name: String,
        country: String = "United Arab Emirates",
        stateProvince: String? = nil
    ) -> University {
        University(
            name: name,
            country: country,
            alphaTwoCode: "AE",
            stateProvince: stateProvince,
            domains: ["\(name.lowercased()).ac.ae"],
            webPages: ["http://example.com"]
        )
    }
}
