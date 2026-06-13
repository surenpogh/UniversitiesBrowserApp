import DomainKit

final class DetailsInteractor {

    private let universityID: University.ID
    private let refresher: UniversityRefreshing

    init(universityID: University.ID, refresher: UniversityRefreshing) {
        self.universityID = universityID
        self.refresher = refresher
    }

    func refresh() async throws -> University? {
        try await refresher.refreshUniversity(id: universityID)
    }
}
