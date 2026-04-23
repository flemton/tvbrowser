import SwiftUI

@main
struct TVBrowserApp: App {
    @StateObject private var store = BrowserStore()

    var body: some Scene {
        WindowGroup {
            BrowserRootView(store: store)
        }
    }
}
