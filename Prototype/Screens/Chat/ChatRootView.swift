//
//  ChatRootView.swift
//  Prototype
//
//  Created by Dima Bykov on 26/04/2026.
//

import SwiftUI

struct ChatRootView: View {
    @State private var presentedThing: String?
    @State private var messageText: String = ""

    private let recentChats: [(id: String, title: String)] = [
        ("c1", "Trip planning ideas"),
        ("c2", "Espresso shot timing"),
        ("c3", "Q3 priorities"),
        ("c4", "Bookshelf reorganization")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                Spacer()
//                LazyVStack(spacing: 0) {
//                    ForEach(recentChats, id: \.id) { chat in
//                        ThingRow(title: chat.title) {
//                            presentedThing = chat.id
//                        }
//                        HorizontalDivider(color: .primary.opacity(0.1))
//                    }
//                }
//                .padding(.top, 8)
//                .padding(.horizontal)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle("New chat")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        AppRouter.shared.handle(.openSurface(.plan))
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        // new chat action
                    } label: {
                        Image(systemName: "clock.arrow.trianglehead.counterclockwise.rotate.90")
                    }
                }
            }
            .safeAreaBar(edge: .bottom) {
                ChatTextField(text: $messageText, onSend: {}).padding(.horizontal).padding(.bottom, 10)
            }
            .background(Color(.secondarySystemBackground).ignoresSafeArea())
        }
        .sheet(item: Binding(
            get: { presentedThing.map { PresentedID(id: $0) } },
            set: { presentedThing = $0?.id }
        )) { wrapper in
            NavigationStack {
                ThingDetailView(thingId: wrapper.id)
            }
        }
    }
}

