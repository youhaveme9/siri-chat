//
//  ChatView.swift
//  SiriChat
//
//  Created by Roshan Kumar on 15/04/26.
//

import SwiftUI
import UniformTypeIdentifiers

/// The main chat screen with message list, streaming indicator, and input bar.
struct ChatView: View {
    @State private var viewModel = ChatViewModel()
    @State private var voiceManager = VoiceInputManager()
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Clean background
                Color(.systemBackground)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    if viewModel.isModelAvailable {
                        chatContent
                    } else {
                        unavailableView
                    }
                }
            }
            .navigationTitle("SiriChat")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Image(systemName: "apple.intelligence")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.tint)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        #if !targetEnvironment(simulator)
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        #endif
                        viewModel.newChat()
                    } label: {
                        Image(systemName: "square.and.pencil")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.tint)
                    }
                }
            }
            // File picker sheet
            .fileImporter(
                isPresented: $viewModel.showFilePicker,
                allowedContentTypes: [.text, .plainText, .sourceCode, .json, .xml, .yaml, .data],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    if let url = urls.first {
                        viewModel.attachFile(url: url)
                    }
                case .failure(let error):
                    viewModel.errorMessage = "Failed to pick file: \(error.localizedDescription)"
                }
            }
            // Image generation sheet
            .sheet(isPresented: $viewModel.showImagePlayground) {
                ImageGenerationView { image in
                    viewModel.addGeneratedImage(image)
                }
            }
        }
        .onAppear {
            voiceManager.requestPermissions()
        }
        // Sync voice transcription to input
        .onChange(of: voiceManager.transcribedText) { _, newValue in
            if !newValue.isEmpty {
                viewModel.currentInput = newValue
            }
        }
    }
    
    // MARK: - Chat Content
    
    private var chatContent: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 14) {
                        if viewModel.messages.isEmpty && !viewModel.isGenerating {
                            emptyStateView
                                .padding(.top, 40)
                        }
                        
                        ForEach(viewModel.messages) { message in
                            MessageBubbleView(message: message)
                                .id(message.id)
                        }
                        
                        // Show streaming text or typing indicator
                        if viewModel.isGenerating {
                            if viewModel.streamingText.isEmpty {
                                TypingIndicatorView()
                                    .id("typingIndicator")
                                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                            } else {
                                StreamingBubbleView(text: viewModel.streamingText)
                                    .id("streamingBubble")
                            }
                        }
                        
                        // Bottom spacer
                        Color.clear
                            .frame(height: 4)
                            .id("bottomAnchor")
                    }
                    .padding(.vertical, 8)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: viewModel.messages.count) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        proxy.scrollTo("bottomAnchor", anchor: .bottom)
                    }
                }
                .onChange(of: viewModel.streamingText) {
                    proxy.scrollTo("bottomAnchor", anchor: .bottom)
                }
                .onChange(of: viewModel.isGenerating) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        proxy.scrollTo("bottomAnchor", anchor: .bottom)
                    }
                }
            }
            
            InputBarView(
                text: $viewModel.currentInput,
                isGenerating: viewModel.isGenerating,
                isRecording: voiceManager.isRecording,
                audioLevel: voiceManager.audioLevel,
                hasAttachment: viewModel.hasAttachment,
                attachmentName: viewModel.attachedFileName,
                onSend: {
                    Task { await viewModel.sendMessage() }
                },
                onAttachFile: {
                    viewModel.showFilePicker = true
                },
                onVoiceToggle: {
                    voiceManager.toggleRecording()
                },
                onImageGenerate: {
                    viewModel.showImagePlayground = true
                },
                onRemoveAttachment: {
                    viewModel.removeAttachment()
                }
            )
        }
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            // Animated gradient orb
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.accentColor.opacity(0.12),
                                Color.accentColor.opacity(0.03),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: 70
                        )
                    )
                    .frame(width: 140, height: 140)
                
                Image(systemName: "apple.intelligence")
                    .font(.system(size: 42, weight: .thin))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(hue: 0.62, saturation: 0.5, brightness: 0.85),
                                Color(hue: 0.52, saturation: 0.6, brightness: 0.8)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            VStack(spacing: 6) {
                Text("Apple Intelligence")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Color(.label))
                
                Text("On-device · Private · No API keys")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(.secondary)
            }
            
            // Suggestion chips
            VStack(spacing: 8) {
                suggestionChip("Explain quantum computing", icon: "atom")
                suggestionChip("Write a haiku about coding", icon: "text.quote")
                suggestionChip("Swift concurrency tips", icon: "swift")
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, 32)
    }
    
    private func suggestionChip(_ text: String, icon: String) -> some View {
        Button {
            viewModel.currentInput = text
            Task { await viewModel.sendMessage() }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.tint)
                    .frame(width: 16)
                
                Text(text)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color(.label).opacity(0.75))
                
                Spacer()
                
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(.systemGray6).opacity(0.7))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(Color(.separator).opacity(0.15), lineWidth: 0.5)
                    )
            )
        }
        .disabled(viewModel.isGenerating)
    }
    
    // MARK: - Unavailable View
    
    private var unavailableView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "apple.intelligence")
                .font(.system(size: 52, weight: .thin))
                .foregroundStyle(.tertiary)
            
            VStack(spacing: 8) {
                Text("Apple Intelligence Unavailable")
                    .font(.system(size: 20, weight: .semibold))
                
                Text(viewModel.errorMessage ?? "This device doesn't support on-device AI.")
                    .font(.system(size: 15))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
        }
    }
}

#Preview {
    ChatView()
}
