import Foundation

public enum DataOrigin: Equatable, Sendable {
    case network
    case cache
}

public struct UniversitiesResult: Equatable, Sendable {
    public let universities: [University]
    public let origin: DataOrigin

    public init(universities: [University], origin: DataOrigin) {
        self.universities = universities
        self.origin = origin
    }
}

public protocol UniversityRepository: Sendable {
    func loadUniversities(country: String) async throws -> UniversitiesResult
    func refreshUniversities(country: String) async throws -> [University]
}
