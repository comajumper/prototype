//
//
//  ContentView.swift
//  Created by Dima Bykov on 25/04/2026.
//
//
//  Bridges SwiftUI to the UIKit RootContainerViewController.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var container: RootContainerViewController = {
        let c = RootContainerViewController(
            thingsRoot: BaseHostingController(ThingsRootView()),
            planRoot:   BaseHostingController(PlanRootView()),
            chatRoot:   BaseHostingController(ChatRootView())
        )
        AppRouter.shared.bind(c)
        return c
    }()

    var body: some View {
        ContainerBridge(container: container)
            .ignoresSafeArea()
    }
}

// MARK: - UIKit bridge

private struct ContainerBridge: UIViewControllerRepresentable {
    let container: RootContainerViewController
    func makeUIViewController(context: Context) -> RootContainerViewController { container }
    func updateUIViewController(_ vc: RootContainerViewController, context: Context) {}
}

// MARK: - App-wide router singleton
//
// Held outside SwiftUI so PrototypeApp can hand deep links to it before
// ContentView has materialized. Bound to the container once it exists.

@MainActor
enum AppRouter {
    static let shared = DeepLinkRouter()
}

#Preview {
    ContentView()
}
