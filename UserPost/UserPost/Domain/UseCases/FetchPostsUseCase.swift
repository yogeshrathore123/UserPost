//
//  FetchPostsUseCase.swift
//  UserPost
//
//  Created by Yogesh Rathore on 29/11/26.
//


// A Single business action (Single Responsibility Principal)
protocol FetchPostsUseCase: Sendable {
    func excute() async throws -> [Post]
}

struct DefaultFetchPostUseCase: FetchPostsUseCase {
    private let postRepository: PostRepository
    
    init(postRepository: PostRepository) {
        self.postRepository = postRepository
    }
    
    // Business rule: posts are always presented in ascending id order
    func excute() async throws -> [Post] {
        try await postRepository.fetchPosts().sorted { $0.id < $1.id }
    }
}
