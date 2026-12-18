import Foundation

public final class ProfileStore: @unchecked Sendable {
    public let baseDirectory: URL
    private let fileManager = FileManager.default
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(baseDirectory: URL? = nil) {
        if let baseDirectory {
            self.baseDirectory = baseDirectory
        } else {
            let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? fileManager.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support", isDirectory: true)
            let poiseDir = appSupport.appendingPathComponent("Poise", isDirectory: true)
            let legacyDir = appSupport.appendingPathComponent("Northstar", isDirectory: true)
            if !fileManager.fileExists(atPath: poiseDir.path) && fileManager.fileExists(atPath: legacyDir.path) {
                try? fileManager.copyItem(at: legacyDir, to: poiseDir)
                let migratedConfig = poiseDir.appendingPathComponent("config.json")
                if fileManager.fileExists(atPath: migratedConfig.path) {
                    try? fileManager.setAttributes([.posixPermissions: 0o600], ofItemAtPath: migratedConfig.path)
                }
            }
            self.baseDirectory = poiseDir
        }
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        self.encoder = enc
        self.decoder = JSONDecoder()
    }

    public var profileURL: URL {
        baseDirectory.appendingPathComponent("profile.json")
    }

    public var profileMarkdownURL: URL {
        baseDirectory.appendingPathComponent("profile.md")
    }

    public var settingsURL: URL {
        baseDirectory.appendingPathComponent("config.json")
    }

    public func ensureDirectoryExists() throws {
        if !fileManager.fileExists(atPath: baseDirectory.path) {
            try fileManager.createDirectory(at: baseDirectory, withIntermediateDirectories: true)
        }
    }

    public func loadProfile() -> CandidateProfile {
        do {
            try ensureDirectoryExists()
            guard fileManager.fileExists(atPath: profileURL.path) else {
                let template = CandidateProfile.starterTemplate
                try saveProfile(template)
                return template
            }
            let data = try Data(contentsOf: profileURL)
            return try decoder.decode(CandidateProfile.self, from: data)
        } catch {
            return CandidateProfile.starterTemplate
        }
    }

    public func saveProfile(_ profile: CandidateProfile) throws {
        try ensureDirectoryExists()
        let data = try encoder.encode(profile)
        try data.write(to: profileURL, options: [.atomic])
        let markdown = profile.toMarkdown()
        try markdown.write(to: profileMarkdownURL, atomically: true, encoding: .utf8)
    }

    public func loadSettings() -> AppSettings {
        do {
            try ensureDirectoryExists()
            guard fileManager.fileExists(atPath: settingsURL.path) else {
                let defaults = AppSettings()
                try saveSettings(defaults)
                return defaults
            }
            let data = try Data(contentsOf: settingsURL)
            var loaded = try decoder.decode(AppSettings.self, from: data)
            if loaded.llmProvider == .gemini && loaded.llmModel.trimmingCharacters(in: .whitespacesAndNewlines) == "gemini-2.5-flash" {
                loaded.llmModel = LLMProvider.gemini.defaultModel
                try? saveSettings(loaded)
            }
            return loaded
        } catch {
            return AppSettings()
        }
    }

    public func saveSettings(_ settings: AppSettings) throws {
        try ensureDirectoryExists()
        let data = try encoder.encode(settings)
        try data.write(to: settingsURL, options: [.atomic])
        // Restrict API config file permissions to current user (rw-------)
        try? fileManager.setAttributes([.posixPermissions: 0o600], ofItemAtPath: settingsURL.path)
    }
}
