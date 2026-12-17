import SwiftUI

@main
struct StreamSnifferProApp: App {
    @StateObject private var store = StreamStore()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environment(\.layoutDirection, .rightToLeft)
                .preferredColorScheme(.dark)
        }
    }
}
