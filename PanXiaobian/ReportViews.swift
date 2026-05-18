import SwiftData
import SwiftUI

@MainActor
final class ReportsViewModel: ObservableObject {
    @Published var reports: [DailyReportRow] = []
    @Published var isLoading = false
    @Published var isGenerating = false
    @Published var errorMessage: String?

    var featured: DailyReportRow? { reports.first }
    var history: [DailyReportRow] { Array(reports.dropFirst()) }

    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            reports = try await APIClient.shared.listReports()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func generate() async {
        isGenerating = true
        errorMessage = nil
        defer { isGenerating = false }

        do {
            let report = try await APIClient.shared.generateDailyReport()
            reports.removeAll { $0.reportDate == report.reportDate }
            reports.insert(report, at: 0)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct ReportsView: View {
    @StateObject private var viewModel = ReportsViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    TopBar(title: "盘小编", subtitle: "AI 市场小编")

                    if let errorMessage = viewModel.errorMessage {
                        ErrorBanner(message: errorMessage)
                            .padding(.horizontal, 20)
                    }

                    if viewModel.isLoading {
                        ProgressView("正在读取日报...")
                            .tint(AppTheme.gold)
                            .foregroundStyle(AppTheme.muted)
                            .frame(maxWidth: .infinity, minHeight: 180)
                    } else if let featured = viewModel.featured {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("最新日报")
                                .font(.headline)
                                .foregroundStyle(AppTheme.gold)
                            NavigationLink {
                                ReportDetailView(report: featured)
                            } label: {
                                ReportSummaryCard(report: featured, featured: true)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 20)
                    } else {
                        EmptyReportCard(isGenerating: viewModel.isGenerating) {
                            Task { await viewModel.generate() }
                        }
                        .padding(.horizontal, 20)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("往期")
                                .font(.title3.weight(.bold))
                            Spacer()
                            Button {
                                Task { await viewModel.generate() }
                            } label: {
                                Label(viewModel.isGenerating ? "整理中" : "生成", systemImage: "arrow.clockwise")
                                    .font(.caption.weight(.semibold))
                            }
                            .disabled(viewModel.isGenerating)
                            .foregroundStyle(AppTheme.gold)
                        }

                        if viewModel.history.isEmpty {
                            Text("还没有更多历史日报。")
                                .foregroundStyle(AppTheme.muted)
                                .paperCard()
                        } else {
                            ForEach(viewModel.history) { report in
                                NavigationLink {
                                    ReportDetailView(report: report)
                                } label: {
                                    ReportSummaryCard(report: report, featured: false)
                                }
                                .buttonStyle(.plain)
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

struct ReportSummaryCard: View {
    let report: DailyReportRow
    let featured: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Text(report.reportJson.marketWeather.emoji)
                    .font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text(report.reportDate)
                        .font(.caption)
                        .foregroundStyle(AppTheme.muted)
                    Text(report.reportJson.marketWeather.label)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.gold)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.muted)
            }

            Text(report.reportJson.editorBrief)
                .font(featured ? .title3.weight(.bold) : .headline)
                .multilineTextAlignment(.leading)

            VStack(alignment: .leading, spacing: 8) {
                ForEach(summaryPoints, id: \.self) { point in
                    HStack(alignment: .top, spacing: 8) {
                        Circle()
                            .fill(AppTheme.gold)
                            .frame(width: 5, height: 5)
                            .padding(.top, 7)
                        Text(point)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.muted)
                            .lineLimit(featured ? 3 : 2)
                    }
                }
            }
        }
        .paperCard()
    }

    private var summaryPoints: [String] {
        var points = [report.reportJson.whatHappened]
        if let first = report.reportJson.watchlistUpdates.first {
            points.append("\(first.name)：\(first.plainExplanation)")
        }
        if let risk = report.reportJson.riskNotes.first {
            points.append(risk)
        }
        return Array(points.prefix(featured ? 3 : 2))
    }
}

struct ReportDetailView: View {
    let report: DailyReportRow

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(report.reportDate)
                        .font(.caption)
                        .foregroundStyle(AppTheme.muted)
                    Text(report.reportJson.editorBrief)
                        .pageTitleFont(size: 28)
                    Text("当前版本优先验证产品体验，内容可能来自演示数据和公开信息整理。")
                        .font(.caption)
                        .foregroundStyle(AppTheme.muted)
                }
                .paperCard()

                DetailSection(title: "今天发生了什么", body: report.reportJson.whatHappened)
                DetailSection(title: report.reportJson.dailyStory.title, body: report.reportJson.dailyStory.body)

                VStack(alignment: .leading, spacing: 12) {
                    Text("我的自选股重点")
                        .font(.headline)
                    ForEach(report.reportJson.watchlistUpdates) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(item.name) \(item.code)")
                                .font(.subheadline.weight(.semibold))
                            Text(item.plainExplanation)
                                .foregroundStyle(AppTheme.muted)
                            Text(item.riskNote)
                                .font(.caption)
                                .foregroundStyle(AppTheme.muted)
                        }
                    }
                }
                .paperCard()

                DetailSection(title: "风险短笺", body: report.reportJson.riskNotes.joined(separator: "\n"))
                DetailSection(title: "收盘以后", body: report.reportJson.closingLetter)
            }
            .padding(20)
        }
        .appScreen()
        .navigationTitle("完整日报")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DetailSection: View {
    let title: String
    let bodyText: String

    init(title: String, body: String) {
        self.title = title
        self.bodyText = body
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            Text(bodyText)
                .foregroundStyle(AppTheme.muted)
                .lineSpacing(4)
        }
        .paperCard()
    }
}

struct EmptyReportCard: View {
    let isGenerating: Bool
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("还没有日报")
                .font(.title3.weight(.bold))
            Text("启动本地 Next.js 服务后，可以先生成一份今日演示日报。")
                .foregroundStyle(AppTheme.muted)
            Button(action: action) {
                Label(isGenerating ? "整理中..." : "生成今日演示日报", systemImage: "arrow.clockwise")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(AppTheme.gold)
                    .foregroundStyle(Color.black)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .disabled(isGenerating)
        }
        .paperCard()
    }
}

struct ErrorBanner: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.caption)
            .foregroundStyle(AppTheme.red)
            .frame(maxWidth: .infinity, alignment: .leading)
            .paperCard()
    }
}
