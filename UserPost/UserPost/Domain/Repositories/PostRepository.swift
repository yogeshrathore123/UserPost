//
//  PostRepository.swift
//  UserPost
//
//  Created by Yogesh Rathore on 29/11/26.
//

protocol PostRepository: Sendable {
    func fetchPosts() async throws -> [Post]
}
