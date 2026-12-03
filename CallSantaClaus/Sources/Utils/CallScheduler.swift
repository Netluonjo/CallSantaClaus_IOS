import Foundation
import UserNotifications

final class CallScheduler: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    static let shared = CallScheduler()

    @Published var pendingIncomingCall: CallType?
    private var foregroundTimer: Timer?

    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func scheduleCall(seconds: Int, callType: CallType) {
        foregroundTimer?.invalidate()
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["santa_scheduled_call"])

        // 1. Foreground timer: triggers IncomingCallView directly if app is active
        foregroundTimer = Timer.scheduledTimer(withTimeInterval: TimeInterval(seconds), repeats: false) { [weak self] _ in
            DispatchQueue.main.async {
                self?.pendingIncomingCall = callType
            }
        }

        // 2. Local notification: wakes/notifies user if app is in background
        let content = UNMutableNotificationContent()
        content.title = "Ông Già Noel 🎅 Đang Gọi!"
        content.body = "Bấm để nghe cuộc gọi \(callType == .video ? "Video" : "Thoại") từ Bắc Cực..."
        content.sound = UNNotificationSound.default
        content.userInfo = ["CALL_TYPE": callType.rawValue]

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(max(1, seconds)), repeats: false)
        let request = UNNotificationRequest(identifier: "santa_scheduled_call", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        let rawType = userInfo["CALL_TYPE"] as? String ?? "VIDEO"
        let callType = CallType(rawValue: rawType) ?? .video
        DispatchQueue.main.async {
            self.foregroundTimer?.invalidate()
            self.pendingIncomingCall = callType
        }
        completionHandler()
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }
}
