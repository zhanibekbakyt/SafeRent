import SwiftUI

// MARK: - Landlord Dashboard
struct LandlordDashboardView: View {
    @EnvironmentObject var appState: AppState
    @State private var showAddApartment = false
    @State private var showNotifications = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    dashboardHeader
                    statsGrid
                    pendingRequestsSection
                    activeContractsSection
                    quickActionsSection
                }
                .padding(.bottom, 24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarHidden(true)
            .sheet(isPresented: $showAddApartment) { AddApartmentView() }
            .sheet(isPresented: $showNotifications) { NotificationsView() }
        }
    }

    var dashboardHeader: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [Color(hex: "0B5940"), Color(hex: "1ABC9C")],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .frame(height: 160).ignoresSafeArea(edges: .top)

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Добро пожаловать").font(.system(size: 15)).foregroundColor(.white.opacity(0.8))
                    Text(appState.currentUser.name.components(separatedBy: " ").first ?? "")
                        .font(.system(size: 26, weight: .bold)).foregroundColor(.white)
                }
                Spacer()
                HStack(spacing: 12) {
                    Button { showNotifications = true } label: {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "bell.fill").font(.system(size: 20)).foregroundColor(.white)
                            if appState.unreadCount > 0 {
                                Circle().fill(.red).frame(width: 10, height: 10).offset(x: 2, y: -2)
                            }
                        }
                    }
                    Button { showAddApartment = true } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "plus").font(.system(size: 14, weight: .bold))
                            Text("Добавить").font(.system(size: 13, weight: .semibold))
                        }
                        .foregroundColor(Color(hex: "0B5940"))
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(.white).cornerRadius(20)
                    }
                }
            }
            .padding(.horizontal, 16).padding(.bottom, 20)
        }
    }

    var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            DashboardStatCard(title: "Объекты", value: "\(appState.myApartments.count)",
                              subtitle: "\(appState.myApartments.filter { $0.status == .available }.count) доступны",
                              icon: "building.2.fill", color: Color(hex: "1A5276"))
            DashboardStatCard(title: "Доход/мес", value: "\(formatPrice(appState.totalMonthlyIncome)) ₸",
                              subtitle: "\(appState.myContracts.filter { $0.status == .active }.count) активных договоров",
                              icon: "banknote.fill", color: Color(hex: "1ABC9C"))
            DashboardStatCard(title: "Заявки", value: "\(appState.myRequests.filter { $0.status == .pending }.count)",
                              subtitle: "Ожидают рассмотрения",
                              icon: "person.badge.plus.fill", color: Color(hex: "F5A623"))
            DashboardStatCard(title: "Рейтинг", value: String(format: "%.1f", appState.currentUser.rating),
                              subtitle: "\(appState.currentUser.reviewsCount) отзывов",
                              icon: "star.fill", color: Color(hex: "E67E22"))
        }
        .padding(16)
    }

    var pendingRequestsSection: some View {
        Group {
            let pending = appState.myRequests.filter { $0.status == .pending }
            if !pending.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("⚡️ Новые заявки").font(.system(size: 17, weight: .bold))
                        Spacer()
                        NavigationLink("Все (\(pending.count))") { RequestsView() }
                            .font(.system(size: 14)).foregroundColor(Color(hex: "1ABC9C"))
                    }.padding(.horizontal, 16)

                    ForEach(pending.prefix(2)) { req in
                        NavigationLink(destination: RequestDetailView(request: req)) {
                            RequestCard(request: req, isCompact: true)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.bottom, 8)
            }
        }
    }

    var activeContractsSection: some View {
        Group {
            let active = appState.myContracts.filter { $0.status == .active }
            if !active.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Активные договоры").font(.system(size: 17, weight: .bold))
                        Spacer()
                        NavigationLink("Все") { ContractsView() }
                            .font(.system(size: 14)).foregroundColor(Color(hex: "1ABC9C"))
                    }.padding(.horizontal, 16)

                    ForEach(active) { contract in
                        NavigationLink(destination: ContractDetailView(contract: contract)) {
                            ActiveContractCompact(contract: contract)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.bottom, 8)
            }
        }
    }

    var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Быстрые действия").font(.system(size: 17, weight: .bold)).padding(.horizontal, 16)
            HStack(spacing: 12) {
                QuickActionButton(icon: "plus.circle.fill", label: "Добавить\nобъект", color: Color(hex: "1A5276")) {
                    showAddApartment = true
                }
                QuickActionButton(icon: "doc.text.fill", label: "Мои\nдоговоры", color: Color(hex: "1ABC9C")) {}
                QuickActionButton(icon: "chart.bar.fill", label: "Аналитика", color: Color(hex: "9B59B6")) {}
                QuickActionButton(icon: "person.fill", label: "Профиль", color: Color(hex: "3498DB")) {}
            }
            .padding(.horizontal, 16)
        }
    }
}

struct DashboardStatCard: View {
    let title: String; let value: String; let subtitle: String; let icon: String; let color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon).font(.system(size: 18)).foregroundColor(color)
                Spacer()
                Image(systemName: "arrow.up.right").font(.system(size: 11)).foregroundColor(.secondary)
            }
            Text(value).font(.system(size: 22, weight: .bold))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 13, weight: .semibold)).foregroundColor(.secondary)
                Text(subtitle).font(.system(size: 11)).foregroundColor(.secondary).lineLimit(1)
            }
        }
        .padding(14)
        .background(Color(.systemBackground)).cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 6, y: 2)
    }
}

struct ActiveContractCompact: View {
    let contract: RentalContract
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(Color(hex: "E8F8F5")).frame(width: 44, height: 44)
                Image(systemName: "doc.text.fill").foregroundColor(Color(hex: "1ABC9C"))
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(contract.apartmentTitle).font(.system(size: 14, weight: .semibold)).lineLimit(1)
                Text(contract.tenant).font(.system(size: 12)).foregroundColor(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text("\(formatPrice(contract.monthlyPayment)) ₸").font(.system(size: 13, weight: .bold))
                Text("в месяц").font(.system(size: 10)).foregroundColor(.secondary)
            }
        }
        .padding(12).background(Color(.systemBackground)).cornerRadius(12)
        .shadow(color: .black.opacity(0.04), radius: 4)
    }
}

struct QuickActionButton: View {
    let icon: String; let label: String; let color: Color; let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(color.opacity(0.12)).frame(width: 52, height: 52)
                    Image(systemName: icon).font(.system(size: 22)).foregroundColor(color)
                }
                Text(label).font(.system(size: 11, weight: .medium)).multilineTextAlignment(.center)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Landlord Apartments View
struct LandlordApartmentsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showAdd = false
    @State private var selectedStatus: ApartmentStatus? = nil

    var filtered: [Apartment] {
        appState.myApartments.filter { selectedStatus == nil || $0.status == selectedStatus }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                statusFilter
                if filtered.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "building.2").font(.system(size: 48)).foregroundColor(.secondary)
                        Text("Нет объектов").font(.system(size: 18, weight: .semibold))
                        Button("Добавить объект") { showAdd = true }
                            .font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
                            .padding(.horizontal, 24).padding(.vertical, 12)
                            .background(Color(hex: "1ABC9C")).cornerRadius(12)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filtered) { apt in
                                NavigationLink(destination: LandlordApartmentDetailView(apartment: apt)) {
                                    LandlordApartmentCard(apartment: apt)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .padding(.horizontal, 16)
                            }
                        }
                        .padding(.top, 12).padding(.bottom, 24)
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Мои объекты")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showAdd = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22)).foregroundColor(Color(hex: "1ABC9C"))
                    }
                }
            }
            .sheet(isPresented: $showAdd) { AddApartmentView() }
        }
    }

    var statusFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                FilterChip(label: "Все", isSelected: selectedStatus == nil) { selectedStatus = nil }
                ForEach(ApartmentStatus.allCases, id: \.self) { s in
                    FilterChip(label: s.rawValue, isSelected: selectedStatus == s, accent: s.color) { selectedStatus = s }
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 12)
        }
    }
}

struct LandlordApartmentCard: View {
    let apartment: Apartment
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: apartment.images.first?.colorHex ?? "EAF0F6"))
                    .frame(width: 80, height: 80)
                Image(systemName: apartment.images.first?.systemIcon ?? "house.fill")
                    .font(.system(size: 32)).foregroundColor(.white.opacity(0.5))
            }
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(apartment.title).font(.system(size: 14, weight: .semibold)).lineLimit(2)
                    Spacer()
                    Text(apartment.status.rawValue)
                        .font(.system(size: 11, weight: .semibold)).foregroundColor(apartment.status.color)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(apartment.status.color.opacity(0.12)).cornerRadius(6)
                }
                Text(apartment.district).font(.system(size: 12)).foregroundColor(.secondary)
                HStack {
                    Text("\(formatPrice(apartment.price)) ₸/мес").font(.system(size: 14, weight: .bold))
                    Spacer()
                    HStack(spacing: 10) {
                        HStack(spacing: 3) {
                            Image(systemName: "eye").font(.system(size: 11)).foregroundColor(.secondary)
                            Text("\(apartment.views)").font(.system(size: 12)).foregroundColor(.secondary)
                        }
                        HStack(spacing: 3) {
                            Image(systemName: "heart").font(.system(size: 11)).foregroundColor(.secondary)
                            Text("\(apartment.favorites)").font(.system(size: 12)).foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .padding(14).background(Color(.systemBackground)).cornerRadius(14)
        .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
    }
}

// MARK: - Landlord Apartment Detail
struct LandlordApartmentDetailView: View {
    @EnvironmentObject var appState: AppState
    let apartment: Apartment
    @State private var showEdit = false

    var requests: [RentalRequest] {
        appState.rentalRequests.filter { $0.apartmentId == apartment.id && $0.status == .pending }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Image
                ZStack {
                    LinearGradient(colors: [Color(hex: apartment.images.first?.colorHex ?? "BDC3C7"),
                                            Color(hex: apartment.images.first?.colorHex ?? "BDC3C7").opacity(0.5)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                    .frame(height: 200)
                    Image(systemName: apartment.images.first?.systemIcon ?? "house.fill")
                        .font(.system(size: 64)).foregroundColor(.white.opacity(0.4))
                }
                .cornerRadius(16).padding(.horizontal, 16)

                VStack(alignment: .leading, spacing: 16) {
                    // Status & stats
                    HStack {
                        Text(apartment.status.rawValue)
                            .font(.system(size: 13, weight: .semibold)).foregroundColor(apartment.status.color)
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(apartment.status.color.opacity(0.1)).cornerRadius(8)
                        Spacer()
                        HStack(spacing: 14) {
                            HStack(spacing: 4) {
                                Image(systemName: "eye.fill").font(.system(size: 12)).foregroundColor(.secondary)
                                Text("\(apartment.views)").font(.system(size: 13))
                            }
                            HStack(spacing: 4) {
                                Image(systemName: "heart.fill").font(.system(size: 12)).foregroundColor(.red)
                                Text("\(apartment.favorites)").font(.system(size: 13))
                            }
                        }
                    }

                    Text(apartment.title).font(.system(size: 20, weight: .bold))
                    Text(apartment.address).font(.system(size: 14)).foregroundColor(.secondary)

                    Divider()

                    // Price
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(formatPrice(apartment.price)) ₸/мес").font(.system(size: 22, weight: .bold))
                            Text("Депозит: \(formatPrice(apartment.depositAmount)) ₸").font(.system(size: 13)).foregroundColor(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("Аренда: \(apartment.minRentalMonths)–\(apartment.maxRentalMonths) мес").font(.system(size: 12)).foregroundColor(.secondary)
                            Text("\(Int(apartment.area)) м² · \(apartment.floor)/\(apartment.totalFloors) эт.").font(.system(size: 13)).foregroundColor(.secondary)
                        }
                    }

                    // Pending requests
                    if !requests.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Заявки на аренду (\(requests.count))").font(.system(size: 16, weight: .semibold))
                            ForEach(requests) { req in
                                NavigationLink(destination: RequestDetailView(request: req)) {
                                    RequestCard(request: req, isCompact: true)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }

                    // Change status
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Изменить статус").font(.system(size: 16, weight: .semibold))
                        HStack(spacing: 8) {
                            ForEach(ApartmentStatus.allCases, id: \.self) { status in
                                Button {
                                    appState.updateApartmentStatus(apartment.id, status: status)
                                } label: {
                                    Text(status.rawValue).font(.system(size: 12, weight: .medium))
                                        .foregroundColor(apartment.status == status ? .white : status.color)
                                        .padding(.horizontal, 12).padding(.vertical, 7)
                                        .background(apartment.status == status ? status.color : status.color.opacity(0.12))
                                        .cornerRadius(10)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                }
                .padding(16)
            }
            .padding(.bottom, 30)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Мой объект")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Requests View
struct RequestsView: View {
    @EnvironmentObject var appState: AppState
    @State private var filter: RequestStatus? = nil

    var filtered: [RentalRequest] {
        appState.myRequests.filter { filter == nil || $0.status == filter }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        FilterChip(label: "Все", isSelected: filter == nil) { filter = nil }
                        ForEach([RequestStatus.pending, .approved, .rejected], id: \.self) { s in
                            FilterChip(label: s.rawValue, isSelected: filter == s, accent: s.color) { filter = s }
                        }
                    }.padding(.horizontal, 16).padding(.vertical, 12)
                }

                if filtered.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "tray.fill").font(.system(size: 44)).foregroundColor(.secondary)
                        Text("Нет заявок").font(.system(size: 18, weight: .semibold))
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filtered) { req in
                                NavigationLink(destination: RequestDetailView(request: req)) {
                                    RequestCard(request: req, isCompact: false)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .padding(.horizontal, 16)
                            }
                        }
                        .padding(.vertical, 12)
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Заявки")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct RequestCard: View {
    let request: RentalRequest; let isCompact: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                HStack(spacing: 8) {
                    ZStack {
                        Circle().fill(Color(hex: "EAF0F6")).frame(width: 38, height: 38)
                        Text(String(request.renterName.prefix(1)))
                            .font(.system(size: 16, weight: .bold)).foregroundColor(Color(hex: "1A5276"))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 5) {
                            Text(request.renterName).font(.system(size: 14, weight: .semibold))
                            if request.renterVerified {
                                Image(systemName: "checkmark.seal.fill").font(.system(size: 11)).foregroundColor(Color(hex: "1ABC9C"))
                            }
                        }
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill").font(.system(size: 10)).foregroundColor(Color(hex: "F5A623"))
                            Text(String(format: "%.1f", request.renterRating)).font(.system(size: 12))
                        }
                    }
                }
                Spacer()
                Text(request.status.rawValue)
                    .font(.system(size: 11, weight: .semibold)).foregroundColor(request.status.color)
                    .padding(.horizontal, 9).padding(.vertical, 4)
                    .background(request.status.color.opacity(0.12)).cornerRadius(7)
            }

            if !isCompact {
                Divider()
                Text(request.apartmentTitle).font(.system(size: 13, weight: .medium)).foregroundColor(.secondary)
                HStack(spacing: 14) {
                    Label("\(formatDate(request.startDate)) – \(formatDate(request.endDate))", systemImage: "calendar")
                    Spacer()
                    Text("\(formatPrice(request.monthlyPayment)) ₸/мес").font(.system(size: 13, weight: .semibold))
                }
                .font(.system(size: 12)).foregroundColor(.secondary)

                if !request.message.isEmpty {
                    Text(request.message).font(.system(size: 12)).foregroundColor(.secondary).lineLimit(2)
                        .padding(8).background(Color(.systemGray6)).cornerRadius(8)
                }
            }
        }
        .padding(isCompact ? 12 : 14)
        .background(Color(.systemBackground)).cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 6, y: 2)
        .overlay(RoundedRectangle(cornerRadius: 14)
            .stroke(request.status == .pending ? Color(hex: "F5A623").opacity(0.4) : Color.clear, lineWidth: 1.5))
    }
}

// MARK: - Request Detail
struct RequestDetailView: View {
    @EnvironmentObject var appState: AppState
    let request: RentalRequest
    @State private var processing = false
    @State private var done = false
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Renter info
                VStack(spacing: 14) {
                    ZStack {
                        Circle().fill(Color(hex: "EAF0F6")).frame(width: 80, height: 80)
                        Text(String(request.renterName.prefix(1))).font(.system(size: 36, weight: .bold)).foregroundColor(Color(hex: "1A5276"))
                    }
                    VStack(spacing: 6) {
                        HStack(spacing: 8) {
                            Text(request.renterName).font(.system(size: 20, weight: .bold))
                            if request.renterVerified {
                                Image(systemName: "checkmark.seal.fill").font(.system(size: 16)).foregroundColor(Color(hex: "1ABC9C"))
                            }
                        }
                        HStack(spacing: 4) {
                            ForEach(0..<5) { i in
                                Image(systemName: "star.fill").font(.system(size: 12))
                                    .foregroundColor(Double(i) < request.renterRating ? Color(hex: "F5A623") : Color(.systemGray4))
                            }
                            Text("(\(String(format: "%.1f", request.renterRating)))").font(.system(size: 13)).foregroundColor(.secondary)
                        }
                        Text(request.renterPhone).font(.system(size: 14)).foregroundColor(.secondary)
                    }
                }
                .frame(maxWidth: .infinity).padding(20).background(Color(.systemBackground)).cornerRadius(14)
                .shadow(color: .black.opacity(0.05), radius: 6)

                // Request details
                VStack(alignment: .leading, spacing: 12) {
                    Text("Условия заявки").font(.system(size: 16, weight: .semibold))
                    Divider()
                    SummaryRow(label: "Объект", value: request.apartmentTitle)
                    SummaryRow(label: "Дата заезда", value: formatDate(request.startDate))
                    SummaryRow(label: "Дата выезда", value: formatDate(request.endDate))
                    SummaryRow(label: "Аренда", value: "\(formatPrice(request.monthlyPayment)) ₸/мес")
                    SummaryRow(label: "Депозит", value: "\(formatPrice(request.depositAmount)) ₸")
                }
                .padding(16).background(Color(.systemBackground)).cornerRadius(14)
                .shadow(color: .black.opacity(0.05), radius: 6)

                // Message
                if !request.message.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Сообщение от арендатора").font(.system(size: 15, weight: .semibold))
                        Text(request.message).font(.system(size: 14)).foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16).background(Color(.systemBackground)).cornerRadius(14)
                    .shadow(color: .black.opacity(0.05), radius: 6)
                }

                // Action buttons
                if request.status == .pending {
                    if done {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(Color(hex: "1ABC9C"))
                            Text("Решение принято").font(.system(size: 14, weight: .medium))
                        }
                        .frame(maxWidth: .infinity).padding(16)
                        .background(Color(hex: "E8F8F5")).cornerRadius(12)
                    } else {
                        HStack(spacing: 12) {
                            Button {
                                processing = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                                    appState.rejectRequest(request.id)
                                    processing = false; done = true
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { dismiss() }
                                }
                            } label: {
                                Text("Отклонить")
                                    .font(.system(size: 15, weight: .semibold)).foregroundColor(.red)
                                    .frame(maxWidth: .infinity).frame(height: 50)
                                    .background(Color.red.opacity(0.1)).cornerRadius(12)
                            }
                            Button {
                                processing = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                                    appState.approveRequest(request.id)
                                    processing = false; done = true
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { dismiss() }
                                }
                            } label: {
                                if processing {
                                    ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .frame(maxWidth: .infinity).frame(height: 50)
                                        .background(Color(hex: "1ABC9C")).cornerRadius(12)
                                } else {
                                    Text("Одобрить")
                                        .font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
                                        .frame(maxWidth: .infinity).frame(height: 50)
                                        .background(Color(hex: "1ABC9C")).cornerRadius(12)
                                }
                            }
                        }
                    }
                }
            }
            .padding(16).padding(.bottom, 30)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Заявка")
        .navigationBarTitleDisplayMode(.inline)
    }
}
