import XCTest
import DomainKit
@testable import ListingFeature

@MainActor
final class ListingPresenterTests: XCTestCase {

    func test_load_onSuccess_publishesLoadedStateWithNetworkOrigin() async {
        let universities = [makeUniversity(name: "United Arab Emirates University")]
        let (presenter, _) = makeSUT(
            loadResult: .success(UniversitiesResult(universities: universities, origin: .network))
        )

        await presenter.load()

        XCTAssertEqual(presenter.state, .loaded(universities: universities, origin: .network))
    }

    func test_load_onCacheFallback_publishesLoadedStateWithCacheOrigin() async {
        let universities = [makeUniversity(name: "Cached University")]
        let (presenter, _) = makeSUT(
            loadResult: .success(UniversitiesResult(universities: universities, origin: .cache))
        )

        await presenter.load()

        XCTAssertEqual(presenter.state, .loaded(universities: universities, origin: .cache))
    }

    func test_load_onEmptyResult_publishesEmptyState() async {
        let (presenter, _) = makeSUT(
            loadResult: .success(UniversitiesResult(universities: [], origin: .network))
        )

        await presenter.load()

        XCTAssertEqual(presenter.state, .empty)
    }

    func test_load_onFailure_publishesFailedState() async {
        let (presenter, _) = makeSUT(loadResult: .failure(AnyError()))

        await presenter.load()

        guard case .failed = presenter.state else {
            return XCTFail("Expected .failed, got \(presenter.state)")
        }
    }

    func test_didSelect_routesToDetails() async {
        let university = makeUniversity(name: "Zayed University")
        let (presenter, router) = makeSUT(
            loadResult: .success(UniversitiesResult(universities: [university], origin: .network))
        )

        presenter.didSelect(university)

        XCTAssertEqual(router.shownUniversity, university)
    }

    func test_didRefresh_updatesStateWithFreshUniversities() async {
        let (presenter, _) = makeSUT(
            loadResult: .success(UniversitiesResult(universities: [], origin: .network))
        )
        let fresh = [makeUniversity(name: "Fresh University")]

        presenter.didRefresh(fresh)

        XCTAssertEqual(presenter.state, .loaded(universities: fresh, origin: .network))
    }

    func test_refreshTriggeredFromDetails_updatesListingStateToo() async throws {
        let fresh = [makeUniversity(name: "Refreshed University")]
        let repository = RepositoryMock(
            loadResult: .success(UniversitiesResult(universities: [], origin: .network)),
            refreshResult: .success(fresh)
        )
        let interactor = ListingInteractor(country: "United Arab Emirates", repository: repository)
        let presenter = ListingPresenter(interactor: interactor, router: RouterSpy())
        interactor.output = presenter

        let updated = try await interactor.refreshUniversity(id: fresh[0].id)

        XCTAssertEqual(updated, fresh[0])
        XCTAssertEqual(presenter.state, .loaded(universities: fresh, origin: .network))
    }

    // MARK: - Helpers

    private func makeSUT(
        loadResult: Result<UniversitiesResult, Error>
    ) -> (ListingPresenter, RouterSpy) {
        let repository = RepositoryMock(loadResult: loadResult, refreshResult: .success([]))
        let interactor = ListingInteractor(country: "United Arab Emirates", repository: repository)
        let router = RouterSpy()
        let presenter = ListingPresenter(interactor: interactor, router: router)
        interactor.output = presenter
        return (presenter, router)
    }

    private func makeUniversity(name: String) -> University {
        University(
            name: name,
            country: "United Arab Emirates",
            alphaTwoCode: "AE",
            stateProvince: nil,
            domains: [],
            webPages: []
        )
    }
}

// MARK: - Test doubles

private struct AnyError: Error {}

private struct RepositoryMock: UniversityRepository {

    let loadResult: Result<UniversitiesResult, Error>
    let refreshResult: Result<[University], Error>

    func loadUniversities(country: String) async throws -> UniversitiesResult {
        try loadResult.get()
    }

    func refreshUniversities(country: String) async throws -> [University] {
        try refreshResult.get()
    }
}

@MainActor
private final class RouterSpy: ListingRouting {

    private(set) var shownUniversity: University?

    func showDetails(for university: University, refresher: UniversityRefreshing) {
        shownUniversity = university
    }
}
