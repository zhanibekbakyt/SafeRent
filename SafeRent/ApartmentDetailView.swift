import SwiftUI

struct ApartmentDetailView: View {
    @EnvironmentObject var appState: AppState
    let apartment: Apartment
    @State private var selectedImageIndex = 0
    @State private var showRentRequest = false
    @State private var isFavorite = false
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                imageGallery
                    .padding(.bottom, 16)

                VStack(alignment: .leading, spacing: 20) {
                    titleSection
                    priceSection
                    statsRow
                    safetySection
                    descriptionSection
                    amenitiesSection
                    rulesSection
                    landlordSection
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 100)
            }
        }
        .ignoresSafeArea(edges: .top)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(false)
        .overlay(alignment: .bottom) { bottomCTA }
        .sheet(isPresented: $showRentRequest) {
            RentRequestView(apartment: apartment)
        }
    }

    // MARK: - Image Gallery
    var imageGallery: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedImageIndex) {
                ForEach(0..<apartment.images.count, id: \.self) { i in
                    ZStack {
                        LinearGradient(
                            colors: [Color(hex: apartment.images[i].colorHex),
                                     Color(hex: apartment.images[i].colorHex).opacity(0.5)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                        VStack(spacing: 8) {
                            Image(systemName: apartment.images[i].systemIcon)
                                .font(.system(size: 72)).foregroundColor(.white.opacity(0.45))
                            Text(apartment.images[i].label)
                                .font(.system(size: 14, weight: .medium)).foregroundColor(.white.opacity(0.7))
                        }
                    }
                    .tag(i)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 300)

            // Dots
            HStack(spacing: 6) {
                ForEach(0..<apartment.images.count, id: \.self) { i in
                    Capsule()
                        .fill(i == selectedImageIndex ? Color.white : Color.white.opacity(0.5))
                        .frame(width: i == selectedImageIndex ? 20 : 7, height: 7)
                        .animation(.spring(response: 0.3), value: selectedImageIndex)
                }
            }
            .padding(.bottom, 16)

            // Status badge
            VStack {
                HStack {
                    if apartment.isVerified {
                        HStack(spacing: 5) {
                            Image(systemName: "checkmark.seal.fill").font(.system(size: 11))
                            Text("Проверено").font(.system(size: 12, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Color(hex: "1ABC9C"))
                        .cornerRadius(20)
                    }
                    Spacer()
                    HStack(spacing: 6) {
                        Image(systemName: "shield.fill").foregroundColor(Color(hex: "1ABC9C")).font(.system(size: 12))
                        Text("\(apartment.safetyScore)").font(.system(size: 14, weight: .bold))
                        Text("безопасность").font(.system(size: 11)).foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(.white).cornerRadius(20)
                    .shadow(color: .black.opacity(0.1), radius: 4)
                }
                .padding(.horizontal, 16).padding(.top, 56)
                Spacer()
            }
        }
    }

    var titleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(apartment.title).font(.system(size: 22, weight: .bold))
            HStack(spacing: 4) {
                Image(systemName: "mappin.circle.fill").foregroundColor(Color(hex: "1A5276"))
                Text(apartment.address).font(.system(size: 14)).foregroundColor(.secondary)
            }
            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Image(systemName: "eye.fill").font(.system(size: 12)).foregroundColor(.secondary)
                    Text("\(apartment.views) просмотров").font(.system(size: 12)).foregroundColor(.secondary)
                }
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill").font(.system(size: 12)).foregroundColor(.red)
                    Text("\(apartment.favorites) в избранном").font(.system(size: 12)).foregroundColor(.secondary)
                }
            }
        }
    }

    var priceSection: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .bottom, spacing: 6) {
                    Text("\(formatPrice(apartment.price)) ₸")
                        .font(.system(size: 28, weight: .bold))
                    Text("/ месяц").font(.system(size: 14)).foregroundColor(.secondary).padding(.bottom, 3)
                }
                HStack(spacing: 10) {
                    Label("Депозит: \(formatPrice(apartment.depositAmount)) ₸", systemImage: "lock.fill")
                        .font(.system(size: 12)).foregroundColor(.secondary)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("Доступно с")
                    .font(.system(size: 11)).foregroundColor(.secondary)
                Text(formatDate(apartment.availableFrom))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(hex: "1ABC9C"))
            }
        }
        .padding(14)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    var statsRow: some View {
        HStack(spacing: 0) {
            ForEach([
                ("bed.double.fill", "\(apartment.rooms) комн."),
                ("square.fill", "\(Int(apartment.area)) м²"),
                ("building.2.fill", "\(apartment.floor)/\(apartment.totalFloors) эт."),
                ("calendar", "\(apartment.yearBuilt) г."),
            ], id: \.0) { icon, value in
                VStack(spacing: 6) {
                    Image(systemName: icon).font(.system(size: 18)).foregroundColor(Color(hex: "1A5276"))
                    Text(value).font(.system(size: 12, weight: .medium))
                }
                .frame(maxWidth: .infinity)
                if icon != "calendar" { Divider().frame(height: 36) }
            }
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.systemGray5)))
    }

    var safetySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Защита аренды").font(.system(size: 17, weight: .semibold))
            VStack(spacing: 10) {
                if apartment.hasEscrow {
                    SafetyFeatureRow(icon: "lock.shield.fill", color: Color(hex: "1ABC9C"),
                                     title: "Эскроу-депозит",
                                     desc: "Депозит \(formatPrice(apartment.depositAmount)) ₸ хранится под защитой")
                }
                if apartment.isVerified {
                    SafetyFeatureRow(icon: "checkmark.seal.fill", color: Color(hex: "1A5276"),
                                     title: "Верифицированный арендодатель",
                                     desc: "Личность подтверждена через eGov Mobile")
                }
                if apartment.hasAI {
                    SafetyFeatureRow(icon: "sparkles", color: Color(hex: "9B59B6"),
                                     title: "AI-фиксация состояния",
                                     desc: "Автоматический осмотр при заезде и выезде")
                }
                SafetyFeatureRow(icon: "doc.text.fill", color: Color(hex: "3498DB"),
                                 title: "Электронный договор",
                                 desc: "Юридически значимая подпись обеих сторон")
            }
        }
    }

    var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Описание").font(.system(size: 17, weight: .semibold))
            Text(apartment.description)
                .font(.system(size: 15)).foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            // Additional info
            HStack(spacing: 20) {
                InfoPill(icon: "network", label: "Потолки \(apartment.ceilingHeight, default: "%.1f") м")
                if apartment.internetIncluded { InfoPill(icon: "wifi", label: "Wi-Fi включён") }
                if apartment.utilitiesIncluded { InfoPill(icon: "bolt.fill", label: "Счета включены") }
            }
        }
    }

    var amenitiesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Удобства (\(apartment.amenities.count))").font(.system(size: 17, weight: .semibold))
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(apartment.amenities, id: \.self) { a in
                    HStack(spacing: 8) {
                        Image(systemName: amenityIcon(a)).font(.system(size: 14)).foregroundColor(Color(hex: "1A5276"))
                        Text(a).font(.system(size: 13))
                        Spacer()
                    }
                    .padding(10)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
            }
        }
    }

    var rulesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Правила проживания").font(.system(size: 17, weight: .semibold))
            VStack(spacing: 6) {
                ForEach(apartment.rules, id: \.self) { rule in
                    HStack(spacing: 8) {
                        Image(systemName: rule.contains("Без") || rule.contains("Не") ? "xmark.circle.fill" : "checkmark.circle.fill")
                            .foregroundColor(rule.contains("Без") || rule.contains("Не") ? .red : Color(hex: "1ABC9C"))
                        Text(rule).font(.system(size: 14))
                        Spacer()
                    }
                }
            }
        }
    }

    var landlordSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Арендодатель").font(.system(size: 17, weight: .semibold))
            HStack(spacing: 14) {
                ZStack {
                    Circle().fill(Color(hex: "1ABC9C").opacity(0.2)).frame(width: 56, height: 56)
                    Text(String(apartment.landlordName.prefix(1)))
                        .font(.system(size: 24, weight: .bold)).foregroundColor(Color(hex: "0E6655"))
                }
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(apartment.landlordName).font(.system(size: 16, weight: .semibold))
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 12)).foregroundColor(Color(hex: "1ABC9C"))
                    }
                    HStack(spacing: 4) {
                        ForEach(0..<5) { i in
                            Image(systemName: "star.fill")
                                .font(.system(size: 10))
                                .foregroundColor(Double(i) < apartment.landlordRating ? Color(hex: "F5A623") : Color(.systemGray4))
                        }
                        Text("(\(String(format: "%.1f", apartment.landlordRating)))")
                            .font(.system(size: 12)).foregroundColor(.secondary)
                    }
                }
                Spacer()
                Button {
                    appState.startChatWith(apartment: apartment)
                } label: {
                    Image(systemName: "bubble.left.fill")
                        .foregroundColor(Color(hex: "1A5276"))
                        .frame(width: 42, height: 42)
                        .background(Color(hex: "EAF0F6")).cornerRadius(12)
                }
            }
            .padding(14)
            .background(Color(.systemGray6)).cornerRadius(12)
        }
    }

    var bottomCTA: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: 12) {
                Button {
                    isFavorite.toggle()
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 20))
                        .foregroundColor(isFavorite ? .red : Color(hex: "1A5276"))
                        .frame(width: 52, height: 52)
                        .background(Color(.systemGray6)).cornerRadius(14)
                }

                Button { showRentRequest = true } label: {
                    Text("Подать заявку на аренду")
                        .font(.system(size: 16, weight: .semibold)).foregroundColor(.white)
                        .frame(maxWidth: .infinity).frame(height: 52)
                        .background(Color(hex: "1A5276")).cornerRadius(14)
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 12)
            .background(Color(.systemBackground))
        }
    }

    func amenityIcon(_ name: String) -> String {
        let map = ["Wi-Fi": "wifi", "Кондиционер": "air.conditioner.horizontal.fill",
                   "Посудомойка": "dishwasher.fill", "Стиральная машина": "washer.fill",
                   "Балкон": "door.sliding.right.hand.open", "Паркинг": "car.fill",
                   "Лифт": "arrow.up.arrow.down", "Охрана": "shield.fill",
                   "Видеонаблюдение": "video.fill", "Детская площадка": "figure.play",
                   "Тренажёрный зал": "dumbbell.fill", "Бассейн": "figure.pool.swim",
                   "Домофон": "phone.fill"]
        return map[name] ?? "checkmark.circle.fill"
    }
}

struct SafetyFeatureRow: View {
    let icon: String; let color: Color; let title: String; let desc: String
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 18)).foregroundColor(color)
                .frame(width: 40, height: 40).background(color.opacity(0.12)).cornerRadius(10)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 14, weight: .semibold))
                Text(desc).font(.system(size: 12)).foregroundColor(.secondary)
            }
            Spacer()
        }
    }
}

struct InfoPill: View {
    let icon: String; let label: String
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.system(size: 11)).foregroundColor(Color(hex: "1A5276"))
            Text(label).font(.system(size: 12))
        }
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(Color(.systemGray6)).cornerRadius(8)
    }
}

// MARK: - Rental Request View (Renter submits)
struct RentRequestView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    let apartment: Apartment

    @State private var startDate = Date().addingTimeInterval(86400 * 7)
    @State private var rentalMonths = 6
    @State private var message = ""
    @State private var step = 0
    @State private var submitted = false

    var endDate: Date {
        Calendar.current.date(byAdding: .month, value: rentalMonths, to: startDate) ?? startDate
    }
    var totalCost: Int { apartment.price * rentalMonths }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress bar
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Rectangle().fill(Color(.systemGray5)).frame(height: 4)
                        Rectangle().fill(Color(hex: "1A5276"))
                            .frame(width: g.size.width * CGFloat(step + 1) / 3.0, height: 4)
                            .animation(.easeInOut, value: step)
                    }
                }.frame(height: 4)

                ScrollView {
                    VStack(spacing: 24) {
                        if submitted {
                            successView
                        } else if step == 0 {
                            periodStep
                        } else if step == 1 {
                            depositStep
                        } else {
                            messageStep
                        }
                    }
                    .padding(20)
                }

                if !submitted {
                    VStack {
                        Divider()
                        HStack(spacing: 12) {
                            if step > 0 {
                                Button("Назад") { withAnimation { step -= 1 } }
                                    .frame(width: 80).frame(height: 50)
                                    .background(Color(.systemGray6)).cornerRadius(12)
                            }
                            Button(step < 2 ? "Далее" : "Отправить заявку") {
                                if step < 2 { withAnimation { step += 1 } }
                                else { submitRequest() }
                            }
                            .font(.system(size: 16, weight: .semibold)).foregroundColor(.white)
                            .frame(maxWidth: .infinity).frame(height: 50)
                            .background(Color(hex: "1A5276")).cornerRadius(12)
                        }
                        .padding(.horizontal, 20).padding(.vertical, 12)
                    }
                    .background(Color(.systemBackground))
                }
            }
            .navigationTitle("Заявка на аренду")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if !submitted { Button("Отмена") { dismiss() } }
                }
            }
        }
    }

    var periodStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Выберите период аренды").font(.system(size: 20, weight: .bold))

            // Object summary
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(hex: apartment.images.first?.colorHex ?? "EAF0F6"))
                        .frame(width: 60, height: 60)
                    Image(systemName: apartment.images.first?.systemIcon ?? "house.fill")
                        .font(.system(size: 26)).foregroundColor(.white.opacity(0.6))
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(apartment.title).font(.system(size: 14, weight: .semibold)).lineLimit(2)
                    Text(apartment.district).font(.system(size: 12)).foregroundColor(.secondary)
                    Text("\(formatPrice(apartment.price)) ₸/мес").font(.system(size: 14, weight: .bold)).foregroundColor(Color(hex: "1A5276"))
                }
            }
            .padding(12).background(Color(.systemGray6)).cornerRadius(12)

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                Text("Дата заезда").font(.system(size: 15, weight: .semibold))
                DatePicker("", selection: $startDate, in: Date()..., displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .accentColor(Color(hex: "1A5276"))
            }

            Divider()

            VStack(alignment: .leading, spacing: 14) {
                Text("Срок аренды").font(.system(size: 15, weight: .semibold))
                Text("Допустимо: \(apartment.minRentalMonths)–\(apartment.maxRentalMonths) мес.")
                    .font(.system(size: 13)).foregroundColor(.secondary)

                HStack {
                    Button { if rentalMonths > apartment.minRentalMonths { rentalMonths -= 1 } } label: {
                        Image(systemName: "minus.circle.fill")
                            .font(.system(size: 28)).foregroundColor(rentalMonths > apartment.minRentalMonths ? Color(hex: "1A5276") : .gray)
                    }
                    Spacer()
                    VStack(spacing: 4) {
                        Text("\(rentalMonths)").font(.system(size: 42, weight: .bold)).foregroundColor(Color(hex: "1A5276"))
                        Text("месяцев").font(.system(size: 14)).foregroundColor(.secondary)
                    }
                    Spacer()
                    Button { if rentalMonths < apartment.maxRentalMonths { rentalMonths += 1 } } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 28)).foregroundColor(rentalMonths < apartment.maxRentalMonths ? Color(hex: "1A5276") : .gray)
                    }
                }
                .padding(16).background(Color(.systemGray6)).cornerRadius(14)

                // Month selector presets
                HStack(spacing: 8) {
                    ForEach([3, 6, 12, 24], id: \.self) { m in
                        if m >= apartment.minRentalMonths && m <= apartment.maxRentalMonths {
                            Button("\(m) мес.") { rentalMonths = m }
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(rentalMonths == m ? .white : Color(hex: "1A5276"))
                                .padding(.horizontal, 12).padding(.vertical, 7)
                                .background(rentalMonths == m ? Color(hex: "1A5276") : Color(hex: "EAF0F6"))
                                .cornerRadius(20)
                        }
                    }
                }
            }

            // Period summary
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Период").font(.system(size: 13)).foregroundColor(.secondary)
                    Text("\(formatDate(startDate)) — \(formatDate(endDate))")
                        .font(.system(size: 14, weight: .semibold))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Итого").font(.system(size: 13)).foregroundColor(.secondary)
                    Text("\(formatPrice(totalCost)) ₸").font(.system(size: 14, weight: .bold)).foregroundColor(Color(hex: "1ABC9C"))
                }
            }
            .padding(14).background(Color(hex: "EAF0F6")).cornerRadius(12)
        }
    }

    var depositStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Эскроу-депозит").font(.system(size: 20, weight: .bold))

            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(LinearGradient(colors: [Color(hex: "E8F8F5"), Color(hex: "D1F2EB")], startPoint: .topLeading, endPoint: .bottomTrailing))
                VStack(spacing: 12) {
                    Image(systemName: "lock.shield.fill").font(.system(size: 44)).foregroundColor(Color(hex: "1ABC9C"))
                    Text("Депозит под защитой").font(.system(size: 18, weight: .bold))
                    Text("\(formatPrice(apartment.depositAmount)) ₸").font(.system(size: 32, weight: .bold)).foregroundColor(Color(hex: "0E6655"))
                    Text("Средства будут заморожены на эскроу-счёте\nSafeRent на весь срок аренды")
                        .font(.system(size: 14)).foregroundColor(.secondary).multilineTextAlignment(.center)
                }.padding(24)
            }

            VStack(spacing: 12) {
                EscrowStepRow(num: "1", icon: "arrow.right.circle.fill", color: Color(hex: "1A5276"),
                              title: "Оплата депозита", desc: "После подписания договора обеими сторонами")
                EscrowStepRow(num: "2", icon: "lock.fill", color: Color(hex: "1ABC9C"),
                              title: "Заморозка средств", desc: "Деньги заблокированы на весь срок аренды")
                EscrowStepRow(num: "3", icon: "arrow.uturn.left.circle.fill", color: Color(hex: "27AE60"),
                              title: "Возврат депозита", desc: "По окончании аренды при отсутствии претензий")
            }

            // Payment breakdown
            VStack(spacing: 8) {
                Text("Расчёт при заселении").font(.system(size: 15, weight: .semibold))
                HStack { Text("Первый месяц аренды"); Spacer(); Text("\(formatPrice(apartment.price)) ₸").fontWeight(.semibold) }
                HStack { Text("Эскроу-депозит"); Spacer(); Text("\(formatPrice(apartment.depositAmount)) ₸").fontWeight(.semibold) }
                Divider()
                HStack {
                    Text("Итого при заселении").fontWeight(.bold)
                    Spacer()
                    Text("\(formatPrice(apartment.price + apartment.depositAmount)) ₸")
                        .fontWeight(.bold).foregroundColor(Color(hex: "1A5276"))
                }
            }
            .font(.system(size: 14))
            .padding(14).background(Color(.systemGray6)).cornerRadius(12)
        }
    }

    var messageStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Сообщение арендодателю").font(.system(size: 20, weight: .bold))

            // Your profile preview
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(Color(hex: "EAF0F6")).frame(width: 52, height: 52)
                    Text(String(appState.currentUser.name.prefix(1)))
                        .font(.system(size: 22, weight: .bold)).foregroundColor(Color(hex: "1A5276"))
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(appState.currentUser.name).font(.system(size: 15, weight: .semibold))
                    HStack(spacing: 6) {
                        HStack(spacing: 3) {
                            Image(systemName: "star.fill").font(.system(size: 10)).foregroundColor(Color(hex: "F5A623"))
                            Text(String(format: "%.1f", appState.currentUser.rating))
                        }
                        if appState.currentUser.isEGovVerified {
                            HStack(spacing: 3) {
                                Image(systemName: "checkmark.seal.fill").font(.system(size: 10)).foregroundColor(Color(hex: "1ABC9C"))
                                Text("eGov")
                            }
                        }
                    }
                    .font(.system(size: 12)).foregroundColor(.secondary)
                }
            }
            .padding(12).background(Color(.systemGray6)).cornerRadius(12)

            VStack(alignment: .leading, spacing: 8) {
                Text("Расскажите о себе").font(.system(size: 15, weight: .semibold))
                Text("Это повышает шанс одобрения заявки").font(.system(size: 12)).foregroundColor(.secondary)
                ZStack(alignment: .topLeading) {
                    if message.isEmpty {
                        Text("Например: Работаю в IT, некурящий, без животных. Планирую долгосрочную аренду...")
                            .font(.system(size: 14)).foregroundColor(.secondary).padding(12)
                    }
                    TextEditor(text: $message)
                        .font(.system(size: 14))
                        .frame(height: 120)
                        .padding(8)
                        .opacity(message.isEmpty ? 0.01 : 1)
                }
                .background(Color(.systemGray6)).cornerRadius(12)
            }

            // Request summary
            VStack(spacing: 8) {
                Text("Итог заявки").font(.system(size: 15, weight: .semibold))
                Divider()
                SummaryRow(label: "Квартира", value: apartment.title)
                SummaryRow(label: "Дата заезда", value: formatDate(startDate))
                SummaryRow(label: "Дата выезда", value: formatDate(endDate))
                SummaryRow(label: "Срок", value: "\(rentalMonths) месяцев")
                SummaryRow(label: "Стоимость", value: "\(formatPrice(apartment.price)) ₸/мес")
                SummaryRow(label: "Депозит", value: "\(formatPrice(apartment.depositAmount)) ₸")
            }
            .padding(14).background(Color(.systemGray6)).cornerRadius(12)
        }
    }

    var successView: some View {
        VStack(spacing: 24) {
            Spacer()
            ZStack {
                Circle().fill(Color(hex: "E8F8F5")).frame(width: 110, height: 110)
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60)).foregroundColor(Color(hex: "1ABC9C"))
            }
            Text("Заявка отправлена!").font(.system(size: 26, weight: .bold))
            Text("Арендодатель получит уведомление и рассмотрит вашу заявку в течение 24 часов.")
                .font(.system(size: 16)).foregroundColor(.secondary).multilineTextAlignment(.center)
            VStack(spacing: 10) {
                SummaryRow(label: "Объект", value: apartment.title)
                SummaryRow(label: "Период", value: "\(formatDate(startDate)) — \(formatDate(endDate))")
                SummaryRow(label: "Аренда", value: "\(formatPrice(apartment.price)) ₸/мес")
            }
            .padding(16).background(Color(.systemGray6)).cornerRadius(14)
            Button("Закрыть") { dismiss() }
                .font(.system(size: 16, weight: .semibold)).foregroundColor(.white)
                .frame(maxWidth: .infinity).frame(height: 52)
                .background(Color(hex: "1A5276")).cornerRadius(14)
            Spacer()
        }
    }

    private func submitRequest() {
        let req = RentalRequest(
            apartmentId: apartment.id, apartmentTitle: apartment.title,
            renterId: appState.currentUser.id, renterName: appState.currentUser.name,
            renterPhone: appState.currentUser.phone, renterRating: appState.currentUser.rating,
            renterVerified: appState.currentUser.isVerified, landlordId: apartment.landlordId,
            startDate: startDate, endDate: endDate,
            monthlyPayment: apartment.price, depositAmount: apartment.depositAmount,
            message: message.isEmpty ? "Здравствуйте, хочу снять вашу квартиру." : message,
            status: .pending, createdAt: Date()
        )
        appState.submitRentalRequest(req)
        withAnimation { submitted = true }
    }
}

struct EscrowStepRow: View {
    let num: String; let icon: String; let color: Color; let title: String; let desc: String
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(color.opacity(0.15)).frame(width: 42, height: 42)
                Image(systemName: icon).font(.system(size: 20)).foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 14, weight: .semibold))
                Text(desc).font(.system(size: 12)).foregroundColor(.secondary)
            }
        }
    }
}

struct SummaryRow: View {
    let label: String; let value: String
    var body: some View {
        HStack {
            Text(label).font(.system(size: 13)).foregroundColor(.secondary)
            Spacer()
            Text(value).font(.system(size: 13, weight: .medium)).multilineTextAlignment(.trailing)
        }
    }
}
