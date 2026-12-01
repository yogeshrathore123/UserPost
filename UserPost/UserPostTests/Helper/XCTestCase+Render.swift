//
//  XCTestCase+Render.swift
//  UserPostTests
//
//  Created by Yogesh Rathore on 01/12/26.
//

import SwiftUI
import XCTest

extension XCTestCase {
    /// Host a SwiftUI view in a real window so 'body', '.task' and list rows are evaluated.
    @MainActor
    @discardableResult
    func render<V: View>(_ view: V, settle: Duration = .microseconds(300)) async throws -> UIWindow {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: view)
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        try await Task.sleep(for: settle)
        window.layoutIfNeeded()
        addTeardownBlock {
            @MainActor in window.isHidden = true
        }
        return window
    }
}
