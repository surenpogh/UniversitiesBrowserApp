import Foundation

public enum NetworkError: Error, Equatable {
    case invalidRequest
    case transport(String)
    case invalidResponse
    case unacceptableStatus(code: Int)
    case decoding(String)
}

extension NetworkError: LocalizedError {

    public var errorDescription: String? {
        switch self {
        case .invalidRequest:
            return "The request could not be built."
        case .transport:
            return "A network connection could not be established."
        case .invalidResponse:
            return "The server returned an unexpected response."
        case .unacceptableStatus(let code):
            return "The server responded with status code \(code)."
        case .decoding:
            return "The server response could not be read."
        }
    }
}
