//
//  InputBarView.swift
//  SiriChat
//
//  Created by Roshan Kumar on 15/04/26.
//

import SwiftUI

/// A floating, minimal input bar with attachment buttons for file, voice, and image.
struct InputBarView: View {
    @Binding var text: String
    let isGenerating: Bool
    let isRecording: Bool
    let audioLevel: Float
    let hasAttachment: Bool
    let attachmentName: String?
    
    let onSend: () -> Void
    let onAttachFile: () -> Void
    let onVoiceToggle: () -> Void
    let onImageGenerate: () -> Void
    let onRemoveAttachment: () -> Void
    
    @FocusState private var isFocused: Bool
    
    private var canSend: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isGenerating
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Attachment preview
            if hasAttachment, let name = attachmentName {
                attachmentPreview(name)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            
            // Voice recording indicator
            if isRecording {
                recordingIndicator
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            
            // Main input area
            VStack(spacing: 8) {
                // Text field row
                HStack(alignment: .bottom, spacing: 10) {
                    // Text input
                    TextField("Message", text: $text, axis: .vertical)
                        .font(.system(size: 16))
                        .lineLimit(1...6)
                        .focused($isFocused)
                        .submitLabel(.send)
                        .onSubmit {
                            if canSend { onSend() }
                        }
                    
                    // Send button
                    if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Button {
                            guard canSend else { return }
                            #if !targetEnvironment(simulator)
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            #endif
                            onSend()
                        } label: {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 30))
                                .foregroundStyle(canSend ? Color.accentColor : Color(.systemGray3))
                                .symbolRenderingMode(.hierarchical)
                        }
                        .disabled(!canSend)
                        .transition(.scale.combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color(.systemGray6).opacity(0.9))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .strokeBorder(
                                    isFocused
                                        ? Color.accentColor.opacity(0.3)
                                        : Color(.separator).opacity(0.2),
                                    lineWidth: 0.5
                                )
                        )
                )
                .animation(.easeInOut(duration: 0.2), value: isFocused)
                
                // Action buttons row
                HStack(spacing: 4) {
                    // File attach
                    toolButton(icon: "paperclip", label: "File") {
                        onAttachFile()
                    }
                    
                    // Voice input
                    toolButton(
                        icon: isRecording ? "mic.fill" : "mic",
                        label: "Voice",
                        isActive: isRecording,
                        activeColor: .red
                    ) {
                        #if !targetEnvironment(simulator)
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        #endif
                        onVoiceToggle()
                    }
                    
                    // Image generation
                    toolButton(icon: "paintpalette", label: "Image") {
                        onImageGenerate()
                    }
                    
                    Spacer()
                    
                    if isGenerating {
                        HStack(spacing: 6) {
                            ProgressView()
                                .scaleEffect(0.7)
                            Text("Thinking...")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.trailing, 8)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .ignoresSafeArea(edges: .bottom)
            )
        }
        .animation(.spring(response: 0.3), value: hasAttachment)
        .animation(.spring(response: 0.3), value: isRecording)
    }
    
    // MARK: - Tool Button
    
    private func toolButton(
        icon: String,
        label: String,
        isActive: Bool = false,
        activeColor: Color = .accentColor,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                Text(label)
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundStyle(isActive ? activeColor : .secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(
                        isActive
                            ? activeColor.opacity(0.1)
                            : Color(.systemGray5).opacity(0.5)
                    )
            )
        }
        .disabled(isGenerating && !isActive)
    }
    
    // MARK: - Attachment Preview
    
    private func attachmentPreview(_ name: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "doc.fill")
                .font(.system(size: 14))
                .foregroundStyle(Color.accentColor)
            
            Text(name)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color(.label))
                .lineLimit(1)
            
            Spacer()
            
            Button {
                onRemoveAttachment()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.accentColor.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(Color.accentColor.opacity(0.12), lineWidth: 0.5)
                )
        )
        .padding(.horizontal, 12)
    }
    
    // MARK: - Recording Indicator
    
    private var recordingIndicator: some View {
        HStack(spacing: 10) {
            // Pulsing red dot
            Circle()
                .fill(Color.red)
                .frame(width: 8, height: 8)
                .scaleEffect(isRecording ? 1.2 : 0.8)
                .opacity(isRecording ? 1 : 0.5)
                .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: isRecording)
            
            Text("Listening...")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
            
            // Simple audio level bar
            HStack(spacing: 2) {
                ForEach(0..<8, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Color.red.opacity(0.6))
                        .frame(width: 3, height: barHeight(for: i))
                }
            }
            .frame(height: 16)
            
            Spacer()
            
            Button {
                onVoiceToggle()
            } label: {
                Text("Done")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.red)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.red.opacity(0.06))
        )
        .padding(.horizontal, 12)
    }
    
    private func barHeight(for index: Int) -> CGFloat {
        let base: CGFloat = 4
        let maxExtra: CGFloat = 12
        let variation = CGFloat(audioLevel) * maxExtra * (0.5 + 0.5 * sin(CGFloat(index) * 1.3))
        return base + variation
    }
}

#Preview {
    VStack {
        Spacer()
        InputBarView(
            text: .constant("Hello"),
            isGenerating: false,
            isRecording: false,
            audioLevel: 0.5,
            hasAttachment: true,
            attachmentName: "readme.txt",
            onSend: {},
            onAttachFile: {},
            onVoiceToggle: {},
            onImageGenerate: {},
            onRemoveAttachment: {}
        )
    }
    .background(Color(.systemBackground))
}
