//
//  UserPostApp.swift
//  UserPost
//
//  Created by Yogesh Rathore on 29/11/26.
//

import SwiftUI

@main
struct UserPostApp: App {
    private let container = AppDependancyContainer()
    
    var body: some Scene {
        WindowGroup {
            ContentView(container: container)
        }
    }
}
