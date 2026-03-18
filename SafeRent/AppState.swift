import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var appPhase: AppPhase = .splash
    @Published var isLoggedIn: Bool = false
    @Published var hasSeenOnboarding: Bool = false
    @Published var currentUser: AppUser = AppUser.sampleRenter
    @Published var selectedRole: UserRole = .renter

    @Published var apartments: [Apartment] = Apartment.sampleData
    @Published var contracts: [RentalContract] = []
    @Published var rentalRequests: [RentalRequest] = []
    @Published var chatThreads: [ChatThread] = []
    @Published var notifications: [AppNotification] = []
    @Published var inspections: [PropertyInspection] = []

    enum AppPhase { case splash, onboarding, roleSelect, auth, main }

    init() { setupSampleData() }

    private func setupSampleData() {
        let apt = Apartment.sampleData

        let c1 = RentalContract(
            apartmentId: apt[0].id, apartmentTitle: apt[0].title, apartmentAddress: apt[0].address,
            landlordId: "landlord1", landlord: "Айгуль Нурсултанова", landlordPhone: "+7 777 555 1234",
            landlordIIN: "780512401234",
            tenantId: "renter1", tenant: "Асель Смагулова", tenantPhone: "+7 777 123 4567",
            tenantIIN: "950312300456",
            startDate: Calendar.current.date(from: DateComponents(year: 2026, month: 3, day: 1))!,
            endDate: Calendar.current.date(from: DateComponents(year: 2027, month: 3, day: 1))!,
            monthlyPayment: 350_000, deposit: 350_000,
            status: .active, landlordSigned: true,
            landlordSignedAt: Calendar.current.date(from: DateComponents(year: 2026, month: 2, day: 25))!,
            tenantSigned: true,
            tenantSignedAt: Calendar.current.date(from: DateComponents(year: 2026, month: 2, day: 26))!,
            contractNumber: "SR-2026-0001",
            specialConditions: "Разрешено проживание с домашними животными по согласованию",
            utilitiesIncluded: false, petsAllowed: true, smokingAllowed: false,
            noiseHoursStart: 23, noiseHoursEnd: 8,
            createdAt: Calendar.current.date(from: DateComponents(year: 2026, month: 2, day: 20))!,
            depositStatus: .frozen
        )

        let c2 = RentalContract(
            apartmentId: apt[1].id, apartmentTitle: apt[1].title, apartmentAddress: apt[1].address,
            landlordId: "landlord2", landlord: "Ержан Каримов", landlordPhone: "+7 701 222 3344",
            landlordIIN: "820405300789",
            tenantId: "renter1", tenant: "Асель Смагулова", tenantPhone: "+7 777 123 4567",
            tenantIIN: "950312300456",
            startDate: Calendar.current.date(from: DateComponents(year: 2026, month: 4, day: 1))!,
            endDate: Calendar.current.date(from: DateComponents(year: 2026, month: 10, day: 1))!,
            monthlyPayment: 200_000, deposit: 200_000,
            status: .pendingLandlord, landlordSigned: false, landlordSignedAt: nil,
            tenantSigned: true, tenantSignedAt: Date().addingTimeInterval(-86400),
            contractNumber: "SR-2026-0002", specialConditions: "",
            utilitiesIncluded: true, petsAllowed: false, smokingAllowed: false,
            noiseHoursStart: 23, noiseHoursEnd: 8,
            createdAt: Date().addingTimeInterval(-86400),
            depositStatus: .notPaid
        )
        contracts = [c1, c2]

        // Rental request for landlord view
        let r1 = RentalRequest(
            apartmentId: apt[0].id, apartmentTitle: apt[0].title,
            renterId: "renter2", renterName: "Данияр Сейтов",
            renterPhone: "+7 701 987 6543", renterRating: 4.5, renterVerified: true,
            landlordId: "landlord1",
            startDate: Date().addingTimeInterval(86400*7),
            endDate: Date().addingTimeInterval(86400*187),
            monthlyPayment: 350_000, depositAmount: 350_000,
            message: "Здравствуйте! Интересует квартира для долгосрочной аренды. Работаю в IT-компании, некурящий, без животных. Могу предоставить рекомендации с предыдущего места аренды.",
            status: .pending, createdAt: Date().addingTimeInterval(-3600*2)
        )
        let r2 = RentalRequest(
            apartmentId: apt[0].id, apartmentTitle: apt[0].title,
            renterId: "renter3", renterName: "Лейла Абенова",
            renterPhone: "+7 705 111 2233", renterRating: 4.8, renterVerified: true,
            landlordId: "landlord1",
            startDate: Date().addingTimeInterval(86400*14),
            endDate: Date().addingTimeInterval(86400*374),
            monthlyPayment: 350_000, depositAmount: 350_000,
            message: "Добрый день! Ищу квартиру для семьи из 3 человек (без детей). Стабильный доход, все документы в порядке.",
            status: .pending, createdAt: Date().addingTimeInterval(-7200)
        )
        rentalRequests = [r1, r2]

        // Chat threads
        let thread1 = ChatThread(
            apartmentId: apt[0].id, apartmentTitle: "ЖК Highvill",
            participantIds: ["renter1", "landlord1"],
            participantNames: ["Асель Смагулова", "Айгуль Нурсултанова"],
            messages: [
                ChatMessage(senderId: "landlord1", senderName: "Айгуль", text: "Здравствуйте! Квартира свободна с 1 марта, всё как на фото.", timestamp: Date().addingTimeInterval(-3600*4), isRead: true, messageType: .text),
                ChatMessage(senderId: "renter1", senderName: "Асель", text: "Отлично! Можно посмотреть завтра в 18:00?", timestamp: Date().addingTimeInterval(-3600*3), isRead: true, messageType: .text),
                ChatMessage(senderId: "landlord1", senderName: "Айгуль", text: "Да, буду ждать! Адрес: ул. Достык 20, ЖК Highvill, подъезд 2.", timestamp: Date().addingTimeInterval(-3600*2), isRead: false, messageType: .text),
            ],
            lastActivity: Date().addingTimeInterval(-3600*2),
            otherPersonName: "Айгуль Нурсултанова", otherPersonColor: "1ABC9C"
        )
        let thread2 = ChatThread(
            apartmentId: apt[1].id, apartmentTitle: "Студия на Абая",
            participantIds: ["renter1", "landlord2"],
            participantNames: ["Асель Смагулова", "Ержан Каримов"],
            messages: [
                ChatMessage(senderId: "landlord2", senderName: "Ержан", text: "Договор отправлен на подпись. Пожалуйста, проверьте все условия.", timestamp: Date().addingTimeInterval(-1800), isRead: false, messageType: .contractNotice),
            ],
            lastActivity: Date().addingTimeInterval(-1800),
            otherPersonName: "Ержан Каримов", otherPersonColor: "3498DB"
        )
        chatThreads = [thread1, thread2]

        // Notifications
        notifications = [
            AppNotification(title: "Новая заявка на аренду!", body: "Данияр Сейтов хочет снять ЖК Highvill", type: .request, isRead: false, createdAt: Date().addingTimeInterval(-3600*2)),
            AppNotification(title: "Договор ожидает подписи", body: "Договор SR-2026-0002 ждёт вашей подписи", type: .contract, isRead: false, createdAt: Date().addingTimeInterval(-3600)),
            AppNotification(title: "Депозит заморожен", body: "350 000 ₸ успешно заморожены на эскроу-счёте", type: .payment, isRead: true, createdAt: Date().addingTimeInterval(-7200)),
            AppNotification(title: "Новое сообщение", body: "Айгуль: Да, буду ждать! Адрес: ул. Достык 20...", type: .message, isRead: true, createdAt: Date().addingTimeInterval(-7200)),
        ]

        // Sample inspection
        let insp = PropertyInspection(
            contractId: c1.id, type: .checkIn, date: c1.startDate,
            notes: "Общее состояние хорошее. Мелкие царапины на кухонном столе зафиксированы.",
            items: [
                InspectionItem(roomName: "Гостиная", condition: .excellent, notes: "Без замечаний", hasPhoto: true),
                InspectionItem(roomName: "Спальня", condition: .good, notes: "Небольшая царапина на стене", hasPhoto: true),
                InspectionItem(roomName: "Кухня", condition: .good, notes: "Царапина на столешнице", hasPhoto: true),
                InspectionItem(roomName: "Санузел", condition: .excellent, notes: "Без замечаний", hasPhoto: false),
            ],
            signedByLandlord: true, signedByTenant: true,
            completedAt: c1.startDate
        )
        inspections = [insp]
    }

    // MARK: - Auth
    func login(phone: String, role: UserRole) {
        selectedRole = role
        currentUser = role == .renter ? AppUser.sampleRenter : AppUser.sampleLandlord
        currentUser.role = role
        isLoggedIn = true
        appPhase = .main
    }

    func logout() {
        isLoggedIn = false
        appPhase = .roleSelect
    }

    // MARK: - Apartments
    func addApartment(_ apt: Apartment) {
        apartments.insert(apt, at: 0)
        addNotification(title: "Объявление опубликовано", body: "\(apt.title) доступно для аренды", type: .system)
    }

    func updateApartmentStatus(_ id: String, status: ApartmentStatus) {
        if let i = apartments.firstIndex(where: { $0.id == id }) {
            apartments[i].status = status
        }
    }

    // MARK: - Requests
    func submitRentalRequest(_ req: RentalRequest) {
        rentalRequests.insert(req, at: 0)
        addNotification(title: "Заявка отправлена!", body: "Ваша заявка на \(req.apartmentTitle) отправлена арендодателю", type: .request)
    }

    func approveRequest(_ requestId: String) {
        guard let i = rentalRequests.firstIndex(where: { $0.id == requestId }) else { return }
        rentalRequests[i].status = .approved
        let req = rentalRequests[i]
        let addr = apartments.first(where: { $0.id == req.apartmentId })?.address ?? ""
        let contract = RentalContract(
            apartmentId: req.apartmentId, apartmentTitle: req.apartmentTitle, apartmentAddress: addr,
            landlordId: currentUser.id, landlord: currentUser.name, landlordPhone: currentUser.phone,
            landlordIIN: currentUser.iin,
            tenantId: req.renterId, tenant: req.renterName, tenantPhone: req.renterPhone,
            tenantIIN: "000000000000",
            startDate: req.startDate, endDate: req.endDate,
            monthlyPayment: req.monthlyPayment, deposit: req.depositAmount,
            status: .pendingTenant,
            landlordSigned: false, landlordSignedAt: nil,
            tenantSigned: false, tenantSignedAt: nil,
            contractNumber: "SR-2026-\(String(format: "%04d", contracts.count + 10))",
            specialConditions: "", utilitiesIncluded: false, petsAllowed: false,
            smokingAllowed: false, noiseHoursStart: 23, noiseHoursEnd: 8,
            createdAt: Date(), depositStatus: .notPaid
        )
        contracts.insert(contract, at: 0)
        addNotification(title: "Заявка одобрена", body: "Создан договор \(contract.contractNumber)", type: .contract)
        updateApartmentStatus(req.apartmentId, status: .pending)
    }

    func rejectRequest(_ requestId: String) {
        if let i = rentalRequests.firstIndex(where: { $0.id == requestId }) {
            rentalRequests[i].status = .rejected
        }
    }

    // MARK: - Contracts
    func signContractAsLandlord(_ contractId: String) {
        guard let i = contracts.firstIndex(where: { $0.id == contractId }) else { return }
        contracts[i].landlordSigned = true
        contracts[i].landlordSignedAt = Date()
        contracts[i].status = contracts[i].tenantSigned ? .active : .pendingTenant
        if contracts[i].status == .active {
            contracts[i].depositStatus = .frozen
            updateApartmentStatus(contracts[i].apartmentId, status: .rented)
        }
        addNotification(title: "Договор подписан", body: "Вы подписали договор \(contracts[i].contractNumber)", type: .contract)
    }

    func signContractAsTenant(_ contractId: String) {
        guard let i = contracts.firstIndex(where: { $0.id == contractId }) else { return }
        contracts[i].tenantSigned = true
        contracts[i].tenantSignedAt = Date()
        contracts[i].status = contracts[i].landlordSigned ? .active : .pendingLandlord
        if contracts[i].status == .active {
            contracts[i].depositStatus = .frozen
        }
        addNotification(title: "Договор подписан!", body: "Договор \(contracts[i].contractNumber) вступил в силу", type: .contract)
    }

    // MARK: - Chat
    func sendMessage(threadId: String, text: String) {
        if let i = chatThreads.firstIndex(where: { $0.id == threadId }) {
            let msg = ChatMessage(senderId: currentUser.id, senderName: currentUser.name,
                                  text: text, timestamp: Date(), isRead: false, messageType: .text)
            chatThreads[i].messages.append(msg)
            chatThreads[i].lastActivity = Date()
        }
    }

    func startChatWith(apartment: Apartment) {
        let existingThread = chatThreads.first(where: { $0.apartmentId == apartment.id })
        guard existingThread == nil else { return }
        let thread = ChatThread(
            apartmentId: apartment.id, apartmentTitle: apartment.title,
            participantIds: [currentUser.id, apartment.landlordId],
            participantNames: [currentUser.name, apartment.landlordName],
            messages: [
                ChatMessage(senderId: "system", senderName: "SafeRent",
                            text: "Чат открыт по объявлению: \(apartment.title)",
                            timestamp: Date(), isRead: true, messageType: .system)
            ],
            lastActivity: Date(),
            otherPersonName: apartment.landlordName, otherPersonColor: "1ABC9C"
        )
        chatThreads.insert(thread, at: 0)
    }

    // MARK: - Notifications
    func addNotification(title: String, body: String, type: AppNotification.NotificationType) {
        notifications.insert(AppNotification(title: title, body: body, type: type, isRead: false, createdAt: Date()), at: 0)
    }

    func markAllNotificationsRead() {
        for i in notifications.indices { notifications[i].isRead = true }
    }

    // MARK: - Computed
    var myContracts: [RentalContract] {
        if currentUser.role == .renter {
            return contracts.filter { $0.tenantId == "renter1" || $0.tenant == currentUser.name }
        } else {
            return contracts.filter { $0.landlordId == "landlord1" || $0.landlord == currentUser.name }
        }
    }

    var myApartments: [Apartment] {
        apartments.filter { $0.landlordId == "landlord1" || $0.landlordName == currentUser.name }
    }

    var myRequests: [RentalRequest] {
        if currentUser.role == .renter {
            return rentalRequests.filter { $0.renterId == "renter1" }
        } else {
            return rentalRequests.filter { $0.landlordId == "landlord1" }
        }
    }

    var unreadCount: Int { notifications.filter { !$0.isRead }.count }

    var totalMonthlyIncome: Int {
        myContracts.filter { $0.status == .active }.reduce(0) { $0 + $1.monthlyPayment }
    }
}
