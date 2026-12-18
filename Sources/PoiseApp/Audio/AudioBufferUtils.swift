@preconcurrency import AVFoundation
@preconcurrency import CoreMedia
import Foundation

public enum AudioBufferUtils {
    /// Extracts mono 16kHz Int16 PCM samples and RMS amplitude [0, 1] from an uncompressed CMSampleBuffer.
    public static func extractPCM16MonoAndRMS(from sampleBuffer: CMSampleBuffer) -> (samples: [Int16], rms: Float) {
        guard CMSampleBufferGetNumSamples(sampleBuffer) > 0,
              let formatDesc = CMSampleBufferGetFormatDescription(sampleBuffer),
              let asbdPtr = CMAudioFormatDescriptionGetStreamBasicDescription(formatDesc) else {
            return ([], 0)
        }

        let asbd = asbdPtr.pointee
        let isFloat = (asbd.mFormatFlags & kAudioFormatFlagIsFloat) != 0
        let isSignedInt = (asbd.mFormatFlags & kAudioFormatFlagIsSignedInteger) != 0
        let isNonInterleaved = (asbd.mFormatFlags & kAudioFormatFlagIsNonInterleaved) != 0
        let channels = max(Int(asbd.mChannelsPerFrame), 1)
        let srcRate = max(asbd.mSampleRate, 8000)

        var blockBufferOut: CMBlockBuffer?
        var bufferListSizeNeeded = 0

        let probeStatus = CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(
            sampleBuffer,
            bufferListSizeNeededOut: &bufferListSizeNeeded,
            bufferListOut: nil,
            bufferListSize: 0,
            blockBufferAllocator: nil,
            blockBufferMemoryAllocator: nil,
            flags: 0,
            blockBufferOut: nil
        )
        guard probeStatus == noErr || probeStatus == kCMSampleBufferError_ArrayTooSmall,
              bufferListSizeNeeded > 0 else {
            return ([], 0)
        }

        let rawABL = UnsafeMutableRawPointer.allocate(
            byteCount: bufferListSizeNeeded,
            alignment: MemoryLayout<AudioBufferList>.alignment
        )
        defer { rawABL.deallocate() }
        let ablPtr = rawABL.assumingMemoryBound(to: AudioBufferList.self)

        let status = CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(
            sampleBuffer,
            bufferListSizeNeededOut: nil,
            bufferListOut: ablPtr,
            bufferListSize: bufferListSizeNeeded,
            blockBufferAllocator: nil,
            blockBufferMemoryAllocator: nil,
            flags: kCMSampleBufferFlag_AudioBufferList_Assure16ByteAlignment,
            blockBufferOut: &blockBufferOut
        )
        guard status == noErr else { return ([], 0) }

        let buffers = UnsafeMutableAudioBufferListPointer(ablPtr)
        guard let firstBuffer = buffers.first,
              let dataPtr = firstBuffer.mData,
              firstBuffer.mDataByteSize > 0 else {
            return ([], 0)
        }

        var monoFloats: [Float] = []
        if isFloat && asbd.mBitsPerChannel == 32 {
            let totalSamples = Int(firstBuffer.mDataByteSize) / MemoryLayout<Float>.size
            let frameCount = isNonInterleaved ? totalSamples : (totalSamples / channels)
            guard frameCount > 0 else { return ([], 0) }
            monoFloats = [Float](repeating: 0, count: frameCount)
            if isNonInterleaved {
                let activeChannels = max(1, min(channels, buffers.count))
                for ch in 0..<activeChannels {
                    if let chPtr = buffers[ch].mData?.assumingMemoryBound(to: Float.self) {
                        for i in 0..<frameCount { monoFloats[i] += chPtr[i] }
                    }
                }
                let inv = 1.0 / Float(activeChannels)
                for i in 0..<frameCount { monoFloats[i] *= inv }
            } else {
                let ptr = dataPtr.assumingMemoryBound(to: Float.self)
                for i in 0..<frameCount {
                    var sum: Float = 0
                    for ch in 0..<channels { sum += ptr[i * channels + ch] }
                    monoFloats[i] = sum / Float(channels)
                }
            }
        } else if isSignedInt && asbd.mBitsPerChannel == 16 {
            let totalSamples = Int(firstBuffer.mDataByteSize) / MemoryLayout<Int16>.size
            let frameCount = isNonInterleaved ? totalSamples : (totalSamples / channels)
            guard frameCount > 0 else { return ([], 0) }
            monoFloats = [Float](repeating: 0, count: frameCount)
            if isNonInterleaved {
                let activeChannels = max(1, min(channels, buffers.count))
                for ch in 0..<activeChannels {
                    if let chPtr = buffers[ch].mData?.assumingMemoryBound(to: Int16.self) {
                        for i in 0..<frameCount { monoFloats[i] += Float(chPtr[i]) / 32768.0 }
                    }
                }
                let inv = 1.0 / Float(activeChannels)
                for i in 0..<frameCount { monoFloats[i] *= inv }
            } else {
                let ptr = dataPtr.assumingMemoryBound(to: Int16.self)
                for i in 0..<frameCount {
                    var sum: Float = 0
                    for ch in 0..<channels { sum += Float(ptr[i * channels + ch]) / 32768.0 }
                    monoFloats[i] = sum / Float(channels)
                }
            }
        } else if isSignedInt && asbd.mBitsPerChannel == 32 {
            let totalSamples = Int(firstBuffer.mDataByteSize) / MemoryLayout<Int32>.size
            let frameCount = isNonInterleaved ? totalSamples : (totalSamples / channels)
            guard frameCount > 0 else { return ([], 0) }
            monoFloats = [Float](repeating: 0, count: frameCount)
            let scale: Float = 2_147_483_648.0
            if isNonInterleaved {
                let activeChannels = max(1, min(channels, buffers.count))
                for ch in 0..<activeChannels {
                    if let chPtr = buffers[ch].mData?.assumingMemoryBound(to: Int32.self) {
                        for i in 0..<frameCount { monoFloats[i] += Float(chPtr[i]) / scale }
                    }
                }
                let inv = 1.0 / Float(activeChannels)
                for i in 0..<frameCount { monoFloats[i] *= inv }
            } else {
                let ptr = dataPtr.assumingMemoryBound(to: Int32.self)
                for i in 0..<frameCount {
                    var sum: Float = 0
                    for ch in 0..<channels { sum += Float(ptr[i * channels + ch]) / scale }
                    monoFloats[i] = sum / Float(channels)
                }
            }
        }

        guard !monoFloats.isEmpty else { return ([], 0) }
        return downsampleAndConvert(monoFloats: monoFloats, sourceRate: srcRate, targetRate: 16_000)
    }

    public static func extractPCM16MonoAndRMS(from pcmBuffer: AVAudioPCMBuffer) -> (samples: [Int16], rms: Float) {
        let frameCount = Int(pcmBuffer.frameLength)
        guard frameCount > 0 else { return ([], 0) }
        let channels = max(Int(pcmBuffer.format.channelCount), 1)
        let srcRate = max(pcmBuffer.format.sampleRate, 8000)

        var monoFloats = [Float](repeating: 0, count: frameCount)
        if let floatData = pcmBuffer.floatChannelData {
            for ch in 0..<channels {
                let chPtr = floatData[ch]
                for i in 0..<frameCount {
                    monoFloats[i] += chPtr[i]
                }
            }
            let inv = 1.0 / Float(channels)
            for i in 0..<frameCount { monoFloats[i] *= inv }
        } else if let int16Data = pcmBuffer.int16ChannelData {
            for ch in 0..<channels {
                let chPtr = int16Data[ch]
                for i in 0..<frameCount {
                    monoFloats[i] += Float(chPtr[i]) / 32768.0
                }
            }
            let inv = 1.0 / Float(channels)
            for i in 0..<frameCount { monoFloats[i] *= inv }
        } else {
            return ([], 0)
        }

        return downsampleAndConvert(monoFloats: monoFloats, sourceRate: srcRate, targetRate: 16_000)
    }

    /// Packs 16kHz mono Int16 samples into SFSpeechAudioBufferRecognitionRequest's native interleaved Int16 PCM format.
    public static func make16kHzInt16PCMBuffer(from samples: [Int16]) -> AVAudioPCMBuffer? {
        guard !samples.isEmpty,
              let format = AVAudioFormat(
                  commonFormat: .pcmFormatInt16,
                  sampleRate: 16_000,
                  channels: 1,
                  interleaved: true
              ),
              let buffer = AVAudioPCMBuffer(
                  pcmFormat: format,
                  frameCapacity: AVAudioFrameCount(samples.count)
              ),
              let dst = buffer.int16ChannelData?[0] else {
            return nil
        }

        buffer.frameLength = AVAudioFrameCount(samples.count)
        samples.withUnsafeBufferPointer { src in
            if let base = src.baseAddress {
                dst.update(from: base, count: samples.count)
            }
        }
        return buffer
    }

    private static func downsampleAndConvert(
        monoFloats: [Float],
        sourceRate: Double,
        targetRate: Double
    ) -> ([Int16], Float) {
        var sumSq: Float = 0
        for s in monoFloats { sumSq += s * s }
        let rms = min(1.0, sqrt(sumSq / Float(monoFloats.count)) * 3.5)

        let ratio = sourceRate / targetRate
        if abs(ratio - 1.0) < 0.05 {
            let pcm16 = monoFloats.map { sample -> Int16 in
                let clamped = max(-1.0, min(1.0, sample))
                return Int16(clamped * 32767.0)
            }
            return (pcm16, rms)
        }

        let targetCount = max(1, Int(Double(monoFloats.count) / ratio))
        var pcm16 = [Int16]()
        pcm16.reserveCapacity(targetCount)
        for i in 0..<targetCount {
            let srcIdx = min(monoFloats.count - 1, Int(Double(i) * ratio))
            let clamped = max(-1.0, min(1.0, monoFloats[srcIdx]))
            pcm16.append(Int16(clamped * 32767.0))
        }
        return (pcm16, rms)
    }
}
