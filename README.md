# SiriChat

A minimal, privacy-first iOS chat application powered entirely by Apple's on-device FoundationModels framework. All inference runs locally — no data ever leaves your device, no API keys required, no internet connection needed.

---

## Overview

SiriChat is a native SwiftUI application built around Apple Intelligence. It demonstrates a clean MVVM architecture integrating `FoundationModels` for multi-turn language model sessions with real-time streaming, along with `ImagePlayground` for on-device image generation and `Speech` for voice input.

The project is intentionally minimal in its dependencies — it relies entirely on Apple's first-party frameworks and compiles with zero third-party packages.

---

## Screenshots

<table>
  <tr>
    <td align="center"><img src="screenshots/IMG_2094.PNG" width="260" alt="Welcome screen with suggested prompts"/><br/>Welcome screen</td>
    <td align="center"><img src="screenshots/IMG_2095.PNG" width="260" alt="Active conversation with streaming response"/><br/>Streaming response</td>
  </tr>
</table>

---

## Features

- **On-device inference** via `FoundationModels` — fully private, no network calls
- **Streaming responses** — tokens appear in real time as the model generates
- **Voice input** — dictate messages using the `Speech` framework
- **File attachments** — attach text-based files and include their content as context
- **Image generation** — generate images on-device via `ImagePlayground`
- **Multi-turn conversations** — stateful sessions maintained by `LanguageModelSession`
- **New chat** — reset the session while keeping the app open

---

## Requirements

| Requirement | Version |
|---|---|
| iOS | 26.0+ |
| Xcode | 26.0 beta or later |
| Swift | 6.0+ |
| Device | iPhone 15 Pro or later |
| Apple Intelligence | Enabled in Settings |

> The app requires a physical device with Apple Intelligence enabled. The Simulator does not support the full FoundationModels stack and will display informative error messages when the model is unavailable.

---

## Architecture

The project follows a standard MVVM pattern with SwiftUI's native `@Observable` macro.

```
SiriChat/
├── Models/
│   └── Message.swift           # Chat message model (text, attachment, image)
├── ViewModels/
│   └── ChatViewModel.swift     # Session management, streaming, file/image handling
└── Views/
    ├── ChatView.swift          # Main conversation screen
    ├── InputBarView.swift      # Floating input bar with action buttons
    ├── MessageBubbleView.swift # Individual message rendering
    ├── TypingIndicatorView.swift
    └── ImageGenerationView.swift
```

### Key Design Decisions

- `ChatViewModel` owns the `LanguageModelSession` and is reconstructed on "New Chat" to fully reset conversation state.
- Streaming is handled by iterating over `session.streamResponse(to:)` and computing deltas from cumulative snapshots.
- File content is injected directly into the prompt with a 3,000-character cap to stay within the model's context window.
- `@Observable` is preferred over `ObservableObject` + `@Published` to reduce boilerplate and align with the Swift 5.9+ observation model.

---

## Getting Started

1. Clone the repository:

   ```bash
   git clone https://github.com/your-username/SiriChat.git
   cd SiriChat
   ```

2. Open the project in Xcode 26 beta or later:

   ```bash
   open SiriChat.xcodeproj
   ```

3. Select your physical iPhone as the run target. Apple Intelligence must be enabled on the device under **Settings > Apple Intelligence & Siri**.

4. Build and run (`Cmd+R`).

No additional configuration, signing setup beyond your own team, or package installation is required.

---

## Apple Intelligence Setup

If the model reports as unavailable at runtime:

1. On your iPhone, go to **Settings > Apple Intelligence & Siri**
2. Ensure Apple Intelligence is toggled on
3. Wait for the on-device model to finish downloading (this may take a few minutes on first setup)
4. Relaunch the app

---

## Frameworks Used

| Framework | Purpose |
|---|---|
| `FoundationModels` | On-device language model sessions and streaming |
| `ImagePlayground` | On-device image generation |
| `Speech` | Voice-to-text input |
| `SwiftUI` | Declarative UI |
| `UniformTypeIdentifiers` | File picker type filtering |

---

## Contributing

Contributions are welcome. Please follow these steps:

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/your-feature-name`
3. Commit your changes with clear messages
4. Open a pull request against the `main` branch

Please read [CONTRIBUTING.md](CONTRIBUTING.md) before submitting a pull request.

---

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.

---

## Acknowledgments

Built using Apple's FoundationModels framework introduced at WWDC 2025. This project is not affiliated with or endorsed by Apple Inc.
