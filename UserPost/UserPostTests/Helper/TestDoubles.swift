//
//  TestDoubles.swift
//  UserPostTests
//
//  Created by Yogesh Rathore on 30/11/26.
//

import Foundation
@testable import UserPost

struct AnyError: Error, Equatable {
    let message: String
}

extension Post {
    static func fixture(id: Int = 1, userId: Int = 1, title: String = "title", body: String = "body") -> Post {
        Post(id: id, userId: userId, title: title, body: body)
    }
}

/// Spy: records the endpoint and return stubbed Json data decode to the requested type.
final class HTTPClientSpy: HTTPClient, @unchecked Sendable {
    private let result: Result<Data, Error>
    private(set) var requestedEndpoints: [any Endpoint] = []
    
    init(result: Result<Data, Error>) {
        self.result = result
    }
    
    func request<T: Decodable & Sendable>(_ endpoint: any Endpoint) async throws -> T {
        requestedEndpoints.append(endpoint)
        return try JSONDecoder().decode(T.self, from: result.get())
    }
}

struct PostRepositoryStub: PostRepository {
    let result: Result<[Post], Error>
    func fetchPosts() async throws -> [Post] {
        try result.get()
    }
}

final class FetchPostsUseCaseStub: FetchPostsUseCase, @unchecked Sendable {
   
    private let result: Result<[Post], Error>
    private let onExecute:() -> Void
    private(set) var executeCallCount = 0
    
    init(result: Result<[Post], Error>, onExecute: @escaping () -> Void = {}) {
        self.result = result
        self.onExecute = onExecute
    }
    
    func excute() async throws -> [Post] {
        executeCallCount += 1
        onExecute()
        return try result.get()
    }
}

enum JsonFixture {
    static let posts = Data("""
        [
            {"userId": 2, "id": 2, "title": "second","body": "body 2"},
            {"userId": 1, "id": 1, "title": "first", "body": "body 1"}
        ]
        """.utf8
        )
}
