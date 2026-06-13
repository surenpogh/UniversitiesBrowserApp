import Foundation
import NetworkKit

enum UniversitiesAPI {

    static func search(country: String, baseURL: URL) -> Endpoint {
        Endpoint(
            baseURL: baseURL,
            path: "search",
            queryItems: [URLQueryItem(name: "country", value: country)]
        )
    }
}
