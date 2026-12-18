import Foundation

public final class SessionStore: @unchecked Sendable {
    public let sessionsDirectory: URL
    private let fileManager = FileManager.default
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(baseDirectory: URL? = nil) {
        let root: URL
        if let baseDirectory {
            root = baseDirectory
        } else {
            let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? fileManager.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support", isDirectory: true)
            root = appSupport.appendingPathComponent("Poise", isDirectory: true)
        }
        self.sessionsDirectory = root.appendingPathComponent("sessions", isDirectory: true)

        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        enc.dateEncodingStrategy = .iso8601
        self.encoder = enc

        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        self.decoder = dec
    }

    public func ensureDirectoryExists() throws {
        if !fileManager.fileExists(atPath: sessionsDirectory.path) {
            try fileManager.createDirectory(at: sessionsDirectory, withIntermediateDirectories: true)
        }
    }

    public func jsonURL(for session: MeetingSession) -> URL {
        sessionsDirectory.appendingPathComponent("\(fileStem(for: session)).json")
    }

    public func markdownURL(for session: MeetingSession) -> URL {
        sessionsDirectory.appendingPathComponent("\(fileStem(for: session)).md")
    }

    public func save(_ session: MeetingSession) throws {
        try ensureDirectoryExists()
        let jsonData = try encoder.encode(session)
        try jsonData.write(to: jsonURL(for: session), options: [.atomic])
        try session.toMarkdown().write(to: markdownURL(for: session), atomically: true, encoding: .utf8)
    }

    public func listSessions() -> [MeetingSession] {
        do {
            try ensureDirectoryExists()
            let files = try fileManager.contentsOfDirectory(
                at: sessionsDirectory,
                includingPropertiesForKeys: [.contentModificationDateKey],
                options: [.skipsHiddenFiles]
            )
            var loaded: [MeetingSession] = []
            for file in files where file.pathExtension == "json" {
                if let data = try? Data(contentsOf: file),
                   let session = try? decoder.decode(MeetingSession.self, from: data) {
                    loaded.append(session)
                }
            }
            return loaded.sorted { $0.startedAt > $1.startedAt }
        } catch {
            return []
        }
    }

    public func delete(_ session: MeetingSession) throws {
        let json = jsonURL(for: session)
        let md = markdownURL(for: session)
        if fileManager.fileExists(atPath: json.path) {
            try fileManager.removeItem(at: json)
        }
        if fileManager.fileExists(atPath: md.path) {
            try fileManager.removeItem(at: md)
        }
    }

    public func deleteAll() throws {
        guard fileManager.fileExists(atPath: sessionsDirectory.path) else { return }
        let files = try fileManager.contentsOfDirectory(
            at: sessionsDirectory,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        )
        for file in files where file.pathExtension == "json" || file.pathExtension == "md" {
            try fileManager.removeItem(at: file)
        }
    }

    private func fileStem(for session: MeetingSession) -> String {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        df.locale = Locale(identifier: "en_US_POSIX")
        let stamp = df.string(from: session.startedAt)
        let shortID = session.id.uuidString.prefix(8)
        return "\(stamp)_\(shortID)"
    }
}
