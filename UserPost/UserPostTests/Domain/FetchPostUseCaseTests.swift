//
//  FetchPostUseCaseTests.swift
//  UserPostTests
//
//  Created by Yogesh Rathore on 01/12/26.
//

import XCTest
@testable import UserPost

@MainActor
final class FetchPostUseCaseTests: XCTestCase {

    func test_execute_returnPostsSortedById() async throws {
        let repository = PostRepositoryStub(result: .success([.fixture(id: 3), .fixture(id: 1), .fixture(id: 2)]))
        let sut = DefaultFetchPostUseCase(postRepository: repository)
        let posts = try await sut.excute()
        XCTAssertEqual(posts.map(\.id), [1, 2, 3])
    }
}
