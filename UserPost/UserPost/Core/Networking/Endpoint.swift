//
//  Endpoint.swift
//  UserPost
//
//  Created by Yogesh Rathore on 29/11/26.
//

import Foundation

enum HTTPMethod: String, Sendable {
    case get = "GET"
}

/// Describes what to call. Each feature declares its own endpoints (Open/Closed Principal).
protocol Endpoint: Sendable {
    var baseURL: URL { get }
    var path: String { get }
    var method: HTTPMethod { get }
}

extension Endpoint {
    func makeRequest() -> URLRequest {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return request
    }
}
