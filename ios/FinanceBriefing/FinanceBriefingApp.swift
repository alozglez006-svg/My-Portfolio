import SwiftUI
import UserNotifications

@main
struct FinanceBriefingApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var viewModel = BriefingViewModel()

    var body: some Scene {
        WindowGroup {
            BriefingView()
                .environmentObject(viewModel)
                .preferredColorScheme(.light) // the cream aesthetic is a light design
                // Widget taps: financebriefing://story/<id>
                .onOpenURL { url in
                    viewModel.handleDeepLink(url)
                }
                // Notification taps land here via AppDelegate
                .onReceive(NotificationCenter.default.publisher(for: .openTopStory)) { _ in
                    viewModel.jumpToTopStory()
                }
        }
    }
}

extension Notification.Name {
    static let openTopStory = Notification.Name("openTopStory")
}

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        Task { await Self.registerForPush() }
        return true
    }

    /// Ask permission, then register with APNs.
    static func registerForPush() async {
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        guard granted else { return }
        await MainActor.run {
            UIApplication.shared.registerForRemoteNotifications()
        }
    }

    /// Forward the APNs device token to the backend so the 9am push can reach this device.
    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let token = deviceToken.map { String(format: "%02x", $0) }.joined()
        Task {
            var request = URLRequest(url: BriefingAPI.baseURL.appendingPathComponent("api/devices"))
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try? JSONEncoder().encode(["token": token])
            _ = try? await URLSession.shared.data(for: request)
        }
    }

    /// User tapped the 9am briefing notification → open the top story.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse) async {
        NotificationCenter.default.post(name: .openTopStory, object: nil)
    }

    /// Show the notification even if the app is foregrounded.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification)
        async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
