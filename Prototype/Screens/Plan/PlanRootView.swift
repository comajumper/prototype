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
    @State private var presentedThingId: String?

    enum Segment { case plan, now }

    // Mock data — replace with your real query later
    private let todayThings: [(id: String, title: String)] = [
        ("p1", "Morning standup"),
        ("p2", "Review design doc"),
        ("p3", "Lunch with Asya"),
        ("p4", "Todoru build session"),
        ("p5", "Espresso experiment")
    ]

    var body: some View {
        VStack(spacing: 16) {
            Button {
                // present date picker later
            } label: {
                Text(selectedDate, style: .date)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white)
            }
            .padding(.top, 24)

            Picker("", selection: $segment) {
                Text("Plan").tag(Segment.plan)
                Text("Now").tag(Segment.now)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20)

            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(todayThings, id: \.id) { thing in
                        ThingRow(title: thing.title) {
                            presentedThingId = thing.id
                        }
                        Divider().background(.white.opacity(0.08))
                    }
                }
                .padding(.top, 8)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(white: 0.10).ignoresSafeArea())
        .sheet(item: Binding(
            get: { presentedThingId.map { PresentedID(id: $0) } },
            set: { presentedThingId = $0?.id }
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
