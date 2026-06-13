import Foundation
import DomainKit

@MainActor
protocol ListingInteractorOutput: AnyObject {
    func didRefresh(_ universities: [University])
}

final class ListingInteractor: @unchecked Sendable {

    let country: String
    private let repository: UniversityRepository
    weak var output: ListingInteractorOutput?

    init(country: String, repository: UniversityRepository) {
        self.country = country
        self.repository = repository
    }

    func loadUniversities() async throws -> UniversitiesResult {
        try await repository.loadUniversities(country: country)
    }

    @discardableResult
    func refresh() async throws -> [University] {
        let fresh = try await repository.refreshUniversities(country: country)
        await notifyOutput(fresh)
        return fresh
    }

    @MainActor
    private func notifyOutput(_ universities: [University]) {
        output?.didRefresh(universities)
    }
}

// MARK: - UniversityRefreshing

extension ListingInteractor: UniversityRefreshing {

    func refreshUniversity(id: University.ID) async throws -> University? {
        let fresh = try await refresh()
        return fresh.first { $0.id == id }
    }
}
