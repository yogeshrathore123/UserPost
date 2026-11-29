//
//  HTTPClient.swift
//  UserPost
//
//  Created by Yogesh Rathore on 29/11/26.
//

import Foundation

/// Abstraction over the transport layer (Dependancy Inversion Principal).
/// Repositories depend on this protocol, never on 'URLSession' directly
protocol HTTPClient: Sendable {
    func request<T: Decodable & Sendable>(_ endpoint: any Endpoint) async throws -> T
}

nonisolated struct URLSessionHTTPClient: HTTPClient {
    private let session: URLSession
    private let decoder: JSONDecoder
    
    init(session: URLSession = .shared, decoder: JSONDecoder = JSONDecoder()) {
        self.session = session
        self.decoder = decoder
    }
    
    /// ' @concurrent' guarntees networking + JSON decoding run off the main actor.
    @concurrent
    func request<T: Decodable & Sendable>(_ endpoint: any Endpoint) async throws -> T {
        let (data, response) = try await session.data(for: endpoint.makeRequest())
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw NetworkError.statusCode(httpResponse.statusCode)
        }
        
        guard !data.isEmpty else {
            throw NetworkError.emptyData
        }
        
        do{
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingFailed
        }
    }
}
