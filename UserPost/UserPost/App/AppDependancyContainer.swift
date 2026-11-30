//
//  AppDependancyContainer.swift
//  UserPost
//
//  Created by Yogesh Rathore on 30/11/26.
//

/// Composition Root: the Only place that knows concrete types and wire them together.
@MainActor
final class AppDependancyContainer {
    private let httpClient: HTTPClient
    
    init(httpClient: HTTPClient = URLSessionHTTPClient()) {
        self.httpClient = httpClient
    }
    
    func makePostListViewModel() -> PostListViewModel {
        let postRepository = RemotePostRepository(client: httpClient)
        let useCase = DefaultFetchPostUseCase(postRepository: postRepository)
        return PostListViewModel(fetchPostUseCase: useCase)
    }
}
