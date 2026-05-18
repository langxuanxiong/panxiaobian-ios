import SwiftData
import SwiftUI

struct AfterCloseView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \AfterCloseRecord.updatedAt, order: .reverse) private var records: [AfterCloseRecord]

    @State private var selectedMood = "平静"
    @State private var reflection = ""
    @State private var reminder = "明天先看事实，不急着判断"
    @State private var savedMessage: String?

    private let moods = ["平静", "焦虑", "疲惫", "开心", "困惑"]
    private let reminders = ["明天先看事实，不急着判断", "少看盘半小时", "只复盘自选股相关信息", "把噪音留在今天"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    TopBar(title: "收盘以后", subtitle: "把市场留在今天，把自己带回生活")

                    VStack(alignment: .leading, spacing: 14) {
                        Text("今天的情绪")
                            .font(.headline)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 8)], spacing: 8) {
                            ForEach(moods, id: \.self) { mood in
                                Button {
                                    selectedMood = mood
                                } label: {
                                    Text(mood)
                                        .font(.subheadline.weight(.semibold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(selectedMood == mood ? AppTheme.gold : AppTheme.paperLight)
                                        .foregroundStyle(selectedMood == mood ? Color.black : AppTheme.ink)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                            }
                        }

                        TextField("今天复盘时，最值得记住的一件事实是什么？", text: $reflection, axis: .vertical)
                            .lineLimit(4...8)
                            .padding(12)
                            .background(AppTheme.paperLight)
                            .clipShape(RoundedRectangle(cornerRadius: 8))

                        Picker("明日提醒", selection: $reminder) {
                            ForEach(reminders, id: \.self) { option in
                                Text(option).tag(option)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(AppTheme.gold)

                        HStack {
                            Button("保存今日记录") {
                                saveToday()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(AppTheme.gold)

                            Button("重置") {
                                resetToday()
                            }
                            .buttonStyle(.bordered)
                            .tint(AppTheme.muted)
                        }

                        if let savedMessage {
                            Text(savedMessage)
                                .font(.caption)
                                .foregroundStyle(AppTheme.green)
                        }
                    }
                    .paperCard()
                    .padding(.horizontal, 20)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("历史记录")
                            .font(.title3.weight(.bold))

                        if records.isEmpty {
                            Text("还没有历史记录。保存一次收盘以后，就会留在这里。")
                                .foregroundStyle(AppTheme.muted)
                                .paperCard()
                        } else {
                            ForEach(records) { record in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(record.dayKey)
                                            .font(.caption)
                                            .foregroundStyle(AppTheme.muted)
                                        Spacer()
                                        Text(record.mood)
                                            .font(.caption.weight(.bold))
                                            .foregroundStyle(AppTheme.gold)
                                    }
                                    Text(record.reflection.isEmpty ? "今天没有写复盘。" : record.reflection)
                                        .lineLimit(2)
                                    Text(record.reminder)
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.muted)
                                }
                                .paperCard()
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)
                }
            }
            .appScreen()
            .navigationBarHidden(true)
            .onAppear(perform: restoreToday)
        }
    }

    private var todayKey: String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.timeZone = TimeZone(identifier: "Asia/Shanghai")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: .now)
    }

    private func restoreToday() {
        guard let record = records.first(where: { $0.dayKey == todayKey }) else { return }
        selectedMood = record.mood
        reflection = record.reflection
        reminder = record.reminder
    }

    private func saveToday() {
        if let existing = records.first(where: { $0.dayKey == todayKey }) {
            existing.mood = selectedMood
            existing.reflection = reflection
            existing.reminder = reminder
            existing.updatedAt = .now
        } else {
            modelContext.insert(AfterCloseRecord(dayKey: todayKey, mood: selectedMood, reflection: reflection, reminder: reminder))
        }
        try? modelContext.save()
        savedMessage = "已保存"
    }

    private func resetToday() {
        records.filter { $0.dayKey == todayKey }.forEach(modelContext.delete)
        try? modelContext.save()
        selectedMood = "平静"
        reflection = ""
        reminder = reminders[0]
        savedMessage = "今日记录已重置"
    }
}
