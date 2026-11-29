//
//  PostEndPoint.swift
//  UserPost
//
//  Created by Yogesh Rathore on 29/11/26.
//

import Foundation

enum PostEndPoint: Endpoint {
    
    case posts
    
    // Force unwrap is safe: compile time constant, validate by unit tests.
    var baseURL: URL {
        URL(string: "https://jsonplaceholder.typicode.com")!
    }
    
    var path: String {
        switch self {
        case .posts: "/posts"
        }
    }
    
    var method: HTTPMethod {
        .get
    }
    
    
}
