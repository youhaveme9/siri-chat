//
//  MessageBubbleView.swift
//  SiriChat
//
//  Created by Roshan Kumar on 15/04/26.
//

import SwiftUI

/// A minimal, beautiful chat bubble with clean design.
/// User messages use a solid accent tint, AI messages use a clean surface.
struct MessageBubbleView: View {
    let message: Message
    @State private var appeared = false
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            if message.isUser { Spacer(minLength: 40) }
            
            if !message.isUser {
                aiAvatar
                    .opacity(appeared ? 1 : 0)
            }
            
            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 6) {
                // Attachment chip (if present)
                if let fileName = message.attachmentName {
                    attachmentChip(fileName)
                }
                
                // Message content
                bubbleContent
                
                // Timestamp
                Text(message.formattedTime)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(.tertiary)
                    .padding(.horizontal, 4)
            }
            
            if !message.isUser { Spacer(minLength: 40) }
        }
        .padding(.horizontal, 14)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 8)
        .onAppear {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                appeared = true
            }
        }
    }
    
    // MARK: - Bubble Content
    
    @ViewBuilder
    private var bubbleContent: some View {
        switch message.type {
        case .image:
            if let uiImage = message.image {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: 260, maxHeight: 260)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
            }
        case .text, .textWithAttachment:
            textBubble
        }
    }
    
    private var textBubble: some View {
        Text(formattedContent)
            .font(.system(size: 15.5))
            .lineSpacing(2)
            .foregroundStyle(message.isUser ? .white : Color(.label))
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(bubbleBackground)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(
                color: message.isUser
                    ? Color.accentColor.opacity(0.15)
                    : Color.black.opacity(0.04),
                radius: message.isUser ? 8 : 4,
                y: 2
            )
    }
    
    /// Simple markdown-like formatting for bold and code.
    private var formattedContent: AttributedString {
        do {
            return try AttributedString(markdown: message.content, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))
        } catch {
            return AttributedString(message.content)
        }
    }
    
    // MARK: - Bubble Background
    
    @ViewBuilder
    private var bubbleBackground: some View {
        if message.isUser {
            // Clean solid accent
            LinearGradient(
                colors: [
                    Color(hue: 0.62, saturation: 0.55, brightness: 0.88),
                    Color(hue: 0.68, saturation: 0.60, brightness: 0.78)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            // Clean surface with thin border
            RoundedRectangle(cornerRadius: 20)
                .fill(colorScheme == .dark
                      ? Color(.systemGray6)
                      : Color.white
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(
                            Color(.separator).opacity(0.3),
                            lineWidth: 0.5
                        )
                )
        }
    }
    
    // MARK: - AI Avatar
    
    private var aiAvatar: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hue: 0.62, saturation: 0.45, brightness: 0.92),
                            Color(hue: 0.52, saturation: 0.55, brightness: 0.85)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 28, height: 28)
            
            Image(systemName: "apple.intelligence")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white)
        }
        .offset(y: 2)
    }
    
    // MARK: - Attachment Chip
    
    private func attachmentChip(_ name: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "doc.fill")
                .font(.system(size: 12))
                .foregroundStyle(Color.accentColor)
            
            Text(name)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(Color.accentColor.opacity(0.08))
                .overlay(
                    Capsule()
                        .strokeBorder(Color.accentColor.opacity(0.15), lineWidth: 0.5)
                )
        )
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 12) {
            MessageBubbleView(message: Message(content: "Hello! How can I help you today?", isUser: false))
            MessageBubbleView(message: Message(content: "What's the capital of France?", isUser: true))
            MessageBubbleView(message: Message(
                content: "The capital of France is **Paris**. It's known as the *City of Light* and is famous for landmarks like the `Eiffel Tower`.",
                isUser: false
            ))
            MessageBubbleView(message: Message(
                content: "Check this file",
                isUser: true,
                type: .textWithAttachment,
                attachmentName: "report.txt"
            ))
        }
        .padding(.vertical)
    }
    .background(Color(.systemBackground))
}
