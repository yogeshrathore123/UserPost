//
//  PostListViewModelTests.swift
//  UserPostTests
//
//  Created by Yogesh Rathore on 30/11/26.
//

import XCTest
@testable import UserPost

@MainActor
final class PostListViewModelTests: XCTestCase {

    func test_init_startIdleWithPost() {
        let sut = makeSUT(result: .success([]))
        
        XCTAssertEqual(sut.state, .idle)
    }
    
    func test_loadPosts_onFailure_setsfailedStateWIthMessage() async {
        let sut = makeSUT(result: .failure(NetworkError.statusCode(500)))
        await sut.loadPosts()
        
        XCTAssertEqual(sut.state, .failed("Request failed with status code 500"))
    }
    
    func test_retry_changesReloadIdToRetriggerLoading() {
        let sut = makeSUT(result: .success([]))
        sut.retry()
        XCTAssertEqual(sut.reloadID, 1)
    }
    
    func test_loadPosts_onSuccess_setLoadedState() async {
        let posts = [Post.fixture(id: 1), .fixture(id: 2)]
        let sut = makeSUT(result: .success(posts))
        await sut.loadPosts()
        
        XCTAssertEqual(sut.state, .loaded(posts))
    }
    
    func test_loadPosts_setsLoadingWhileFetching() async {
        var stateDuringFetch: ViewState<[Post]>?
        var sut: PostListViewModel!
        let useCase = FetchPostsUseCaseStub(result: .success([])) {
            MainActor.assumeIsolated {
                stateDuringFetch = sut.state
            }
        }
        sut = PostListViewModel(fetchPostUseCase: useCase)
        await sut.loadPosts()
        XCTAssertEqual(stateDuringFetch, .loading)
     }

    //MARK: - Helpers
    private func makeSUT(result: Result<[Post], Error>) -> PostListViewModel {
        PostListViewModel(fetchPostUseCase: FetchPostsUseCaseStub(result: result))
    }
}
