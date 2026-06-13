import Foundation

public struct University: Hashable, Identifiable, Sendable {

    public let name: String
    public let country: String
    public let alphaTwoCode: String
    public let stateProvince: String?
    public let domains: [String]
    public let webPages: [String]

    
    // TODO: Currently backend response is not providing stable unique identifier for University model
    // My current solution has risk in case if there are more than 1 universities with the same name and country
    // or if for some reason backend dicede to change name or country of university
    // Adding stable unique id in backend response will solve this issue
    public var id: String { "\(name)|\(country)" }

    public init(
        name: String,
        country: String,
        alphaTwoCode: String,
        stateProvince: String?,
        domains: [String],
        webPages: [String]
    ) {
        self.name = name
        self.country = country
        self.alphaTwoCode = alphaTwoCode
        self.stateProvince = stateProvince
        self.domains = domains
        self.webPages = webPages
    }
}
