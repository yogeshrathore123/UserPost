//
//  PostRowView.swift
//  UserPost
//
//  Created by Yogesh Rathore on 30/11/26.
//

import SwiftUI

struct PostRowView: View {
    let post: Post
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(post.title.capitalized)
                .font(.headline)
                .lineLimit(2)
            Text(post.body)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding(.vertical, 4)
    }
}
