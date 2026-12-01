//
//  PresentationViewTests.swift
//  UserPostTests
//
//  Created by Yogesh Rathore on 01/12/26.
//

import SwiftUI
import XCTest
@testable import UserPost

@MainActor
final class PresentationViewTests: XCTestCase {

    func test_postListView_renderLoadedState() async throws {
        let viewModel = makeViewModel(result: .success([.fixture(id: 1), .fixture(id: 2)]))
        
        try await render(PostListView(viewModel: viewModel))
        
        XCTAssertEqual(viewModel.state, .loaded([.fixture(id: 1), .fixture(id: 2)]))
    }
        
    func test_postListView_renderEmptyState() async throws {
        let viewModel = makeViewModel(result: .success([]))
        try await render(PostListView(viewModel: viewModel))
        XCTAssertEqual(viewModel.state, .loaded([]))
    }
    
    func test_postListView_renderfailedState() async throws {
        let viewModel = makeViewModel(result: .failure(NetworkError.invalidResponse))
        try await render(PostListView(viewModel: viewModel))
        XCTAssertEqual(viewModel.state, .failed("The Server returned an invalid response."))
    }
    
    func test_postDetailView_render() async throws {
        let window = try await render(NavigationStack
                                      {
            PostDetailView(post: .fixture())
        })
        XCTAssertNotNil(window.rootViewController?.view)
    }
    
    func test_contentView_wiresCOntainerAndLoadsPosts() async throws {
        let container = AppDependancyContainer(httpClient: HTTPClientSpy(result: .success(JsonFixture.posts)))
        let window = try await render(ContentView(container: container))
        XCTAssertNotNil(window.rootViewController)
                                      
    }

    private func makeViewModel(result: Result<[Post], Error>) -> PostListViewModel {
        PostListViewModel(fetchPostUseCase: FetchPostsUseCaseStub(result: result))
    }
}
