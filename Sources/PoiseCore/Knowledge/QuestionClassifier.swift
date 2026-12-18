import Foundation
import NaturalLanguage

/// Labels a question by its nearest neighbors in the labeled question bank, using Apple's
/// on-device contextual embedding model. Building the index embeds ~2,000 questions
/// (about 20 s), so it runs in the background and is cached on disk; until it is ready,
/// `classify` returns nil and QuestionDetector falls back to keyword rules.
public final class QuestionClassifier: @unchecked Sendable {
    public struct Entry: Sendable {
        public let question: String
        public let labels: [PMCompetency]
    }

    public static let shared = QuestionClassifier()

    /// Neighbors that vote. 9 scored best on held-out questions (5 was within a point).
    public let k: Int

    private let lock = NSLock()
    private var embedding: NLContextualEmbedding?
    private var entries: [Entry] = []
    private var vectors: [[Float]] = []
    private var ready = false
    private var started = false

    public init(k: Int = 9) {
        self.k = k
    }

    public var isReady: Bool {
        lock.lock(); defer { lock.unlock() }
        return ready
    }

    /// Every labeled question shipped with the app.
    public static func bundledEntries() -> [Entry] {
        LabeledQuestionBank.raw.split(separator: "\n").compactMap { line in
            let parts = line.split(separator: "\t", maxSplits: 1)
            guard parts.count == 2 else { return nil }
            let labels = parts[1].split(separator: "|").compactMap { PMCompetency(rawValue: String($0)) }
            return labels.isEmpty ? nil : Entry(question: String(parts[0]), labels: labels)
        }
    }

    /// Deterministic 80/20 split by question text, so evals can score on questions the
    /// index never saw.
    public static func isHeldOut(_ question: String) -> Bool {
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in question.lowercased().utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return hash % 5 == 0
    }

    /// Builds the index. Blocking: call it off the main thread. Safe to call more than once.
    public func warmUp(entries: [Entry] = QuestionClassifier.bundledEntries(), cacheDirectory: URL? = QuestionClassifier.defaultCacheDirectory()) {
        lock.lock()
        if started { lock.unlock(); return }
        started = true
        lock.unlock()

        guard let model = NLContextualEmbedding(language: .english), model.hasAvailableAssets,
              (try? model.load()) != nil else {
            return
        }

        let cacheURL = cacheDirectory.map { dir in
            dir.appendingPathComponent("question-index-\(model.modelIdentifier)-\(Self.fingerprint(entries)).bin")
        }
        var built: [[Float]]? = cacheURL.flatMap { Self.readCache($0, count: entries.count, dimension: model.dimension) }
        if built == nil {
            var fresh: [[Float]] = []
            fresh.reserveCapacity(entries.count)
            for entry in entries {
                fresh.append(Self.vector(for: entry.question, model: model) ?? [Float](repeating: 0, count: model.dimension))
            }
            built = fresh
            if let cacheURL { Self.writeCache(fresh, to: cacheURL) }
        }

        lock.lock()
        embedding = model
        self.entries = entries
        vectors = built ?? []
        ready = !vectors.isEmpty
        lock.unlock()
    }

    /// The most likely type, or nil while the index isn't ready.
    public func classify(_ question: String) -> PMCompetency? {
        lock.lock(); defer { lock.unlock() }
        guard ready, let model = embedding, let query = Self.vector(for: question, model: model) else {
            return nil
        }
        var scored: [(Float, Int)] = vectors.indices.map { index in
            var dot: Float = 0
            let candidate = vectors[index]
            for i in 0..<query.count { dot += query[i] * candidate[i] }
            return (dot, index)
        }
        scored.sort { $0.0 > $1.0 }
        // A near-identical labeled question settles it; neighbors only vote otherwise.
        if let top = scored.first, top.0 >= 0.98, let label = entries[top.1].labels.first {
            return label
        }
        var votes: [PMCompetency: Float] = [:]
        for (similarity, index) in scored.prefix(k) {
            let labels = entries[index].labels
            for label in labels {
                votes[label, default: 0] += similarity / Float(labels.count)
            }
        }
        return votes.max { $0.value < $1.value }?.key
    }

    public static func defaultCacheDirectory() -> URL? {
        guard let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }
        let dir = base.appendingPathComponent("Poise", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    /// Mean of the token vectors, normalized to unit length.
    private static func vector(for text: String, model: NLContextualEmbedding) -> [Float]? {
        guard let result = try? model.embeddingResult(for: text, language: .english) else { return nil }
        var sum = [Double](repeating: 0, count: model.dimension)
        var count = 0.0
        result.enumerateTokenVectors(in: text.startIndex..<text.endIndex) { tokenVector, _ in
            for i in 0..<min(tokenVector.count, sum.count) { sum[i] += tokenVector[i] }
            count += 1
            return true
        }
        guard count > 0 else { return nil }
        let length = sqrt(sum.reduce(0) { $0 + $1 * $1 })
        guard length > 0 else { return nil }
        return sum.map { Float($0 / length) }
    }

    private static func fingerprint(_ entries: [Entry]) -> String {
        var hash: UInt64 = 0xcbf29ce484222325
        for entry in entries {
            for byte in (entry.question + entry.labels.map(\.rawValue).joined()).utf8 {
                hash ^= UInt64(byte)
                hash = hash &* 0x100000001b3
            }
        }
        return String(hash, radix: 16)
    }

    private static func readCache(_ url: URL, count: Int, dimension: Int) -> [[Float]]? {
        guard let data = try? Data(contentsOf: url), data.count == count * dimension * MemoryLayout<Float>.size else {
            return nil
        }
        let floats = data.withUnsafeBytes { Array($0.bindMemory(to: Float.self)) }
        return (0..<count).map { Array(floats[($0 * dimension)..<(($0 + 1) * dimension)]) }
    }

    private static func writeCache(_ vectors: [[Float]], to url: URL) {
        var flat: [Float] = []
        flat.reserveCapacity(vectors.count * (vectors.first?.count ?? 0))
        for vector in vectors { flat.append(contentsOf: vector) }
        let data = flat.withUnsafeBufferPointer { Data(buffer: $0) }
        try? data.write(to: url, options: .atomic)
    }
}
