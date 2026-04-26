//
//  ThingDetailView.swift
//  Prototype
//
//  Created by Dima Bykov on 26/04/2026.
//
//
//  Pushed from Things and Plan when user taps a thing.
//
 
import SwiftUI
 
struct ThingDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let thingId: String
 
    var body: some View {
        VStack(spacing: 16) {
            Text("Thing detail")
                .font(.system(size: 32, weight: .semibold))
            Text("ID: \(thingId)")
                .foregroundStyle(.secondary)
            Spacer()
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") { dismiss() }
            }
        }
        .padding(.top, 80)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground).ignoresSafeArea())
        .foregroundStyle(.primary)
    }
}
 
