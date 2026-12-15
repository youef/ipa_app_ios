import SwiftUI

@main
struct YousefTerminalApp: App {
    var body: some Scene {
        WindowGroup {
            TerminalRootView()
                .preferredColorScheme(.dark)
                .environment(\.layoutDirection, .rightToLeft)
        }
    }
}

private enum Palette {
    static let bg = Color(red: 0.035, green: 0.047, blue: 0.075)
    static let panel = Color(red: 0.075, green: 0.09, blue: 0.13)
    static let raised = Color(red: 0.105, green: 0.125, blue: 0.17)
    static let mint = Color(red: 0.28, green: 0.91, blue: 0.73)
    static let muted = Color(red: 0.55, green: 0.62, blue: 0.72)
}

private enum Tab: String, CaseIterable {
    case home = "الرئيسية", terminal = "الطرفية", lab = "المختبر", files = "ملفاتي", settings = "الإعدادات"
    var icon: String {
        switch self {
        case .home: "square.grid.2x2"
        case .terminal: "terminal"
        case .lab: "chevron.left.forwardslash.chevron.right"
        case .files: "folder"
        case .settings: "gearshape"
        }
    }
}

struct TerminalRootView: View {
    @State private var tab: Tab = .home
    @State private var command = ""
    @State private var output = ["YOUSEF TERMINAL • الإصدار 1.1", "مساحة عمل محلية آمنة جاهزة.", "اكتب help لعرض الأوامر.", ""]
    @State private var history = UserDefaults.standard.stringArray(forKey: "yousef.history") ?? []
    @State private var directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    @State private var refresh = false

    private var root: URL { FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0] }
    private var items: [URL] {
        _ = refresh
        return (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles]))?.sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending } ?? []
    }

    var body: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                Group {
                    switch tab {
                    case .home: home
                    case .terminal: terminal
                    case .lab: CodeLabView()
                    case .files: files
                    case .settings: settings
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                tabBar
            }
        }
        .tint(Palette.mint)
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: "terminal.fill")
                .font(.system(size: 21, weight: .bold)).foregroundStyle(Palette.mint)
                .frame(width: 46, height: 46)
                .background(Palette.mint.opacity(0.13), in: RoundedRectangle(cornerRadius: 15))
            VStack(alignment: .leading, spacing: 3) {
                Text("يوسف").font(.system(size: 19, weight: .heavy, design: .rounded))
                Text("مساحة المطوّر المحلية").font(.system(size: 10)).foregroundStyle(Palette.muted)
            }
            Spacer()
            Label("على هذا الجهاز", systemImage: "iphone")
                .font(.system(size: 9, weight: .semibold)).foregroundStyle(Palette.mint)
                .padding(.horizontal, 10).padding(.vertical, 8)
                .background(Palette.mint.opacity(0.1), in: Capsule())
        }
        .padding(.horizontal, 20).padding(.top, 10).padding(.bottom, 15)
    }

    private var home: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 7) {
                    Text("مساحة عملك،").font(.system(size: 29, weight: .bold, design: .rounded))
                    Text("أدواتك وملفاتك في مكان واحد.").font(.system(size: 15)).foregroundStyle(Palette.muted)
                }
                UpdateCenterView()
                HStack(spacing: 10) {
                    stat("الأوامر", "\(history.count)", "command")
                    stat("العناصر", "\(items.count)", "folder")
                    stat("التخزين", "محلي", "iphone")
                }
                VStack(alignment: .leading, spacing: 12) {
                    section("ابدأ العمل", "وصول سريع")
                    actionCard("افتح الطرفية", detail: "نفّذ أوامر داخل مساحة التطبيق", icon: "chevron.left.forwardslash.chevron.right", tint: Palette.mint) { tab = .terminal }
                    actionCard("مساحة الملفات", detail: "تصفّح ملفاتك المحلية", icon: "folder.fill", tint: .blue) { tab = .files }
                }
                VStack(alignment: .leading, spacing: 10) {
                    section("خصوصيتك أولاً", "محلي أولاً")
                    Label {
                        Text("ملفاتك وسجل أوامرك محفوظة داخل التطبيق على جهازك، ولا تُرفع إلى خادم في هذه النسخة.")
                            .font(.system(size: 12)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                    } icon: {
                        Image(systemName: "lock.shield.fill").foregroundStyle(Palette.mint)
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.mint.opacity(0.07), in: RoundedRectangle(cornerRadius: 15))
                }
            }
            .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 24)
        }
    }

    private var terminal: some View {
        VStack(spacing: 0) {
            HStack {
                HStack(spacing: 6) {
                    Circle().fill(.red.opacity(0.85)).frame(width: 8, height: 8)
                    Circle().fill(.orange.opacity(0.85)).frame(width: 8, height: 8)
                    Circle().fill(Palette.mint).frame(width: 8, height: 8)
                }
                Spacer()
                Text("جلسة محلية • YOUSEF").font(.system(size: 10, weight: .semibold, design: .monospaced)).foregroundStyle(Palette.muted)
            }
            .padding(13).background(Palette.raised)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 7) {
                        ForEach(Array(output.enumerated()), id: \.offset) { index, line in
                            Text(line.isEmpty ? " " : line)
                                .font(.system(size: 12, weight: .medium, design: .monospaced))
                                .foregroundStyle(line.hasPrefix("$") ? Palette.mint : (line.hasPrefix("خطأ:") ? .orange : Color(red: 0.82, green: 0.86, blue: 0.92)))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .textSelection(.enabled).id(index)
                        }
                    }.padding(14)
                }
                .onChange(of: output.count) { _, count in proxy.scrollTo(count - 1, anchor: .bottom) }
            }
            .environment(\.layoutDirection, .leftToRight)
            .background(Color(red: 0.018, green: 0.027, blue: 0.045))
            HStack(spacing: 9) {
                Text("$").font(.system(size: 15, weight: .bold, design: .monospaced)).foregroundStyle(Palette.mint)
                TextField("اكتب أمراً مثل help أو ls", text: $command)
                    .font(.system(size: 13, design: .monospaced))
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                    .submitLabel(.send).onSubmit(run)
                Button(action: run) {
                    Image(systemName: "arrow.up").font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Palette.bg).frame(width: 35, height: 35)
                        .background(Palette.mint, in: RoundedRectangle(cornerRadius: 11))
                }.buttonStyle(.plain)
            }
            .padding(11).background(Palette.panel)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(["help", "pwd", "ls", "whoami", "date", "clear"], id: \.self) { item in
                        Button(item) { command = item; run() }
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundStyle(Palette.mint).padding(.horizontal, 11).padding(.vertical, 8)
                            .background(Palette.mint.opacity(0.09), in: Capsule())
                    }
                }.padding(.horizontal, 12).padding(.vertical, 10)
            }.background(Palette.panel)
        }
        .padding(.horizontal, 13).padding(.bottom, 10)
    }

    private var files: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("ملفاتي").font(.system(size: 23, weight: .bold))
                    Text("مجلد المستندات الخاص بالتطبيق").font(.system(size: 11)).foregroundStyle(Palette.muted)
                }
                Spacer()
                Button {
                    let url = directory.appendingPathComponent("مجلد جديد", isDirectory: true)
                    try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
                    refresh.toggle()
                } label: {
                    Image(systemName: "folder.badge.plus").foregroundStyle(Palette.mint)
                        .frame(width: 40, height: 40).background(Palette.mint.opacity(0.1), in: RoundedRectangle(cornerRadius: 13))
                }
            }
            HStack {
                Label(directory.lastPathComponent.isEmpty ? "Documents" : directory.lastPathComponent, systemImage: "folder.fill")
                    .font(.system(size: 11, design: .monospaced)).foregroundStyle(Palette.muted)
                Spacer()
                Button("المجلد الرئيسي") { directory = root; refresh.toggle() }
                    .font(.system(size: 10, weight: .semibold))
            }
            .padding(12).background(Palette.panel, in: RoundedRectangle(cornerRadius: 13))
            List {
                ForEach(items, id: \.path) { url in
                    Button {
                        let isDir = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
                        if isDir { directory = url; refresh.toggle() }
                        else { tab = .terminal; command = "cat \(url.lastPathComponent)" }
                    } label: {
                        HStack(spacing: 11) {
                            Image(systemName: ((try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false) ? "folder.fill" : "doc.text")
                                .foregroundStyle(Palette.mint).frame(width: 28)
                            Text(url.lastPathComponent).font(.system(size: 13, weight: .medium)).foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "chevron.left").font(.system(size: 9)).foregroundStyle(Palette.muted)
                        }.padding(.vertical, 5)
                    }
                    .listRowBackground(Palette.panel)
                }
            }
            .listStyle(.plain).scrollContentBackground(.hidden).id(refresh)
            .overlay {
                if items.isEmpty {
                    ContentUnavailableView("المجلد فارغ", systemImage: "folder", description: Text("أنشئ ملفاً أو مجلداً من الطرفية."))
                }
            }
        }
        .padding(.horizontal, 18).padding(.top, 10)
    }

    private var settings: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("الإعدادات").font(.system(size: 24, weight: .bold))
                setting("اللغة", value: "العربية", icon: "character.bubble")
                setting("المظهر", value: "داكن", icon: "moon.stars")
                setting("مكان الحفظ", value: "على هذا الجهاز", icon: "iphone")
                setting("سجل الأوامر", value: "\(history.count) أمر", icon: "clock.arrow.circlepath")\n                UpdateCenterView()\n                VStack(alignment: .leading, spacing: 7) {\n                    Label("بيئة Linux", systemImage: "terminal.fill").font(.system(size: 14, weight: .bold))\n                    Text("هذه النسخة توفر مساحة أوامر وملفات معزولة داخل iOS. نواة الجهاز تبقى نواة Apple؛ تشغيل نواة Linux كاملة يحتاج محاكاة افتراضية مدعومة، ولا يمكن استبدال نواة iOS.")\n                        .font(.system(size: 11)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)\n                }.padding(14).background(Palette.panel, in: RoundedRectangle(cornerRadius: 14))
                Button(role: .destructive) {
                    history.removeAll()
                    UserDefaults.standard.removeObject(forKey: "yousef.history")
                } label: {
                    Label("مسح سجل الأوامر", systemImage: "trash")
                        .font(.system(size: 13, weight: .semibold))
                        .frame(maxWidth: .infinity).padding(14)
                        .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
                }
                Text("YOUSEF TERMINAL • 1.1").font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(Palette.muted).frame(maxWidth: .infinity).padding(.top, 20)
            }.padding(20)
        }
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { item in
                Button { tab = item } label: {
                    VStack(spacing: 5) {
                        Image(systemName: item.icon).font(.system(size: 17, weight: .semibold))
                        Text(item.rawValue).font(.system(size: 9, weight: .semibold))
                    }
                    .foregroundStyle(tab == item ? Palette.mint : Palette.muted)
                    .frame(maxWidth: .infinity).padding(.vertical, 11).contentShape(Rectangle())
                }.buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 6).background(Palette.panel)
        .overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.07)).frame(height: 1) }
    }

    private func stat(_ title: String, _ value: String, _ icon: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Image(systemName: icon).font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.mint)
            Text(value).font(.system(size: 19, weight: .bold, design: .rounded))
            Text(title).font(.system(size: 10)).foregroundStyle(Palette.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(13)
        .background(Palette.panel, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.06)))
    }

    private func section(_ title: String, _ subtitle: String) -> some View {
        HStack {
            Text(title).font(.system(size: 16, weight: .bold))
            Spacer()
            Text(subtitle).font(.system(size: 10)).foregroundStyle(Palette.muted)
        }
    }

    private func actionCard(_ title: String, detail: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 13) {
                Image(systemName: icon).font(.system(size: 20, weight: .bold)).foregroundStyle(tint)
                    .frame(width: 47, height: 47).background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.system(size: 14, weight: .bold)).foregroundStyle(.white)
                    Text(detail).font(.system(size: 11)).foregroundStyle(Palette.muted)
                }
                Spacer()
                Image(systemName: "arrow.up.left").foregroundStyle(Palette.muted)
            }
            .padding(14).background(Palette.panel, in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.06)))
        }.buttonStyle(.plain)
    }

    private func setting(_ title: String, value: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(Palette.mint).frame(width: 34, height: 34)
                .background(Palette.mint.opacity(0.1), in: RoundedRectangle(cornerRadius: 11))
            Text(title).font(.system(size: 13, weight: .semibold))
            Spacer()
            Text(value).font(.system(size: 11)).foregroundStyle(Palette.muted)
        }.padding(13).background(Palette.panel, in: RoundedRectangle(cornerRadius: 14))
    }

    private func safeURL(_ name: String) -> URL? {
        let url = directory.appendingPathComponent(name).standardizedFileURL
        let base = root.standardizedFileURL.path
        guard url.path == base || url.path.hasPrefix(base + "/") else { return nil }
        return url
    }

    private func run() {
        let raw = command.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty else { return }
        history.append(raw)
        if history.count > 150 { history.removeFirst(history.count - 150) }
        UserDefaults.standard.set(history, forKey: "yousef.history")
        output.append("$ \(raw)")
        let parts = raw.split(separator: " ", maxSplits: 2).map(String.init)
        var result = ""
        switch parts.first ?? "" {
        case "help":
            result = """
            الأوامر المتاحة:
              help                 المساعدة
              pwd                  المسار الحالي
              ls                   عرض الملفات
              mkdir <name>         إنشاء مجلد
              touch <file>         إنشاء ملف
              cat <file>           قراءة ملف نصي
              write <file> <text>  كتابة نص في ملف
              whoami               اسم المستخدم
              date                 التاريخ والوقت
              history              سجل الأوامر
              clear                مسح الشاشة
            """
        case "pwd": result = directory.path
        case "ls":
            result = items.isEmpty ? "المجلد فارغ" : items.map { url in
                let isDir = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
                return (isDir ? "📁 " : "📄 ") + url.lastPathComponent
            }.joined(separator: "\n")
        case "mkdir", "touch":
            guard parts.count >= 2, let url = safeURL(parts[1]) else { result = "خطأ: حدد اسماً صالحاً داخل مساحة التطبيق."; break }
            do {
                if parts[0] == "mkdir" { try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true) }
                else if !FileManager.default.fileExists(atPath: url.path) { FileManager.default.createFile(atPath: url.path, contents: Data()) }
                result = "تم إنشاء: \(parts[1])"
                refresh.toggle()
            } catch { result = "خطأ: \(error.localizedDescription)" }
        case "cat":
            guard parts.count >= 2, let url = safeURL(parts[1]) else { result = "خطأ: حدد ملفاً صالحاً."; break }
            do { result = try String(contentsOf: url, encoding: .utf8) }
            catch { result = "خطأ: الملف غير موجود أو ليس نصياً." }
        case "write":
            guard parts.count == 3, let url = safeURL(parts[1]) else { result = "خطأ: write filename text"; break }
            do {
                try parts[2].write(to: url, atomically: true, encoding: .utf8)
                result = "تم حفظ الملف محلياً."
                refresh.toggle()
            } catch { result = "خطأ: \(error.localizedDescription)" }
        case "whoami": result = "yousef"
        case "date": result = Date.now.formatted(date: .complete, time: .standard)
        case "history": result = history.enumerated().map { "\($0.offset + 1)  \($0.element)" }.joined(separator: "\n")
        case "clear": output.removeAll(); command = ""; return
        default: result = "خطأ: الأمر غير مدعوم. اكتب help."
        }
        output.append(contentsOf: result.components(separatedBy: "\n"))
        output.append("")
        command = ""
    }
}
