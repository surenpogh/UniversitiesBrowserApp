import Foundation
import DomainKit
import NetworkKit

public final class DefaultUniversityRepository: UniversityRepository, @unchecked Sendable {

    private let httpClient: HTTPClient
    private let store: UniversityStoring
    private let baseURL: URL

    public init(httpClient: HTTPClient, store: UniversityStoring, baseURL: URL) {
        self.httpClient = httpClient
        self.store = store
        self.baseURL = baseURL
    }

    public func loadUniversities(country: String) async throws -> UniversitiesResult {
        do {
            let fresh = try await fetchAndCache(country: country)
            return UniversitiesResult(universities: fresh, origin: .network)
        } catch {
            if let cached = try? await store.universities(country: country), !cached.isEmpty {
                return UniversitiesResult(universities: cached, origin: .cache)
            }
            throw error
        }
    }

    public func refreshUniversities(country: String) async throws -> [University] {
        try await fetchAndCache(country: country)
    }

    private func fetchAndCache(country: String) async throws -> [University] {
        let endpoint = UniversitiesAPI.search(country: country, baseURL: baseURL)
        let dtos = try await httpClient.send(endpoint, decodingTo: [UniversityDTO].self)
        let universities = dtos.map { $0.toDomain() }

        try? await store.replace(with: universities, country: country)

        return universities
    }
}
