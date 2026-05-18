import SwiftUI

enum AppTheme {
    static let ink = Color(red: 0.93, green: 0.91, blue: 0.86)
    static let muted = Color(red: 0.67, green: 0.65, blue: 0.58)
    static let background = Color(red: 0.05, green: 0.06, blue: 0.05)
    static let paper = Color(red: 0.11, green: 0.12, blue: 0.10)
    static let paperLight = Color(red: 0.15, green: 0.16, blue: 0.13)
    static let gold = Color(red: 0.83, green: 0.68, blue: 0.36)
    static let red = Color(red: 0.82, green: 0.38, blue: 0.33)
    static let green = Color(red: 0.36, green: 0.62, blue: 0.45)
}

struct ScreenBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .background(AppTheme.background.ignoresSafeArea())
            .foregroundStyle(AppTheme.ink)
    }
}

extension View {
    func appScreen() -> some View {
        modifier(ScreenBackground())
    }

    func pageTitleFont(size: CGFloat = 32) -> some View {
        font(.custom("Times New Roman", size: size).weight(.black))
    }

    func paperCard() -> some View {
        padding(16)
            .background(AppTheme.paper)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(AppTheme.ink.opacity(0.12), lineWidth: 1)
            )
    }
}

struct TopBar: View {
    let title: String
    let subtitle: String
    @State private var showingAccount = false

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .pageTitleFont()
                Text(subtitle)
                    .font(.callout)
                    .foregroundStyle(AppTheme.muted)
            }
            Spacer()
            Button {
                showingAccount = true
            } label: {
                Image(systemName: "person.crop.circle")
                    .font(.title3)
                    .foregroundStyle(AppTheme.ink)
                    .frame(width: 38, height: 38)
                    .background(AppTheme.paperLight)
                    .clipShape(Circle())
            }
            .accessibilityLabel("我的")
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .sheet(isPresented: $showingAccount) {
            AccountView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }
}
