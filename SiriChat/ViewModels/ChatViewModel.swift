//
//  ChatViewModel.swift
//  SiriChat
//
//  Created by Roshan Kumar on 15/04/26.
//

import Foundation
import FoundationModels
import Observation
import UIKit

/// ViewModel managing the chat session with Apple's on-device foundation model.
/// Uses LanguageModelSession for multi-turn conversations with streaming support.
@Observable
final class ChatViewModel {
    
    // MARK: - Published State
    
    var messages: [Message] = []
    var currentInput: String = ""
    var isGenerating: Bool = false
    var streamingText: String = ""
    var errorMessage: String?
    var isModelAvailable: Bool = true
    
    // File attachment
    var attachedFileName: String?
    var attachedFileContent: String?
    var hasAttachment: Bool { attachedFileName != nil }
    
    // Sheets
    var showFilePicker: Bool = false
    var showImagePlayground: Bool = false
    
    // MARK: - Private
    
    private var session: LanguageModelSession
    private var streamingMessageID: UUID?
    
    // MARK: - Init
    
    init() {
        self.session = LanguageModelSession()
        checkModelAvailability()
    }
    
    // MARK: - Model Availability
    
    /// Check if the on-device model is available on this device.
    private func checkModelAvailability() {
        let availability = SystemLanguageModel.default.availability
        switch availability {
        case .available:
            isModelAvailable = true
        case .unavailable:
            isModelAvailable = false
            errorMessage = "Apple Intelligence is not available on this device. Requires iPhone 15 Pro or later with Apple Intelligence enabled."
        default:
            isModelAvailable = false
            errorMessage = "The on-device AI model is not ready. Please ensure Apple Intelligence is enabled in Settings."
        }
    }
    
    // MARK: - Send Message
    
    /// Send a message and stream the AI response token-by-token.
    func sendMessage() async {
        let text = currentInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isGenerating else { return }
        
        // Reset error
        errorMessage = nil
        
        // Build user message
        let userMessage = Message(
            content: text,
            isUser: true,
            type: hasAttachment ? .textWithAttachment : .text,
            attachmentName: attachedFileName
        )
        messages.append(userMessage)
        
        // Build the prompt (include file content if attached)
        var prompt = text
        if let fileName = attachedFileName, let fileContent = attachedFileContent {
            prompt = "I'm sharing a file with you.\n\n📎 File: \(fileName)\n```\n\(fileContent)\n```\n\n\(text)"
        }
        
        // Clear input
        currentInput = ""
        let savedFileName = attachedFileName
        removeAttachment()
        
        // Start generating
        isGenerating = true
        streamingText = ""
        let assistantID = UUID()
        streamingMessageID = assistantID
        
        do {
            // Use streaming for real-time token output
            let stream = session.streamResponse(to: prompt)
            var previousContent = ""
            
            for try await snapshot in stream {
                let content = snapshot.content
                // FoundationModels returns cumulative text — compute the delta
                if content.count > previousContent.count {
                    streamingText = content
                }
                previousContent = content
            }
            
            // Streaming complete — add the final message
            let finalContent = previousContent.isEmpty ? "I couldn't generate a response." : previousContent
            let assistantMessage = Message(
                id: assistantID,
                content: finalContent,
                isUser: false
            )
            messages.append(assistantMessage)
            
        } catch {
            // Handle errors gracefully
            let errorText = handleError(error)
            let errorMsg = Message(
                id: assistantID,
                content: errorText,
                isUser: false
            )
            messages.append(errorMsg)
            errorMessage = errorText
        }
        
        // Clean up
        isGenerating = false
        streamingText = ""
        streamingMessageID = nil
    }
    
    // MARK: - File Attachment
    
    /// Attach a file from a security-scoped URL.
    func attachFile(url: URL) {
        guard url.startAccessingSecurityScopedResource() else { return }
        defer { url.stopAccessingSecurityScopedResource() }
        
        do {
            let data = try Data(contentsOf: url)
            let fileName = url.lastPathComponent
            
            // Try to read as text
            if let textContent = String(data: data, encoding: .utf8) {
                attachedFileName = fileName
                // Limit file content to avoid exceeding context window
                let maxChars = 3000
                if textContent.count > maxChars {
                    attachedFileContent = String(textContent.prefix(maxChars)) + "\n... (truncated)"
                } else {
                    attachedFileContent = textContent
                }
            } else {
                attachedFileName = fileName
                attachedFileContent = "[Binary file: \(fileName), \(data.count) bytes]"
            }
        } catch {
            errorMessage = "Failed to read file: \(error.localizedDescription)"
        }
    }
    
    /// Remove the current attachment.
    func removeAttachment() {
        attachedFileName = nil
        attachedFileContent = nil
    }
    
    // MARK: - Image Generation
    
    /// Add a generated image to the chat.
    func addGeneratedImage(_ image: UIImage) {
        guard let data = image.pngData() else { return }
        
        let imageMessage = Message(
            content: "Generated image",
            isUser: false,
            type: .image,
            imageData: data
        )
        messages.append(imageMessage)
    }
    
    // MARK: - New Chat
    
    /// Start a fresh conversation by creating a new session.
    func newChat() {
        messages.removeAll()
        streamingText = ""
        isGenerating = false
        errorMessage = nil
        removeAttachment()
        session = LanguageModelSession()
    }
    
    // MARK: - Error Handling
    
    private func handleError(_ error: Error) -> String {
        let description = String(describing: error)
        
        // Simulator-specific: safety model or thoughtContents decoding failures
        if description.contains("thoughtContents") || description.contains("instruct_300m.safety")
            || description.contains("SensitiveContentAnalysis") {
            return "🖥️ The on-device AI model is not fully available in the Simulator. Please run on a physical iPhone with Apple Intelligence enabled."
        } else if error is DecodingError {
            return "🖥️ Model decoding error — this typically happens in the Simulator. Please test on a physical device with Apple Intelligence."
        } else if description.contains("guardedContent") || description.contains("guardrail") {
            return "⚠️ The model declined to respond to this request due to content safety guidelines."
        } else if description.contains("contextOverflow") || description.contains("context") {
            return "📝 The conversation has grown too long. Please start a new chat."
        } else if description.contains("unavailable") {
            return "🔌 The AI model is currently unavailable. Please try again later."
        } else {
            return "Something went wrong: \(error.localizedDescription)"
        }
    }
}
