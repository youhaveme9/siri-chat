# Contributing to SiriChat

Thank you for taking the time to contribute. This document outlines the process for reporting issues, suggesting features, and submitting code changes.

---

## Code of Conduct

This project follows the [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). By participating you are expected to uphold this standard.

---

## Reporting Bugs

Before opening a new issue, search the existing issues to see if it has already been reported.

When filing a bug report, include:

- iOS version and device model
- Xcode version
- A clear description of the expected vs. actual behavior
- Steps to reproduce
- Any relevant error output from the Xcode console

---

## Suggesting Features

Open an issue with the label `enhancement`. Describe:

- The problem the feature would solve
- Your proposed solution
- Any alternatives you considered

---

## Development Setup

1. Fork the repository on GitHub
2. Clone your fork locally:
   ```bash
   git clone https://github.com/your-username/SiriChat.git
   ```
3. Open `SiriChat.xcodeproj` in Xcode 26 beta or later
4. Run on a physical device with Apple Intelligence enabled

There are no package dependencies to install — the project uses only Apple first-party frameworks.

---

## Submitting a Pull Request

1. Create a branch from `main`:
   ```bash
   git checkout -b feature/short-description
   ```

2. Make your changes. Keep commits focused and atomic.

3. Write or update tests where applicable in the `SiriChatTests` target.

4. Ensure the project builds cleanly with no warnings on a physical device target.

5. Open a pull request against the `main` branch. The PR description should explain:
   - What the change does
   - Why it is needed
   - How it was tested

---

## Code Style

- Follow Swift API Design Guidelines
- Use `@Observable` over `ObservableObject` for new observable types
- Keep view files focused on layout; move logic into view models
- Add doc comments (`///`) to public types and non-trivial functions
- Do not introduce third-party dependencies without prior discussion in an issue

---

## Commit Messages

Use the imperative mood in the subject line:

```
Add voice input cancellation support
Fix streaming delta computation on long responses
Refactor attachment preview into a standalone view
```

Keep the subject line under 72 characters. Add a body if the change requires further explanation.

---

## Review Process

All pull requests require at least one approving review before merging. Reviewers may request changes; please address feedback promptly or leave a comment if you disagree with a suggestion.
