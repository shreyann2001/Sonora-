import SwiftUI
import FirebaseCore
import FirebaseFirestore

@main
struct SonoraApp: App {
    init() {
        // Initialize Firebase
        if Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil {
            FirebaseApp.configure()
        } else {
            print("⚠️ Warning: GoogleService-Info.plist not found in bundle! Make sure to add it.")
        }
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
    }
}
