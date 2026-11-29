//
//  NetworkError.swift
//  UserPost
//
//  Created by Yogesh Rathore on 29/11/26.
//

import Foundation

enum NetworkError: LocalizedError, Equatable {
    case invalidURL
    case invalidResponse
    case statusCode(Int)
    case decodingFailed
    case emptyData
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
             "Invalid URL"
        case .invalidResponse:
            "The Server returned an invalid response."
        case .statusCode(let code):
            "Request failed with status code \(code)"
        case .decodingFailed:
            "Unable to read the data from the server"
        case .emptyData:
            "The Server return empty data"
        }
    }
}
