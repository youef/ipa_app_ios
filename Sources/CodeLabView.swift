import SwiftUI

private struct RuntimeInfo: Decodable, Identifiable {
    let language: String
    let version: String
    let aliases: [String]?
    var id: String { language + version }
}

private struct ExecutionRequest: Encodable {
    struct File: Encodable { let content: String }
    let language: String
    let version: String
    let files: [File]
}

private struct ExecutionResponse: Decodable {
    struct Stream: Decodable { let stdout: String; let stderr: String }
    let run: Stream
}

struct CodeLabView: View {
    @State private var runtimes: [RuntimeInfo] = []
    @State private var selectedLanguage = "python"
    @State private var source = "print(\"مرحباً من يوسف!\")\nfor i in range(1, 6):\n    print(f\"العدد: {i}\")"
    @State private var result = "اختر اللغة ثم اضغط تشغيل. يتطلب التنفيذ اتصالاً بالإنترنت."
    @State private var isLoading = false
    @State private var loadError: String?

    private let endpoint = URL(string: "https://emkc.org/api/v2/piston")!

    private var selectedRuntime: RuntimeInfo? {
        runtimes.first { $0.language == selectedLanguage || ($0.aliases ?? []).contains(selectedLanguage) }
    }

    private var languages: [String] {
        let preferred = ["python", "javascript", "typescript", "c", "c++", "java", "php", "ruby", "go", "rust", "swift", "bash", "csharp", "kotlin", "r"]
        let available = Set(runtimes.flatMap { [$0.language] + ($0.aliases ?? []) })
        return preferred.filter { available.contains($0) } + runtimes.map(\.language).filter { !preferred.contains($0) }.reduce(into: [String]()) { if !$0.contains($1) { $0.append($1) } }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text("مختبر البرمجة").font(.system(size: 24, weight: .bold))
                Text("اكتب وشغّل تجاربك بلغات متعددة").font(.system(size: 12)).foregroundStyle(.secondary)
            }
            HStack {
                Menu {
                    ForEach(languages, id: \.self) { language in
                        Button(language.uppercased()) { selectedLanguage = language; loadTemplate(for: language) }
                    }
                } label: {
                    Label(selectedLanguage.uppercased(), systemImage: "chevron.down")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .padding(.horizontal, 12).padding(.vertical, 10)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                }
                Spacer()
                if isLoading { ProgressView().tint(.green) }
                Button(action: execute) {
                    Label("تشغيل", systemImage: "play.fill")
                        .font(.system(size: 12, weight: .bold))
                        .padding(.horizontal, 15).padding(.vertical, 10)
                        .background(Color.green, in: RoundedRectangle(cornerRadius: 10))
                        .foregroundStyle(.black)
                }
                .disabled(isLoading || selectedRuntime == nil)
            }
            Text("المحرر").font(.system(size: 12, weight: .semibold)).foregroundStyle(.secondary)
            TextEditor(text: $source)
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .scrollContentBackground(.hidden)
                .padding(8)
                .background(Color(red: 0.018, green: 0.027, blue: 0.045), in: RoundedRectangle(cornerRadius: 13))
                .environment(\.layoutDirection, .leftToRight)
                .frame(minHeight: 230)
                .overlay(alignment: .topLeading) {
                    if source.isEmpty {
                        Text("اكتب الكود هنا…").font(.system(size: 12, design: .monospaced))
                            .foregroundStyle(.gray).padding(14).allowsHitTesting(false)
                    }
                }
            HStack {
                Text("النتيجة").font(.system(size: 12, weight: .semibold))
                Spacer()
                Button("مسح") { result = "" }.font(.system(size: 11))
            }
            ScrollView {
                Text(result.isEmpty ? "لا توجد نتائج بعد." : result)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(result.localizedCaseInsensitiveContains("error") ? .orange : Color.green)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
                    .padding(12)
            }
            .frame(minHeight: 100, maxHeight: 155)
            .background(Color(red: 0.018, green: 0.027, blue: 0.045), in: RoundedRectangle(cornerRadius: 12))
            Text("التنفيذ يتم عبر خدمة Piston على الإنترنت؛ لا ترسل كلمات مرور أو مفاتيح أو بيانات خاصة.")
                .font(.system(size: 10)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .task { await loadRuntimes() }
    }

    @MainActor
    private func loadRuntimes() async {
        guard let url = URL(string: "https://emkc.org/api/v2/piston/runtimes") else { return }
        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 20
            let (data, _) = try await URLSession.shared.data(for: request)
            let fetched = try JSONDecoder().decode([RuntimeInfo].self, from: data)
            runtimes = fetched
            if !fetched.contains(where: { $0.language == selectedLanguage || ($0.aliases ?? []).contains(selectedLanguage) }) {
                selectedLanguage = fetched.first(where: { $0.language == "python" })?.language ?? fetched.first?.language ?? "python"
            }
            loadError = nil
            if fetched.isEmpty { loadError = "لم تُرجع الخدمة أي لغات متاحة." }
        } catch {
            loadError = "تعذر تحميل قائمة اللغات: \(error.localizedDescription)"
            result = loadError ?? ""
        }
    }

    @MainActor
    private func execute() {
        guard let runtime = selectedRuntime else {
            result = loadError ?? "اللغة غير متاحة حالياً. تحقق من اتصال الإنترنت."
            return
        }
        guard !source.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            result = "اكتب كوداً أولاً."
            return
        }
        isLoading = true
        result = "جارٍ تنفيذ الكود…"
        let code = source
        Task {
            do {
                let url = endpoint.appendingPathComponent("execute")
                var request = URLRequest(url: url)
                request.httpMethod = "POST"
                request.timeoutInterval = 45
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                request.httpBody = try JSONEncoder().encode(ExecutionRequest(language: runtime.language, version: runtime.version, files: [.init(content: code)]))
                let (data, response) = try await URLSession.shared.data(for: request)
                guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                    throw URLError(.badServerResponse)
                }
                let decoded = try JSONDecoder().decode(ExecutionResponse.self, from: data)
                let stdout = decoded.run.stdout
                let stderr = decoded.run.stderr
                result = [stdout, stderr.isEmpty ? nil : "خطأ:\n" + stderr].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: "\n")
                if result.isEmpty { result = "اكتمل التنفيذ دون مخرجات." }
            } catch {
                result = "تعذر تنفيذ الكود: \(error.localizedDescription)\nتحقق من الاتصال وحاول مجدداً."
            }
            isLoading = false
        }
    }

    private func loadTemplate(for language: String) {
        switch language {
        case "python": source = "print(\"مرحباً من يوسف!\")\nfor i in range(1, 6):\n    print(i)"
        case "javascript", "node": source = "console.log('Hello from Yousef!');"
        case "typescript": source = "const message: string = 'Hello from Yousef!';\nconsole.log(message);"
        case "c": source = "#include <stdio.h>\nint main() {\n    printf(\"Hello from Yousef!\\n\");\n    return 0;\n}"
        case "c++": source = "#include <iostream>\nint main() { std::cout << \"Hello from Yousef!\\n\"; }"
        case "java": source = "public class Main {\n  public static void main(String[] args) {\n    System.out.println(\"Hello from Yousef!\");\n  }\n}"
        case "php": source = "<?php echo 'Hello from Yousef!'; ?>"
        case "ruby": source = "puts 'Hello from Yousef!'"
        case "go": source = "package main\nimport \"fmt\"\nfunc main() { fmt.Println(\"Hello from Yousef!\") }"
        case "rust": source = "fn main() { println!(\"Hello from Yousef!\"); }"
        case "swift": source = "print(\"Hello from Yousef!\")"
        case "bash": source = "echo 'Hello from Yousef!'"
        default: source = "// اكتب كودك هنا"
        }
        result = "جاهز للتشغيل بلغة \(language)."
    }
}
