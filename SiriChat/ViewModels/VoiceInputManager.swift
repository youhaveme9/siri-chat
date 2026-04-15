//
//  VoiceInputManager.swift
//  SiriChat
//
//  Created by Roshan Kumar on 15/04/26.
//

import Foundation
import Speech
import AVFoundation
import Observation

/// Manages speech-to-text input using SFSpeechRecognizer and AVAudioEngine.
@Observable
final class VoiceInputManager {
    
    enum State: Equatable {
        case idle
        case recording
        case processing
        case error(String)
    }
    
    var state: State = .idle
    var transcribedText: String = ""
    var isAuthorized: Bool = false
    var audioLevel: Float = 0.0
    
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale.current)
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private var silenceTimer: Timer?
    
    var isRecording: Bool {
        state == .recording
    }
    
    // MARK: - Permissions
    
    func requestPermissions() {
        SFSpeechRecognizer.requestAuthorization { [weak self] authStatus in
            DispatchQueue.main.async {
                switch authStatus {
                case .authorized:
                    self?.requestMicrophonePermission()
                case .denied, .restricted:
                    self?.isAuthorized = false
                    self?.state = .error("Speech recognition permission denied. Enable in Settings.")
                case .notDetermined:
                    self?.isAuthorized = false
                @unknown default:
                    self?.isAuthorized = false
                }
            }
        }
    }
    
    private func requestMicrophonePermission() {
        AVAudioApplication.requestRecordPermission { [weak self] granted in
            DispatchQueue.main.async {
                self?.isAuthorized = granted
                if !granted {
                    self?.state = .error("Microphone permission denied. Enable in Settings.")
                }
            }
        }
    }
    
    // MARK: - Recording
    
    func toggleRecording() {
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }
    
    func startRecording() {
        guard isAuthorized else {
            requestPermissions()
            return
        }
        
        guard let recognizer = speechRecognizer, recognizer.isAvailable else {
            state = .error("Speech recognition is not available.")
            return
        }
        
        // Cancel any previous task
        recognitionTask?.cancel()
        recognitionTask = nil
        
        // Configure audio session
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            state = .error("Failed to set up audio session.")
            return
        }
        
        // Create recognition request
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let request = recognitionRequest else { return }
        request.shouldReportPartialResults = true
        request.addsPunctuation = true
        
        // Start recognition task
        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }
            
            if let result {
                DispatchQueue.main.async {
                    self.transcribedText = result.bestTranscription.formattedString
                    
                    // Reset silence timer
                    self.silenceTimer?.invalidate()
                    self.silenceTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: false) { _ in
                        self.stopRecording()
                    }
                }
            }
            
            if error != nil || (result?.isFinal ?? false) {
                DispatchQueue.main.async {
                    self.stopAudioEngine()
                    if self.state == .recording {
                        self.state = .idle
                    }
                }
            }
        }
        
        // Install audio tap
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
            
            // Calculate audio level for visualization
            let channelData = buffer.floatChannelData?[0]
            let frames = buffer.frameLength
            if let data = channelData {
                var sum: Float = 0
                for i in 0..<Int(frames) {
                    sum += abs(data[i])
                }
                let avg = sum / Float(frames)
                DispatchQueue.main.async {
                    self?.audioLevel = min(avg * 10, 1.0)
                }
            }
        }
        
        do {
            audioEngine.prepare()
            try audioEngine.start()
            state = .recording
            transcribedText = ""
        } catch {
            state = .error("Failed to start audio engine.")
        }
    }
    
    func stopRecording() {
        silenceTimer?.invalidate()
        silenceTimer = nil
        stopAudioEngine()
        state = transcribedText.isEmpty ? .idle : .processing
        
        // Brief delay then mark as idle
        if !transcribedText.isEmpty {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                self?.state = .idle
            }
        }
    }
    
    private func stopAudioEngine() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil
        audioLevel = 0
    }
}
