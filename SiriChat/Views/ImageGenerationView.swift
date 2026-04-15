//
//  ImageGenerationView.swift
//  SiriChat
//
//  Created by Roshan Kumar on 15/04/26.
//

import SwiftUI
import ImagePlayground

/// Wraps Apple's ImagePlayground for on-device image generation.
/// Presents as a sheet and returns the generated image.
struct ImageGenerationView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.supportsImagePlayground) private var supportsImagePlayground
    let onImageGenerated: (UIImage) -> Void
    
    @State private var showPlayground = false
    @State private var prompt: String = ""
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()
                
                // Icon
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hue: 0.08, saturation: 0.7, brightness: 1.0).opacity(0.15),
                                    Color(hue: 0.85, saturation: 0.6, brightness: 0.95).opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: "paintpalette.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    Color(hue: 0.08, saturation: 0.7, brightness: 1.0),
                                    Color(hue: 0.85, saturation: 0.6, brightness: 0.95)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                
                VStack(spacing: 8) {
                    Text("Create an Image")
                        .font(.system(size: 22, weight: .semibold))
                    
                    Text("Describe what you'd like to create")
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                }
                
                // Prompt input
                TextField("A cat wearing sunglasses on a beach...", text: $prompt, axis: .vertical)
                    .font(.system(size: 16))
                    .lineLimit(2...4)
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemGray6))
                    )
                    .padding(.horizontal, 24)
                
                // Generate button
                Button {
                    showPlayground = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                        Text("Generate with Image Playground")
                            .fontWeight(.semibold)
                    }
                    .font(.system(size: 16))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(
                                supportsImagePlayground
                                ? AnyShapeStyle(LinearGradient(
                                    colors: [
                                        Color(hue: 0.08, saturation: 0.65, brightness: 0.95),
                                        Color(hue: 0.85, saturation: 0.55, brightness: 0.9)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
                                : AnyShapeStyle(Color.gray)
                            )
                    )
                    .padding(.horizontal, 24)
                }
                .disabled(!supportsImagePlayground || prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                
                if !supportsImagePlayground {
                    Text("Image Playground is not available on this device.")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                Spacer()
            }
            .navigationTitle("Image Generation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(.secondary)
                }
            }
            .imagePlaygroundSheet(
                isPresented: $showPlayground,
                concept: prompt
            ) { url in
                // Image Playground returns a URL to the generated image
                if let data = try? Data(contentsOf: url),
                   let image = UIImage(data: data) {
                    onImageGenerated(image)
                }
                dismiss()
            }
        }
    }
}
