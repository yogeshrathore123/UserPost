//
//  Post.swift
//  UserPost
//
//  Created by Yogesh Rathore on 29/11/26.
//

struct Post: Identifiable, Hashable, Sendable {
    let id: Int
    let userId: Int
    let title: String
    let body: String
}
