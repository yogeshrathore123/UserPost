//
//  RemotePostRepository.swift
//  UserPost
//
//  Created by Yogesh Rathore on 29/11/26.
//

struct RemotePostRepository: PostRepository {
  
    private let client: HTTPClient
    
    init(client: HTTPClient) {
        self.client = client
    }
    
    func fetchPosts() async throws -> [Post] {
        let dtos: [PostDTO] = try await client.request(PostEndPoint.posts)
        return dtos.map { $0.toDomain()}
    }
}
