//
//  NetworkErrorTests.swift
//  UserPostTests
//
//  Created by Yogesh Rathore on 01/12/26.
//

import XCTest
@testable import UserPost

final class NetworkErrorTests: XCTestCase {

    func test_errorDesription_isUserFriendlyForEveryCase() {
        XCTAssertEqual(NetworkError.invalidURL.errorDescription, "Invalid URL")
        XCTAssertEqual(NetworkError.invalidResponse.errorDescription, "The Server returned an invalid response.")
        XCTAssertEqual(NetworkError.statusCode(500).errorDescription, "Request failed with status code 500")
        XCTAssertEqual(NetworkError.decodingFailed.errorDescription, "Unable to read the data from the server")
        XCTAssertEqual(NetworkError.emptyData.errorDescription, "The Server return empty data")
    }
}
