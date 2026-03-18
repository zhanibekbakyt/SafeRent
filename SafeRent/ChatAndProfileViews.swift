import SwiftUI

// MARK: - Chat List View
struct ChatListView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationStack {
            Group {
                if appState.chatThreads.isEmpty {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "bubble.left.and.bubble.right").font(.system(size: 48)).foregroundColor(.secondary)
                        Text("Нет активных чатов").font(.system(size: 18, weight: .semibold))
                        Text("Начните общение с арендодателем через объявление").font(.system(size: 14)).foregroundColor(.secondary).multilineTextAlignment(.center).padding(.horizontal, 32)
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(appState.chatThreads) { thread in
                            NavigationLink(destination: ChatDetailView(thread: thread)) {
                                ThreadRow(thread: thread)
                            }
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Сообщения")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct ThreadRow: View {
    let thread: ChatThread
    var lastMessage: ChatMessage? { thread.messages.last }
    var unreadCount: Int { thread.messages.filter { !$0.isRead && $0.senderId != "system" }.count }

    var body: some View {
        HStack(spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                Circle().fill(Color(hex: thread.otherPersonColor).opacity(0.2)).frame(width: 52, height: 52)
                Text(String(thread.otherPersonName.prefix(1))).font(.system(size: 22, weight: .bold)).foregroundColor(Color(hex: thread.otherPersonColor))
                if unreadCount > 0 {
                    Circle().fill(.red).frame(width: 18, height: 18)
                        .overlay(Text("\(unreadCount)").font(.system(size: 10, weight: .bold)).foregroundColor(.white))
                        .offset(x: 4, y: 4)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(thread.otherPersonName).font(.system(size: 15, weight: .semibold))
                    Spacer()
                    Text(formatDate(thread.lastActivity, format: "HH:mm")).font(.system(size: 12)).foregroundColor(.secondary)
                }
                Text(thread.apartmentTitle).font(.system(size: 12)).foregroundColor(Color(hex: "1A5276"))
                if let last = lastMessage {
                    Text(last.messageType == .system ? "Чат открыт" : last.text)
                        .font(.system(size: 13)).foregroundColor(.secondary).lineLimit(1)
                        .fontWeight(unreadCount > 0 ? .medium : .regular)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Chat Detail View
struct ChatDetailView: View {
    @EnvironmentObject var appState: AppState
    let thread: ChatThread

    @State private var messageText = ""
    @State private var scrollToBottom = false

    var currentThread: ChatThread {
        appState.chatThreads.first(where: { $0.id == thread.id }) ?? thread
    }

    var body: some View {
        VStack(spacing: 0) {
            // Chat header
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(Color(hex: thread.otherPersonColor).opacity(0.2)).frame(width: 40, height: 40)
                    Text(String(thread.otherPersonName.prefix(1))).font(.system(size: 18, weight: .bold)).foregroundColor(Color(hex: thread.otherPersonColor))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(thread.otherPersonName).font(.system(size: 15, weight: .semibold))
                    Text(thread.apartmentTitle).font(.system(size: 12)).foregroundColor(.secondary)
                }
                Spacer()
                Button { } label: {
                    Image(systemName: "phone.fill").foregroundColor(Color(hex: "1A5276"))
                        .frame(width: 36, height: 36).background(Color(hex: "EAF0F6")).cornerRadius(10)
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 10)
            .background(Color(.systemBackground))
            Divider()

            // Protection banner
            HStack(spacing: 8) {
                Image(systemName: "shield.fill").font(.system(size: 12)).foregroundColor(Color(hex: "1ABC9C"))
                Text("Переписка защищена SafeRent. Не передавайте деньги за пределами платформы.")
                    .font(.system(size: 11)).foregroundColor(.secondary)
            }
            .padding(.horizontal, 16).padding(.vertical, 8)
            .background(Color(hex: "F0FBF8"))
            Divider()

            // Messages
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(currentThread.messages) { msg in
                            MessageBubble(
                                message: msg,
                                isFromMe: msg.senderId == appState.currentUser.id
                            )
                            .id(msg.id)
                        }
                    }
                    .padding(16)
                }
                .onChange(of: currentThread.messages.count) { _ in
                    if let last = currentThread.messages.last {
                        withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                    }
                }
                .onAppear {
                    if let last = currentThread.messages.last {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
            }

            // Input bar
            HStack(spacing: 10) {
                Button { } label: {
                    Image(systemName: "paperclip").font(.system(size: 20)).foregroundColor(.secondary)
                }
                TextField("Сообщение...", text: $messageText)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(Color(.systemGray6)).cornerRadius(20)
                Button {
                    guard !messageText.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                    appState.sendMessage(threadId: thread.id, text: messageText)
                    messageText = ""
                } label: {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 18)).foregroundColor(.white)
                        .frame(width: 36, height: 36)
                        .background(messageText.isEmpty ? Color.gray : Color(hex: "1A5276"))
                        .clipShape(Circle())
                }
                .disabled(messageText.isEmpty)
            }
            .padding(.horizontal, 16).padding(.vertical, 10)
            .background(Color(.systemBackground))
        }
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
    }
}

struct MessageBubble: View {
    let message: ChatMessage
    let isFromMe: Bool

    var body: some View {
        HStack {
            if isFromMe { Spacer() }

            VStack(alignment: isFromMe ? .trailing : .leading, spacing: 4) {
                if message.messageType == .system {
                    Text(message.text)
                        .font(.system(size: 12)).foregroundColor(.secondary)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Color(.systemGray6)).cornerRadius(12)
                } else if message.messageType == .contractNotice {
                    HStack(spacing: 8) {
                        Image(systemName: "doc.text.fill").foregroundColor(Color(hex: "1A5276"))
                        Text(message.text).font(.system(size: 13))
                    }
                    .padding(12)
                    .background(Color(hex: "EAF0F6")).cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: "1A5276").opacity(0.3), lineWidth: 1))
                } else {
                    Text(message.text)
                        .font(.system(size: 15))
                        .foregroundColor(isFromMe ? .white : .primary)
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .background(isFromMe ? Color(hex: "1A5276") : Color(.systemBackground))
                        .cornerRadius(18, corners: isFromMe
                            ? [.topLeft, .topRight, .bottomLeft]
                            : [.topLeft, .topRight, .bottomRight])
                        .shadow(color: .black.opacity(0.06), radius: 3, y: 1)
                }
                Text(formatDate(message.timestamp, format: "HH:mm"))
                    .font(.system(size: 10)).foregroundColor(.secondary)
            }
            .frame(maxWidth: 280, alignment: isFromMe ? .trailing : .leading)

            if !isFromMe { Spacer() }
        }
    }
}

// MARK: - District Map View
struct DistrictMapView: View {
    @State private var selectedDistrict: District? = nil
    let districts = District.sampleData

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Map mock
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(LinearGradient(colors: [Color(hex: "D5E8C4"), Color(hex: "C4D8E8")],
                                                 startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(height: 240)

                        // District bubbles mockup
                        VStack(spacing: 8) {
                            HStack(spacing: 16) {
                                districtBubble("Медеуский", .high, x: 0, y: 0)
                                districtBubble("Бостандыкский", .high, x: 0, y: 0)
                                districtBubble("Алмалинский", .high, x: 0, y: 0)
                            }
                            HStack(spacing: 16) {
                                districtBubble("Ауэзовский", .medium, x: 0, y: 0)
                                districtBubble("Алатауский", .medium, x: 0, y: 0)
                            }
                            HStack(spacing: 16) {
                                districtBubble("Жетысуский", .low, x: 0, y: 0)
                            }
                        }
                        .padding(16)
                    }
                    .padding(.horizontal, 16)

                    // Legend
                    HStack(spacing: 20) {
                        ForEach([(SafetyLevel.high, "Высокий"), (.medium, "Средний"), (.low, "Низкий")], id: \.1) { level, label in
                            HStack(spacing: 6) {
                                Circle().fill(level.color).frame(width: 10, height: 10)
                                Text(label).font(.system(size: 12)).foregroundColor(.secondary)
                            }
                        }
                    }

                    // District cards
                    VStack(spacing: 10) {
                        Text("Районы Алматы").font(.system(size: 18, weight: .bold)).frame(maxWidth: .infinity, alignment: .leading)
                        ForEach(districts) { d in
                            DistrictCard(district: d, isSelected: selectedDistrict?.id == d.id) {
                                selectedDistrict = selectedDistrict?.id == d.id ? nil : d
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.vertical, 16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Карта безопасности")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    func districtBubble(_ name: String, _ level: SafetyLevel, x: CGFloat, y: CGFloat) -> some View {
        VStack(spacing: 3) {
            Circle().fill(level.color.opacity(0.85)).frame(width: 52, height: 52)
                .overlay(Circle().stroke(.white.opacity(0.6), lineWidth: 2))
                .overlay(Text(String(name.prefix(1))).font(.system(size: 18, weight: .bold)).foregroundColor(.white))
            Text(name.components(separatedBy: " ").first ?? "").font(.system(size: 9)).foregroundColor(.secondary)
        }
    }
}

struct DistrictCard: View {
    let district: District; let isSelected: Bool; let onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: isSelected ? 12 : 0) {
                HStack(spacing: 12) {
                    Circle().fill(district.safetyLevel.color).frame(width: 14, height: 14)
                    Text(district.name).font(.system(size: 15, weight: .semibold))
                    Spacer()
                    Text("~\(formatPrice(district.avgPrice)) ₸/мес")
                        .font(.system(size: 13)).foregroundColor(.secondary)
                    Image(systemName: isSelected ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12)).foregroundColor(.secondary)
                }
                if isSelected {
                    Divider()
                    HStack(spacing: 0) {
                        ScoreItem(label: "Безопасность", value: district.comfortScore, color: district.safetyLevel.color)
                        Divider().frame(height: 40)
                        ScoreItem(label: "Транспорт", value: district.transportScore, color: Color(hex: "3498DB"))
                        Divider().frame(height: 40)
                        ScoreItem(label: "Экология", value: district.ecoScore, color: Color(hex: "27AE60"))
                    }
                    Text(district.description).font(.system(size: 13)).foregroundColor(.secondary)
                }
            }
            .padding(14).background(Color(.systemBackground)).cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 4)
            .overlay(RoundedRectangle(cornerRadius: 12)
                .stroke(isSelected ? district.safetyLevel.color : Color.clear, lineWidth: 1.5))
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.easeInOut(duration: 0.25), value: isSelected)
    }
}

struct ScoreItem: View {
    let label: String; let value: Int; let color: Color
    var body: some View {
        VStack(spacing: 4) {
            Text("\(value)").font(.system(size: 18, weight: .bold)).foregroundColor(color)
            Text(label).font(.system(size: 10)).foregroundColor(.secondary)
        }.frame(maxWidth: .infinity)
    }
}

// MARK: - Profile View
struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @State private var showLogoutAlert = false

    var user: AppUser { appState.currentUser }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    profileHeader
                    statsRow
                    verificationSection
                    settingsSection
                    logoutButton
                }
                .padding(.bottom, 30)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Профиль")
            .navigationBarTitleDisplayMode(.large)
            .alert("Выход из аккаунта", isPresented: $showLogoutAlert) {
                Button("Выйти", role: .destructive) { appState.logout() }
                Button("Отмена", role: .cancel) {}
            }
        }
    }

    var profileHeader: some View {
        VStack(spacing: 14) {
            ZStack(alignment: .bottomTrailing) {
                Circle().fill(Color(hex: user.avatarColor).opacity(0.2)).frame(width: 90, height: 90)
                Text(String(user.name.prefix(1))).font(.system(size: 40, weight: .bold)).foregroundColor(Color(hex: user.avatarColor))
                if user.isVerified {
                    ZStack {
                        Circle().fill(.white).frame(width: 28, height: 28)
                        Image(systemName: "checkmark.seal.fill").font(.system(size: 20)).foregroundColor(Color(hex: "1ABC9C"))
                    }
                    .offset(x: 6, y: 6)
                }
            }
            VStack(spacing: 6) {
                Text(user.name).font(.system(size: 22, weight: .bold))
                Text(user.role.rawValue)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14).padding(.vertical, 5)
                    .background(user.role == .landlord ? Color(hex: "1ABC9C") : Color(hex: "1A5276"))
                    .cornerRadius(20)
                Text(user.phone).font(.system(size: 14)).foregroundColor(.secondary)
                HStack(spacing: 4) {
                    ForEach(0..<5) { i in
                        Image(systemName: "star.fill").font(.system(size: 11))
                            .foregroundColor(Double(i) < user.rating ? Color(hex: "F5A623") : Color(.systemGray4))
                    }
                    Text("(\(user.reviewsCount) отзывов)").font(.system(size: 12)).foregroundColor(.secondary)
                }
            }
            if !user.bio.isEmpty {
                Text(user.bio).font(.system(size: 14)).foregroundColor(.secondary).multilineTextAlignment(.center).padding(.horizontal, 32)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(20).background(Color(.systemBackground))
        .cornerRadius(16, corners: [.bottomLeft, .bottomRight])
    }

    var statsRow: some View {
        HStack(spacing: 0) {
            ProfileStat(value: "\(user.rentalsCount)", label: user.role == .landlord ? "Сдано" : "Аренд")
            Divider().frame(height: 40)
            ProfileStat(value: "\(user.monthsOnPlatform)", label: "Мес. на платформе")
            Divider().frame(height: 40)
            ProfileStat(value: user.role == .renter ? "\(formatPrice(user.depositHeld)) ₸" : "\(formatPrice(appState.totalMonthlyIncome)) ₸",
                        label: user.role == .renter ? "Депозит" : "Доход/мес")
        }
        .padding(14).background(Color(.systemBackground)).cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 4)
        .padding(.horizontal, 16)
    }

    var verificationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Верификация").font(.system(size: 16, weight: .semibold)).padding(.horizontal, 16)
            VStack(spacing: 0) {
                VerificationRow(icon: "person.crop.circle.fill.badge.checkmark", title: "Личность подтверждена",
                                subtitle: "ИИН: \(user.iin.prefix(3))***\(user.iin.suffix(3))",
                                isVerified: user.isVerified)
                Divider().padding(.horizontal, 16)
                VerificationRow(icon: "iphone.and.arrow.right", title: "Телефон подтверждён",
                                subtitle: user.phone, isVerified: true)
                Divider().padding(.horizontal, 16)
                VerificationRow(icon: "building.columns.fill", title: "eGov Mobile",
                                subtitle: user.isEGovVerified ? "Учётная запись связана" : "Не подключено",
                                isVerified: user.isEGovVerified)
            }
            .background(Color(.systemBackground)).cornerRadius(14)
            .shadow(color: .black.opacity(0.05), radius: 4)
            .padding(.horizontal, 16)
        }
    }

    var settingsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Настройки").font(.system(size: 16, weight: .semibold)).padding(.horizontal, 16)
            VStack(spacing: 0) {
                SettingsRow(icon: "bell.fill", label: "Уведомления", color: Color(hex: "9B59B6"))
                Divider().padding(.horizontal, 16)
                SettingsRow(icon: "questionmark.circle.fill", label: "Помощь и поддержка", color: Color(hex: "3498DB"))
                Divider().padding(.horizontal, 16)
                SettingsRow(icon: "doc.text.fill", label: "Правила использования", color: .gray)
                Divider().padding(.horizontal, 16)
                SettingsRow(icon: "shield.fill", label: "Конфиденциальность", color: Color(hex: "1A5276"))
            }
            .background(Color(.systemBackground)).cornerRadius(14)
            .shadow(color: .black.opacity(0.05), radius: 4)
            .padding(.horizontal, 16)
        }
    }

    var logoutButton: some View {
        Button { showLogoutAlert = true } label: {
            HStack(spacing: 8) {
                Image(systemName: "arrow.right.circle.fill")
                Text("Выйти из аккаунта")
            }
            .font(.system(size: 15, weight: .medium)).foregroundColor(.red)
            .frame(maxWidth: .infinity).frame(height: 50)
            .background(Color.red.opacity(0.08)).cornerRadius(14)
        }
        .padding(.horizontal, 16)
    }
}

struct ProfileStat: View {
    let value: String; let label: String
    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.system(size: 16, weight: .bold))
            Text(label).font(.system(size: 11)).foregroundColor(.secondary).multilineTextAlignment(.center)
        }.frame(maxWidth: .infinity)
    }
}

struct VerificationRow: View {
    let icon: String; let title: String; let subtitle: String; let isVerified: Bool
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 20))
                .foregroundColor(isVerified ? Color(hex: "1ABC9C") : .secondary)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 14, weight: .medium))
                Text(subtitle).font(.system(size: 12)).foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: isVerified ? "checkmark.circle.fill" : "exclamationmark.circle")
                .foregroundColor(isVerified ? Color(hex: "1ABC9C") : .secondary)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }
}

struct SettingsRow: View {
    let icon: String; let label: String; let color: Color
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 16)).foregroundColor(color)
                .frame(width: 32, height: 32).background(color.opacity(0.1)).cornerRadius(8)
            Text(label).font(.system(size: 14))
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 12)).foregroundColor(.secondary)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }
}
