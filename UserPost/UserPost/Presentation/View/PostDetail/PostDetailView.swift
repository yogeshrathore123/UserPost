//
//  PostDetailView.swift
//  UserPost
//
//  Created by Yogesh Rathore on 30/11/26.
//

import SwiftUI

struct PostDetailView: View {
    let post: Post
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(post.title.capitalized)
                    .font(.title2.bold())
                Label("User \(post.userId)", systemImage: "person.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text(post.body)
                    .font(.body)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Post #\(post.id)")
        .navigationBarTitleDisplayMode(.inline)
    }
}
