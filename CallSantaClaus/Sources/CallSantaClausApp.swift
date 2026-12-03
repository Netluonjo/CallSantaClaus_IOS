import SwiftUI

private enum ActiveScreen: Identifiable {
    case incoming(CallType)
    case videoCall
    case voiceCall

    var id: String {
        switch self {
        case .incoming(let type): return "incoming_\(type.rawValue)"
        case .videoCall: return "videoCall"
        case .voiceCall: return "voiceCall"
        }
    }
}

@main
struct CallSantaClausApp: App {
    @StateObject private var callScheduler = CallScheduler.shared
    @State private var activeScreen: ActiveScreen?
    @State private var showChat = false

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                MainDashboardView(
                    onStartInstantCall: { callType in
                        activeScreen = .incoming(callType)
                    },
                    onOpenChat: {
                        showChat = true
                    },
                    onScheduleCall: { seconds, callType in
                        callScheduler.scheduleCall(seconds: seconds, callType: callType)
                    }
                )
                .navigationDestination(isPresented: $showChat) {
                    let profile = PreferencesHelper.shared.getChildProfile()
                    ChatView(
                        childName: profile.name,
                        wishlist: profile.wishlist,
                        onBack: { showChat = false },
                        onStartVideoCall: {
                            activeScreen = .videoCall
                        }
                    )
                }
            }
            .preferredColorScheme(.dark)
            .onAppear {
                callScheduler.requestNotificationPermission()
            }
            .onChange(of: callScheduler.pendingIncomingCall) { newCall in
                if let callType = newCall {
                    activeScreen = .incoming(callType)
                    callScheduler.pendingIncomingCall = nil
                }
            }
            .fullScreenCover(item: $activeScreen) { screen in
                let childName = PreferencesHelper.shared.getChildProfile().name
                switch screen {
                case .incoming(let callType):
                    IncomingCallView(
                        callType: callType,
                        childName: childName,
                        onAccept: {
                            activeScreen = (callType == .video) ? .videoCall : .voiceCall
                        },
                        onDecline: {
                            activeScreen = nil
                        }
                    )
                case .videoCall:
                    VideoCallView(
                        childName: childName,
                        onEndCall: {
                            activeScreen = nil
                        }
                    )
                case .voiceCall:
                    VoiceCallView(
                        childName: childName,
                        onEndCall: {
                            activeScreen = nil
                        },
                        onSwitchToVideo: {
                            activeScreen = .videoCall
                        }
                    )
                }
            }
        }
    }
}
