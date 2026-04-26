//
//  ChatRootView.swift
//  Prototype
//
//  Created by Dima Bykov on 26/04/2026.
//

import SwiftUI

struct ChatRootView: View {
    @State private var presentedThingId: String?

    private let recentChats: [(id: String, title: String)] = [
        ("c1", "Trip planning ideas"),
        ("c2", "Espresso shot timing"),
        ("c3", "Q3 priorities"),
        ("c4", "Bookshelf reorganization")
    ]

    var body: some View {
        VStack(spacing: 16) {
            Text("Chat")
                .font(.system(size: 32, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.top, 24)

            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(recentChats, id: \.id) { chat in
                        ThingRow(title: chat.title) {
                            presentedThingId = chat.id
                        }
                        Divider().background(.white.opacity(0.08))
                    }
                }
                .padding(.top, 8)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.55, green: 0.25, blue: 0.15).ignoresSafeArea())
        .sheet(item: Binding(
            get: { presentedThingId.map { PresentedID(id: $0) } },
            set: { presentedThingId = $0?.id }
        )) { wrapper in
            NavigationStack {
                ThingDetailView(thingId: wrapper.id)
            }
        }
    }
}
