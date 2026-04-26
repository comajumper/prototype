//
//  TabBar.swift
//  Prototype
//
//  Created by Dima Bykov on 26/04/2026.
//

import SwiftUI

struct TabBar<Tab: Hashable>: View {
    let tabs: [(tab: Tab, label: String, icon: String?)]
    @Binding var selection: Tab

    @Namespace private var pillNamespace

    var body: some View {
        HStack(spacing: 4) {
            ForEach(tabs, id: \.tab) { item in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        selection = item.tab
                    }
                } label: {
                    HStack(spacing: 6) {
                        if let icon = item.icon {
                            Image(systemName: icon)
                                .font(.system(size: 15, weight: .medium))
                        }
                        Text(item.label)
                            .font(.system(size: 15, weight: .medium))
                    }
                    .foregroundStyle(selection == item.tab ? Color.primary : Color.secondary)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background {
                        if selection == item.tab {
                            Capsule()
                                .glassEffect(.regular.interactive(), in: Capsule())
                                .matchedGeometryEffect(id: "pill", in: pillNamespace)
                        }
                    }
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            Capsule()
                .glassEffect(.clear, in: Capsule())
                .shadow(color: .black.opacity(0.15), radius: 12, x: 0, y: 4)
        )
    }
}
