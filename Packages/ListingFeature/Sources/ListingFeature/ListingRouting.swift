import DomainKit

@MainActor
public protocol ListingRouting: AnyObject {
    func showDetails(for university: University, refresher: UniversityRefreshing)
}
