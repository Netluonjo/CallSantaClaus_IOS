import SwiftUI

struct ChatView: View {
    let childName: String
    let wishlist: String
    let onBack: () -> Void
    let onStartVideoCall: () -> Void

    @State private var messages: [ChatMessage] = []
    @State private var inputText: String = ""
    @State private var isSantaTyping: Bool = false
    @State private var showClearAlert: Bool = false

    private let quickQuestions = [
        "Cháu muốn xin quà Noel! 🎁",
        "Bắc Cực có lạnh lắm không ạ? ❄️",
        "Tuần lộc Rudolph đang làm gì? 🦌",
        "Cháu có nằm trong danh sách Bé Ngoan không? ⭐",
        "Làm sao để gặp Santa đêm Noel? 🎄"
    ]

    var body: some View {
        ZStack {
            Color.christmasDarkBg.ignoresSafeArea()
            SnowfallEffect(flakeCount: 20).ignoresSafeArea()

            VStack(spacing: 0) {
                // Top App Bar
                HStack(spacing: 12) {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                    }

                    Image("santa_avatar")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 42, height: 42)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.christmasGold, lineWidth: 1.5))

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Ông Già Noel 🎅")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(.white)
                        Text(isSantaTyping ? "Đang soạn tin nhắn..." : "Trực tuyến tại Bắc Cực 🟢")
                            .font(.system(size: 12))
                            .foregroundColor(isSantaTyping ? .christmasGold : .white.opacity(0.7))
                    }

                    Spacer()

                    Button(action: { showClearAlert = true }) {
                        Image(systemName: "trash.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.white.opacity(0.75))
                    }
                    .padding(.trailing, 8)

                    Button(action: onStartVideoCall) {
                        Image(systemName: "video.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.christmasGold)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.christmasDarkRed)

                // Messages List
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(messages) { msg in
                                ChatBubble(message: msg)
                                    .id(msg.id)
                            }

                            if isSantaTyping {
                                HStack {
                                    TypingIndicator()
                                    Spacer()
                                }
                                .id("typing_indicator")
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                    }
                    .onChange(of: messages.count) { _ in
                        scrollToBottom(proxy: proxy)
                    }
                    .onChange(of: isSantaTyping) { _ in
                        scrollToBottom(proxy: proxy)
                    }
                    .onAppear {
                        loadInitialMessages()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            scrollToBottom(proxy: proxy)
                        }
                    }
                }

                // Quick Prompt Chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(quickQuestions, id: \.self) { question in
                            Button(action: { sendUserMessage(question) }) {
                                Text(question)
                                    .font(.system(size: 12))
                                    .foregroundColor(.christmasCream)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(Color.christmasCardBg)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.christmasGreen, lineWidth: 1)
                                    )
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                }

                // Bottom Input Field
                HStack(spacing: 8) {
                    TextField("", text: $inputText, prompt: Text("Nhắn tin gửi Santa...").foregroundColor(.white.opacity(0.5)))
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color(hex: 0x1E382B))
                        .clipShape(RoundedRectangle(cornerRadius: 24))

                    Button(action: { sendUserMessage(inputText) }) {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.white)
                            .frame(width: 46, height: 46)
                            .background(Color.christmasRed)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.christmasSurface)
            }
        }
        .navigationBarHidden(true)
        .alert("Làm mới cuộc trò chuyện? 🎅", isPresented: $showClearAlert) {
            Button("Hủy", role: .cancel) {}
            Button("Xóa & Bắt đầu lại", role: .destructive) {
                resetMessages()
            }
        } message: {
            Text("Lịch sử tin nhắn sẽ được xóa và Santa sẽ bắt đầu cuộc trò chuyện mới cùng cháu.")
        }
    }

    private func loadInitialMessages() {
        let saved = PreferencesHelper.shared.getChatMessages()
        if !saved.isEmpty {
            messages = saved
        } else {
            resetMessages()
        }
    }

    private func resetMessages() {
        PreferencesHelper.shared.clearChatHistory()
        let defaults = [
            ChatMessage(
                sender: "Santa",
                text: "Ho Ho Ho! 🎅 Chào cháu \(childName) yêu quý! Ta đang kiểm tra lại danh sách quà tại Bắc Cực đây!",
                isFromSanta: true
            ),
            ChatMessage(
                sender: "Santa",
                text: "Năm nay cháu đã làm được nhiều việc tốt chưa nào? Cháu muốn xin món quà gì trong đêm Noel?",
                isFromSanta: true
            )
        ]
        messages = defaults
        PreferencesHelper.shared.saveChatMessages(defaults)
    }

    private func sendUserMessage(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let userMsg = ChatMessage(sender: childName, text: trimmed, isFromSanta: false)
        messages.append(userMsg)
        PreferencesHelper.shared.saveChatMessages(messages)
        inputText = ""

        isSantaTyping = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            isSantaTyping = false
            let reply = SantaDialogueManager.shared.getSantaReply(
                input: trimmed,
                childName: childName,
                wishlist: wishlist
            )
            let santaMsg = ChatMessage(sender: "Santa", text: reply, isFromSanta: true)
            messages.append(santaMsg)
            PreferencesHelper.shared.saveChatMessages(messages)
        }
    }

    private func scrollToBottom(proxy: ScrollViewProxy) {
        if isSantaTyping {
            withAnimation {
                proxy.scrollTo("typing_indicator", anchor: .bottom)
            }
        } else if let last = messages.last {
            withAnimation {
                proxy.scrollTo(last.id, anchor: .bottom)
            }
        }
    }
}

private struct ChatBubble: View {
    let message: ChatMessage

    private var formattedTime: String {
        let date = Date(timeIntervalSince1970: message.timestamp / 1000.0)
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            if !message.isFromSanta {
                Spacer(minLength: 40)
            } else {
                Image("santa_avatar")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())
                    .padding(.top, 4)
            }

            VStack(alignment: message.isFromSanta ? .leading : .trailing, spacing: 2) {
                Text(message.text)
                    .font(.system(size: 14))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(message.isFromSanta ? Color(hex: 0x7A1515) : Color(hex: 0x1B5E20))
                    .clipShape(
                        UnevenRoundedRectangle(
                            topLeadingRadius: 16,
                            bottomLeadingRadius: message.isFromSanta ? 2 : 16,
                            bottomTrailingRadius: message.isFromSanta ? 16 : 2,
                            topTrailingRadius: 16
                        )
                    )

                Text(formattedTime)
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.5))
            }
            .frame(maxWidth: 280, alignment: message.isFromSanta ? .leading : .trailing)

            if message.isFromSanta {
                Spacer(minLength: 40)
            }
        }
    }
}

private struct TypingIndicator: View {
    var body: some View {
        Text("🎅 Santa đang gõ tin nhắn...")
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(.christmasGold)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(hex: 0x7A1515).opacity(0.6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
