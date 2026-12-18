@preconcurrency import AVFoundation
import CoreAudio
@preconcurrency import CoreMedia
import Foundation
import PoiseCore
@preconcurrency import ScreenCaptureKit

public enum AudioChannelRole: Sendable {
    case systemAudio
    case microphone
}

public protocol CallAudioCaptureDelegate: AnyObject, Sendable {
    func callAudioDidReceive(sampleBuffer: CMSampleBuffer, role: AudioChannelRole, pcm16: [Int16], rms: Float)
    func callAudioDidReceive(pcmBuffer: AVAudioPCMBuffer, role: AudioChannelRole, pcm16: [Int16], rms: Float)
    func callAudioDidFail(error: String, recoverable: Bool)
    func callAudioDidWarn(message: String)
}

public final class CallAudioCapture: NSObject, SCStreamOutput, SCStreamDelegate, @unchecked Sendable {
    public weak var delegate: CallAudioCaptureDelegate?

    private var stream: SCStream?
    private var audioEngine: AVAudioEngine?
    private var engineConfigObserver: NSObjectProtocol?
    private var configChangeWorkItem: DispatchWorkItem?
    private let screenQueue = DispatchQueue(label: "com.personal.poise.screen", qos: .utility)
    private let audioQueue = DispatchQueue(label: "com.personal.poise.audio", qos: .userInitiated)
    private var deviceListeners: [(AudioObjectPropertyAddress, AudioObjectPropertyListenerBlock)] = []

    public func start(mode: AudioCaptureMode) async throws {
        await stop()

        switch mode {
        case .micOnly:
            try startMicEngine()
        case .systemOnly:
            try await startScreenCapture()
        case .systemAndMic:
            // Run SCStream for system/call audio and AVAudioEngine for mic independently
            // so headset/USB-C format switches don't stall system audio capture.
            try await startScreenCapture()
            do {
                try startMicEngine()
            } catch {
                // Keep system call audio running even if mic hardware is busy
                delegate?.callAudioDidWarn(
                    message: "Mic unavailable (\(error.localizedDescription)); capturing call audio only."
                )
            }
        }
        startDeviceListeners()
    }

    public func stop() async {
        stopDeviceListeners()
        configChangeWorkItem?.cancel()
        configChangeWorkItem = nil
        if let observer = engineConfigObserver {
            NotificationCenter.default.removeObserver(observer)
            engineConfigObserver = nil
        }
        if let activeStream = stream {
            stream = nil
            try? await activeStream.stopCapture()
        }
        if let engine = audioEngine {
            engine.inputNode.removeTap(onBus: 0)
            engine.stop()
            audioEngine = nil
        }
    }

    private func startMicEngine() throws {
        let engine = AVAudioEngine()
        let inputNode = engine.inputNode
        engine.prepare()

        let hwFormat = inputNode.inputFormat(forBus: 0)
        let outFormat = inputNode.outputFormat(forBus: 0)
        let activeChannels = max(hwFormat.channelCount, outFormat.channelCount)
        let activeRate = max(hwFormat.sampleRate, outFormat.sampleRate)
        guard activeChannels > 0, activeRate > 0 else {
            throw NSError(
                domain: "PoiseCapture",
                code: -2,
                userInfo: [NSLocalizedDescriptionKey: "No active microphone input device detected."]
            )
        }

        // Pass nil format so AVAudioEngine binds dynamically to the active headset / EarPods / built-in sample rate
        inputNode.installTap(onBus: 0, bufferSize: 2048, format: nil) { [weak self] buffer, _ in
            guard let self else { return }
            let (pcm16, rms) = AudioBufferUtils.extractPCM16MonoAndRMS(from: buffer)
            if !pcm16.isEmpty {
                self.delegate?.callAudioDidReceive(pcmBuffer: buffer, role: .microphone, pcm16: pcm16, rms: rms)
            }
        }

        try engine.start()
        self.audioEngine = engine

        // Observe route/headset changes only after startup completes, debouncing rapid AUHAL switch events
        engineConfigObserver = NotificationCenter.default.addObserver(
            forName: .AVAudioEngineConfigurationChange,
            object: engine,
            queue: nil
        ) { [weak self] _ in
            self?.scheduleDeviceChangeRestart()
        }
    }

    /// Debounces bursts of device events into one restart, which rebinds the mic
    /// to the current default input and restarts call-audio capture.
    private func scheduleDeviceChangeRestart() {
        audioQueue.async { [weak self] in
            guard let self else { return }
            self.configChangeWorkItem?.cancel()
            let work = DispatchWorkItem { [weak self] in
                self?.delegate?.callAudioDidFail(
                    error: "Audio device changed (headphones or call voice mode switched).",
                    recoverable: true
                )
            }
            self.configChangeWorkItem = work
            self.audioQueue.asyncAfter(deadline: .now() + 0.45, execute: work)
        }
    }

    /// Watches the system default input and output devices so capture follows
    /// headphones, AirPods, USB mics, or a newly selected output automatically.
    private func startDeviceListeners() {
        stopDeviceListeners()
        let selectors: [AudioObjectPropertySelector] = [
            kAudioHardwarePropertyDefaultInputDevice,
            kAudioHardwarePropertyDefaultOutputDevice
        ]
        for selector in selectors {
            var address = AudioObjectPropertyAddress(
                mSelector: selector,
                mScope: kAudioObjectPropertyScopeGlobal,
                mElement: kAudioObjectPropertyElementMain
            )
            let block: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
                self?.scheduleDeviceChangeRestart()
            }
            let status = AudioObjectAddPropertyListenerBlock(
                AudioObjectID(kAudioObjectSystemObject), &address, audioQueue, block
            )
            if status == noErr {
                deviceListeners.append((address, block))
            }
        }
    }

    private func stopDeviceListeners() {
        for (address, block) in deviceListeners {
            var addr = address
            AudioObjectRemovePropertyListenerBlock(
                AudioObjectID(kAudioObjectSystemObject), &addr, audioQueue, block
            )
        }
        deviceListeners.removeAll()
    }

    private func startScreenCapture() async throws {
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
        guard let display = content.displays.first else {
            throw NSError(
                domain: "PoiseCapture",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "No active display found for system audio capture."]
            )
        }

        let selfBundleID = Bundle.main.bundleIdentifier
        let excludedApps = content.applications.filter { app in
            guard let selfBundleID else { return false }
            return app.bundleIdentifier == selfBundleID
        }

        let filter = SCContentFilter(
            display: display,
            excludingApplications: excludedApps,
            exceptingWindows: []
        )

        let config = SCStreamConfiguration()
        config.width = 2
        config.height = 2
        config.minimumFrameInterval = CMTime(value: 1, timescale: 1)
        config.showsCursor = false
        config.capturesAudio = true
        config.excludesCurrentProcessAudio = true
        config.sampleRate = 48_000
        config.channelCount = 1
        config.captureMicrophone = false

        let scStream = SCStream(filter: filter, configuration: config, delegate: self)
        try scStream.addStreamOutput(self, type: .screen, sampleHandlerQueue: screenQueue)
        try scStream.addStreamOutput(self, type: .audio, sampleHandlerQueue: audioQueue)

        try await scStream.startCapture()
        self.stream = scStream
    }

    public func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
        guard CMSampleBufferDataIsReady(sampleBuffer) else { return }

        if type == .audio {
            let (pcm16, rms) = AudioBufferUtils.extractPCM16MonoAndRMS(from: sampleBuffer)
            if !pcm16.isEmpty {
                delegate?.callAudioDidReceive(sampleBuffer: sampleBuffer, role: .systemAudio, pcm16: pcm16, rms: rms)
            }
        }
    }

    public func stream(_ stream: SCStream, didStopWithError error: any Error) {
        let nsError = error as NSError
        let isPermissionRevoked = nsError.domain == "com.apple.ScreenCaptureKit.SCStreamErrorDomain"
            && (nsError.code == -3801 || nsError.code == -3805)
        delegate?.callAudioDidFail(error: error.localizedDescription, recoverable: !isPermissionRevoked)
    }
}
