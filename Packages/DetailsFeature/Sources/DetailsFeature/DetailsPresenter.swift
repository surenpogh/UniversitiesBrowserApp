import Foundation
import Combine
import DomainKit

@MainActor
final class DetailsPresenter: ObservableObject {

    @Published private(set) var university: University
    @Published private(set) var isRefreshing = false
    @Published private(set) var infoMessage: String?

    private let interactor: DetailsInteractor
    private let router: DetailsRouting

    init(university: University, interactor: DetailsInteractor, router: DetailsRouting) {
        self.university = university
        self.interactor = interactor
        self.router = router
    }

    func refreshTapped() {
        guard !isRefreshing else { return }
        Task { await refresh() }
    }

    func refresh() async {
        isRefreshing = true
        infoMessage = nil
        defer { isRefreshing = false }

        do {
            if let updated = try await interactor.refresh() {
                university = updated
            } else {
                infoMessage = "This university is no longer in the latest results. Showing the last loaded data."
            }
        } catch {
            infoMessage = "Refresh failed. Showing the last loaded data."
        }
    }
}
