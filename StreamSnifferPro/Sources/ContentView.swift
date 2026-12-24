import SwiftUI
import UIKit
import StreamExtractor

struct ContentView: View {
    @EnvironmentObject private var store: StreamStore
    @State private var urlText = ""
    @State private var playlist = ""
    @State private var showImport = false
    @State private var shareURL: URL?
    @State private var alert: String?
    @State private var isExtracting = false

    var body: some View {
        TabView {
            home.tabItem { Label("الرئيسية", systemImage: "waveform.path") }
            library.tabItem { Label("المكتبة", systemImage: "play.rectangle") }
            tools.tabItem { Label("الأدوات", systemImage: "wrench.and.screwdriver") }
        }
        .tint(.cyan)
        .alert("Stream Sniffer Pro", isPresented: Binding(
            get: { alert != nil }, set: { if !$0 { alert = nil } }
        )) {
            Button("حسناً", role: .cancel) { alert = nil }
        } message: { Text(alert ?? "") }
        .sheet(isPresented: $showImport) { importSheet }
        .sheet(item: Binding(
            get: { shareURL.map(ShareItem.init(url:)) },
            set: { shareURL = $0?.url }
        )) { item in ActivityView(items: [item.url]) }
    }

    private var home: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("STREAM SNIFFER PRO").font(.caption.bold()).tracking(2).foregroundStyle(.cyan)
                        Text("مركز روابط البث").font(.largeTitle.bold())
                        Text("احفظ ونظّم روابط البث وقوائم التشغيل التي تملك حق استخدامها.")
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))

                    HStack {
                        metric("كل الروابط", "\(store.entries.count)", "link")
                        metric("M3U8", "\(store.entries.filter { $0.kind == .hls }.count)", "dot.radiowaves.left.and.right")
                        metric("MP4", "\(store.entries.filter { $0.kind == .mp4 }.count)", "film")
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Label("إضافة رابط", systemImage: "plus.circle.fill").font(.headline)
                        TextField("https://example.com/video.m3u8", text: $urlText)
                            .textInputAutocapitalization(.never).keyboardType(.URL).autocorrectionDisabled()
                            .padding(13).background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
                        Button {
                            do { try store.add(urlText); urlText = ""; alert = "تم حفظ الرابط المباشر." }
                            catch { alert = error.localizedDescription }
                        } label: {
                            Label("حفظ رابط مباشر", systemImage: "link.badge.plus")
                                .frame(maxWidth: .infinity).padding(.vertical, 10)
                        }.buttonStyle(.bordered)

                        Button(action: extractPage) {
                            HStack {
                                if isExtracting { ProgressView().tint(.white) }
                                Label(isExtracting ? "جارٍ فحص الصفحة..." : "استخراج مصادر الفيديو",
                                      systemImage: "viewfinder")
                            }
                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(isExtracting || urlText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                        Button { showImport = true } label: {
                            Label("استيراد قائمة M3U", systemImage: "text.badge.plus")
                                .frame(maxWidth: .infinity).padding(.vertical, 8)
                        }.buttonStyle(.bordered)
                    }
                    .padding(18).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))

                    Label("الإصدار الحالي ينظّم الروابط المدخلة أو المستوردة فقط؛ لا يراقب تطبيقات iOS الأخرى ولا يتجاوز DRM أو تشفير HTTPS.",
                          systemImage: "lock.shield")
                        .font(.footnote).foregroundStyle(.secondary)
                }.padding()
            }.navigationTitle("الرئيسية")
        }
    }

    private var library: some View {
        NavigationStack {
            VStack(spacing: 8) {
                TextField("بحث بالعنوان أو الرابط أو النطاق", text: $store.search)
                    .padding(12).background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        chip("الكل", nil)
                        ForEach(StreamKind.allCases) { kind in chip(kind.rawValue, kind) }
                    }.padding(.horizontal)
                }
                List {
                    ForEach(store.visible) { item in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(item.title).font(.headline).lineLimit(1)
                                Spacer()
                                Text(item.kind.rawValue).font(.caption2.bold()).foregroundStyle(.cyan)
                            }
                            Text(item.host).font(.caption).foregroundStyle(.secondary)
                            Text(item.url.absoluteString).font(.caption2).textSelection(.enabled)
                            HStack {
                                Button("نسخ") { UIPasteboard.general.string = item.url.absoluteString; alert = "تم نسخ الرابط." }
                                Spacer()
                                Text(item.addedAt.formatted(date: .numeric, time: .shortened))
                                    .font(.caption2).foregroundStyle(.tertiary)
                            }
                        }.padding(.vertical, 5)
                        .swipeActions {
                            Button(role: .destructive) { store.delete(item) } label: { Label("حذف", systemImage: "trash") }
                        }
                    }
                }.listStyle(.plain)
            }.padding(.top, 8).navigationTitle("المكتبة")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("تصدير M3U") { export(store.exportM3U(), ext: "m3u") }
                        Button("تصدير TXT") { export(store.exportTXT(), ext: "txt") }
                    } label: { Image(systemName: "square.and.arrow.up") }
                }
            }
        }
    }

    private var tools: some View {
        NavigationStack {
            List {
                Section("الاستيراد والتصدير") {
                    Button("استيراد نص M3U") { showImport = true }
                    Button("تصدير M3U") { export(store.exportM3U(), ext: "m3u") }
                    Button("تصدير TXT") { export(store.exportTXT(), ext: "txt") }
                }
                Section("معلومات") {
                    LabeledContent("الإصدار", value: "1.0.0")
                    LabeledContent("النظام", value: "iOS 16+")
                    Text("تُحفظ البيانات محلياً على الجهاز ولا تُرسل إلى خادم.")
                    Text("لا تتضمن هذه النسخة اعتراض اتصالات التطبيقات الأخرى أو فك تشفير المحتوى المحمي.")
                }
            }.navigationTitle("الأدوات")
        }
    }

    private var importSheet: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Text("الصق محتوى ملف M3U").font(.headline)
                TextEditor(text: $playlist).font(.system(.footnote, design: .monospaced))
                    .padding(8).background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
                Button("استيراد الروابط") {
                    let count = store.importM3U(playlist)
                    playlist = ""; showImport = false; alert = "تم استيراد \(count) رابط."
                }.buttonStyle(.borderedProminent).disabled(playlist.isEmpty)
                Spacer()
            }.padding().navigationTitle("استيراد M3U")
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("إغلاق") { showImport = false } } }
        }
    }

    private func extractPage() {
        let raw = urlText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let pageURL = URL(string: raw),
              ["http", "https"].contains(pageURL.scheme?.lowercased() ?? ""),
              pageURL.host != nil else {
            alert = "أدخل رابط صفحة ويب صحيحاً يبدأ بـ HTTP أو HTTPS."
            return
        }

        isExtracting = true
        Task {
            do {
                let found = try await StreamExtractor().streams(for: pageURL)
                var saved = 0
                for stream in found {
                    do {
                        try store.add(stream.url.absoluteString)
                        saved += 1
                    } catch {
                        // Skip duplicates while preserving other discovered streams.
                    }
                }
                isExtracting = false
                urlText = ""
                alert = saved > 0
                    ? "تم العثور على \(found.count) مصدر وحفظ \(saved) رابط جديد."
                    : "عُثر على \(found.count) مصدر، لكنها محفوظة مسبقاً."
            } catch {
                isExtracting = false
                alert = "لم يتم العثور على رابط بث مباشر. قد تحتاج الصفحة إلى تشغيل الفيديو، أو قد تستخدم حماية DRM، أو تتطلب تسجيل دخول."
            }
        }
    }

    private func metric(_ title: String, _ value: String, _ icon: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon).foregroundStyle(.cyan)
            Text(value).font(.title2.bold()).monospacedDigit()
            Text(title).font(.caption2).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(12)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private func chip(_ title: String, _ kind: StreamKind?) -> some View {
        Button(title) { store.filter = kind }
            .font(.caption.bold()).padding(.horizontal, 12).padding(.vertical, 8)
            .background(store.filter == kind ? Color.cyan.opacity(0.25) : Color.gray.opacity(0.15), in: Capsule())
            .buttonStyle(.plain)
    }

    private func export(_ text: String, ext: String) {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("StreamSnifferExport.\(ext)")
        do { try text.write(to: file, atomically: true, encoding: .utf8); shareURL = file }
        catch { alert = error.localizedDescription }
    }
}

private struct ShareItem: Identifiable {
    let id = UUID()
    let url: URL
    init(url: URL) { self.url = url }
}

private struct ActivityView: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
