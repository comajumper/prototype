//
//  ThingsRootView.swift
//  Prototype
//
//  Created by Dima Bykov on 26/04/2026.
//

//
//  ThingsRootView.swift
//

import SwiftUI

struct ThingsRootView: View {
    @State private var segment: Segment = .things
    @State private var presentedSavedId: String?     // → fullScreenCover
    @State private var presentedThingId: String?     // → sheet

    enum Segment { case saved, things }

    var body: some View {
        VStack(spacing: 16) {
            Text("Things")
                .font(.system(size: 32, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.top, 24)

            Picker("", selection: $segment) {
                Text("Saved").tag(Segment.saved)
                Text("Things").tag(Segment.things)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20)

            ScrollView {
                switch segment {
                case .saved:   savedList
                case .things:  thingsList
                }
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(white: 0.1).ignoresSafeArea())

        // Saved → fullScreenCover
        .fullScreenCover(item: Binding(
            get: { presentedSavedId.map { PresentedID(id: $0) } },
            set: { presentedSavedId = $0?.id }
        )) { wrapper in
            NavigationStack {
                ThingDetailView(thingId: wrapper.id)
            }
        }

        // Things → sheet
        .sheet(item: Binding(
            get: { presentedThingId.map { PresentedID(id: $0) } },
            set: { presentedThingId = $0?.id }
        )) { wrapper in
            NavigationStack {
                ThingDetailView(thingId: wrapper.id)
            }
        }
    }

    // MARK: - Lists

    private var savedList: some View {
        LazyVStack(spacing: 0) {
            ForEach(0..<10, id: \.self) { i in
                ThingRow(title: "Saved #\(i)") {
                    presentedSavedId = "saved-\(i)"
                }
                Divider().background(.white.opacity(0.08))
            }
        }
        .padding(.top, 8)
    }

    private var thingsList: some View {
        LazyVStack(spacing: 0) {
            ForEach(0..<10, id: \.self) { i in
                ThingRow(title: "Thing #\(i)") {
                    presentedThingId = "thing-\(i)"
                }
                Divider().background(.white.opacity(0.08))
            }
        }
        .padding(.top, 8)
    }
}
