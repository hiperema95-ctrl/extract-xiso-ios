import SwiftUI

@main
struct ExtractXISOApp: App {
    init() {
        XISOLogger.shared.logSessionStart()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}
