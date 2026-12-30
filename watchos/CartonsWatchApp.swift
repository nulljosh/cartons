import SwiftUI

@main
struct CartonsWatchApp: App {
    var body: some Scene {
        WindowGroup {
            GlanceView(title: "Cartons", empty: "Add a package in Cartons on your iPhone to see it here.", tint: .brown)
        }
    }
}
