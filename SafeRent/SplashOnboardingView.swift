import SwiftUI

// MARK: - Splash
struct SplashView: View {
    @EnvironmentObject var appState: AppState
    @State private var scale: CGFloat = 0.7
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "0D2137"), Color(hex: "1A5276"), Color(hex: "1ABC9C")],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                ZStack {
                    RoundedRectangle(cornerRadius: 32)
                        .fill(.white.opacity(0.15))
                        .frame(width: 120, height: 120)
                    RoundedRectangle(cornerRadius: 28)
                        .fill(.white).frame(width: 108, height: 108)
                    ZStack(alignment: .bottomTrailing) {
                        Image(systemName: "shield.fill")
                            .font(.system(size: 56))
                            .foregroundColor(Color(hex: "1A5276"))
                        ZStack {
                            Circle().fill(Color(hex: "1ABC9C")).frame(width: 36, height: 36)
                            Image(systemName: "house.fill").font(.system(size: 18)).foregroundColor(.white)
                        }.offset(x: 12, y: 12)
                    }
                }
                .scaleEffect(scale)

                VStack(spacing: 8) {
                    Text("SafeRent")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.white)
                    Text("Безопасная аренда жилья")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.8))
                }
                .opacity(opacity)

                HStack(spacing: 10) {
                    ForEach(0..<3) { i in
                        Circle()
                            .fill(.white.opacity(0.5))
                            .frame(width: 8, height: 8)
                            .scaleEffect(opacity > 0 ? 1 : 0.1)
                            .animation(.easeOut(duration: 0.4).delay(Double(i) * 0.15 + 0.6), value: opacity)
                    }
                }.padding(.top, 20)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) { scale = 1.0 }
            withAnimation(.easeIn(duration: 0.5).delay(0.3)) { opacity = 1 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                withAnimation(.easeInOut(duration: 0.4)) {
                    appState.appPhase = appState.hasSeenOnboarding ? .roleSelect : .onboarding
                }
            }
        }
    }
}

// MARK: - Onboarding
struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var page = 0

    struct OnbPage {
        let icon: String; let iconColor: Color; let bgColor: Color
        let title: String; let desc: String
    }

    let pages: [OnbPage] = [
        OnbPage(icon: "shield.checkered", iconColor: Color(hex: "1A5276"), bgColor: Color(hex: "EAF0F6"),
                title: "Безопасная аренда",
                desc: "Все арендодатели проходят проверку через eGov. Мошенничество исключено"),
        OnbPage(icon: "lock.shield.fill", iconColor: Color(hex: "1ABC9C"), bgColor: Color(hex: "E8F8F5"),
                title: "Депозит под защитой",
                desc: "Ваши деньги хранятся на эскроу-счёте SafeRent. Возврат гарантирован законом"),
        OnbPage(icon: "doc.text.fill", iconColor: Color(hex: "3498DB"), bgColor: Color(hex: "EBF5FB"),
                title: "Цифровой договор",
                desc: "Подпишите договор онлайн с электронной подписью. Юридическая сила — как у бумажного"),
        OnbPage(icon: "sparkles", iconColor: Color(hex: "9B59B6"), bgColor: Color(hex: "F5EEF8"),
                title: "AI-фиксация жилья",
                desc: "Состояние квартиры фиксируется при заезде и выезде. Споры о повреждениях решаются объективно"),
    ]

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button("Пропустить") { done() }
                        .foregroundColor(.secondary).padding(.trailing, 20).padding(.top, 16)
                }

                Spacer()

                TabView(selection: $page) {
                    ForEach(0..<pages.count, id: \.self) { i in
                        VStack(spacing: 32) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 32)
                                    .fill(pages[i].bgColor).frame(width: 140, height: 140)
                                Image(systemName: pages[i].icon)
                                    .font(.system(size: 64, weight: .light))
                                    .foregroundColor(pages[i].iconColor)
                            }
                            VStack(spacing: 14) {
                                Text(pages[i].title)
                                    .font(.system(size: 28, weight: .bold))
                                Text(pages[i].desc)
                                    .font(.system(size: 17))
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 32)
                            }
                        }.tag(i)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 420)
                .animation(.easeInOut, value: page)

                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { i in
                        Capsule()
                            .fill(i == page ? Color(hex: "1A5276") : Color.gray.opacity(0.25))
                            .frame(width: i == page ? 32 : 8, height: 8)
                            .animation(.spring(response: 0.4), value: page)
                    }
                }.padding(.vertical, 32)

                Spacer()

                Button(action: { if page < pages.count - 1 { withAnimation { page += 1 } } else { done() } }) {
                    HStack(spacing: 10) {
                        Text(page < pages.count - 1 ? "Далее" : "Начать")
                            .font(.system(size: 18, weight: .semibold))
                        Image(systemName: page < pages.count - 1 ? "chevron.right" : "checkmark")
                    }
                    .foregroundColor(.white).frame(maxWidth: .infinity).frame(height: 58)
                    .background(Color(hex: "1A5276")).cornerRadius(18)
                }
                .padding(.horizontal, 24).padding(.bottom, 50)
            }
        }
    }

    private func done() {
        appState.hasSeenOnboarding = true
        withAnimation { appState.appPhase = .roleSelect }
    }
}

// MARK: - Role Selection
struct RoleSelectView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedRole: UserRole? = nil
    @State private var appeared = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "0A1929"), Color(hex: "1A3A5C"), Color(hex: "0E6655")],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(.white.opacity(0.12)).frame(width: 88, height: 88)
                        Image(systemName: "shield.fill")
                            .font(.system(size: 44)).foregroundColor(.white)
                    }
                    Text("SafeRent").font(.system(size: 36, weight: .bold)).foregroundColor(.white)
                    Text("Выберите свою роль").font(.system(size: 18)).foregroundColor(.white.opacity(0.75))
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : -24)

                Spacer()

                VStack(spacing: 16) {
                    RoleCard(role: .renter, icon: "person.fill", title: "Я арендатор",
                             subtitle: "Ищу квартиру для аренды",
                             features: ["Поиск жилья", "Эскроу-депозит", "Электронный договор", "Оплата ЖКХ"],
                             gradient: [Color(hex: "1A4A7A"), Color(hex: "2E86C1")],
                             isSelected: selectedRole == .renter) { selectedRole = .renter }

                    RoleCard(role: .landlord, icon: "building.2.fill", title: "Я арендодатель",
                             subtitle: "Сдаю квартиру в аренду",
                             features: ["Управление объектами", "Проверка жильцов", "Аналитика доходов", "Договоры"],
                             gradient: [Color(hex: "0B5940"), Color(hex: "1ABC9C")],
                             isSelected: selectedRole == .landlord) { selectedRole = .landlord }
                }
                .padding(.horizontal, 20)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 48)

                Spacer()

                Button {
                    if let role = selectedRole {
                        appState.selectedRole = role
                        withAnimation { appState.appPhase = .auth }
                    }
                } label: {
                    Text("Продолжить")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(selectedRole != nil ? Color(hex: "1A5276") : .white.opacity(0.5))
                        .frame(maxWidth: .infinity).frame(height: 58)
                        .background(selectedRole != nil ? .white : Color.white.opacity(0.15))
                        .cornerRadius(18)
                }
                .disabled(selectedRole == nil)
                .padding(.horizontal, 20).padding(.bottom, 52)
                .opacity(appeared ? 1 : 0)
            }
        }
        .onAppear { withAnimation(.easeOut(duration: 0.6)) { appeared = true } }
    }
}

struct RoleCard: View {
    let role: UserRole; let icon: String; let title: String; let subtitle: String
    let features: [String]; let gradient: [Color]; let isSelected: Bool; let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 14) {
                    ZStack {
                        Circle().fill(.white.opacity(0.2)).frame(width: 54, height: 54)
                        Image(systemName: icon).font(.system(size: 26)).foregroundColor(.white)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title).font(.system(size: 21, weight: .bold)).foregroundColor(.white)
                        Text(subtitle).font(.system(size: 14)).foregroundColor(.white.opacity(0.8))
                    }
                    Spacer()
                    ZStack {
                        Circle().fill(.white.opacity(isSelected ? 1 : 0.2)).frame(width: 28, height: 28)
                        if isSelected {
                            Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundColor(gradient[0])
                        }
                    }
                }
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(features, id: \.self) { f in
                        HStack(spacing: 7) {
                            Circle().fill(.white.opacity(0.8)).frame(width: 5, height: 5)
                            Text(f).font(.system(size: 13)).foregroundColor(.white.opacity(0.9))
                            Spacer()
                        }
                    }
                }
            }
            .padding(20)
            .background(LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing))
            .cornerRadius(22)
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(isSelected ? 0.9 : 0), lineWidth: 2.5))
            .shadow(color: gradient[0].opacity(isSelected ? 0.5 : 0.2), radius: isSelected ? 18 : 8, y: 6)
            .scaleEffect(isSelected ? 1.02 : 1.0)
            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
