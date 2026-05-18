import SwiftData
import SwiftUI

@MainActor
final class WatchlistViewModel: ObservableObject {
    @Published var items: [WatchlistItem] = []
    @Published var searchResults: [StockCatalogItem] = []
    @Published var input = ""
    @Published var isLoading = false
    @Published var errorMessage: String?

    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            items = try await APIClient.shared.listWatchlist()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func search() async {
        guard !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            searchResults = []
            return
        }

        do {
            searchResults = try await APIClient.shared.searchStocks(query: input)
        } catch {
            searchResults = []
        }
    }

    func add(_ text: String? = nil) async {
        let value = (text ?? input).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }

        do {
            _ = try await APIClient.shared.addWatchlist(input: value)
            input = ""
            searchResults = []
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func delete(_ item: WatchlistItem) async {
        do {
            try await APIClient.shared.deleteWatchlist(id: item.id)
            items.removeAll { $0.id == item.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct WatchlistView: View {
    @StateObject private var viewModel = WatchlistViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    TopBar(title: "自选", subtitle: "维护你想让小编重点关注的股票池")

                    if let errorMessage = viewModel.errorMessage {
                        ErrorBanner(message: errorMessage)
                            .padding(.horizontal, 20)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("证券索引")
                            .font(.headline)
                        HStack(spacing: 10) {
                            TextField("输入代码或名称", text: $viewModel.input)
                                .textInputAutocapitalization(.characters)
                                .padding(12)
                                .background(AppTheme.paperLight)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .onChange(of: viewModel.input) {
                                    Task { await viewModel.search() }
                                }

                            Button {
                                Task { await viewModel.add() }
                            } label: {
                                Image(systemName: "plus")
                                    .font(.headline.weight(.bold))
                                    .frame(width: 42, height: 42)
                                    .background(AppTheme.gold)
                                    .foregroundStyle(Color.black)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }

                        ForEach(viewModel.searchResults) { stock in
                            Button {
                                Task { await viewModel.add(stock.code) }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(stock.name)
                                            .font(.subheadline.weight(.semibold))
                                        Text("\(stock.code) · \(stock.sector)")
                                            .font(.caption)
                                            .foregroundStyle(AppTheme.muted)
                                    }
                                    Spacer()
                                    Image(systemName: "plus.circle")
                                        .foregroundStyle(AppTheme.gold)
                                }
                                .padding(10)
                                .background(AppTheme.paperLight)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .paperCard()
                    .padding(.horizontal, 20)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("自选池")
                            .font(.title3.weight(.bold))

                        if viewModel.isLoading {
                            ProgressView("正在读取自选股...")
                                .tint(AppTheme.gold)
                        } else if viewModel.items.isEmpty {
                            Text("还没有自选股。先添加几只你关注的股票。")
                                .foregroundStyle(AppTheme.muted)
                                .paperCard()
                        } else {
                            ForEach(viewModel.items) { item in
                                WatchlistItemCard(item: item) {
                                    Task { await viewModel.delete(item) }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)
                }
            }
            .appScreen()
            .navigationBarHidden(true)
        }
        .task { await viewModel.load() }
    }
}

struct WatchlistItemCard: View {
    let item: WatchlistItem
    let delete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(item.name)
                        .font(.headline)
                    Text(item.code)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.gold)
                }
                Text("\(item.market) · \(item.sector)")
                    .font(.caption)
                    .foregroundStyle(AppTheme.muted)
                Text("小编关注：近期重点关注板块情绪、公告变化和资金偏好的切换。")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.muted)
            }
            Spacer()
            Button(role: .destructive, action: delete) {
                Image(systemName: "trash")
            }
            .tint(AppTheme.red)
        }
        .paperCard()
    }
}
