import SwiftUI
import AVFoundation

struct VideoCallView: View {
    let childName: String
    let onEndCall: () -> Void

    @State private var isMuted = false
    @State private var isSpeakerOn = true
    @State private var useFrontCamera = true
    @State private var cameraAuthorized = AVCaptureDevice.authorizationStatus(for: .video) == .authorized
    @State private var callSeconds = 0
    @State private var isBreathing = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var formattedDuration: String {
        String(format: "%02d:%02d", callSeconds / 60, callSeconds % 60)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            // 1. Fullscreen Santa Video Feed with breathing animation
            Image("santa_video_call")
                .resizable()
                .scaledToFill()
                .scaleEffect(isBreathing ? 1.025 : 1.0)
                .ignoresSafeArea()

            // Holiday snowfall effect over video
            SnowfallEffect(flakeCount: 20)
                .ignoresSafeArea()

            VStack {
                // Top Gradient & Call Info Bar
                ZStack(alignment: .top) {
                    LinearGradient(
                        colors: [Color.black.opacity(0.7), Color.clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 150)
                    .ignoresSafeArea(edges: .top)

                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Ông Già Noel 🎅")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)

                            HStack(spacing: 6) {
                                Circle()
                                    .fill(Color(hex: 0x4CAF50))
                                    .frame(width: 8, height: 8)
                                Text("HD 1080p • \(formattedDuration)")
                                    .font(.system(size: 13))
                                    .foregroundColor(.white.opacity(0.85))
                            }

                            if !childName.trimmingCharacters(in: .whitespaces).isEmpty && childName != "Bé Yêu" {
                                Text("Đang trò chuyện cùng: \(childName)")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.christmasGold)
                            }
                        }

                        Spacer()

                        // 2. Picture-in-Picture (PiP) Front Camera View
                        ZStack {
                            if cameraAuthorized {
                                CameraPreviewView(useFrontCamera: useFrontCamera)
                            } else {
                                Button(action: requestCameraPermission) {
                                    VStack(spacing: 4) {
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 24))
                                            .foregroundColor(.white)
                                        Text("Bật Cam")
                                            .font(.system(size: 11))
                                            .foregroundColor(.white)
                                    }
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                }
                            }
                        }
                        .frame(width: 110, height: 150)
                        .background(Color(white: 0.25))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.christmasGold, lineWidth: 2)
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                }

                Spacer()

                // Bottom Gradient & Call Controls Bar
                ZStack(alignment: .bottom) {
                    LinearGradient(
                        colors: [Color.clear, Color.black.opacity(0.85)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 180)
                    .ignoresSafeArea(edges: .bottom)

                    HStack(spacing: 24) {
                        // Mute
                        Button(action: { isMuted.toggle() }) {
                            Image(systemName: isMuted ? "mic.slash.fill" : "mic.fill")
                                .font(.system(size: 22))
                                .foregroundColor(isMuted ? .black : .white)
                                .frame(width: 54, height: 54)
                                .background(isMuted ? Color.white : Color.white.opacity(0.25))
                                .clipShape(Circle())
                        }

                        // Flip Camera
                        Button(action: { useFrontCamera.toggle() }) {
                            Image(systemName: "arrow.triangle.2.circlepath.camera.fill")
                                .font(.system(size: 22))
                                .foregroundColor(.white)
                                .frame(width: 54, height: 54)
                                .background(Color.white.opacity(0.25))
                                .clipShape(Circle())
                        }

                        // Speaker
                        Button(action: {
                            isSpeakerOn.toggle()
                            SoundManager.shared.setSpeaker(enabled: isSpeakerOn)
                        }) {
                            Image(systemName: isSpeakerOn ? "speaker.wave.3.fill" : "speaker.slash.fill")
                                .font(.system(size: 22))
                                .foregroundColor(isSpeakerOn ? .black : .white)
                                .frame(width: 54, height: 54)
                                .background(isSpeakerOn ? Color.christmasGold : Color.white.opacity(0.25))
                                .clipShape(Circle())
                        }

                        // End Call
                        Button(action: {
                            SoundManager.shared.stopSantaGreeting()
                            onEndCall()
                        }) {
                            Image(systemName: "phone.down.fill")
                                .font(.system(size: 26))
                                .foregroundColor(.white)
                                .frame(width: 64, height: 64)
                                .background(Color.callDeclineRed)
                                .clipShape(Circle())
                        }
                    }
                    .padding(.bottom, 32)
                }
            }
        }
        .onAppear {
            SoundManager.shared.playSantaGreeting(speakerOn: isSpeakerOn)
            requestCameraPermission()
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                isBreathing = true
            }
        }
        .onDisappear {
            SoundManager.shared.stopSantaGreeting()
        }
        .onReceive(timer) { _ in
            callSeconds += 1
        }
    }

    private func requestCameraPermission() {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        if status == .notDetermined {
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    cameraAuthorized = granted
                }
            }
        } else {
            cameraAuthorized = (status == .authorized)
        }
    }
}
