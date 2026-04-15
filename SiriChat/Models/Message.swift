//
//  Message.swift
//  SiriChat
//
//  Created by Roshan Kumar on 15/04/26.
//

import Foundation
import SwiftUI

/// The type of content in a message.
enum MessageType: Equatable {
    case text
    case textWithAttachment
    case image
}

/// Represents a single chat message in the conversation.
struct Message: Identifiable, Equatable {
    let id: UUID
    var content: String
    let isUser: Bool
    let timestamp: Date
    let type: MessageType
    
    // Attachment support
    var attachmentName: String?
    var attachmentContent: String?
    
    // Image support
    var imageData: Data?
    
    init(
        id: UUID = UUID(),
        content: String,
        isUser: Bool,
        timestamp: Date = Date(),
        type: MessageType = .text,
        attachmentName: String? = nil,
        attachmentContent: String? = nil,
        imageData: Data? = nil
    ) {
        self.id = id
        self.content = content
        self.isUser = isUser
        self.timestamp = timestamp
        self.type = type
        self.attachmentName = attachmentName
        self.attachmentContent = attachmentContent
        self.imageData = imageData
    }
    
    /// Formatted timestamp string for display.
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }
    
    /// Get UIImage from imageData if available.
    var image: UIImage? {
        guard let data = imageData else { return nil }
        return UIImage(data: data)
    }
}
