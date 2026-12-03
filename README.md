# 🎅 Mô Phỏng Trò chuyện Với Santa (iOS - SwiftUI)

Phiên bản iOS (Xcode / SwiftUI) mô phỏng cuộc gọi video FaceTime, cuộc gọi thoại và nhắn tin với Ông Già Noel (Santa Claus), chuyển đổi 1:1 từ bản Android.

## 🚀 Cách mở và chạy trên Xcode
1. Clone repository về máy Mac:
   ```bash
   git clone https://github.com/Netluonjo/CallSantaClaus_IOS.git
   ```
2. Mở file `CallSantaClaus.xcodeproj` bằng **Xcode**.
3. Chọn target **CallSantaClaus** → **Signing & Capabilities** → chọn **Team** (nếu chạy trên iPhone thật).
4. Nhấn **Run (`Cmd + R`)** để chạy trên Simulator hoặc iPhone.

## ⚙️ GitHub Actions
Workflow `.github/workflows/ios-build.yml` tự động build trên `macos-latest` mỗi khi push lên nhánh `main` và xuất artifact `CallSantaClaus-iOS-Simulator.zip`.
