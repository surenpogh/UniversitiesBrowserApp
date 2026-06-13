import Foundation
import DomainKit

@MainActor
final class ListingPresenter: ObservableObject {

    enum State: Equatable {
        case loading
        case loaded(universities: [University], origin: DataOrigin)
        case empty
        case failed(message: String)
    }

    @Published private(set) var state: State = .loading

    private let interactor: ListingInteractor
    private let router: ListingRouting
    private var hasLoaded = false

    init(interactor: ListingInteractor, router: ListingRouting) {
        self.interactor = interactor
        self.router = router
    }

    // MARK: - View events

    func viewIsReady() {
        guard !hasLoaded else { return }
        hasLoaded = true
        Task { await load() }
    }

    func retryTapped() {
        Task { await load() }
    }

    func pullToRefresh() async {
        try? await interactor.refresh()
    }

    func didSelect(_ university: University) {
        router.showDetails(for: university, refresher: interactor)
    }

    // MARK: - Loading

    func load() async {
        state = .loading
        do {
            let result = try await interactor.loadUniversities()
            state = result.universities.isEmpty
                ? .empty
                : .loaded(universities: result.universities, origin: result.origin)
        } catch {
            state = .failed(message: Self.userMessage(for: error))
        }
    }

    private static func userMessage(for error: Error) -> String {
        if let description = (error as? LocalizedError)?.errorDescription {
            return description
        }
        return "Couldn't load universities. Check your connection and try again."
    }
}

// MARK: - ListingInteractorOutput

extension ListingPresenter: ListingInteractorOutput {

    func didRefresh(_ universities: [University]) {
        state = universities.isEmpty
            ? .empty
            : .loaded(universities: universities, origin: .network)
    }
}
