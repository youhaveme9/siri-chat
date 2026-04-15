//
//  TypingIndicatorView.swift
//  SiriChat
//
//  Created by Roshan Kumar on 15/04/26.
//

import SwiftUI

/// Modern shimmer-style typing indicator shown while the AI model is generating.
struct TypingIndicatorView: View {
    @State private var phase: CGFloat = 0
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            // AI Avatar
            aiAvatar
            
            // Shimmer bar
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(Color(.label).opacity(0.25))
                        .frame(width: 7, height: 7)
                        .scaleEffect(dotScale(for: i))
                        .opacity(dotOpacity(for: i))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color(.systemGray6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .strokeBorder(Color(.separator).opacity(0.2), lineWidth: 0.5)
                    )
            )
            
            Spacer()
        }
        .padding(.horizontal, 14)
        .onAppear {
            withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                phase = 1
            }
        }
    }
    
    private func dotScale(for index: Int) -> CGFloat {
        let offset = CGFloat(index) / 3.0
        let adjustedPhase = (phase + offset).truncatingRemainder(dividingBy: 1.0)
        return 0.6 + 0.4 * sin(adjustedPhase * .pi * 2)
    }
    
    private func dotOpacity(for index: Int) -> CGFloat {
        let offset = CGFloat(index) / 3.0
        let adjustedPhase = (phase + offset).truncatingRemainder(dividingBy: 1.0)
        return 0.3 + 0.7 * sin(adjustedPhase * .pi * 2)
    }
    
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
}

/// Shows AI's partial streaming text in a clean bubble as it generates.
struct StreamingBubbleView: View {
    let text: String
    @State private var cursorVisible = true
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            // AI Avatar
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
            
            VStack(alignment: .leading) {
                HStack(alignment: .bottom, spacing: 0) {
                    Text(text)
                        .font(.system(size: 15.5))
                        .lineSpacing(2)
                        .foregroundStyle(Color(.label))
                    
                    // Minimal blinking cursor
                    Rectangle()
                        .fill(Color.accentColor)
                        .frame(width: 2, height: 16)
                        .opacity(cursorVisible ? 1 : 0)
                        .animation(
                            .easeInOut(duration: 0.5).repeatForever(autoreverses: true),
                            value: cursorVisible
                        )
                        .padding(.leading, 1)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(.systemGray6))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .strokeBorder(Color(.separator).opacity(0.2), lineWidth: 0.5)
                        )
                )
            }
            
            Spacer(minLength: 40)
        }
        .padding(.horizontal, 14)
        .onAppear {
            cursorVisible = false
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        TypingIndicatorView()
        StreamingBubbleView(text: "The capital of France is Paris...")
    }
    .padding(.vertical)
    .background(Color(.systemBackground))
}
