import SwiftUI

struct AddApartmentView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    @State private var step = 0
    @State private var published = false

    // Basic info
    @State private var title = ""
    @State private var address = ""
    @State private var district = "Алмалинский район"
    @State private var rooms = 2
    @State private var area = ""
    @State private var floor = ""
    @State private var totalFloors = ""
    @State private var yearBuilt = ""
    @State private var ceilingHeight = "2.7"
    @State private var description = ""

    // Pricing
    @State private var price = ""
    @State private var depositAmount = ""
    @State private var minMonths = 6
    @State private var maxMonths = 12
    @State private var utilitiesIncluded = false
    @State private var internetIncluded = false

    // Features
    @State private var hasParking = false
    @State private var hasFurniture = true
    @State private var hasAppliances = false
    @State private var hasEscrow = true
    @State private var selectedAmenities: Set<String> = []
    @State private var selectedRules: Set<String> = []
    @State private var petsAllowed = false
    @State private var smokingAllowed = false

    let allAmenities = ["Wi-Fi", "Кондиционер", "Посудомойка", "Стиральная машина", "Балкон",
                        "Паркинг", "Лифт", "Охрана", "Видеонаблюдение", "Детская площадка",
                        "Тренажёрный зал", "Бассейн", "Домофон", "Сауна"]
    let allRules = ["Без курения", "Без животных", "Тихий час с 23:00", "Не более 2 жильцов",
                    "Только долгосрочная аренда", "Без вечеринок"]
    let districts = ["Алмалинский район", "Медеуский район", "Бостандыкский район",
                     "Ауэзовский район", "Алатауский район", "Жетысуский район"]

    let steps = ["Основное", "Цена", "Удобства", "Правила", "Фото"]

    var isStepValid: Bool {
        switch step {
        case 0: return !title.isEmpty && !address.isEmpty && !area.isEmpty && !floor.isEmpty
        case 1: return !price.isEmpty && !depositAmount.isEmpty
        default: return true
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Step progress
                stepProgressBar

                ScrollView {
                    VStack(spacing: 0) {
                        if published {
                            successView
                        } else {
                            stepContent
                        }
                    }
                    .padding(20).padding(.bottom, 20)
                }

                if !published {
                    bottomBar
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Новое объявление")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if !published {
                        Button("Отмена") { dismiss() }
                    }
                }
            }
        }
    }

    // MARK: - Step Progress Bar
    var stepProgressBar: some View {
        VStack(spacing: 8) {
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Rectangle().fill(Color(.systemGray5)).frame(height: 3)
                    Rectangle().fill(Color(hex: "1ABC9C"))
                        .frame(width: g.size.width * CGFloat(step + 1) / CGFloat(steps.count), height: 3)
                        .animation(.easeInOut(duration: 0.3), value: step)
                }
            }.frame(height: 3)

            HStack(spacing: 0) {
                ForEach(0..<steps.count, id: \.self) { i in
                    VStack(spacing: 4) {
                        ZStack {
                            Circle()
                                .fill(i < step ? Color(hex: "1ABC9C") : (i == step ? Color(hex: "1A5276") : Color(.systemGray5)))
                                .frame(width: 28, height: 28)
                            if i < step {
                                Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundColor(.white)
                            } else {
                                Text("\(i+1)").font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(i == step ? .white : .secondary)
                            }
                        }
                        Text(steps[i]).font(.system(size: 10))
                            .foregroundColor(i == step ? Color(hex: "1A5276") : .secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .background(Color(.systemBackground))
        return Divider()
    }

    // MARK: - Step Content
    @ViewBuilder
    var stepContent: some View {
        switch step {
        case 0: basicInfoStep
        case 1: pricingStep
        case 2: amenitiesStep
        case 3: rulesStep
        case 4: photosStep
        default: EmptyView()
        }
    }

    // MARK: - Step 0: Basic Info
    var basicInfoStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            sectionHeader(icon: "doc.text.fill", title: "Основная информация", color: Color(hex: "1A5276"))

            inputField(label: "Название объявления *", placeholder: "Напр: 2-комн. квартира в ЖК Highvill", text: $title)

            inputField(label: "Точный адрес *", placeholder: "ул. Достык 20, кв. 45", text: $address)

            VStack(alignment: .leading, spacing: 8) {
                Text("Район *").font(.system(size: 14, weight: .medium)).foregroundColor(.secondary)
                Picker("Район", selection: $district) {
                    ForEach(districts, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.menu)
                .padding(12).background(Color(.systemBackground)).cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.systemGray4), lineWidth: 1))
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Количество комнат *").font(.system(size: 14, weight: .medium)).foregroundColor(.secondary)
                HStack(spacing: 0) {
                    ForEach([1, 2, 3, 4, 5], id: \.self) { r in
                        Button {
                            rooms = r
                        } label: {
                            Text(r == 5 ? "5+" : "\(r)")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(rooms == r ? .white : .primary)
                                .frame(maxWidth: .infinity).frame(height: 44)
                                .background(rooms == r ? Color(hex: "1A5276") : Color(.systemBackground))
                        }
                        .buttonStyle(PlainButtonStyle())
                        if r < 5 { Divider().frame(height: 44) }
                    }
                }
                .background(Color(.systemBackground)).cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.systemGray4), lineWidth: 1))
            }

            HStack(spacing: 12) {
                inputField(label: "Площадь (м²) *", placeholder: "65", text: $area, keyboard: .decimalPad)
                inputField(label: "Этаж *", placeholder: "8", text: $floor, keyboard: .numberPad)
                inputField(label: "Всего этажей", placeholder: "16", text: $totalFloors, keyboard: .numberPad)
            }

            HStack(spacing: 12) {
                inputField(label: "Год постройки", placeholder: "2020", text: $yearBuilt, keyboard: .numberPad)
                inputField(label: "Высота потолков (м)", placeholder: "2.7", text: $ceilingHeight, keyboard: .decimalPad)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Описание").font(.system(size: 14, weight: .medium)).foregroundColor(.secondary)
                ZStack(alignment: .topLeading) {
                    if description.isEmpty {
                        Text("Опишите квартиру: ремонт, мебель, инфраструктура рядом...")
                            .foregroundColor(.secondary).font(.system(size: 14)).padding(12)
                    }
                    TextEditor(text: $description).font(.system(size: 14))
                        .frame(height: 120).padding(8)
                        .opacity(description.isEmpty ? 0.01 : 1)
                }
                .background(Color(.systemBackground)).cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.systemGray4), lineWidth: 1))
            }
        }
    }

    // MARK: - Step 1: Pricing
    var pricingStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            sectionHeader(icon: "banknote.fill", title: "Цена и условия", color: Color(hex: "1ABC9C"))

            VStack(alignment: .leading, spacing: 8) {
                Text("Арендная плата (₸/мес) *").font(.system(size: 14, weight: .medium)).foregroundColor(.secondary)
                HStack {
                    TextField("350 000", text: $price).keyboardType(.numberPad).font(.system(size: 20, weight: .bold))
                    Text("₸/мес").foregroundColor(.secondary)
                }
                .padding(14).background(Color(.systemBackground)).cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: "1A5276"), lineWidth: 1.5))
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Страховой депозит (₸) *").font(.system(size: 14, weight: .medium)).foregroundColor(.secondary)
                HStack {
                    TextField("350 000", text: $depositAmount).keyboardType(.numberPad).font(.system(size: 18))
                    Text("₸").foregroundColor(.secondary)
                    if !depositAmount.isEmpty && !price.isEmpty {
                        Text("= \(String(format: "%.0f", (Double(depositAmount) ?? 0) / (Double(price) ?? 1))) мес.")
                            .font(.system(size: 12)).foregroundColor(Color(hex: "1ABC9C"))
                    }
                }
                .padding(14).background(Color(.systemBackground)).cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.systemGray4), lineWidth: 1))
                Text("Обычно = 1 месяц аренды").font(.system(size: 12)).foregroundColor(.secondary)
            }

            // Escrow toggle
            Toggle(isOn: $hasEscrow) {
                HStack(spacing: 10) {
                    Image(systemName: "lock.shield.fill").foregroundColor(Color(hex: "1ABC9C"))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Эскроу-защита депозита").font(.system(size: 14, weight: .medium))
                        Text("Депозит хранится в SafeRent — это доверие арендаторов").font(.system(size: 12)).foregroundColor(.secondary)
                    }
                }
            }
            .tint(Color(hex: "1ABC9C"))
            .padding(14).background(Color(.systemBackground)).cornerRadius(12)

            // Rental period
            VStack(alignment: .leading, spacing: 12) {
                Text("Срок аренды (месяцев)").font(.system(size: 14, weight: .medium)).foregroundColor(.secondary)
                HStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Минимум: \(minMonths) мес.").font(.system(size: 13))
                        Slider(value: Binding(get: { Double(minMonths) }, set: { minMonths = Int($0) }),
                               in: 1...12, step: 1)
                            .accentColor(Color(hex: "1A5276"))
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Максимум: \(maxMonths) мес.").font(.system(size: 13))
                        Slider(value: Binding(get: { Double(maxMonths) }, set: { maxMonths = max(Int($0), minMonths) }),
                               in: 1...36, step: 1)
                            .accentColor(Color(hex: "1A5276"))
                    }
                }
                HStack {
                    Capsule().fill(Color(hex: "EAF0F6")).frame(height: 6).overlay(
                        GeometryReader { g in
                            Capsule().fill(Color(hex: "1A5276"))
                                .frame(width: g.size.width * CGFloat(minMonths) / 36.0)
                        }
                    )
                }
            }
            .padding(14).background(Color(.systemBackground)).cornerRadius(12)

            // Utilities
            VStack(spacing: 10) {
                Toggle("Коммунальные услуги включены", isOn: $utilitiesIncluded).tint(Color(hex: "1A5276"))
                Divider()
                Toggle("Интернет включён", isOn: $internetIncluded).tint(Color(hex: "1A5276"))
            }
            .padding(14).background(Color(.systemBackground)).cornerRadius(12)

            // Additional features
            VStack(spacing: 10) {
                ToggleRow(icon: "car.fill", label: "Паркинг", isOn: $hasParking)
                Divider()
                ToggleRow(icon: "sofa.fill", label: "С мебелью", isOn: $hasFurniture)
                Divider()
                ToggleRow(icon: "washer.fill", label: "Бытовая техника", isOn: $hasAppliances)
            }
            .padding(14).background(Color(.systemBackground)).cornerRadius(12)
        }
    }

    // MARK: - Step 2: Amenities
    var amenitiesStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            sectionHeader(icon: "star.fill", title: "Удобства и особенности", color: Color(hex: "9B59B6"))

            Text("Выберите все доступные удобства").font(.system(size: 14)).foregroundColor(.secondary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(allAmenities, id: \.self) { amenity in
                    AmenityToggleCard(
                        label: amenity,
                        isSelected: selectedAmenities.contains(amenity)
                    ) {
                        if selectedAmenities.contains(amenity) {
                            selectedAmenities.remove(amenity)
                        } else {
                            selectedAmenities.insert(amenity)
                        }
                    }
                }
            }

            Text("\(selectedAmenities.count) удобств выбрано")
                .font(.system(size: 13)).foregroundColor(Color(hex: "1ABC9C"))
                .padding(10).background(Color(hex: "E8F8F5")).cornerRadius(8)
        }
    }

    // MARK: - Step 3: Rules
    var rulesStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            sectionHeader(icon: "list.clipboard.fill", title: "Правила проживания", color: Color(hex: "E67E22"))

            VStack(spacing: 10) {
                HStack(spacing: 0) {
                    Button { petsAllowed = false } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "xmark.circle.fill").font(.system(size: 14))
                            Text("Без животных")
                        }
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(!petsAllowed ? .white : .primary)
                        .frame(maxWidth: .infinity).frame(height: 44)
                        .background(!petsAllowed ? Color.red.opacity(0.8) : Color(.systemGray6))
                    }
                    .buttonStyle(PlainButtonStyle())

                    Button { petsAllowed = true } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill").font(.system(size: 14))
                            Text("Можно с питомцами")
                        }
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(petsAllowed ? .white : .primary)
                        .frame(maxWidth: .infinity).frame(height: 44)
                        .background(petsAllowed ? Color(hex: "1ABC9C") : Color(.systemGray6))
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .cornerRadius(12)

                HStack(spacing: 0) {
                    Button { smokingAllowed = false } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "smoke.fill").font(.system(size: 14))
                            Text("Без курения")
                        }
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(!smokingAllowed ? .white : .primary)
                        .frame(maxWidth: .infinity).frame(height: 44)
                        .background(!smokingAllowed ? Color.red.opacity(0.8) : Color(.systemGray6))
                    }
                    .buttonStyle(PlainButtonStyle())

                    Button { smokingAllowed = true } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill").font(.system(size: 14))
                            Text("Разрешено курить")
                        }
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(smokingAllowed ? .white : .primary)
                        .frame(maxWidth: .infinity).frame(height: 44)
                        .background(smokingAllowed ? Color(hex: "1A5276") : Color(.systemGray6))
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .cornerRadius(12)
            }

            Text("Дополнительные правила").font(.system(size: 15, weight: .semibold))
            VStack(spacing: 8) {
                ForEach(allRules, id: \.self) { rule in
                    Button {
                        if selectedRules.contains(rule) { selectedRules.remove(rule) }
                        else { selectedRules.insert(rule) }
                    } label: {
                        HStack {
                            Image(systemName: selectedRules.contains(rule) ? "checkmark.square.fill" : "square")
                                .font(.system(size: 20))
                                .foregroundColor(selectedRules.contains(rule) ? Color(hex: "1A5276") : .gray)
                            Text(rule).font(.system(size: 14)).foregroundColor(.primary)
                            Spacer()
                        }
                        .padding(12).background(Color(.systemBackground)).cornerRadius(10)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }

    // MARK: - Step 4: Photos
    var photosStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            sectionHeader(icon: "camera.fill", title: "Фотографии", color: Color(hex: "3498DB"))

            Text("Хорошие фотографии — ключ к быстрой сдаче. Добавьте как минимум 4 фото.")
                .font(.system(size: 14)).foregroundColor(.secondary)

            // Photo grid mock
            let rooms = ["Гостиная", "Спальня", "Кухня", "Санузел", "Балкон", "Вид из окна"]
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(rooms, id: \.self) { room in
                    VStack(spacing: 6) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10).fill(Color(.systemGray6)).frame(height: 90)
                            VStack(spacing: 4) {
                                Image(systemName: "camera.fill").font(.system(size: 20)).foregroundColor(.secondary)
                                Text(room).font(.system(size: 10)).foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }

            // AI hint
            HStack(spacing: 10) {
                Image(systemName: "sparkles").font(.system(size: 20)).foregroundColor(Color(hex: "9B59B6"))
                VStack(alignment: .leading, spacing: 3) {
                    Text("AI анализ фотографий").font(.system(size: 13, weight: .semibold))
                    Text("Наш AI проверит фото и поможет выявить несоответствия для акта осмотра").font(.system(size: 12)).foregroundColor(.secondary)
                }
            }
            .padding(14).background(Color(hex: "F5EEF8")).cornerRadius(12)

            // Preview summary
            VStack(alignment: .leading, spacing: 10) {
                Text("Предварительный просмотр").font(.system(size: 15, weight: .semibold))
                Divider()
                SummaryRow(label: "Название", value: title.isEmpty ? "—" : title)
                SummaryRow(label: "Адрес", value: address.isEmpty ? "—" : address)
                SummaryRow(label: "Комнат", value: "\(rooms)")
                SummaryRow(label: "Площадь", value: area.isEmpty ? "—" : "\(area) м²")
                SummaryRow(label: "Цена", value: price.isEmpty ? "—" : "\(price) ₸/мес")
                SummaryRow(label: "Депозит", value: depositAmount.isEmpty ? "—" : "\(depositAmount) ₸")
                SummaryRow(label: "Срок", value: "\(minMonths)–\(maxMonths) мес.")
                SummaryRow(label: "Удобства", value: "\(selectedAmenities.count) выбрано")
                SummaryRow(label: "Эскроу", value: hasEscrow ? "✓ Да" : "Нет")
            }
            .padding(14).background(Color(.systemGray6)).cornerRadius(12)
        }
    }

    // MARK: - Success View
    var successView: some View {
        VStack(spacing: 24) {
            Spacer().frame(height: 40)
            ZStack {
                Circle().fill(Color(hex: "E8F8F5")).frame(width: 110, height: 110)
                Image(systemName: "checkmark.circle.fill").font(.system(size: 60)).foregroundColor(Color(hex: "1ABC9C"))
            }
            Text("Объявление опубликовано!").font(.system(size: 24, weight: .bold))
            Text("Ваше объявление появится в результатах поиска для арендаторов.")
                .font(.system(size: 15)).foregroundColor(.secondary).multilineTextAlignment(.center)

            VStack(spacing: 8) {
                SummaryRow(label: "Название", value: title)
                SummaryRow(label: "Цена", value: "\(price) ₸/мес")
                SummaryRow(label: "Депозит", value: "\(depositAmount) ₸")
            }
            .padding(14).background(Color(.systemGray6)).cornerRadius(14)

            Button("Перейти к объектам") { dismiss() }
                .font(.system(size: 16, weight: .semibold)).foregroundColor(.white)
                .frame(maxWidth: .infinity).frame(height: 52).background(Color(hex: "1ABC9C")).cornerRadius(14)
        }
    }

    // MARK: - Bottom Bar
    var bottomBar: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: 12) {
                if step > 0 {
                    Button("Назад") { withAnimation { step -= 1 } }
                        .frame(width: 80).frame(height: 50)
                        .background(Color(.systemGray6)).cornerRadius(12)
                }
                Button(step < steps.count - 1 ? "Далее →" : "Опубликовать") {
                    if step < steps.count - 1 {
                        withAnimation { step += 1 }
                    } else {
                        publishApartment()
                    }
                }
                .font(.system(size: 16, weight: .semibold)).foregroundColor(.white)
                .frame(maxWidth: .infinity).frame(height: 50)
                .background(isStepValid ? Color(hex: "1ABC9C") : Color.gray).cornerRadius(12)
                .disabled(!isStepValid)
            }
            .padding(.horizontal, 20).padding(.vertical, 12)
            .background(Color(.systemBackground))
        }
    }

    // MARK: - Helpers
    func sectionHeader(icon: String, title: String, color: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).font(.system(size: 20)).foregroundColor(color)
            Text(title).font(.system(size: 18, weight: .bold))
        }
    }

    func inputField(label: String, placeholder: String, text: Binding<String>, keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).font(.system(size: 14, weight: .medium)).foregroundColor(.secondary)
            TextField(placeholder, text: text)
                .keyboardType(keyboard)
                .padding(12)
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.systemGray4), lineWidth: 1))
        }
    }

    private func publishApartment() {
        let images: [ApartmentImage] = [
            ApartmentImage(systemIcon: "sofa.fill", colorHex: "E8D5B7", label: "Гостиная"),
            ApartmentImage(systemIcon: "bed.double.fill", colorHex: "B7D3E8", label: "Спальня"),
            ApartmentImage(systemIcon: "fork.knife", colorHex: "D5E8B7", label: "Кухня"),
        ]
        let apt = Apartment(
            title: title, address: address, district: district, city: "Алматы",
            price: Int(price.replacingOccurrences(of: " ", with: "")) ?? 0,
            rooms: rooms,
            area: Double(area.replacingOccurrences(of: ",", with: ".")) ?? 0,
            floor: Int(floor) ?? 1,
            totalFloors: Int(totalFloors) ?? 1,
            isVerified: false, safetyScore: 80,
            hasEscrow: hasEscrow, hasAI: false,
            description: description.isEmpty ? "Квартира в хорошем состоянии." : description,
            landlordId: appState.currentUser.id,
            landlordName: appState.currentUser.name,
            landlordPhone: appState.currentUser.phone,
            landlordRating: appState.currentUser.rating,
            status: .available,
            amenities: Array(selectedAmenities),
            rules: Array(selectedRules) + (petsAllowed ? [] : ["Без животных"]) + (smokingAllowed ? [] : ["Без курения"]),
            depositAmount: Int(depositAmount.replacingOccurrences(of: " ", with: "")) ?? 0,
            minRentalMonths: minMonths, maxRentalMonths: maxMonths,
            availableFrom: Date(),
            images: images,
            yearBuilt: Int(yearBuilt) ?? 2020,
            ceilingHeight: Double(ceilingHeight.replacingOccurrences(of: ",", with: ".")) ?? 2.7,
            hasParking: hasParking, hasFurniture: hasFurniture, hasAppliances: hasAppliances,
            internetIncluded: internetIncluded, utilitiesIncluded: utilitiesIncluded,
            views: 0, favorites: 0
        )
        appState.addApartment(apt)
        withAnimation { published = true }
    }
}

struct AmenityToggleCard: View {
    let label: String; let isSelected: Bool; let onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 16))
                    .foregroundColor(isSelected ? Color(hex: "1A5276") : .gray)
                Text(label).font(.system(size: 13)).foregroundColor(.primary)
                Spacer()
            }
            .padding(10)
            .background(isSelected ? Color(hex: "EAF0F6") : Color(.systemBackground))
            .cornerRadius(10)
            .overlay(RoundedRectangle(cornerRadius: 10)
                .stroke(isSelected ? Color(hex: "1A5276") : Color(.systemGray4), lineWidth: 1))
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ToggleRow: View {
    let icon: String; let label: String; @Binding var isOn: Bool
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 16)).foregroundColor(Color(hex: "1A5276"))
                .frame(width: 24)
            Text(label).font(.system(size: 14))
            Spacer()
            Toggle("", isOn: $isOn).labelsHidden().tint(Color(hex: "1A5276"))
        }
    }
}
