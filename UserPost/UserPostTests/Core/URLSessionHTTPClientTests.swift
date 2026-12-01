//
//  URLSessionHTTPClientTests.swift
//  UserPostTests
//
//  Created by Yogesh Rathore on 01/12/26.
//

import XCTest
@testable import UserPost

final class URLSessionHTTPClientTests: XCTestCase {
    private let url = URL(string: "https://jsonplaceholder.typicode.com/posts")!
    
    override func tearDown() {
        URLProtocolStub.reset()
        super.tearDown()
    }
    
    func test_request_buildRequestFromEndpoint() async throws {
        stub(statusCode: 200, data: JsonFixture.posts)
        
        let _: [PostDTO] = try await makeSUT().request(PostEndPoint.posts)
        
        let request = try XCTUnwrap(URLProtocolStub.lastRequest)
        XCTAssertEqual(request.url, url)
        XCTAssertEqual(request.httpMethod, "GET")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Accept"), "application/json")
    }
    
    func test_request_on2xxWithValidJson_returnDecodedValue() async throws {
        stub(statusCode: 200, data: JsonFixture.posts)
        
        let dtos: [PostDTO] = try await makeSUT().request(PostEndPoint.posts)
        
        XCTAssertEqual(dtos.map(\.id), [2, 1])
    }
    
    func test_request_onNon2xxStatus_throwsStatusCodeError() async {
        stub(statusCode: 404, data: Data())
        await assertThrows(NetworkError.statusCode(404))
    }
    
    func test_request_onInvalidJson_throwsDecodingFailed() async {
        stub(statusCode: 200, data: Data("invalid".utf8))
        await assertThrows(NetworkError.decodingFailed)
    }
    
    func test_request_onNonHTTPResponse_throwsInvalidResponse() async {
        let response = URLResponse(url: url, mimeType: nil, expectedContentLength: 0, textEncodingName: nil)
        URLProtocolStub.stub = .init(data: Data(), response: response, error: nil)
        
        await assertThrows(NetworkError.invalidResponse)
    }
    
    func test_request_onTransportError_rethrowsError() async {
        URLProtocolStub.stub = .init(data: nil, response: nil, error: URLError(.notConnectedToInternet))
        
        do {
            let _: [PostDTO] = try await makeSUT().request(PostEndPoint.posts)
            XCTFail("Expected error")
        } catch {
            XCTAssertEqual((error as? URLError)?.code, .notConnectedToInternet)
        }
    }
    
    //MARK: - Helpers
    
    private func makeSUT() -> URLSessionHTTPClient {
        URLSessionHTTPClient(session: URLProtocolStub.makeSession())
    }
    
    private func stub(statusCode: Int, data: Data) {
        let response  = HTTPURLResponse(url: url, statusCode: statusCode, httpVersion: nil, headerFields: nil)
        URLProtocolStub.stub = .init(data: data, response: response, error: nil)
    }
    
    private func assertThrows(_ expected: NetworkError, file: StaticString = #filePath, line: UInt = #line) async {
        do {
            let _ : [PostDTO] = try await makeSUT().request(PostEndPoint.posts)
            XCTFail("Expected \(expected)", file: file, line: line)
        } catch {
            XCTAssertEqual(error as? NetworkError, expected, file: file, line: line)
        }
    }

}
