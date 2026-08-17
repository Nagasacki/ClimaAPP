import Foundation

struct Endpoint {
    let path: String
    let method: HTTPMethod
    let body: Data?
    let headers: [String: String]

    init(
        path: String,
        method: HTTPMethod,
        body: Data? = nil,
        headers: [String: String] = [:]
    ) {
        self.path = path
        self.method = method
        self.body = body
        self.headers = headers
    }
}
