import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @State private var searchText = ""
    @State private var selectedRooms: Int? = nil
    @State private var maxPrice: Double = 600_000
    @State private var showFilters = false
    @State private var showNotifications = false

    var filtered: [Apartment] {
        appState.apartments.filter { apt in
            apt.status == .available &&
            (searchText.isEmpty || apt.title.localizedCaseInsensitiveContains(searchText) || apt.district.localizedCaseInsensitiveContains(searchText)) &&
            (selectedRooms == nil || apt.rooms == selectedRooms) &&
            apt.price <= Int(maxPrice)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    headerSection
                    searchBar
                    filterChips
                    if !filtered.isEmpty {
                        featuredBanner
                        listingsSection
                    } else {
                        emptyState
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarHidden(true)
            .sheet(isPresented: $showFilters) { FilterSheet(maxPrice: $maxPrice, selectedRooms: $selectedRooms) }
            .sheet(isPresented: $showNotifications) { NotificationsView() }
        }
    }

    var headerSection: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [Color(hex: "1A4A7A"), Color(hex: "1A5276")],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .frame(height: 130)
                .ignoresSafeArea(edges: .top)

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Найти жильё").font(.system(size: 26, weight: .bold)).foregroundColor(.white)
                    HStack(spacing: 6) {
                        Image(systemName: "mappin.fill").font(.system(size: 12)).foregroundColor(.white.opacity(0.8))
                        Text("Алматы, Казахстан").font(.system(size: 14)).foregroundColor(.white.opacity(0.85))
                    }
                }
                Spacer()
                Button { showNotifications = true } label: {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "bell.fill").font(.system(size: 22)).foregroundColor(.white)
                        if appState.unreadCount > 0 {
                            Circle().fill(.red).frame(width: 10, height: 10).offset(x: 2, y: -2)
                        }
                    }
                }
            }
            .padding(.horizontal, 16).padding(.bottom, 20)
        }
    }

    var searchBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                TextField("Район, метро, адрес...", text: $searchText)
                if !searchText.isEmpty {
                    Button { searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.secondary)
                    }
                }
            }
            .padding(12)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.06), radius: 4, y: 2)

            Button { showFilters = true } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 18)).foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color(hex: "1A5276")).cornerRadius(12)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 14)
    }

    var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                FilterChip(label: "Все", isSelected: selectedRooms == nil) { selectedRooms = nil }
                ForEach([1, 2, 3, 4], id: \.self) { r in
                    FilterChip(label: "\(r)-комн.", isSelected: selectedRooms == r) { selectedRooms = r }
                }
                FilterChip(label: "Эскроу", isSelected: false, icon: "lock.fill", accent: Color(hex: "1ABC9C")) {}
                FilterChip(label: "Проверено", isSelected: false, icon: "checkmark.seal.fill", accent: Color(hex: "1A5276")) {}
            }
            .padding(.horizontal, 16).padding(.bottom, 8)
        }
    }

    var featuredBanner: some View {
        Button(action: {}) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(.white.opacity(0.2)).frame(width: 48, height: 48)
                    Image(systemName: "shield.checkered").font(.system(size: 22)).foregroundColor(.white)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("Безопасная аренда SafeRent")
                        .font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
                    HStack(spacing: 10) {
                        Label("Проверка", systemImage: "checkmark.seal.fill")
                        Label("Эскроу", systemImage: "lock.fill")
                        Label("AI", systemImage: "sparkles")
                    }
                    .font(.system(size: 11)).foregroundColor(.white.opacity(0.9))
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundColor(.white.opacity(0.7))
            }
            .padding(16)
            .background(LinearGradient(colors: [Color(hex: "1A5276"), Color(hex: "1ABC9C")],
                                       startPoint: .leading, endPoint: .trailing))
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.horizontal, 16).padding(.bottom, 16)
    }

    var listingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Рекомендации").font(.system(size: 20, weight: .bold))
                Spacer()
                Text("\(filtered.count) объектов").font(.system(size: 13)).foregroundColor(.secondary)
            }
            .padding(.horizontal, 16)

            ForEach(filtered) { apt in
                NavigationLink(destination: ApartmentDetailView(apartment: apt)) {
                    ApartmentCard(apartment: apt)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal, 16)
            }
        }
        .padding(.bottom, 24)
    }

    var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass").font(.system(size: 48)).foregroundColor(.secondary)
            Text("Ничего не найдено").font(.system(size: 18, weight: .semibold))
            Text("Попробуйте изменить параметры поиска").font(.system(size: 14)).foregroundColor(.secondary)
            Button("Сбросить фильтры") { searchText = ""; selectedRooms = nil; maxPrice = 600_000 }
                .font(.system(size: 15, weight: .medium)).foregroundColor(Color(hex: "1A5276"))
        }
        .padding(40)
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let label: String; let isSelected: Bool
    var icon: String? = nil; var accent: Color = Color(hex: "1A5276")
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let icon { Image(systemName: icon).font(.system(size: 11)) }
                Text(label).font(.system(size: 13, weight: .medium))
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(isSelected ? accent : Color(.systemBackground))
            .cornerRadius(20)
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color(.systemGray4), lineWidth: isSelected ? 0 : 1))
            .shadow(color: .black.opacity(0.04), radius: 3, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Apartment Card
struct ApartmentCard: View {
    let apartment: Apartment

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image area
            ZStack(alignment: .top) {
                // Simulated room image
                ZStack {
                    LinearGradient(
                        colors: [
                            Color(hex: apartment.images.first?.colorHex ?? "BDC3C7"),
                            Color(hex: apartment.images.first?.colorHex ?? "BDC3C7").opacity(0.6)
                        ],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                    .frame(height: 200)

                    // Furniture silhouette
                    VStack {
                        Spacer()
                        HStack(spacing: 12) {
                            Image(systemName: apartment.images.first?.systemIcon ?? "photo")
                                .font(.system(size: 44))
                                .foregroundColor(.white.opacity(0.4))
                        }
                        Spacer()
                    }
                    // Room label
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Text(apartment.images.first?.label ?? "")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.horizontal, 10).padding(.vertical, 4)
                                .background(.black.opacity(0.25))
                                .cornerRadius(6)
                                .padding(10)
                        }
                    }
                }
                .frame(height: 200)

                // Top badges
                HStack(alignment: .top) {
                    if apartment.isVerified {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.seal.fill").font(.system(size: 10))
                            Text("Проверено").font(.system(size: 11, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(Color(hex: "1ABC9C")).cornerRadius(8)
                    }
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "shield.fill").font(.system(size: 10)).foregroundColor(Color(hex: "1ABC9C"))
                        Text("\(apartment.safetyScore)").font(.system(size: 13, weight: .bold))
                    }
                    .padding(.horizontal, 9).padding(.vertical, 5)
                    .background(.white).cornerRadius(8)
                    .shadow(color: .black.opacity(0.1), radius: 3)
                }
                .padding(10)

                // Image count dots
                if apartment.images.count > 1 {
                    VStack {
                        Spacer()
                        HStack(spacing: 4) {
                            ForEach(0..<min(apartment.images.count, 5), id: \.self) { i in
                                Circle()
                                    .fill(i == 0 ? Color.white : Color.white.opacity(0.5))
                                    .frame(width: i == 0 ? 8 : 5, height: i == 0 ? 8 : 5)
                            }
                        }.padding(.bottom, 10)
                    }
                }
            }
            .cornerRadius(16, corners: [.topLeft, .topRight])

            // Info section
            VStack(alignment: .leading, spacing: 10) {
                Text(apartment.title)
                    .font(.system(size: 16, weight: .semibold))
                    .lineLimit(2)

                HStack(spacing: 4) {
                    Image(systemName: "mappin.circle.fill").font(.system(size: 13)).foregroundColor(.secondary)
                    Text(apartment.district).font(.system(size: 13)).foregroundColor(.secondary)
                    Spacer()
                    Text("👁 \(apartment.views)").font(.system(size: 11)).foregroundColor(.secondary)
                }

                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(formatPrice(apartment.price)) ₸")
                            .font(.system(size: 22, weight: .bold))
                        Text("в месяц").font(.system(size: 11)).foregroundColor(.secondary)
                    }
                    Spacer()
                    HStack(spacing: 6) {
                        if apartment.hasEscrow {
                            BadgeIcon(icon: "lock.fill", color: Color(hex: "1ABC9C"), bg: Color(hex: "E8F8F5"))
                        }
                        if apartment.hasAI {
                            BadgeIcon(icon: "sparkles", color: Color(hex: "9B59B6"), bg: Color(hex: "F5EEF8"))
                        }
                        if apartment.hasParking {
                            BadgeIcon(icon: "car.fill", color: Color(hex: "3498DB"), bg: Color(hex: "EBF5FB"))
                        }
                    }
                }

                HStack(spacing: 14) {
                    ApartmentStat(icon: "bed.double.fill", value: "\(apartment.rooms)-комн.")
                    ApartmentStat(icon: "square.fill", value: "\(Int(apartment.area)) м²")
                    ApartmentStat(icon: "building.2.fill", value: "\(apartment.floor)/\(apartment.totalFloors)")
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill").font(.system(size: 11)).foregroundColor(Color(hex: "F5A623"))
                        Text(String(format: "%.1f", apartment.landlordRating)).font(.system(size: 12, weight: .medium))
                    }
                }
                .font(.system(size: 12)).foregroundColor(.secondary)
            }
            .padding(14)
        }
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.07), radius: 10, x: 0, y: 3)
    }
}

struct BadgeIcon: View {
    let icon: String; let color: Color; let bg: Color
    var body: some View {
        Image(systemName: icon).font(.system(size: 13)).foregroundColor(color)
            .frame(width: 30, height: 30).background(bg).cornerRadius(8)
    }
}

struct ApartmentStat: View {
    let icon: String; let value: String
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 11))
            Text(value)
        }
    }
}

// MARK: - Filter Sheet
struct FilterSheet: View {
    @Binding var maxPrice: Double
    @Binding var selectedRooms: Int?
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Количество комнат") {
                    HStack(spacing: 10) {
                        ForEach([nil, 1, 2, 3, 4], id: \.self) { r in
                            Button {
                                selectedRooms = r
                            } label: {
                                Text(r == nil ? "Все" : "\(r!)")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(selectedRooms == r ? .white : .primary)
                                    .frame(maxWidth: .infinity).frame(height: 40)
                                    .background(selectedRooms == r ? Color(hex: "1A5276") : Color(.systemGray6))
                                    .cornerRadius(10)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Максимальная цена: \(formatPrice(Int(maxPrice))) ₸/мес") {
                    Slider(value: $maxPrice, in: 100_000...1_000_000, step: 10_000)
                        .accentColor(Color(hex: "1A5276"))
                }

                Section {
                    Toggle("С эскроу-депозитом", isOn: .constant(false))
                    Toggle("Только проверенные", isOn: .constant(false))
                    Toggle("С парковкой", isOn: .constant(false))
                    Toggle("Можно с животными", isOn: .constant(false))
                }
            }
            .navigationTitle("Фильтры")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Сбросить") { maxPrice = 600_000; selectedRooms = nil }
                        .foregroundColor(.red)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") { dismiss() }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color(hex: "1A5276"))
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Notifications View
struct NotificationsView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(appState.notifications) { n in
                    HStack(spacing: 14) {
                        ZStack {
                            Circle().fill(n.type.color.opacity(0.15)).frame(width: 44, height: 44)
                            Image(systemName: n.type.icon).foregroundColor(n.type.color)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(n.title).font(.system(size: 14, weight: n.isRead ? .regular : .semibold))
                            Text(n.body).font(.system(size: 13)).foregroundColor(.secondary).lineLimit(2)
                            Text(formatDate(n.createdAt, format: "HH:mm · dd MMM"))
                                .font(.system(size: 11)).foregroundColor(.secondary)
                        }
                        if !n.isRead {
                            Circle().fill(Color(hex: "1A5276")).frame(width: 8, height: 8)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Уведомления")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Прочитать все") { appState.markAllNotificationsRead() }
                        .foregroundColor(Color(hex: "1A5276"))
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Закрыть") { dismiss() }
                }
            }
        }
    }
}
