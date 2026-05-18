import SwiftUI

struct AccountView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .font(.headline)
                                .foregroundStyle(AppTheme.red)
                                .frame(width: 40, height: 40)
                                .background(AppTheme.paperLight)
                                .clipShape(Circle())
                        }
                        .accessibilityLabel("退出本地体验")

                        Spacer()
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("我的")
                            .pageTitleFont(size: 36)
                        Text("盘小编的本地设置和安全边界")
                            .foregroundStyle(AppTheme.muted)
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 14) {
                            Image(systemName: "person.crop.circle")
                                .font(.title)
                                .foregroundStyle(AppTheme.gold)
                                .frame(width: 54, height: 54)
                                .background(AppTheme.paperLight)
                                .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 4) {
                                Text("本地体验账号")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(AppTheme.gold)
                                Text("单用户演示模式")
                                    .font(.title3.weight(.bold))
                                Text("现在先验证产品体验，登录、多端同步和推送会放到后续阶段。")
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.muted)
                            }
                        }
                    }
                    .paperCard()

                    VStack(spacing: 12) {
                        AccountRow(
                            tag: "数据",
                            title: "本地轻量数据",
                            message: "自选、日报缓存、聊天草稿和收盘记录优先服务当前设备体验，暂不做云端同步。",
                            systemImage: "tray.full"
                        )

                        AccountRow(
                            tag: "日报 / 自选",
                            title: "围绕关注池整理信息",
                            message: "日报详情、历史目录和小编追问会围绕你的自选股展开。",
                            systemImage: "book.pages"
                        )

                        AccountRow(
                            tag: "安全",
                            title: "不荐股，不预测，不给买卖建议",
                            message: "盘小编只做市场信息整理、新闻解释、风险提醒和情绪陪伴。",
                            systemImage: "shield.checkered"
                        )
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("后续会放在这里")
                            .font(.headline)
                        Text("登录、多设备同步、收盘推送、长期记忆、数据导出和通知设置。")
                            .foregroundStyle(AppTheme.muted)
                        Text("当前未接入真实登录，左上角退出只会关闭此页面，不会清空本地演示数据。")
                            .font(.caption)
                            .foregroundStyle(AppTheme.muted)
                    }
                    .paperCard()
                }
                .padding(20)
            }
            .appScreen()
            .navigationBarHidden(true)
        }
    }
}

struct AccountRow: View {
    let tag: String
    let title: String
    let message: String
    let systemImage: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(tag)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.gold)
                Text(title)
                    .font(.headline)
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.muted)
                    .lineSpacing(3)
            }

            Spacer()

            Image(systemName: systemImage)
                .font(.headline)
                .foregroundStyle(AppTheme.gold)
        }
        .paperCard()
    }
}

#Preview {
    AccountView()
}
