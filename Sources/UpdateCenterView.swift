import SwiftUI
import UserNotifications

private struct GitHubRelease: Decodable {
    struct Asset: Decodable {
        let name: String
        let browser_download_url: URL
    }
    let tag_name: String
    let name: String?
    let body: String?
    let html_url: URL
    let assets: [Asset]
    let draft: Bool
}

@MainActor
final class ReleaseUpdateModel: ObservableObject {
    @Published var release: GitHubRelease?
    @Published var isChecking = false
    @Published var status = "لم يتم التحقق بعد."
    @Published var error: String?

    private let releasesURL = URL(string: "https://api.github.com/repos/youef/ipa_app_ios/releases?per_page=15")!
    private let repositoryURL = URL(string: "https://github.com/youef/ipa_app_ios/releases")!
    private let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"

    var ipaAsset: URL? {
        release?.assets.first(where: { $0.name.lowercased().hasSuffix(".ipa") })?.browser_download_url
    }

    var updateAvailable: Bool {
        guard let release else { return false }
        return normalized(release.tag_name) != normalized(currentVersion)
    }

    func check() async {
        guard !isChecking else { return }
        isChecking = true
        defer { isChecking = false }
        do {
            var request = URLRequest(url: releasesURL)
            request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
            request.setValue("YousefTerminal-iOS", forHTTPHeaderField: "User-Agent")
            request.timeoutInterval = 20
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                throw URLError(.badServerResponse)
            }
            let releases = try JSONDecoder().decode([GitHubRelease].self, from: data)
            guard let newest = releases.first(where: { !$0.draft && $0.assets.contains(where: { $0.name.lowercased().hasSuffix(".ipa") }) }) else {
                release = nil
                status = "لا يوجد إصدار IPA منشور حتى الآن."
                return
            }
            release = newest
            status = updateAvailable ? "يتوفر إصدار جديد للتثبيت." : "تطبيقك على آخر إصدار معروف."
            if updateAvailable {
                await notifyIfNeeded(tag: newest.tag_name)
            }
        } catch {
            self.error = error.localizedDescription
            status = "تعذر التحقق. تحقق من اتصال الإنترنت."
        }
    }

    private func normalized(_ value: String) -> String {
        value.lowercased().replacingOccurrences(of: "yousef-terminal-build-", with: "")
            .replacingOccurrences(of: "v", with: "")
            .trimmingCharacters(in: CharacterSet(charactersIn: " .-_"))
    }

    private func notifyIfNeeded(tag: String) async {
        let key = "yousef.lastNotifiedRelease"
        guard UserDefaults.standard.string(forKey: key) != tag else { return }
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        var allowed = settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
        if settings.authorizationStatus == .notDetermined {
            allowed = (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        }
        if allowed {
            let content = UNMutableNotificationContent()
            content.title = "تحديث جديد ليوسف"
            content.body = "يتوفر إصدار جديد. افتح التطبيق لمراجعة التحديث وتنزيله."
            content.sound = .default
            let request = UNNotificationRequest(identifier: "yousef-release-\(tag)", content: content, trigger: nil)
            try? await center.add(request)
        }
        UserDefaults.standard.set(tag, forKey: key)
    }

    func openInstallLink() {
        if let url = ipaAsset {
            UIApplication.shared.open(url)
        } else {
            UIApplication.shared.open(release?.html_url ?? repositoryURL)
        }
    }

    func openReleases() { UIApplication.shared.open(repositoryURL) }
}

struct UpdateCenterView: View {
    @StateObject private var model = ReleaseUpdateModel()

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                Label("التحديثات", systemImage: "arrow.down.circle.fill")
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                Button {
                    Task { await model.check() }
                } label: {
                    if model.isChecking { ProgressView() }
                    else { Label("تحقق الآن", systemImage: "arrow.clockwise").font(.system(size: 11, weight: .semibold)) }
                }
                .disabled(model.isChecking)
            }
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: model.updateAvailable ? "arrow.down.app.fill" : "checkmark.seal.fill")
                    .font(.system(size: 20)).foregroundStyle(model.updateAvailable ? .orange : Color.green)
                VStack(alignment: .leading, spacing: 5) {
                    Text(model.updateAvailable ? "يتوفر تحديث جديد" : "مركز تحديث يوسف")
                        .font(.system(size: 13, weight: .bold))
                    Text(model.status).font(.system(size: 11)).foregroundStyle(.secondary)
                    if let release = model.release {
                        Text(release.name ?? release.tag_name)
                            .font(.system(size: 11, weight: .semibold))
                        if let notes = release.body, !notes.isEmpty {
                            Text(notes).font(.system(size: 10)).foregroundStyle(.secondary).lineLimit(4)
                        }
                    }
                }
            }
            if model.updateAvailable {
                Button {
                    model.openInstallLink()
                } label: {
                    Label("تنزيل IPA وفتح التثبيت", systemImage: "arrow.down.to.line")
                        .font(.system(size: 12, weight: .bold))
                        .frame(maxWidth: .infinity).padding(12)
                        .background(Color.green, in: RoundedRectangle(cornerRadius: 11))
                        .foregroundStyle(.black)
                }
                Text("بعد التنزيل، أكمل التثبيت عبر AltStore أو SideStore أو أداة التوقيع التي تستخدمها.")
                    .font(.system(size: 10)).foregroundStyle(.secondary)
            } else {
                Button("فتح صفحة الإصدارات") { model.openReleases() }
                    .font(.system(size: 11, weight: .semibold))
            }
            Text("يتم فحص إصدارات GitHub عند فتح مركز التحديثات. إشعارات النظام اختيارية وتتطلب إذناً منك.")
                .font(.system(size: 10)).foregroundStyle(.secondary)
        }
        .padding(14)
        .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 15))
        .task { await model.check() }
    }
}
