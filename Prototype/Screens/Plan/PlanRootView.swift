//
//  PlanRootView.swift
//  Prototype
//
//  Created by Dima Bykov on 26/04/2026.
//

import SwiftUI

struct PlanRootView: View {
    @State private var segment: Segment = .plan
    @State private var selectedDate: Date = .now
    @State private var presentedThing: String?
    @State private var showInlineTitle = false   // ← drives title visibility
    
    enum Segment { case plan, now }
    
    private let todayThings: [(id: String, title: String)] = [
        ("p1", "Morning standup"),
        ("p2", "Review design doc"),
        ("p3", "Lunch with Asya"),
        ("p4", "Todoru build session"),
        ("p5", "Espresso experiment")
    ]
    
    private func formatPlanDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        }
        if calendar.isDateInYesterday(date) {
            return "Yesterday"
        }
        if calendar.isDateInTomorrow(date) {
            return "Tomorrow"
        }
        return date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Custom large heading — disappears as user scrolls
                    Text(formatPlanDate(selectedDate))
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 16)
                        .opacity(!showInlineTitle ? 1 : 0)
                    
                    LazyVStack(spacing: 0) {
                        ForEach(todayThings, id: \.id) { thing in
                            ThingRow(title: thing.title) {
                                presentedThing = thing.id
                            }
                            HorizontalDivider(color: .primary.opacity(0.1))
                        }
                    }
                    .padding(.top, 8)
                    .padding(.horizontal)
                }
            }
            .onScrollGeometryChange(for: CGFloat.self) { geom in
                geom.contentOffset.y
            } action: { _, newOffset in
                // Threshold: when the large heading has scrolled out of view.
                // ~60pt accounts for heading + its padding.
                let shouldShow = newOffset > 20
                if shouldShow != showInlineTitle {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showInlineTitle = shouldShow
                    }
                }
            }
            .navigationTitle(showInlineTitle ? formatPlanDate(selectedDate) : "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        AppRouter.shared.handle(.openSurface(.things))
                    } label: {
                        Image(systemName: "tray.full")
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        AppRouter.shared.handle(.openSurface(.chat))
                    } label: {
                        Image(systemName: "bubble.left.and.bubble.right")
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemBackground).ignoresSafeArea())
        }
        .sheet(item: Binding(
            get: { presentedThing.map { PresentedID(id: $0) } },
            set: { presentedThing = $0?.id }
        )) { wrapper in
            NavigationStack {
                ThingDetailView(thingId: wrapper.id)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .openPlanForDate)) { note in
            if let d = note.userInfo?["date"] as? Date {
                selectedDate = d
            }
        }
    }
}
