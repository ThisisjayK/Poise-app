import AppKit
@preconcurrency import AVFoundation
import CoreGraphics
@preconcurrency import Speech

public struct PermissionSnapshot: Equatable, Sendable {
    public var screenRecordingGranted: Bool
    public var microphoneGranted: Bool
    public var speechRecognitionGranted: Bool

    public init(
        screenRecordingGranted: Bool = false,
        microphoneGranted: Bool = false,
        speechRecognitionGranted: Bool = false
    ) {
        self.screenRecordingGranted = screenRecordingGranted
        self.microphoneGranted = microphoneGranted
        self.speechRecognitionGranted = speechRecognitionGranted
    }
}

@MainActor
public enum PermissionsHelper {
    public static func currentSnapshot() -> PermissionSnapshot {
        let screenOK = CGPreflightScreenCaptureAccess()
        let micOK = AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
        let speechOK = SFSpeechRecognizer.authorizationStatus() == .authorized
        return PermissionSnapshot(
            screenRecordingGranted: screenOK,
            microphoneGranted: micOK,
            speechRecognitionGranted: speechOK
        )
    }

    public static func requestMicrophone() async -> Bool {
        let status = AVCaptureDevice.authorizationStatus(for: .audio)
        switch status {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .audio)
        default:
            return false
        }
    }

    public static func requestSpeechRecognition() async -> Bool {
        let status = SFSpeechRecognizer.authorizationStatus()
        switch status {
        case .authorized:
            return true
        case .notDetermined:
            return await withCheckedContinuation { continuation in
                SFSpeechRecognizer.requestAuthorization { newStatus in
                    continuation.resume(returning: newStatus == .authorized)
                }
            }
        default:
            return false
        }
    }

    public static func requestScreenRecording() -> Bool {
        CGRequestScreenCaptureAccess()
    }

    public static func openScreenRecordingSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
            NSWorkspace.shared.open(url)
        }
    }

    public static func openMicrophoneSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone") {
            NSWorkspace.shared.open(url)
        }
    }

    public static func openSpeechSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_SpeechRecognition") {
            NSWorkspace.shared.open(url)
        }
    }
}
