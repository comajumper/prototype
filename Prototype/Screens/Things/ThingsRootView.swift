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
    @State private var presentedThing: String?
    @State private var path: [ThingsSection] = []
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    NavigationLink(value: ThingsSection.inbox) {
                        SectionRow(icon: "tray", title: "Inbox", count: 12)
                    }
                }
                .listRowBackground(colorScheme == .dark ? Color.white.opacity(0.06) : Color(.systemBackground))
                
                Section {
                    NavigationLink(value: ThingsSection.saved) {
                        SectionRow(icon: "bookmark", title: "Saved", count: 5)
                    }
                }
                .listRowBackground(colorScheme == .dark ? Color.white.opacity(0.06) : Color(.systemBackground))
                
                Section() {
                    NavigationLink(value: ThingsSection.projects) {
                        SectionRow(icon: "folder", title: "Projects", count: 4)
                    }
                    NavigationLink(value: ThingsSection.areas) {
                        SectionRow(icon: "square.stack", title: "Areas", count: 3)
                    }
                    NavigationLink(value: ThingsSection.tags) {
                        SectionRow(icon: "tag", title: "Tags", count: 9)
                    }
                }
                .listRowBackground(colorScheme == .dark ? Color.white.opacity(0.06) : Color(.systemBackground))
            }
            .listStyle(.sidebar)
            .scrollContentBackground(.hidden)
            .background(Color(.secondarySystemBackground).ignoresSafeArea())
            .navigationDestination(for: ThingsSection.self) { section in
                ThingsListView(section: section, presentedThing: $presentedThing)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        AppRouter.shared.handle(.openSurface(.plan))
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                }
            }
        }
        .onChange(of: path) { _, newPath in
                AppRouter.shared.setThingsDepth(newPath.count)
            }
        .sheet(item: Binding(
            get: { presentedThing.map { PresentedID(id: $0) } },
            set: { presentedThing = $0?.id }
        )) { wrapper in
            NavigationStack { ThingDetailView(thingId: wrapper.id) }
        }
    }
}

// MARK: - Sections enum

enum ThingsSection: Hashable {
    case inbox, saved, projects, areas, tags

    var title: String {
        switch self {
        case .inbox:    return "Inbox"
        case .saved:    return "Saved"
        case .projects: return "Projects"
        case .areas:    return "Areas"
        case .tags:     return "Tags"
        }
    }
}

// MARK: - Section row in the root list

private struct SectionRow: View {
    let icon: String
    let title: String
    let count: Int

    var body: some View {
        HStack {
            Image(systemName: icon)
                .frame(width: 24)
                .foregroundStyle(.primary.opacity(0.8))
            Text(title)
                .foregroundStyle(.primary)
            Spacer()
            Text("\(count)")
                .foregroundStyle(.primary.opacity(0.4))
                .font(.callout)
        }
    }
}

// MARK: - Pushed list of things in a section

private struct ThingsListView: View {
    let section: ThingsSection
    @Binding var presentedThing: String?

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(0..<10, id: \.self) { i in
                    ThingRow(title: "\(section.title) thing #\(i)") {
                        presentedThing = "\(section)-\(i)"
                    }
                    HorizontalDivider(color: .primary.opacity(0.1))
                }
            }
            .padding(.top, 8)
            .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.secondarySystemBackground).ignoresSafeArea())
        .navigationTitle(section.title)
        .navigationBarTitleDisplayMode(.large)
    }
}

#Preview {
    ThingsRootView()
}
