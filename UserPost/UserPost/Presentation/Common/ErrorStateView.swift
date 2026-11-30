//
//  ErrorStateView.swift
//  UserPost
//
//  Created by Yogesh Rathore on 29/11/26.
//

import SwiftUI

struct ErrorStateView: View {
    let message: String
    let OnRetry: () -> Void
    
    var body: some View {
        ContentUnavailableView {
            Label("Something went wrong", systemImage: "exclamationmark.triangle")
        } description: {
            Text(message)
        } actions: {
            Button("Retry", action: OnRetry)
                .buttonStyle(.borderedProminent)
        }
    }
}
