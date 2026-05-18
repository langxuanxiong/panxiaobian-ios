import SwiftData
import SwiftUI

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messages: [ChatBubble] = [
        ChatBubble(role: "assistant", content: "我是盘小编。你可以问我日报、自选股、公告和市场情绪，我不会替你做买卖决定。")
    ]
    @Published var input = ""
    @Published var isSending = false
    @Published var errorMessage: String?

    func send() async {
        let question = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty, !isSending else { return }

        messages.append(ChatBubble(role: "user", content: question))
        input = ""
        isSending = true
        errorMessage = nil
        defer { isSending = false }

        do {
            let answer = try await APIClient.shared.askEditor(question: question)
            messages.append(ChatBubble(role: "assistant", content: answer))
        } catch {
            errorMessage = error.localizedDescription
            messages.append(ChatBubble(role: "assistant", content: "小编刚刚没有连上本地服务。确认 Next.js 在 localhost:3000 运行后，我们再问一次。"))
        }
    }
}

struct ChatBubble: Identifiable, Equatable {
    let id = UUID()
    let role: String
    let content: String
}

struct ChatView: View {
    @StateObject private var viewModel = ChatViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TopBar(title: "小编", subtitle: "追问日报、公告和自选股变化")

                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }
                            if viewModel.isSending {
                                HStack {
                                    ProgressView()
                                        .tint(AppTheme.gold)
                                    Text("小编正在整理信息...")
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.muted)
                                    Spacer()
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                        .padding(.vertical, 16)
                    }
                    .onChange(of: viewModel.messages.count) {
                        if let last = viewModel.messages.last {
                            withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                        }
                    }
                }

                VStack(spacing: 8) {
                    HStack(spacing: 10) {
                        TextField("追问日报、公告或自选股", text: $viewModel.input, axis: .vertical)
                            .lineLimit(1...3)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(AppTheme.paper)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                        Button {
                            Task { await viewModel.send() }
                        } label: {
                            Image(systemName: "arrow.up")
                                .font(.headline.weight(.bold))
                                .frame(width: 40, height: 40)
                                .background(AppTheme.gold)
                                .foregroundStyle(Color.black)
                                .clipShape(Circle())
                        }
                        .disabled(viewModel.input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isSending)
                    }

                    Text("盘小编只整理信息、解释风险和陪你复盘，不提供荐股、预测或买卖建议。")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.muted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(16)
                .background(AppTheme.background)
            }
            .appScreen()
            .navigationBarHidden(true)
        }
    }
}

struct MessageBubble: View {
    let message: ChatBubble

    private var isUser: Bool { message.role == "user" }

    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 48) }

            VStack(alignment: .leading, spacing: 6) {
                Text(isUser ? "你" : "小编")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(isUser ? Color.black.opacity(0.7) : AppTheme.gold)
                Text(message.content)
                    .font(.subheadline)
                    .lineSpacing(3)
            }
            .padding(12)
            .background(isUser ? AppTheme.gold : AppTheme.paper)
            .foregroundStyle(isUser ? Color.black : AppTheme.ink)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            if !isUser { Spacer(minLength: 48) }
        }
        .padding(.horizontal, 20)
    }
}
