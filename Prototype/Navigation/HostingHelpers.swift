//
//  HostingHelpers.swift
//  Created by Dima Bykov on 26/04/2026.
//
//  Connect UIKit with SwiftUI
//


import UIKit
import SwiftUI
import SwiftData

// MARK: - Environment key carrying a resolver (not the nav itself)

private struct HostingNavResolverKey: EnvironmentKey {
    static let defaultValue: () -> UINavigationController? = { nil }
}

extension EnvironmentValues {
    var hostingNav: () -> UINavigationController? {
        get { self[HostingNavResolverKey.self] }
        set { self[HostingNavResolverKey.self] = newValue }
    }
}

// MARK: - BaseHostingController

final class BaseHostingController<Content: View>: UIHostingController<AnyView> {
    init(_ rootView: Content, modelContext: ModelContext? = nil) {
        // Build a holder that the resolver closure will read from after self exists.
        let holder = NavHolder()
        var view = AnyView(rootView)
        if let ctx = modelContext {
            view = AnyView(rootView.environment(\.modelContext, ctx))
        }
        view = AnyView(view.environment(\.hostingNav, { holder.nav }))
        super.init(rootView: view)
        holder.owner = self   // resolver now points at this controller
    }

    @MainActor required dynamic init?(coder: NSCoder) {
        fatalError("init(coder:) not supported")
    }
}

private final class NavHolder {
    weak var owner: UIViewController?
    var nav: UINavigationController? { owner?.navigationController }
}

// MARK: - Push convenience

extension UINavigationController {
    func pushSwiftUI<Content: View>(_ view: Content,
                                    modelContext: ModelContext? = nil,
                                    animated: Bool = true) {
        pushViewController(BaseHostingController(view, modelContext: modelContext), animated: animated)
    }
}
