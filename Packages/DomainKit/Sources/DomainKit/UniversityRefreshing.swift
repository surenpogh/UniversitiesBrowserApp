import Foundation

public protocol UniversityRefreshing: AnyObject, Sendable {
    func refreshUniversity(id: University.ID) async throws -> University?
}
