import SwiftUI

struct ContractsView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedContract: RentalContract?

    var isLandlord: Bool { appState.currentUser.role == .landlord }

    var pendingContracts: [RentalContract] {
        appState.myContracts.filter { $0.status == .pendingLandlord || $0.status == .pendingTenant }
    }
    var activeContracts: [RentalContract] {
        appState.myContracts.filter { $0.status == .active }
    }
    var otherContracts: [RentalContract] {
        appState.myContracts.filter { $0.status != .active && $0.status != .pendingLandlord && $0.status != .pendingTenant }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if !pendingContracts.isEmpty {
                        contractSection(title: "⚡️ Ожидают подписи", contracts: pendingContracts, urgent: true)
                    }
                    if !activeContracts.isEmpty {
                        contractSection(title: "Активные договоры", contracts: activeContracts, urgent: false)
                    }
                    if !otherContracts.isEmpty {
                        contractSection(title: "Завершённые", contracts: otherContracts, urgent: false)
                    }
                    if appState.myContracts.isEmpty {
                        emptyState
                    }
                }
                .padding(16)
                .padding(.bottom, 20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Договоры")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    func contractSection(title: String, contracts: [RentalContract], urgent: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.system(size: 16, weight: .semibold))
                .foregroundColor(urgent ? Color(hex: "E67E22") : .primary)

            ForEach(contracts) { contract in
                NavigationLink(destination: ContractDetailView(contract: contract)) {
                    ContractCard(contract: contract, isLandlord: isLandlord)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }

    var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text").font(.system(size: 48)).foregroundColor(.secondary)
            Text("Нет договоров").font(.system(size: 18, weight: .semibold))
            Text(isLandlord ? "Когда жилец подаст заявку и вы её одобрите, здесь появится договор"
                           : "Когда вы подадите заявку на аренду, здесь появится договор")
                .font(.system(size: 14)).foregroundColor(.secondary).multilineTextAlignment(.center)
        }
        .padding(40)
    }
}

struct ContractCard: View {
    let contract: RentalContract
    let isLandlord: Bool

    var needsMySignature: Bool {
        isLandlord ? (!contract.landlordSigned && contract.status == .pendingLandlord)
                   : (!contract.tenantSigned && contract.status == .pendingTenant)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(contract.contractNumber).font(.system(size: 12)).foregroundColor(.secondary)
                    Text(contract.apartmentTitle).font(.system(size: 15, weight: .semibold)).lineLimit(2)
                }
                Spacer()
                Label(contract.status.rawValue, systemImage: contract.status.icon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(contract.status.color)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(contract.status.color.opacity(0.12))
                    .cornerRadius(8)
            }

            Divider()

            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(isLandlord ? "Арендатор" : "Арендодатель").font(.system(size: 11)).foregroundColor(.secondary)
                    Text(isLandlord ? contract.tenant : contract.landlord).font(.system(size: 13, weight: .medium))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text("Период").font(.system(size: 11)).foregroundColor(.secondary)
                    Text("\(formatDate(contract.startDate)) – \(formatDate(contract.endDate))").font(.system(size: 12, weight: .medium))
                }
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Ежемесячно").font(.system(size: 11)).foregroundColor(.secondary)
                    Text("\(formatPrice(contract.monthlyPayment)) ₸").font(.system(size: 16, weight: .bold))
                }
                Spacer()
                // Signature status
                HStack(spacing: 10) {
                    SignaturePill(name: "А", signed: contract.landlordSigned, label: "Арендодатель")
                    SignaturePill(name: "Т", signed: contract.tenantSigned, label: "Арендатор")
                }
            }

            if needsMySignature {
                HStack(spacing: 6) {
                    Image(systemName: "pen.circle.fill").font(.system(size: 14)).foregroundColor(Color(hex: "F5A623"))
                    Text("Требуется ваша подпись").font(.system(size: 13, weight: .medium)).foregroundColor(Color(hex: "E67E22"))
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(hex: "FEF9E7")).cornerRadius(8)
            }
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(needsMySignature ? Color(hex: "F5A623") : Color.clear, lineWidth: 1.5))
    }
}

struct SignaturePill: View {
    let name: String; let signed: Bool; let label: String
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: signed ? "checkmark.circle.fill" : "clock.fill")
                .font(.system(size: 11))
                .foregroundColor(signed ? Color(hex: "1ABC9C") : Color(.systemGray3))
            Text(label).font(.system(size: 11))
                .foregroundColor(signed ? Color(hex: "1ABC9C") : .secondary)
        }
    }
}

// MARK: - Contract Detail View
struct ContractDetailView: View {
    @EnvironmentObject var appState: AppState
    let contract: RentalContract
    @State private var showSignSheet = false
    @State private var showUtilities = false
    @State private var showInspection = false

    var isLandlord: Bool { appState.currentUser.role == .landlord }
    var canSign: Bool {
        isLandlord ? (!contract.landlordSigned) : (!contract.tenantSigned)
    }
    var currentContract: RentalContract {
        appState.contracts.first(where: { $0.id == contract.id }) ?? contract
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                contractHeader
                signaturesCard
                contractBody
                actionButtons
            }
            .padding(16).padding(.bottom, 30)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Договор \(contract.contractNumber)")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showSignSheet) { SignContractSheet(contract: currentContract) }
        .sheet(isPresented: $showUtilities) { UtilityPaymentsView(contract: contract) }
        .sheet(isPresented: $showInspection) { InspectionView(contract: contract) }
    }

    var contractHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(currentContract.status.rawValue, systemImage: currentContract.status.icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(currentContract.status.color)
                    .cornerRadius(8)
                Spacer()
                Text(contract.contractNumber).font(.system(size: 13)).foregroundColor(.secondary)
            }

            Text(contract.apartmentTitle).font(.system(size: 19, weight: .bold))
            Text(contract.apartmentAddress).font(.system(size: 13)).foregroundColor(.secondary)

            Divider()

            HStack(spacing: 0) {
                ContractStatCell(label: "Аренда", value: "\(formatPrice(contract.monthlyPayment)) ₸/мес")
                Divider().frame(height: 36)
                ContractStatCell(label: "Депозит", value: "\(formatPrice(contract.deposit)) ₸")
                Divider().frame(height: 36)
                ContractStatCell(label: "Статус депозита", value: contract.depositStatus.rawValue)
            }
        }
        .padding(16).background(Color(.systemBackground)).cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 6)
    }

    var signaturesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Подписи сторон").font(.system(size: 16, weight: .semibold))
            Divider()
            SignatureStatusRow(role: "Арендодатель", name: currentContract.landlord,
                               signed: currentContract.landlordSigned, signedAt: currentContract.landlordSignedAt)
            Divider()
            SignatureStatusRow(role: "Арендатор", name: currentContract.tenant,
                               signed: currentContract.tenantSigned, signedAt: currentContract.tenantSignedAt)

            if canSign {
                Button { showSignSheet = true } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "pencil.and.signature").font(.system(size: 16))
                        Text("Подписать договор").font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundColor(.white).frame(maxWidth: .infinity).frame(height: 48)
                    .background(Color(hex: "1A5276")).cornerRadius(12)
                }
            }
        }
        .padding(16).background(Color(.systemBackground)).cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 6)
    }

    var contractBody: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Содержание договора").font(.system(size: 16, weight: .semibold))

            ContractClause(num: "1", title: "Предмет договора",
                           text: "Арендодатель \(contract.landlord) передаёт Арендатору \(contract.tenant) во временное пользование жилое помещение по адресу: \(contract.apartmentAddress).")
            ContractClause(num: "2", title: "Срок аренды",
                           text: "Договор заключён с \(formatDate(contract.startDate)) по \(formatDate(contract.endDate)). Срок аренды составляет \(monthsBetween(contract.startDate, contract.endDate)) месяцев.")
            ContractClause(num: "3", title: "Арендная плата",
                           text: "Ежемесячная арендная плата составляет \(formatPrice(contract.monthlyPayment)) тенге. Оплата производится до 5 числа каждого месяца. Коммунальные услуги \(contract.utilitiesIncluded ? "включены" : "оплачиваются отдельно").")
            ContractClause(num: "4", title: "Обеспечительный депозит",
                           text: "Арендатор вносит обеспечительный депозит \(formatPrice(contract.deposit)) тенге на эскроу-счёт SafeRent. Депозит возвращается после окончания аренды при отсутствии претензий.")
            ContractClause(num: "5", title: "Правила проживания",
                           text: "Животные: \(contract.petsAllowed ? "разрешены" : "запрещены"). Курение: \(contract.smokingAllowed ? "разрешено" : "запрещено"). Тихий час: с \(contract.noiseHoursStart):00 до \(contract.noiseHoursEnd):00.")
            if !contract.specialConditions.isEmpty {
                ContractClause(num: "6", title: "Особые условия", text: contract.specialConditions)
            }
            ContractClause(num: "7", title: "Электронная подпись",
                           text: "Настоящий договор подписывается электронной подписью сторон в соответствии с Законом РК «Об электронном документе и электронной цифровой подписи».")
        }
        .padding(16).background(Color(.systemBackground)).cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 6)
    }

    var actionButtons: some View {
        VStack(spacing: 10) {
            if currentContract.status == .active {
                Button { showUtilities = true } label: {
                    HStack {
                        Image(systemName: "bolt.fill").foregroundColor(Color(hex: "F5A623"))
                        Text("Коммунальные платежи").font(.system(size: 15, weight: .medium))
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(.secondary)
                    }
                    .padding(14).background(Color(.systemBackground)).cornerRadius(12)
                    .shadow(color: .black.opacity(0.05), radius: 4)
                }
                .buttonStyle(PlainButtonStyle())

                Button { showInspection = true } label: {
                    HStack {
                        Image(systemName: "checklist").foregroundColor(Color(hex: "3498DB"))
                        Text("Акт осмотра квартиры").font(.system(size: 15, weight: .medium))
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(.secondary)
                    }
                    .padding(14).background(Color(.systemBackground)).cornerRadius(12)
                    .shadow(color: .black.opacity(0.05), radius: 4)
                }
                .buttonStyle(PlainButtonStyle())
            }

            Button { } label: {
                HStack {
                    Image(systemName: "arrow.down.circle.fill").foregroundColor(Color(hex: "1A5276"))
                    Text("Скачать PDF").font(.system(size: 15, weight: .medium))
                    Spacer()
                    Image(systemName: "chevron.right").foregroundColor(.secondary)
                }
                .padding(14).background(Color(.systemBackground)).cornerRadius(12)
                .shadow(color: .black.opacity(0.05), radius: 4)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }

    func monthsBetween(_ start: Date, _ end: Date) -> Int {
        Calendar.current.dateComponents([.month], from: start, to: end).month ?? 0
    }
}

struct ContractStatCell: View {
    let label: String; let value: String
    var body: some View {
        VStack(spacing: 3) {
            Text(label).font(.system(size: 11)).foregroundColor(.secondary)
            Text(value).font(.system(size: 12, weight: .semibold)).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

struct ContractClause: View {
    let num: String; let title: String; let text: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("\(num). \(title)").font(.system(size: 14, weight: .semibold)).foregroundColor(Color(hex: "1A5276"))
            Text(text).font(.system(size: 13)).foregroundColor(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        Divider()
    }
}

struct SignatureStatusRow: View {
    let role: String; let name: String; let signed: Bool; let signedAt: Date?
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(role).font(.system(size: 12)).foregroundColor(.secondary)
                Text(name).font(.system(size: 14, weight: .medium))
            }
            Spacer()
            if signed {
                VStack(alignment: .trailing, spacing: 2) {
                    HStack(spacing: 5) {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(Color(hex: "1ABC9C"))
                        Text("Подписано").font(.system(size: 13, weight: .medium)).foregroundColor(Color(hex: "1ABC9C"))
                    }
                    if let at = signedAt {
                        Text(formatDate(at, format: "dd.MM.yyyy HH:mm")).font(.system(size: 11)).foregroundColor(.secondary)
                    }
                }
            } else {
                HStack(spacing: 5) {
                    Image(systemName: "clock.fill").foregroundColor(Color(hex: "F5A623"))
                    Text("Ожидает").font(.system(size: 13)).foregroundColor(Color(hex: "F5A623"))
                }
            }
        }
    }
}

// MARK: - Sign Contract Sheet
struct SignContractSheet: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    let contract: RentalContract

    @State private var agreed = false
    @State private var signing = false
    @State private var signed = false
    var isLandlord: Bool { appState.currentUser.role == .landlord }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if signed {
                        successView
                    } else {
                        pendingView
                    }
                }
                .padding(20)
            }
            .navigationTitle(signed ? "Договор подписан" : "Подписание договора")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !signed {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Отмена") { dismiss() }
                    }
                }
            }
        }
    }

    var pendingView: some View {
        VStack(spacing: 20) {
            // Identity card
            VStack(spacing: 10) {
                ZStack {
                    Circle().fill(Color(hex: "EAF0F6")).frame(width: 72, height: 72)
                    Text(String(appState.currentUser.name.prefix(1)))
                        .font(.system(size: 32, weight: .bold)).foregroundColor(Color(hex: "1A5276"))
                }
                Text(appState.currentUser.name).font(.system(size: 18, weight: .bold))
                Text(isLandlord ? "Арендодатель" : "Арендатор").font(.system(size: 13)).foregroundColor(.secondary)
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill").foregroundColor(Color(hex: "1ABC9C"))
                    Text("Верифицирован через eGov").font(.system(size: 12)).foregroundColor(Color(hex: "1ABC9C"))
                }
            }
            .padding(20).background(Color(.systemGray6)).cornerRadius(14)

            // Contract summary
            VStack(alignment: .leading, spacing: 10) {
                Text("Договор аренды").font(.system(size: 16, weight: .bold))
                Text(contract.contractNumber).font(.system(size: 12)).foregroundColor(.secondary)
                Divider()
                SummaryRow(label: "Объект", value: contract.apartmentTitle)
                SummaryRow(label: "Адрес", value: contract.apartmentAddress)
                SummaryRow(label: "Арендодатель", value: contract.landlord)
                SummaryRow(label: "Арендатор", value: contract.tenant)
                SummaryRow(label: "Срок", value: "\(formatDate(contract.startDate)) — \(formatDate(contract.endDate))")
                SummaryRow(label: "Ежемесячно", value: "\(formatPrice(contract.monthlyPayment)) ₸")
                SummaryRow(label: "Депозит", value: "\(formatPrice(contract.deposit)) ₸")
            }
            .padding(16).background(Color(.systemGray6)).cornerRadius(14)

            // Agreement checkbox
            Button { agreed.toggle() } label: {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: agreed ? "checkmark.square.fill" : "square")
                        .font(.system(size: 22))
                        .foregroundColor(agreed ? Color(hex: "1A5276") : .gray)
                    Text("Я прочитал(а) и согласен(на) с условиями договора аренды. Подтверждаю, что подпись является юридически значимой согласно законодательству РК.")
                        .font(.system(size: 14)).foregroundColor(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .buttonStyle(PlainButtonStyle())

            Button(action: signContract) {
                if signing {
                    ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    HStack(spacing: 8) {
                        Image(systemName: "pencil.and.signature")
                        Text("Подписать договор")
                    }
                    .font(.system(size: 16, weight: .semibold))
                }
            }
            .foregroundColor(.white).frame(maxWidth: .infinity).frame(height: 54)
            .background(agreed ? Color(hex: "1A5276") : Color.gray).cornerRadius(14)
            .disabled(!agreed || signing)
        }
    }

    var successView: some View {
        VStack(spacing: 24) {
            Spacer().frame(height: 40)
            ZStack {
                Circle().fill(Color(hex: "E8F8F5")).frame(width: 110, height: 110)
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60)).foregroundColor(Color(hex: "1ABC9C"))
            }
            Text("Подпись добавлена!").font(.system(size: 24, weight: .bold))
            Text(isLandlord
                 ? "Договор подписан с вашей стороны. Арендатор получит уведомление."
                 : "Договор подписан с вашей стороны. Арендодатель получит уведомление.")
                .font(.system(size: 15)).foregroundColor(.secondary).multilineTextAlignment(.center)

            Button("Готово") { dismiss() }
                .font(.system(size: 16, weight: .semibold)).foregroundColor(.white)
                .frame(maxWidth: .infinity).frame(height: 52)
                .background(Color(hex: "1ABC9C")).cornerRadius(14)
        }
    }

    private func signContract() {
        signing = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            if isLandlord {
                appState.signContractAsLandlord(contract.id)
            } else {
                appState.signContractAsTenant(contract.id)
            }
            signing = false
            withAnimation { signed = true }
        }
    }
}

// MARK: - Utility Payments View
struct UtilityPaymentsView: View {
    @EnvironmentObject var appState: AppState
    let contract: RentalContract
    @State private var payments: [UtilityPayment]
    @Environment(\.dismiss) var dismiss

    init(contract: RentalContract) {
        self.contract = contract
        _payments = State(initialValue: UtilityPayment.sampleData(contractId: contract.id, monthlyPayment: contract.monthlyPayment))
    }

    var totalUnpaid: Int { payments.filter { !$0.isPaid }.reduce(0) { $0 + $1.amount } }
    var totalPaid: Int { payments.filter { $0.isPaid }.reduce(0) { $0 + $1.amount } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Summary
                    HStack(spacing: 12) {
                        PaymentSummaryCard(title: "К оплате", amount: totalUnpaid, color: Color(hex: "E67E22"), icon: "exclamationmark.circle.fill")
                        PaymentSummaryCard(title: "Оплачено", amount: totalPaid, color: Color(hex: "1ABC9C"), icon: "checkmark.circle.fill")
                    }
                    .padding(.horizontal, 16)

                    // Pay all
                    if totalUnpaid > 0 {
                        Button {
                            for i in payments.indices { if !payments[i].isPaid { payments[i].isPaid = true; payments[i].paidAt = Date() } }
                        } label: {
                            HStack {
                                Image(systemName: "creditcard.fill")
                                Text("Оплатить всё — \(formatPrice(totalUnpaid)) ₸")
                            }
                            .font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
                            .frame(maxWidth: .infinity).frame(height: 50)
                            .background(Color(hex: "1A5276")).cornerRadius(14)
                        }
                        .padding(.horizontal, 16)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Март 2026").font(.system(size: 16, weight: .semibold)).padding(.horizontal, 16)
                        ForEach(payments.indices, id: \.self) { i in
                            PaymentRow(payment: payments[i]) {
                                payments[i].isPaid = true
                                payments[i].paidAt = Date()
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                }
                .padding(.vertical, 16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Платежи")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Закрыть") { dismiss() } }
            }
        }
    }
}

struct PaymentSummaryCard: View {
    let title: String; let amount: Int; let color: Color; let icon: String
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 22)).foregroundColor(color)
            Text(title).font(.system(size: 12)).foregroundColor(.secondary)
            Text("\(formatPrice(amount)) ₸").font(.system(size: 16, weight: .bold)).foregroundColor(color)
        }
        .frame(maxWidth: .infinity).padding(14)
        .background(color.opacity(0.08)).cornerRadius(12)
    }
}

struct PaymentRow: View {
    let payment: UtilityPayment; let onPay: () -> Void
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(payment.isPaid ? Color(hex: "E8F8F5") : Color(hex: "FEF9E7"))
                    .frame(width: 46, height: 46)
                Image(systemName: payment.icon)
                    .font(.system(size: 19))
                    .foregroundColor(payment.isPaid ? Color(hex: "1ABC9C") : Color(hex: "F5A623"))
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(payment.title).font(.system(size: 14, weight: .medium))
                Text(payment.periodLabel).font(.system(size: 11)).foregroundColor(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text("\(formatPrice(payment.amount)) ₸").font(.system(size: 14, weight: .semibold))
                if payment.isPaid {
                    HStack(spacing: 3) {
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 10)).foregroundColor(Color(hex: "1ABC9C"))
                        Text("Оплачено").font(.system(size: 11)).foregroundColor(Color(hex: "1ABC9C"))
                    }
                } else {
                    Button("Оплатить", action: onPay)
                        .font(.system(size: 12, weight: .semibold)).foregroundColor(.white)
                        .padding(.horizontal, 12).padding(.vertical, 5)
                        .background(Color(hex: "1A5276")).cornerRadius(8)
                }
            }
        }
        .padding(12)
        .background(Color(.systemBackground)).cornerRadius(12)
        .shadow(color: .black.opacity(0.04), radius: 4)
    }
}

// MARK: - Inspection View
struct InspectionView: View {
    @EnvironmentObject var appState: AppState
    let contract: RentalContract
    @Environment(\.dismiss) var dismiss
    @State private var items: [InspectionItem] = [
        InspectionItem(roomName: "Гостиная", condition: .good, notes: "", hasPhoto: false),
        InspectionItem(roomName: "Спальня", condition: .good, notes: "", hasPhoto: false),
        InspectionItem(roomName: "Кухня", condition: .good, notes: "", hasPhoto: false),
        InspectionItem(roomName: "Санузел", condition: .good, notes: "", hasPhoto: false),
        InspectionItem(roomName: "Балкон", condition: .good, notes: "", hasPhoto: false),
    ]

    var avgScore: Double {
        Double(items.map { $0.condition.score }.reduce(0, +)) / Double(items.count)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Score
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Общее состояние").font(.system(size: 14)).foregroundColor(.secondary)
                            Text(String(format: "%.1f / 5.0", avgScore)).font(.system(size: 28, weight: .bold)).foregroundColor(Color(hex: "1A5276"))
                        }
                        Spacer()
                        ZStack {
                            Circle().stroke(Color(.systemGray5), lineWidth: 6).frame(width: 70, height: 70)
                            Circle().trim(from: 0, to: avgScore / 5.0)
                                .stroke(Color(hex: "1ABC9C"), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                                .frame(width: 70, height: 70).rotationEffect(.degrees(-90))
                        }
                    }
                    .padding(16).background(Color(.systemBackground)).cornerRadius(14)
                    .shadow(color: .black.opacity(0.05), radius: 6)

                    ForEach(items.indices, id: \.self) { i in
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text(items[i].roomName).font(.system(size: 16, weight: .semibold))
                                Spacer()
                                Text(items[i].condition.rawValue)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(items[i].condition.color)
                                    .padding(.horizontal, 10).padding(.vertical, 4)
                                    .background(items[i].condition.color.opacity(0.12)).cornerRadius(8)
                            }

                            // Condition picker
                            HStack(spacing: 6) {
                                ForEach(ItemCondition.allCases, id: \.self) { cond in
                                    Button {
                                        items[i].condition = cond
                                    } label: {
                                        Circle().fill(items[i].condition == cond ? cond.color : Color(.systemGray5))
                                            .frame(width: 24, height: 24)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                                Spacer()
                                Button {
                                    items[i].hasPhoto.toggle()
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: items[i].hasPhoto ? "camera.fill" : "camera")
                                            .font(.system(size: 14))
                                        Text(items[i].hasPhoto ? "Фото добавлено" : "Добавить фото")
                                            .font(.system(size: 12))
                                    }
                                    .foregroundColor(items[i].hasPhoto ? Color(hex: "1ABC9C") : .secondary)
                                }
                            }

                            TextField("Замечания...", text: $items[i].notes)
                                .font(.system(size: 13))
                                .padding(10).background(Color(.systemGray6)).cornerRadius(8)
                        }
                        .padding(14).background(Color(.systemBackground)).cornerRadius(14)
                        .shadow(color: .black.opacity(0.04), radius: 4)
                    }

                    Button("Сохранить акт осмотра") { dismiss() }
                        .font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
                        .frame(maxWidth: .infinity).frame(height: 50)
                        .background(Color(hex: "1A5276")).cornerRadius(14)
                        .padding(.bottom, 16)
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Акт осмотра")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Закрыть") { dismiss() } }
            }
        }
    }
}
