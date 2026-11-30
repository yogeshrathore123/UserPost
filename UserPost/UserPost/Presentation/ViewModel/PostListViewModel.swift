//
//  PostListViewModel.swift
//  UserPost
//
//  Created by Yogesh Rathore on 29/11/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class PostListViewModel {
    private(set) var state: ViewState<[Post]> = .idle
    /// Changing this re-triggers the view's  '.task(id:)', which SwiftUI cancel/restarts for us.
    private(set) var reloadID = 0
    private let fetchPostUseCase: FetchPostsUseCase
    
    init(fetchPostUseCase: FetchPostsUseCase) {
        self.fetchPostUseCase = fetchPostUseCase
    }
    
    func loadPosts() async {
        state = .loading
        do {
            state = .loaded(try await fetchPostUseCase.excute())
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
    
    func retry() {
        reloadID += 1
    }
}
