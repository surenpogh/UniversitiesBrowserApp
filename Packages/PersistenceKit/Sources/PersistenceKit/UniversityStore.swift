import CoreData
import DomainKit

public protocol UniversityStoring: Sendable {
    func universities(country: String) async throws -> [University]
    func replace(with universities: [University], country: String) async throws
}

public final class UniversityStore: UniversityStoring, @unchecked Sendable {

    private let stack: CoreDataStack

    public init(stack: CoreDataStack) {
        self.stack = stack
    }

    public func universities(country: String) async throws -> [University] {
        try await stack.container.performBackgroundTask { context in
            let request = NSFetchRequest<CDUniversity>(entityName: "CDUniversity")
            request.predicate = NSPredicate(format: "country ==[c] %@", country)
            request.sortDescriptors = [NSSortDescriptor(key: "sortIndex", ascending: true)]
            return try context.fetch(request).map { $0.toDomain() }
        }
    }

    public func replace(with universities: [University], country: String) async throws {
        try await stack.container.performBackgroundTask { context in
            let request = NSFetchRequest<CDUniversity>(entityName: "CDUniversity")
            request.predicate = NSPredicate(format: "country ==[c] %@", country)
            for existing in try context.fetch(request) {
                context.delete(existing)
            }

            for (index, university) in universities.enumerated() {
                let object = CDUniversity(context: context)
                object.fill(from: university, sortIndex: Int64(index))
            }

            if context.hasChanges {
                try context.save()
            }
        }
    }
}

// MARK: - Mapping

extension CDUniversity {

    func toDomain() -> University {
        University(
            name: name,
            country: country,
            alphaTwoCode: alphaTwoCode,
            stateProvince: stateProvince,
            domains: Self.decodeStrings(domainsData),
            webPages: Self.decodeStrings(webPagesData)
        )
    }

    func fill(from university: University, sortIndex: Int64) {
        name = university.name
        country = university.country
        alphaTwoCode = university.alphaTwoCode
        stateProvince = university.stateProvince
        domainsData = try? JSONEncoder().encode(university.domains)
        webPagesData = try? JSONEncoder().encode(university.webPages)
        self.sortIndex = sortIndex
    }

    private static func decodeStrings(_ data: Data?) -> [String] {
        guard let data else { return [] }
        return (try? JSONDecoder().decode([String].self, from: data)) ?? []
    }
}
