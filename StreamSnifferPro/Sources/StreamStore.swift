import Foundation
import Combine

enum StreamKind: String, CaseIterable, Identifiable {
    case hls = "HLS / M3U8"
    case m3u = "M3U"
    case mp4 = "MP4"
    case other = "رابط آخر"
    var id: String { rawValue }

    static func classify(_ url: URL) -> StreamKind {
        let path = url.path.lowercased()
        if path.contains(".m3u8") { return .hls }
        if path.contains(".m3u") { return .m3u }
        if path.contains(".mp4") { return .mp4 }
        return .other
    }
}

struct StreamEntry: Identifiable, Codable, Equatable {
    var id = UUID()
    var url: URL
    var title: String
    var addedAt = Date()
    var kindName: String
    var kind: StreamKind { StreamKind(rawValue: kindName) ?? .other }
    var host: String { url.host ?? "غير معروف" }

    init(url: URL, title: String? = nil) {
        self.url = url
        self.title = title ?? url.lastPathComponent
        self.kindName = StreamKind.classify(url).rawValue
    }
}

@MainActor
final class StreamStore: ObservableObject {
    @Published private(set) var entries: [StreamEntry] = []
    @Published var search = ""
    @Published var filter: StreamKind?
    private let key = "stream.sniffer.entries.v1"

    init() { load() }

    var visible: [StreamEntry] {
        entries.filter {
            (filter == nil || $0.kind == filter) &&
            (search.isEmpty || $0.title.localizedCaseInsensitiveContains(search) ||
             $0.host.localizedCaseInsensitiveContains(search) ||
             $0.url.absoluteString.localizedCaseInsensitiveContains(search))
        }
    }

    func add(_ raw: String) throws {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: value),
              ["http", "https"].contains(url.scheme?.lowercased() ?? ""),
              url.host != nil else { throw StoreError.invalid }
        guard !entries.contains(where: { $0.url == url }) else { throw StoreError.duplicate }
        entries.insert(StreamEntry(url: url), at: 0)
        save()
    }

    @discardableResult
    func importM3U(_ text: String) -> Int {
        var title: String?
        var count = 0
        for raw in text.components(separatedBy: .newlines) {
            let line = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty { continue }
            if line.hasPrefix("#EXTINF") {
                title = line.split(separator: ",", maxSplits: 1).last.map(String.init)
                continue
            }
            if line.hasPrefix("#") { continue }
            guard let url = URL(string: line),
                  ["http", "https"].contains(url.scheme?.lowercased() ?? ""),
                  url.host != nil,
                  !entries.contains(where: { $0.url == url }) else { continue }
            entries.insert(StreamEntry(url: url, title: title), at: 0)
            count += 1
            title = nil
        }
        if count > 0 { save() }
        return count
    }

    func delete(_ item: StreamEntry) {
        entries.removeAll { $0.id == item.id }
        save()
    }

    func exportM3U() -> String {
        "#EXTM3U\n" + entries.map {
            "#EXTINF:-1,\($0.title.replacingOccurrences(of: "\n", with: " "))\n\($0.url.absoluteString)"
        }.joined(separator: "\n") + "\n"
    }

    func exportTXT() -> String {
        entries.map { "\($0.title)\n\($0.url.absoluteString)" }.joined(separator: "\n\n")
    }

    private func save() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let value = try? JSONDecoder().decode([StreamEntry].self, from: data) else { return }
        entries = value
    }

    enum StoreError: LocalizedError {
        case invalid, duplicate
        var errorDescription: String? {
            self == .invalid ? "أدخل رابط HTTP أو HTTPS صحيحاً." : "الرابط محفوظ مسبقاً."
        }
    }
}
