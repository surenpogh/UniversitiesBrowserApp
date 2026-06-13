import XCTest
import DomainKit
@testable import DetailsFeature

@MainActor
final class DetailsPresenterTests: XCTestCase {

    func test_refresh_onSuccess_updatesUniversity() async {
        let original = makeUniversity(name: "Old Name", stateProvince: nil)
        let updated = makeUniversity(name: "Old Name", stateProvince: "Dubai")
        let presenter = makeSUT(university: original, refreshResult: .success(updated))

        await presenter.refresh()

        XCTAssertEqual(presenter.university, updated)
        XCTAssertNil(presenter.infoMessage)
        XCTAssertFalse(presenter.isRefreshing)
    }

    func test_refresh_whenItemDisappearsFromResults_keepsDataAndInforms() async {
        let original = makeUniversity(name: "Removed University", stateProvince: nil)
        let presenter = makeSUT(university: original, refreshResult: .success(nil))

        await presenter.refresh()

        XCTAssertEqual(presenter.university, original)
        XCTAssertNotNil(presenter.infoMessage)
    }

    func test_refresh_onFailure_keepsDataAndInforms() async {
        let original = makeUniversity(name: "Stable University", stateProvince: nil)
        let presenter = makeSUT(university: original, refreshResult: .failure(AnyError()))

        await presenter.refresh()

        XCTAssertEqual(presenter.university, original)
        XCTAssertNotNil(presenter.infoMessage)
        XCTAssertFalse(presenter.isRefreshing)
    }

    // MARK: - Helpers

    private func makeSUT(
        university: University,
        refreshResult: Result<University?, Error>
    ) -> DetailsPresenter {
        let refresher = RefresherStub(result: refreshResult)
        let interactor = DetailsInteractor(universityID: university.id, refresher: refresher)
        return DetailsPresenter(
            university: university,
            interactor: interactor,
            router: RouterSpy()
        )
    }

    private func makeUniversity(name: String, stateProvince: String?) -> University {
        University(
            name: name,
            country: "United Arab Emirates",
            alphaTwoCode: "AE",
            stateProvince: stateProvince,
            domains: [],
            webPages: []
        )
    }
}

// MARK: - Test doubles

private struct AnyError: Error {}

private final class RefresherStub: UniversityRefreshing, @unchecked Sendable {

    private let result: Result<University?, Error>

    init(result: Result<University?, Error>) {
        self.result = result
    }

    func refreshUniversity(id: University.ID) async throws -> University? {
        try result.get()
    }
}

@MainActor
private final class RouterSpy: DetailsRouting {
    func close() {}
}
