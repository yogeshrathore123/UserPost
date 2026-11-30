//
//  ContentView.swift
//  UserPost
//
//  Created by Yogesh Rathore on 29/11/26.
//

import SwiftUI

/// Root view: owns the root ViewModel's lifetime ('@State') and hands it to the feature view.
struct ContentView: View {
    @State private var postListViewModel: PostListViewModel
    
    init(container: AppDependancyContainer) {
        _postListViewModel = State(initialValue: container.makePostListViewModel())
    }
    var body: some View {
        PostListView(viewModel: postListViewModel)
    }
}
