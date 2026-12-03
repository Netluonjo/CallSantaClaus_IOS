import SwiftUI

struct IncomingCallView: View {
    let callType: CallType
    let childName: String
    let onAccept: () -> Void
    let onDecline: () -> Void

    @State private var isPulsing = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(hex: 0x2C0A0A),
                    Color(hex: 0x0D1E15),
                    Color(hex: 0x050B08)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            SnowfallEffect(flakeCount: 35)
                .ignoresSafeArea()

            VStack {
                // Header info
                VStack(spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: callType == .video ? "video.fill" : "phone.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.christmasGold)
                        Text(callType == .video ? "Cuộc gọi Video đến..." : "Cuộc gọi Thoại đến...")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.christmasGold)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Color.christmasRed.opacity(0.25))
                    .clipShape(Capsule())
                    .padding(.bottom, 6)

                    Text("Ông Già Noel 🎅")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    Text("Xưởng Quà Bắc Cực • +1 (800) SANTA-POLE")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))

                    if !childName.trimmingCharacters(in: .whitespaces).isEmpty && childName != "Bé Yêu" {
                        Text("Santa đang tìm gặp: \(childName)")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.christmasGold)
                            .padding(.top, 2)
                    }
                }
                .padding(.top, 36)

                Spacer()

                // Santa Avatar with glowing pulse
                ZStack {
                    Circle()
                        .fill(Color.christmasGold.opacity(0.15))
                        .frame(width: 220, height: 220)
                        .scaleEffect(isPulsing ? 1.15 : 1.0)

                    Image("santa_avatar")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 175, height: 175)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.christmasGold, lineWidth: 3))
                }
                .frame(width: 240, height: 240)

                Spacer()

                // Accept & Decline Buttons
                HStack {
                    VStack(spacing: 8) {
                        Button(action: {
                            SoundManager.shared.stopRingtoneAndVibration()
                            onDecline()
                        }) {
                            Image(systemName: "phone.down.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.white)
                                .frame(width: 72, height: 72)
                                .background(Color.callDeclineRed)
                                .clipShape(Circle())
                        }
                        Text("Từ chối")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.8))
                    }

                    Spacer()

                    VStack(spacing: 8) {
                        Button(action: {
                            SoundManager.shared.stopRingtoneAndVibration()
                            onAccept()
                        }) {
                            Image(systemName: callType == .video ? "video.fill" : "phone.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.white)
                                .frame(width: 72, height: 72)
                                .background(Color.callAcceptGreen)
                                .clipShape(Circle())
                                .scaleEffect(isPulsing ? 1.15 : 1.0)
                        }
                        Text("Nghe máy")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 44)
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 24)
        }
        .onAppear {
            SoundManager.shared.startRingtoneAndVibration()
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
        .onDisappear {
            SoundManager.shared.stopRingtoneAndVibration()
        }
    }
}
