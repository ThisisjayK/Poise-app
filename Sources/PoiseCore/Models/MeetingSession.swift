import Foundation

public struct TranscriptEntry: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let speaker: String
    public let isInterviewer: Bool
    public let text: String
    public let timestamp: Date

    public init(
        id: UUID = UUID(),
        speaker: String,
        isInterviewer: Bool,
        text: String,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.speaker = speaker
        self.isInterviewer = isInterviewer
        self.text = text
        self.timestamp = timestamp
    }
}

public struct SavedCueRecord: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let timestamp: Date
    public let questionText: String
    public let competency: PMCompetency
    public let opener: String
    public let beats: [String]
    public let personalTieIn: String
    public let watchout: String

    public init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        questionText: String,
        competency: PMCompetency,
        opener: String,
        beats: [String],
        personalTieIn: String,
        watchout: String
    ) {
        self.id = id
        self.timestamp = timestamp
        self.questionText = questionText
        self.competency = competency
        self.opener = opener
        self.beats = beats
        self.personalTieIn = personalTieIn
        self.watchout = watchout
    }

    public init(from cue: TeleprompterCue, timestamp: Date = Date()) {
        self.id = UUID()
        self.timestamp = timestamp
        self.questionText = cue.questionText
        self.competency = cue.competency
        self.opener = cue.opener
        self.beats = cue.beats
        self.personalTieIn = cue.personalTieIn
        self.watchout = cue.watchout
    }
}

public struct MeetingSession: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var title: String
    public var targetCompany: String
    public let startedAt: Date
    public var updatedAt: Date
    public var endedAt: Date?
    public var entries: [TranscriptEntry]
    public var cues: [SavedCueRecord]

    public init(
        id: UUID = UUID(),
        title: String,
        targetCompany: String,
        startedAt: Date = Date(),
        updatedAt: Date = Date(),
        endedAt: Date? = nil,
        entries: [TranscriptEntry] = [],
        cues: [SavedCueRecord] = []
    ) {
        self.id = id
        self.title = title
        self.targetCompany = targetCompany
        self.startedAt = startedAt
        self.updatedAt = updatedAt
        self.endedAt = endedAt
        self.entries = entries
        self.cues = cues
    }

    public func formattedTimestamp(for date: Date) -> String {
        let elapsed = max(0, Int(date.timeIntervalSince(startedAt)))
        let minutes = elapsed / 60
        let seconds = elapsed % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    public func formattedTranscript() -> String {
        entries.map { entry in
            let role = entry.isInterviewer ? "THEM" : "ME"
            return "[\(formattedTimestamp(for: entry.timestamp))] \(role): \(entry.text)"
        }.joined(separator: "\n")
    }

    public func toMarkdown() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short

        var lines: [String] = []
        lines.append("# \(title)")
        lines.append("- Started: \(formatter.string(from: startedAt))")
        if let endedAt {
            lines.append("- Ended: \(formatter.string(from: endedAt))")
        }
        if !targetCompany.isEmpty && !targetCompany.hasPrefix("[") {
            lines.append("- Target Company: \(targetCompany)")
        }
        lines.append("- Turns: \(entries.count) | Cues Generated: \(cues.count)")
        lines.append("")
        lines.append("## Transcript")
        if entries.isEmpty {
            lines.append("_No speech recorded in this session._")
        } else {
            for entry in entries {
                let role = entry.isInterviewer ? "THEM" : "ME"
                lines.append("- **[\(formattedTimestamp(for: entry.timestamp))] \(role):** \(entry.text)")
            }
        }
        lines.append("")
        if !cues.isEmpty {
            lines.append("## Generated Cues")
            for cue in cues {
                lines.append("### [\(formattedTimestamp(for: cue.timestamp))] \(cue.competency.displayName): \(cue.questionText)")
                if !cue.opener.isEmpty { lines.append("- Opener: \(cue.opener)") }
                for beat in cue.beats {
                    lines.append("- \(beat)")
                }
                if !cue.personalTieIn.isEmpty { lines.append("- Your Proof: \(cue.personalTieIn)") }
                if !cue.watchout.isEmpty { lines.append("- Watchout: \(cue.watchout)") }
                lines.append("")
            }
        }
        return lines.joined(separator: "\n")
    }
}
