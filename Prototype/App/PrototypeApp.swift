//
//  PrototypeApp.swift
//  Created by Dima Bykov on 25/04/2026.
//
//  @main entry. Wires deep-link entry points (URL scheme, widget intent,
//  push notifications) into the AppRouter.
//
 
import SwiftUI
import SwiftData
 
@Model
final class Thing {
    var id: UUID
    var title: String
    var createdAt: Date

    init(title: String) {
        self.id = UUID()
        self.title = title
        self.createdAt = .now
    }
}

@main
struct PrototypeApp: App {
 
//     Replace with your real model schema if you have one.
    let modelContainer: ModelContainer = {
        do {
            return try ModelContainer(for: Thing.self)
        } catch {
            fatalError("ModelContainer init failed: \(error)")
        }
    }()
 
    var body: some Scene {
        WindowGroup {
            ContentView()
                // ── URL scheme: todoru://...
                .onOpenURL { url in
                    if let link = DeepLink(url: url) {
                        AppRouter.shared.handle(link)
                    }
                }
                // ── Widget tap: handled via NSUserActivity
                .onContinueUserActivity("com.todoru.openThing") { activity in
                    if let urlStr = activity.userInfo?["deeplink"] as? String,
                       let url = URL(string: urlStr),
                       let link = DeepLink(url: url) {
                        AppRouter.shared.handle(link)
                    }
                }
        }
        .modelContainer(modelContainer)
    }
}
 
// MARK: - Push notification handling
//
// Push notifications run through AppDelegate or UNUserNotificationCenterDelegate.
// In whichever you use, call into AppRouter from the response handler:
//
//   func userNotificationCenter(_ center: UNUserNotificationCenter,
//                               didReceive response: UNNotificationResponse,
//                               withCompletionHandler completionHandler: @escaping () -> Void) {
//       let userInfo = response.notification.request.content.userInfo
//       if let link = DeepLink(pushUserInfo: userInfo) {
//           Task { @MainActor in AppRouter.shared.handle(link) }
//       }
//       completionHandler()
//   }
