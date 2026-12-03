import SwiftUI

struct MainDashboardView: View {
    let onStartInstantCall: (CallType) -> Void
    let onOpenChat: () -> Void
    let onScheduleCall: (Int, CallType) -> Void

    @State private var profile: ChildProfile = PreferencesHelper.shared.getChildProfile()
    @State private var showProfileDialog = false
    @State private var showScheduleDialog = false
    @State private var showVipDialog = false
    @State private var showShareSheet = false
    @State private var selectedCallTypeForSchedule: CallType = .video
    @State private var countdownText = "..."
    @State private var toastMessage: String?

    private let countdownTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.christmasDarkBg.ignoresSafeArea()
            SnowfallEffect(flakeCount: 35).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    // 1. Header Banner matching App Store screenshot
                    AppStoreHeaderBanner(onShareClick: { showShareSheet = true })

                    // 2. Christmas Countdown Card
                    HStack(spacing: 12) {
                        Text("🎄")
                            .font(.system(size: 28))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Đếm ngược đến Đêm Giáng Sinh 24/12")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.christmasGold)
                            Text(countdownText)
                                .font(.system(size: 16, weight: .heavy))
                                .foregroundColor(.white)
                        }
                        Spacer()
                    }
                    .padding(14)
                    .background(Color(hex: 0x1E382B))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.christmasGold.opacity(0.5), lineWidth: 1)
                    )
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 6)

                    // 3. Child Personalization Quick Card
                    Button(action: { showProfileDialog = true }) {
                        HStack {
                            HStack(spacing: 10) {
                                Text("🎁")
                                    .font(.system(size: 24))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Đang đặt tên bé: \(profile.name)")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.white)
                                    Text("Santa sẽ gọi đúng tên bé trong cuộc gọi")
                                        .font(.system(size: 12))
                                        .foregroundColor(.white.opacity(0.65))
                                }
                            }
                            Spacer()
                            Text("Đổi tên ✏️")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.christmasGold)
                        }
                        .padding(14)
                        .background(Color.christmasSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)

                    // 4. Feature Cards Header
                    HStack {
                        Text("Tính năng chính")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 8)

                    // Video Call Card
                    MainActionCard(
                        title: "Cuộc gọi Video với Santa",
                        subtitle: "FaceTime trực tiếp với Ông Già Noel tại xưởng quà",
                        systemImage: "video.fill",
                        accentColor: .christmasRed,
                        onInstantClick: { onStartInstantCall(.video) },
                        onScheduleClick: {
                            selectedCallTypeForSchedule = .video
                            showScheduleDialog = true
                        }
                    )

                    // Voice Call Card
                    MainActionCard(
                        title: "Cuộc gọi Thoại với Santa",
                        subtitle: "Chuông điện thoại reo thật, nghe giọng Santa chúc mừng",
                        systemImage: "phone.fill",
                        accentColor: .christmasGreen,
                        onInstantClick: { onStartInstantCall(.voice) },
                        onScheduleClick: {
                            selectedCallTypeForSchedule = .voice
                            showScheduleDialog = true
                        }
                    )

                    // Chat with Santa Card
                    Button(action: onOpenChat) {
                        HStack(spacing: 14) {
                            Image(systemName: "message.fill")
                                .font(.system(size: 22))
                                .foregroundColor(.white)
                                .frame(width: 50, height: 50)
                                .background(Color(hex: 0x8E24AA))
                                .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Trò chuyện cùng Santa")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                Text("Nhắn tin gửi danh sách quà Noel cho Santa")
                                    .font(.system(size: 13))
                                    .foregroundColor(.white.opacity(0.7))
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundColor(.white.opacity(0.5))
                        }
                        .padding(16)
                        .background(Color.christmasSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(Color.white.opacity(0.08), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)

                    // In-App Purchase VIP Mockup Card
                    Button(action: { showVipDialog = true }) {
                        HStack(spacing: 12) {
                            Text("👑")
                                .font(.system(size: 28))

                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text("Mở Khóa Gói VIP Santa")
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundColor(.christmasGold)
                                    Text("PRO")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(.black)
                                        .padding(.horizontal, 4)
                                        .padding(.vertical, 1)
                                        .background(Color.christmasGold)
                                        .clipShape(RoundedRectangle(cornerRadius: 4))
                                }
                                Text("Gọi video 4K không giới hạn • Xóa toàn bộ quảng cáo")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.8))
                            }

                            Spacer()
                        }
                        .padding(16)
                        .background(Color(hex: 0x261D10))
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(Color.christmasGold, lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .padding(.bottom, 28)
                }
            }

            // Dialog Overlays
            if showScheduleDialog {
                ScheduleCallDialog(
                    callType: selectedCallTypeForSchedule,
                    onDismiss: { showScheduleDialog = false },
                    onConfirm: { delaySeconds in
                        showScheduleDialog = false
                        onScheduleCall(delaySeconds, selectedCallTypeForSchedule)
                        showToast("🎅 Đã lên lịch! Santa sẽ gọi sau \(delaySeconds) giây!")
                    }
                )
            }

            if showProfileDialog {
                ChildProfileDialog(
                    currentProfile: profile,
                    onDismiss: { showProfileDialog = false },
                    onSave: { updated in
                        profile = updated
                        PreferencesHelper.shared.saveChildProfile(updated)
                        showProfileDialog = false
                        showToast("Đã lưu hồ sơ bé: \(updated.name)!")
                    }
                )
            }

            if showVipDialog {
                VipPurchaseDialog(
                    onDismiss: { showVipDialog = false },
                    onPurchase: {
                        showVipDialog = false
                        showToast("🎉 Cảm ơn bạn! Đã mở khóa thành công Gói VIP Santa!")
                    }
                )
            }

            // Toast overlay
            if let msg = toastMessage {
                VStack {
                    Spacer()
                    Text(msg)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.black.opacity(0.85))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.christmasGold.opacity(0.6), lineWidth: 1))
                        .padding(.bottom, 32)
                }
                .transition(.opacity)
            }
        }
        .onAppear { updateCountdown() }
        .onReceive(countdownTimer) { _ in updateCountdown() }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [
                "Tải ngay ứng dụng Mô Phỏng Trò chuyện Với Santa để gọi video và trò chuyện cùng Ông Già Noel! 🎅🎄"
            ])
        }
    }

    private func updateCountdown() {
        let now = Date()
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year], from: now)
        components.month = 12
        components.day = 24
        components.hour = 20
        components.minute = 0
        components.second = 0

        var christmas = calendar.date(from: components) ?? now
        if christmas < now {
            components.year = (components.year ?? 2026) + 1
            christmas = calendar.date(from: components) ?? now
        }

        let diff = max(0, Int(christmas.timeIntervalSince(now)))
        let days = diff / 86400
        let hours = (diff / 3600) % 24
        let minutes = (diff / 60) % 60
        let seconds = diff % 60
        countdownText = "\(days) ngày \(hours)h \(minutes)m \(seconds)s"
    }

    private func showToast(_ message: String) {
        withAnimation { toastMessage = message }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation { toastMessage = nil }
        }
    }
}

private struct AppStoreHeaderBanner: View {
    let onShareClick: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            // App Icon with mini call/video badges
            ZStack(alignment: .bottom) {
                Image("santa_icon")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 90, height: 90)
                    .clipShape(RoundedRectangle(cornerRadius: 22))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )

                HStack(spacing: 8) {
                    Image(systemName: "phone.down.fill")
                        .font(.system(size: 11))
                        .foregroundColor(.white)
                        .frame(width: 24, height: 24)
                        .background(Color.callDeclineRed)
                        .clipShape(Circle())

                    Image(systemName: "video.fill")
                        .font(.system(size: 11))
                        .foregroundColor(.white)
                        .frame(width: 24, height: 24)
                        .background(Color.callAcceptGreen)
                        .clipShape(Circle())
                }
                .padding(.bottom, 6)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Mô Phỏng Trò chuyện Với Santa")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .lineSpacing(2)

                Text("Chat, gọi video với Santa")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))

                Text("Chỉ dành cho điện thoại\nMiễn phí · Mua in-app")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.top, 2)

                Button(action: onShareClick) {
                    HStack(spacing: 6) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 12))
                        Text("Chia sẻ")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.25))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.top, 4)
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 20)
        .background(
            LinearGradient(
                colors: [
                    Color(hex: 0x6B4226),
                    Color(hex: 0x4A4B2F),
                    Color(hex: 0x0F4327),
                    Color(hex: 0x0A301B)
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
    }
}

private struct MainActionCard: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let accentColor: Color
    let onInstantClick: () -> Void
    let onScheduleClick: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .frame(width: 46, height: 46)
                    .background(accentColor)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))
                }

                Spacer()
            }

            HStack(spacing: 10) {
                Button(action: onInstantClick) {
                    Text("Gọi Ngay 📞")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Button(action: onScheduleClick) {
                    Text("Hẹn Giờ ⏰")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.christmasGold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.christmasGold, lineWidth: 1)
                        )
                }
            }
        }
        .padding(16)
        .background(Color.christmasSurface)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
    }
}

private struct ScheduleCallDialog: View {
    let callType: CallType
    let onDismiss: () -> Void
    let onConfirm: (Int) -> Void

    @State private var selectedSeconds: Int = 10

    private let delays: [(String, Int)] = [
        ("10 Giây (Thử nghiệm)", 10),
        ("30 Giây", 30),
        ("1 Phút", 60),
        ("5 Phút", 300),
        ("15 Phút", 900)
    ]

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea().onTapGesture { onDismiss() }

            VStack(alignment: .leading, spacing: 12) {
                Text("⏰ Hẹn Giờ Cuộc Gọi Santa")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.christmasGold)

                Text("Điện thoại sẽ tự động đổ chuông và hiển thị màn hình cuộc gọi \(callType == .video ? "Video" : "Thoại") sau khoảng thời gian bạn chọn.")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.8))

                VStack(spacing: 4) {
                    ForEach(delays, id: \.1) { label, sec in
                        Button(action: { selectedSeconds = sec }) {
                            HStack(spacing: 10) {
                                Image(systemName: selectedSeconds == sec ? "largecircle.fill.circle" : "circle")
                                    .foregroundColor(selectedSeconds == sec ? .christmasGold : .white.opacity(0.6))
                                Text(label)
                                    .font(.system(size: 14))
                                    .foregroundColor(.white)
                                Spacer()
                            }
                            .padding(.vertical, 10)
                            .padding(.horizontal, 12)
                            .background(selectedSeconds == sec ? Color.christmasRed.opacity(0.3) : Color.clear)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }

                HStack {
                    Spacer()
                    Button("Hủy", action: onDismiss)
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.horizontal, 12)
                    Button(action: { onConfirm(selectedSeconds) }) {
                        Text("Bắt Đầu Hẹn Giờ")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Color.christmasRed)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                .padding(.top, 6)
            }
            .padding(20)
            .background(Color.christmasSurface)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.christmasGold, lineWidth: 1.5))
            .padding(.horizontal, 24)
        }
    }
}

private struct ChildProfileDialog: View {
    let currentProfile: ChildProfile
    let onDismiss: () -> Void
    let onSave: (ChildProfile) -> Void

    @State private var name: String
    @State private var wishlist: String
    @State private var behavior: String

    init(currentProfile: ChildProfile, onDismiss: @escaping () -> Void, onSave: @escaping (ChildProfile) -> Void) {
        self.currentProfile = currentProfile
        self.onDismiss = onDismiss
        self.onSave = onSave
        _name = State(initialValue: currentProfile.name)
        _wishlist = State(initialValue: currentProfile.wishlist)
        _behavior = State(initialValue: currentProfile.behaviorStatus)
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea().onTapGesture { onDismiss() }

            VStack(alignment: .leading, spacing: 12) {
                Text("🎁 Hồ Sơ Của Bé")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.christmasGold)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Tên của bé (Ví dụ: Bé Bo, Minh Anh)")
                        .font(.system(size: 11))
                        .foregroundColor(.christmasGold)
                    TextField("", text: $name)
                        .foregroundColor(.white)
                        .padding(10)
                        .background(Color.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Món quà bé ước (Đồ chơi, xe đua...)")
                        .font(.system(size: 11))
                        .foregroundColor(.christmasGold)
                    TextField("", text: $wishlist)
                        .foregroundColor(.white)
                        .padding(10)
                        .background(Color.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Lời dặn của Santa (Chăm ăn rau, ngủ sớm...)")
                        .font(.system(size: 11))
                        .foregroundColor(.christmasGold)
                    TextField("", text: $behavior)
                        .foregroundColor(.white)
                        .padding(10)
                        .background(Color.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                HStack {
                    Spacer()
                    Button("Đóng", action: onDismiss)
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.horizontal, 12)
                    Button(action: {
                        var updated = currentProfile
                        updated.name = name.trimmingCharacters(in: .whitespaces).isEmpty ? "Bé Yêu" : name
                        updated.wishlist = wishlist.trimmingCharacters(in: .whitespaces).isEmpty ? "Món quà bất ngờ" : wishlist
                        updated.behaviorStatus = behavior
                        onSave(updated)
                    }) {
                        Text("Lưu Thông Tin")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Color.christmasGreen)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                .padding(.top, 6)
            }
            .padding(20)
            .background(Color.christmasSurface)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.christmasRed, lineWidth: 1.5))
            .padding(.horizontal, 24)
        }
    }
}

private struct VipPurchaseDialog: View {
    let onDismiss: () -> Void
    let onPurchase: () -> Void

    private let benefits = [
        "✨ Cuộc gọi Video 4K không giới hạn",
        "✨ Santa gọi đúng tên riêng của từng bé",
        "✨ Xóa bỏ hoàn toàn mọi quảng cáo",
        "✨ Nhận giấy chứng nhận Bé Ngoan có chữ ký Santa"
    ]

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea().onTapGesture { onDismiss() }

            VStack(spacing: 12) {
                Text("🎅👑")
                    .font(.system(size: 36))

                Text("Gói VIP Santa Siêu Cấp")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.christmasGold)

                Text("Trải nghiệm Giáng Sinh hoàn hảo cho bé yêu")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.7))

                VStack(alignment: .leading, spacing: 8) {
                    ForEach(benefits, id: \.self) { benefit in
                        Text(benefit)
                            .font(.system(size: 13))
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 8)

                Button(action: onPurchase) {
                    Text("Mở Khóa Ngay • 49.000 đ")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.christmasWarmGold)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Button("Để sau", action: onDismiss)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.top, 4)
            }
            .padding(22)
            .background(Color(hex: 0x1E170A))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.christmasGold, lineWidth: 2))
            .padding(.horizontal, 24)
        }
    }
}

private struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
