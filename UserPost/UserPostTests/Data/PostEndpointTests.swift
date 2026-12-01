//
//  PostEndpointTests.swift
//  UserPostTests
//
//  Created by Yogesh Rathore on 01/12/26.
//

import XCTest
@testable import UserPost

final class PostEndpointTests: XCTestCase {
    
    func test_posts_hasExpectedURLAndMethod() {
        let request = PostEndPoint.posts.makeRequest()
        
        XCTAssertEqual(request.url?.absoluteString, "https://jsonplaceholder.typicode.com/posts")
        XCTAssertEqual(request.httpMethod, "GET")
    }
}

@MainActor
final class PostDTOTests: XCTestCase {
    func test_toDomain_mapAllFields() {
        let dto = PostDTO(userId: 7, id: 3, title: "t", body: "b")
        XCTAssertEqual(dto.toDomain(), Post(id: 3, userId: 7, title: "t", body: "b"))
    }
}

@MainActor
final class RemotePostRepositoryTests: XCTestCase {
    

    func test_fetchPosts_propagatesClientError() async {
        let sut = RemotePostRepository(client: HTTPClientSpy(result: .failure(NetworkError.statusCode(500))))
        
        do {
            _ = try await sut.fetchPosts()
            XCTFail("Expected error")
        } catch {
            XCTAssertEqual(error as? NetworkError, .statusCode(500))
        }
    }
}

