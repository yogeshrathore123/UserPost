//
//  PostListView.swift
//  UserPost
//
//  Created by Yogesh Rathore on 30/11/26.
//

import SwiftUI

struct PostListView: View {
    @Bindable var viewModel: PostListViewModel
    
    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Posts")
        }
        .task(id: viewModel.reloadID) {
            await viewModel.loadPosts()
        }
    }
    
    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView("Loading posts...")
        case .loaded(let value):
            loadContent(value)
        case .failed(let string):
            ErrorStateView(message: string, OnRetry: viewModel.retry)
        }
    }
    
    @ViewBuilder
    private func loadContent(_ posts: [Post]) -> some View {
        if posts.isEmpty {
            ContentUnavailableView("No Data available", systemImage: "error")
        } else {
            List(posts) { post in
                NavigationLink {
                    PostDetailView(post: post)
                } label: {
                    PostRowView(post: post)
                }
            }
            .listStyle(.plain)
        }
    }
}
