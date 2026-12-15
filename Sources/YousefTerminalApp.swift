import SwiftUI

@main
struct YousefTerminalApp: App {
    var body: some Scene {
        WindowGroup {
            TerminalRootView()
                .preferredColorScheme(.dark)
        }
    }
}

private enum YTheme {
    static let bg = Color(red: 0.035, green: 0.055, blue: 0.09)
    static let panel = Color(red: 0.065, green: 0.09, blue: 0.14)
    static let panel2 = Color(red: 0.085, green: 0.12, blue: 0.18)
    static let mint = Color(red: 0.20, green: 0.91, blue: 0.72)
    static let blue = Color(red: 0.30, green: 0.62, blue: 1.0)
    static let muted = Color(red: 0.52, green: 0.61, blue: 0.72)
}

private enum AppTab: String, CaseIterable {
    case home = "الرئيسية"
    case terminal = "Terminal"
    case tools = "الأدوات"
    case settings = "الإعدادات"

    var symbol: String {
        switch self {
        case .home: return "square.grid.2x2.fill"
        case .terminal: return "chevron.left.forwardslash.chevron.right"
        case .tools: return "wrench.and.screwdriver.fill"
        case .settings: return "slider.horizontal.3"
        }
    }
}

struct TerminalRootView: View {
    @State private var tab: AppTab = .home
    @State private var command = ""
    @State private var output: [String] = [
        "YOUSEF TERMINAL [Version 1.0]",
        "Secure local console initialized.",
        "Type 'help' to view available commands.",
        ""
    ]
    @State private var history: [String] = []
    @State private var sessionCount = 1

    var body: some View {
        ZStack {
            YTheme.bg.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                Group {
                    switch tab {
                    case .home: dashboard
                    case .terminal: terminal
                    case .tools: tools
                    case .settings: settings
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                bottomBar
            }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14).fill(YTheme.mint.opacity(0.13))
                Image(systemName: "terminal.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(YTheme.mint)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 3) {
                Text("YOUSEF").font(.system(size: 17, weight: .black, design: .rounded)).tracking(2)
                Text("DEVELOPER ENVIRONMENT").font(.system(size: 9, weight: .semibold, design: .monospaced)).tracking(1.3).foregroundStyle(YTheme.muted)
            }
            Spacer()
            HStack(spacing: 6) {
                Circle().fill(YTheme.mint).frame(width: 7, height: 7)
                Text("LOCAL").font(.system(size: 10, weight: .bold, design: .monospaced)).foregroundStyle(YTheme.mint)
            }
            .padding(.horizontal, 11).padding(.vertical, 8)
            .background(YTheme.mint.opacity(0.10), in: Capsule())
        }
        .padding(.horizontal, 20).padding(.top, 10).padding(.bottom, 16)
    }

    private var dashboard: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("مساحة عملك،").font(.system(size: 28, weight: .bold, design: .rounded)).foregroundStyle(.white)
                    Text("بأسلوب المطورين المحترفين.").font(.system(size: 17, weight: .medium)).foregroundStyle(YTheme.muted)
                }
                HStack(spacing: 10) {
                    metric("الجلسات", value: "\(sessionCount)", icon: "terminal", tint: YTheme.mint)
                    metric("الأوامر", value: "\(history.count)", icon: "command", tint: YTheme.blue)
                    metric("الحالة", value: "جاهز", icon: "checkmark.circle", tint: YTheme.mint)
                }
                VStack(alignment: .leading, spacing: 14) {
                    sectionTitle("تشغيل سريع", subtitle: "ابدأ جلسة جديدة")
                    Button { tab = .terminal } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "chevron.left.forwardslash.chevron.right")
                                .font(.system(size: 22, weight: .bold)).foregroundStyle(YTheme.mint)
                                .frame(width: 48, height: 48)
                                .background(YTheme.mint.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                            VStack(alignment: .leading, spacing: 4) {
                                Text("فتح Terminal").font(.system(size: 16, weight: .bold)).foregroundStyle(.white)
                                Text("أوامر محلية داخل التطبيق").font(.system(size: 12)).foregroundStyle(YTheme.muted)
                            }
                            Spacer()
                            Image(systemName: "arrow.up.left").foregroundStyle(YTheme.mint)
                        }
                        .padding(16).background(YTheme.panel, in: RoundedRectangle(cornerRadius: 20))
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.06)))
                    }
                    .buttonStyle(.plain)
                }
                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle("بيئة العمل", subtitle: "الوحدات المتاحة")
                    featureRow("Command Console", detail: "مفسّر أوامر مدمج", icon: "terminal.fill", status: "متاح")
                    featureRow("Command History", detail: "سجل الأوامر السابقة", icon: "clock.arrow.circlepath", status: "متاح")
                    featureRow("SSH Client", detail: "الاتصال بالخوادم البعيدة", icon: "network", status: "قريباً")
                    featureRow("Code Workspace", detail: "مساحة ملفات ومشاريع", icon: "folder.fill", status: "قريباً")
                }
                HStack(spacing: 8) {
                    Image(systemName: "info.circle.fill").foregroundStyle(YTheme.blue)
                    Text("هذه نسخة أولية آمنة؛ لا توفر صلاحيات نظام أوامر Linux كاملة.")
                        .font(.system(size: 11)).foregroundStyle(YTheme.muted)
                }
                .padding(13).frame(maxWidth: .infinity, alignment: .leading)
                .background(YTheme.blue.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal, 20).padding(.bottom, 24)
        }
    }

    private var terminal: some View {
        VStack(spacing: 0) {
            HStack {
                HStack(spacing: 6) {
                    Circle().fill(Color.red.opacity(0.9)).frame(width: 8, height: 8)
                    Circle().fill(Color.orange.opacity(0.9)).frame(width: 8, height: 8)
                    Circle().fill(YTheme.mint).frame(width: 8, height: 8)
                }
                Text("yousef@iphone: ~").font(.system(size: 11, weight: .medium, design: .monospaced)).foregroundStyle(YTheme.muted)
                Spacer()
                Text("SESSION 01").font(.system(size: 9, weight: .bold, design: .monospaced)).foregroundStyle(YTheme.mint)
            }
            .padding(14).background(YTheme.panel2)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 7) {
                        ForEach(Array(output.enumerated()), id: \.offset) { index, line in
                            Text(line.isEmpty ? " " : line)
                                .font(.system(size: 12, weight: .medium, design: .monospaced))
                                .foregroundStyle(line.hasPrefix("$") ? YTheme.mint : (line.hasPrefix("!") ? Color.orange : Color(red: 0.78, green: 0.84, blue: 0.91)))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .id(index)
                        }
                    }
                    .padding(14)
                }
                .onChange(of: output.count) { _, _ in
                    proxy.scrollTo(output.count - 1, anchor: .bottom)
                }
            }
            .background(Color(red: 0.025, green: 0.04, blue: 0.065))
            HStack(spacing: 8) {
                Text("$").font(.system(size: 15, weight: .bold, design: .monospaced)).foregroundStyle(YTheme.mint)
                TextField("اكتب أمراً...", text: $command)
                    .font(.system(size: 13, design: .monospaced))
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                    .submitLabel(.send).onSubmit(runCommand)
                Button(action: runCommand) {
                    Image(systemName: "arrow.up").font(.system(size: 13, weight: .bold))
                        .foregroundStyle(YTheme.bg).frame(width: 34, height: 34)
                        .background(YTheme.mint, in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
            .padding(12).background(YTheme.panel)
            quickCommands
        }
        .padding(.horizontal, 14).padding(.bottom, 12)
    }

    private var quickCommands: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(["help", "pwd", "ls", "whoami", "date", "clear"], id: \.self) { item in
                    Button(item) { command = item; runCommand() }
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(YTheme.mint)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(YTheme.mint.opacity(0.09), in: Capsule())
                }
            }
            .padding(.top, 12)
        }
    }

    private var tools: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                sectionTitle("Developer Tools", subtitle: "أدوات مساحة العمل")
                toolCard("Python Console", detail: "تشغيل أمثلة تعليمية داخل التطبيق", icon: "chevron.left.forwardslash.chevron.right", tag: "قريباً")
                toolCard("Git Workspace", detail: "إدارة مستودعات ومفاهيم Git", icon: "arrow.triangle.branch", tag: "قريباً")
                toolCard("Network Inspector", detail: "عرض معلومات اتصال عامة", icon: "point.3.connected.trianglepath.dotted", tag: "قريباً")
                toolCard("SSH Connections", detail: "ملفات تعريف للخوادم البعيدة", icon: "server.rack", tag: "قريباً")
            }.padding(20)
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 18) {
            sectionTitle("الإعدادات", subtitle: "تخصيص YOUSEF TERMINAL")
            featureRow("المظهر", detail: "داكن احترافي", icon: "moon.stars.fill", status: "نشط")
            featureRow("الإصدار", detail: "Yousef Terminal 1.0", icon: "info.circle", status: "1.0")
            featureRow("الأمان", detail: "بيئة أوامر داخلية معزولة", icon: "lock.shield.fill", status: "مفعّل")
            Spacer()
            Text("Designed for developers • YOUSEF")
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(YTheme.muted).frame(maxWidth: .infinity)
        }
        .padding(20)
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { item in
                Button { tab = item } label: {
                    VStack(spacing: 5) {
                        Image(systemName: item.symbol).font(.system(size: 17, weight: .semibold))
                        Text(item.rawValue).font(.system(size: 9, weight: .semibold))
                    }
                    .foregroundStyle(tab == item ? YTheme.mint : YTheme.muted)
                    .frame(maxWidth: .infinity).padding(.vertical, 11)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .background(YTheme.panel.opacity(0.98))
        .overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.06)).frame(height: 1) }
    }

    private func metric(_ title: String, value: String, icon: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon).foregroundStyle(tint).font(.system(size: 15))
            Text(value).font(.system(size: 19, weight: .bold, design: .rounded)).foregroundStyle(.white)
            Text(title).font(.system(size: 10, weight: .medium)).foregroundStyle(YTheme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(13)
        .background(YTheme.panel, in: RoundedRectangle(cornerRadius: 16))
    }

    private func sectionTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: 17, weight: .bold)).foregroundStyle(.white)
            Text(subtitle).font(.system(size: 11)).foregroundStyle(YTheme.muted)
        }
    }

    private func featureRow(_ title: String, detail: String, icon: String, status: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 15, weight: .semibold)).foregroundStyle(YTheme.mint)
                .frame(width: 38, height: 38).background(YTheme.mint.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 13, weight: .semibold)).foregroundStyle(.white)
                Text(detail).font(.system(size: 10)).foregroundStyle(YTheme.muted)
            }
            Spacer()
            Text(status).font(.system(size: 9, weight: .bold)).foregroundStyle(YTheme.mint)
        }
        .padding(12).background(YTheme.panel, in: RoundedRectangle(cornerRadius: 15))
    }

    private func toolCard(_ title: String, detail: String, icon: String, tag: String) -> some View {
        HStack(spacing: 13) {
            Image(systemName: icon).font(.system(size: 19)).foregroundStyle(YTheme.mint)
                .frame(width: 46, height: 46).background(YTheme.mint.opacity(0.10), in: RoundedRectangle(cornerRadius: 13))
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.system(size: 14, weight: .bold)).foregroundStyle(.white)
                Text(detail).font(.system(size: 11)).foregroundStyle(YTheme.muted)
            }
            Spacer()
            Text(tag).font(.system(size: 9, weight: .bold)).foregroundStyle(YTheme.blue)
        }
        .padding(14).background(YTheme.panel, in: RoundedRectangle(cornerRadius: 17))
    }

    private func runCommand() {
        let raw = command.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty else { return }
        history.append(raw)
        output.append("$ " + raw)
        let parts = raw.split(separator: " ", maxSplits: 1).map(String.init)
        let result: String
        switch parts.first ?? "" {
        case "help":
            result = "Available: help, clear, pwd, ls, whoami, date, uname, echo, history"
        case "pwd":
            result = "/app/Documents"
        case "ls":
            result = "Documents/   Projects/   Downloads/   README.txt"
        case "whoami":
            result = "yousef"
        case "date":
            result = Date.now.formatted(date: .complete, time: .standard)
        case "uname":
            result = "Darwin iOS • sandboxed application environment"
        case "echo":
            result = parts.count > 1 ? parts[1] : ""
        case "history":
            result = history.enumerated().map { "\($0.offset + 1)  \($0.element)" }.joined(separator: "\n")
        case "clear":
            output = []
            command = ""
            return
        default:
            result = "! Command not found in the built-in console. Type 'help'."
        }
        output.append(contentsOf: result.components(separatedBy: "\n"))
        output.append("")
        command = ""
    }
}
