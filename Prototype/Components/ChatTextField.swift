//
//  ChatTextField.swift
//  Prototype
//
//  Created by Dima Bykov on 26/04/2026.
//

import SwiftUI

struct ChatTextField: View {
    @Binding var text: String
    var placeholder: String = "Message"
    var isSendingDisabled: Bool = false   // external veto: streaming, offline, rate-limited, etc.
    var onSend: () -> Void
    
    @FocusState private var isFocused: Bool
    
    private var hasContent: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private var canSend: Bool {
        hasContent && !isSendingDisabled
    }
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            TextField(placeholder, text: $text, axis: .vertical)
                .font(.system(size: 18))
                .lineLimit(1...5)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .focused($isFocused)
                .onSubmit(send)
            
            if canSend {
                Button(action: send) {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(height: 20)
                }
                .buttonStyle(.borderedProminent)
                .padding(.bottom, 6)
                .padding(.trailing, 8)
                .transition(.scale.combined(with: .opacity))
                .accessibilityLabel("Send message")
            }
        }
        .frame(minHeight: 48)
        .glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .animation(.snappy, value: hasContent)
    }
    
    private func send() {
        guard canSend else { return }
        onSend()
        isFocused = true
    }
}
