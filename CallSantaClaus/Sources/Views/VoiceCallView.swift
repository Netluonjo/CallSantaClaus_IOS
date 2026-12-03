import SwiftUI

struct VoiceCallView: View {
    let childName: String
    let onEndCall: () -> Void
    let onSwitchToVideo: () -> Void

    @State private var isMuted = false
    @State private var isSpeakerOn = true
    @State private var callSeconds = 0
    @State private var waveAnimating = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var formattedDuration: String {
        String(format: "%02d:%02d", callSeconds / 60, callSeconds % 60)
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(hex: 0x1E0707),
                    Color(hex: 0x0F1E15),
                    Color(hex: 0x070E0A)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            SnowfallEffect(flakeCount: 25)
                .ignoresSafeArea()

            VStack {
                // Header info
                VStack(spacing: 6) {
                    Text("Ông Già Noel 🎅")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)

                    Text(formattedDuration)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.christmasGold)

                    if !childName.trimmingCharacters(in: .whitespaces).isEmpty && childName != "Bé Yêu" {
                        Text("Santa đang dặn dò: \(childName)")
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.75))
                    }
                }
                .padding(.top, 44)

                Spacer()

                // Santa Avatar with audio wave rings
                ZStack {
                    Circle()
                        .fill(Color.christmasGold.opacity(waveAnimating ? 0.0 : 0.4))
                        .frame(width: 180, height: 180)
                        .scaleEffect(waveAnimating ? 1.35 : 1.0)

                    Image("santa_avatar")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 170, height: 170)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.christmasGold, lineWidth: 3))
                }
                .frame(width: 240, height: 240)

                Spacer()

                // In-Call Grid Buttons
                VStack(spacing: 32) {
                    HStack(spacing: 36) {
                        CallActionButton(
                            systemImage: isMuted ? "mic.slash.fill" : "mic.fill",
                            label: "Tắt tiếng",
                            isActive: isMuted
                        ) {
                            isMuted.toggle()
                        }

                        CallActionButton(
                            systemImage: "video.fill",
                            label: "Video Call",
                            isActive: false
                        ) {
                            SoundManager.shared.stopSantaGreeting()
                            onSwitchToVideo()
                        }

                        CallActionButton(
                            systemImage: isSpeakerOn ? "speaker.wave.3.fill" : "speaker.slash.fill",
                            label: "Loa ngoài",
                            isActive: isSpeakerOn
                        ) {
                            isSpeakerOn.toggle()
                            SoundManager.shared.setSpeaker(enabled: isSpeakerOn)
                        }
                    }

                    // End Call Button
                    Button(action: {
                        SoundManager.shared.stopSantaGreeting()
                        onEndCall()
                    }) {
                        Image(systemName: "phone.down.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white)
                            .frame(width: 72, height: 72)
                            .background(Color.callDeclineRed)
                            .clipShape(Circle())
                    }
                }
                .padding(.bottom, 36)
            }
            .padding(.horizontal, 24)
        }
        .onAppear {
            SoundManager.shared.playSantaGreeting(speakerOn: isSpeakerOn)
            withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                waveAnimating = true
            }
        }
        .onDisappear {
            SoundManager.shared.stopSantaGreeting()
        }
        .onReceive(timer) { _ in
            callSeconds += 1
        }
    }
}

private struct CallActionButton: View {
    let systemImage: String
    let label: String
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            Button(action: action) {
                Image(systemName: systemImage)
                    .font(.system(size: 24))
                    .foregroundColor(isActive ? .black : .white)
                    .frame(width: 60, height: 60)
                    .background(isActive ? Color.white : Color.white.opacity(0.2))
                    .clipShape(Circle())
            }
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.8))
        }
    }
}
