//
//  DeepLinks.swift
//  Created by Dima Bykov on 26/04/2026.
//
//  Routes external intents (URL scheme, widget intents, push payloads)
//  into the right surface and screen.
//
//  Add cases as you add link-able destinations.
//

import UIKit
import SwiftUI

// MARK: - DeepLink type

enum DeepLink {
    case openSurface(Surface)
    case openThing(id: String)
    case openChat(id: String)
    case openPlanForDate(Date)
    // add more as you add destinations
}

// MARK: - URL parsing
//
// todoru://things                  → openSurface(.things)
// todoru://thing/<id>              → openThing(id:)
// todoru://chat/<id>               → openChat(id:)
// todoru://plan?date=YYYY-MM-DD    → openPlanForDate(_:)

extension DeepLink {
    init?(url: URL) {
        guard url.scheme == "todoru" else { return nil }
        let host = url.host ?? ""
        let pathComponents = url.pathComponents.filter { $0 != "/" }

        switch host {
        case "things":
            if let id = pathComponents.first { self = .openThing(id: id) }
            else { self = .openSurface(.things) }

        case "thing":
            guard let id = pathComponents.first else { return nil }
            self = .openThing(id: id)

        case "chat":
            if let id = pathComponents.first { self = .openChat(id: id) }
            else { self = .openSurface(.chat) }

        case "plan":
            let comps = URLComponents(url: url, resolvingAgainstBaseURL: false)
            if let dateStr = comps?.queryItems?.first(where: { $0.name == "date" })?.value,
               let date = ISO8601DateFormatter.dateOnly.date(from: dateStr) {
                self = .openPlanForDate(date)
            } else {
                self = .openSurface(.plan)
            }

        default:
            return nil
        }
    }
}

private extension ISO8601DateFormatter {
    static let dateOnly: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withFullDate]
        return f
    }()
}

// MARK: - Push notification payload parsing
//
// Expects userInfo like:  { "deeplink": "todoru://thing/abc123" }

extension DeepLink {
    init?(pushUserInfo: [AnyHashable: Any]) {
        guard let str = pushUserInfo["deeplink"] as? String,
              let url = URL(string: str) else { return nil }
        self.init(url: url)
    }
}

// MARK: - Router

@MainActor
final class DeepLinkRouter {

    var thingsDepth: Int = 0
        var chatDepth: Int = 0
        var planDepth: Int = 0

        func setThingsDepth(_ depth: Int) { thingsDepth = depth }
        func setChatDepth(_ depth: Int) { chatDepth = depth }
        func setPlanDepth(_ depth: Int) { planDepth = depth }
    
    private weak var container: RootContainerViewController?

    /// Links that arrive before the container is ready (cold launch) sit here
    /// until `bind(_:)` is called, then replay.
    private var pending: [DeepLink] = []

    func bind(_ container: RootContainerViewController) {
        self.container = container
        let queued = pending
        pending.removeAll()
        for link in queued { handle(link) }
    }

    func handle(_ link: DeepLink) {
        guard let container else {
            pending.append(link)
            return
        }

        switch link {

        case .openSurface(let surface):
            container.switchTo(surface)

        case .openThing(let id):
            container.switchTo(.things)
            // Reset to root then push detail. Adjust to your real init.
            let nav = container.nav(for: .things)
            nav.popToRootViewController(animated: false)
            nav.pushSwiftUI(ThingDetailView(thingId: id))

        case .openChat(let id):
            container.switchTo(.chat)
            let nav = container.nav(for: .chat)
            nav.popToRootViewController(animated: false)
            // Replace with your real Chat detail view when you have one.
            // nav.pushSwiftUI(ChatDetailView(chatId: id))
            _ = id

        case .openPlanForDate(let date):
            container.switchTo(.plan)
            // Communicate the date to PlanRootView via a shared store / notification.
            NotificationCenter.default.post(name: .openPlanForDate, object: nil, userInfo: ["date": date])
        }
    }
}

// MARK: - Notification name for date-jump

extension Notification.Name {
    static let openPlanForDate = Notification.Name("openPlanForDate")
}
import Foundation
