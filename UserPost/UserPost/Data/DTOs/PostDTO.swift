//
//  PostDTO.swift
//  UserPost
//
//  Created by Yogesh Rathore on 29/11/26.
//

import Foundation

/// Mirrors the API JSON, Kept seprate from 'Post' so API changes don't leak into Domain/UI.
/// 'nonisolated' : decode off the main actor by 'HTTPClient', So its 'Decodable' conformance must not be MainActor-isolated
nonisolated struct PostDTO: Decodable, Sendable {
    let userId: Int
    let id: Int
    let title: String
    let body: String
    
    func toDomain() -> Post {
        Post(id: id, userId: userId, title: title, body: body)
    }
}
