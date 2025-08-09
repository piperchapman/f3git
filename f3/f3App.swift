import SwiftUI
import FirebaseCore
import SwiftData
import UIKit
import FirebaseAuth
import GoogleSignIn
import FirebaseFirestore

// Firebase AppDelegate
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {
        FirebaseApp.configure()
        
        let db = Firestore.firestore()
        let settings = FirestoreSettings()
        settings.cacheSettings = PersistentCacheSettings(sizeBytes: NSNumber(value: Int64.max))
        db.settings = settings
        
        
        return true
    }

    func application(_ app: UIApplication,
                     open url: URL,
                     options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        return GIDSignIn.sharedInstance.handle(url)
    }
}

@main
struct f3App: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var router = AppRouter()

    var body: some Scene {
        WindowGroup {
            RouterView {
                if let user = authViewModel.user {
                    MainView(user: user)
                        .environmentObject(authViewModel)
                } else {
                    LoginView()
                }
            }
        }
        .environmentObject(authViewModel)
        .environmentObject(router)
    }
}
