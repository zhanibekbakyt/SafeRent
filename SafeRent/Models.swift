import Foundation
import SwiftUI

// MARK: - User Role
enum UserRole: String, Codable, CaseIterable {
    case renter = "Арендатор"
    case landlord = "Арендодатель"
}

// MARK: - App User
struct AppUser: Codable {
    var id: String = UUID().uuidString
    var name: String
    var phone: String
    var email: String
    var role: UserRole
    var rating: Double
    var reviewsCount: Int
    var rentalsCount: Int
    var monthsOnPlatform: Int
    var isVerified: Bool
    var isEGovVerified: Bool
    var depositHeld: Int
    var avatarColor: String
    var bio: String
    var iin: String

    static let sampleRenter = AppUser(
        name: "Асель Смагулова", phone: "+7 777 123 4567", email: "asel@mail.ru",
        role: .renter, rating: 4.8, reviewsCount: 5, rentalsCount: 2,
        monthsOnPlatform: 8, isVerified: true, isEGovVerified: true,
        depositHeld: 350_000, avatarColor: "1A5276", bio: "Ответственный арендатор, некурящая",
        iin: "950312300456"
    )
    static let sampleLandlord = AppUser(
        name: "Айгуль Нурсултанова", phone: "+7 777 555 1234", email: "aigul@mail.ru",
        role: .landlord, rating: 4.9, reviewsCount: 12, rentalsCount: 8,
        monthsOnPlatform: 24, isVerified: true, isEGovVerified: true,
        depositHeld: 0, avatarColor: "1ABC9C", bio: "Сдаю квартиры в Алматы уже 5 лет",
        iin: "780512401234"
    )
}

// MARK: - Apartment
struct Apartment: Identifiable, Codable {
    var id: String = UUID().uuidString
    var title: String
    var address: String
    var district: String
    var city: String
    var price: Int
    var rooms: Int
    var area: Double
    var floor: Int
    var totalFloors: Int
    var isVerified: Bool
    var safetyScore: Int
    var hasEscrow: Bool
    var hasAI: Bool
    var description: String
    var landlordId: String
    var landlordName: String
    var landlordPhone: String
    var landlordRating: Double
    var status: ApartmentStatus
    var amenities: [String]
    var rules: [String]
    var depositAmount: Int
    var minRentalMonths: Int
    var maxRentalMonths: Int
    var availableFrom: Date
    var images: [ApartmentImage]
    var yearBuilt: Int
    var ceilingHeight: Double
    var hasParking: Bool
    var hasFurniture: Bool
    var hasAppliances: Bool
    var internetIncluded: Bool
    var utilitiesIncluded: Bool
    var views: Int
    var favorites: Int

    static let gradientPairs: [(String, String)] = [
        ("E8D5B7", "D4B896"), ("B7D3E8", "96C0D4"),
        ("D5E8B7", "BEDD96"), ("E8B7D5", "D496C0"),
        ("B7E8E8", "96D4D4"), ("E8E8B7", "D4D496"),
    ]
}

struct ApartmentImage: Identifiable, Codable {
    var id: String = UUID().uuidString
    var systemIcon: String
    var colorHex: String
    var label: String
}

enum ApartmentStatus: String, Codable, CaseIterable {
    case available = "Доступно"
    case rented = "Сдано"
    case pending = "На рассмотрении"
    case inactive = "Неактивно"

    var color: Color {
        switch self {
        case .available: return Color(hex: "1ABC9C")
        case .rented: return Color(hex: "3498DB")
        case .pending: return Color(hex: "F5A623")
        case .inactive: return .gray
        }
    }
}

// MARK: - Rental Request
struct RentalRequest: Identifiable, Codable {
    var id: String = UUID().uuidString
    var apartmentId: String
    var apartmentTitle: String
    var renterId: String
    var renterName: String
    var renterPhone: String
    var renterRating: Double
    var renterVerified: Bool
    var landlordId: String
    var startDate: Date
    var endDate: Date
    var monthlyPayment: Int
    var depositAmount: Int
    var message: String
    var status: RequestStatus
    var createdAt: Date
}

enum RequestStatus: String, Codable {
    case pending = "Ожидает"
    case approved = "Одобрена"
    case rejected = "Отклонена"
    case cancelled = "Отменена"

    var color: Color {
        switch self {
        case .pending: return Color(hex: "F5A623")
        case .approved: return Color(hex: "1ABC9C")
        case .rejected: return .red
        case .cancelled: return .gray
        }
    }
}

// MARK: - Rental Contract
struct RentalContract: Identifiable, Codable {
    var id: String = UUID().uuidString
    var apartmentId: String
    var apartmentTitle: String
    var apartmentAddress: String
    var landlordId: String
    var landlord: String
    var landlordPhone: String
    var landlordIIN: String
    var tenantId: String
    var tenant: String
    var tenantPhone: String
    var tenantIIN: String
    var startDate: Date
    var endDate: Date
    var monthlyPayment: Int
    var deposit: Int
    var status: ContractStatus
    var landlordSigned: Bool
    var landlordSignedAt: Date?
    var tenantSigned: Bool
    var tenantSignedAt: Date?
    var contractNumber: String
    var specialConditions: String
    var utilitiesIncluded: Bool
    var petsAllowed: Bool
    var smokingAllowed: Bool
    var noiseHoursStart: Int  // 23
    var noiseHoursEnd: Int    // 8
    var createdAt: Date
    var depositStatus: DepositStatus
}

enum ContractStatus: String, Codable {
    case draft = "Черновик"
    case pendingLandlord = "Ожидает арендодателя"
    case pendingTenant = "Ожидает арендатора"
    case active = "Активный"
    case expired = "Истёк"
    case terminated = "Расторгнут"

    var color: Color {
        switch self {
        case .draft: return .gray
        case .pendingLandlord, .pendingTenant: return Color(hex: "F5A623")
        case .active: return Color(hex: "1ABC9C")
        case .expired: return .gray
        case .terminated: return .red
        }
    }
    var icon: String {
        switch self {
        case .active: return "checkmark.circle.fill"
        case .pendingLandlord, .pendingTenant: return "clock.fill"
        case .terminated: return "xmark.circle.fill"
        default: return "doc.fill"
        }
    }
}

enum DepositStatus: String, Codable {
    case notPaid = "Не оплачен"
    case frozen = "Заморожен"
    case returned = "Возвращён"
    case partialReturn = "Частичный возврат"
    case forfeited = "Удержан"
}

// MARK: - Chat
struct ChatMessage: Identifiable, Codable {
    var id: String = UUID().uuidString
    var senderId: String
    var senderName: String
    var text: String
    var timestamp: Date
    var isRead: Bool
    var messageType: MessageType
}

enum MessageType: String, Codable {
    case text, system, contractNotice, paymentRequest, viewingRequest
}

struct ChatThread: Identifiable, Codable {
    var id: String = UUID().uuidString
    var apartmentId: String
    var apartmentTitle: String
    var participantIds: [String]
    var participantNames: [String]
    var messages: [ChatMessage]
    var lastActivity: Date
    var otherPersonName: String
    var otherPersonColor: String
}

// MARK: - Utility Payment
struct UtilityPayment: Identifiable, Codable {
    var id: String = UUID().uuidString
    var contractId: String
    var title: String
    var amount: Int
    var dueDate: Date
    var isPaid: Bool
    var paidAt: Date?
    var icon: String
    var category: PaymentCategory
    var periodLabel: String
}

enum PaymentCategory: String, Codable {
    case rent, electricity, gas, water, internet, maintenance, parking, other
}

// MARK: - Property Inspection
struct PropertyInspection: Identifiable, Codable {
    var id: String = UUID().uuidString
    var contractId: String
    var type: InspectionType
    var date: Date
    var notes: String
    var items: [InspectionItem]
    var signedByLandlord: Bool
    var signedByTenant: Bool
    var completedAt: Date?
}

enum InspectionType: String, Codable {
    case checkIn = "Заезд"
    case checkOut = "Выезд"
    case routine = "Плановая"
}

struct InspectionItem: Identifiable, Codable {
    var id: String = UUID().uuidString
    var roomName: String
    var condition: ItemCondition
    var notes: String
    var hasPhoto: Bool
}

enum ItemCondition: String, Codable, CaseIterable {
    case excellent = "Отлично"
    case good = "Хорошо"
    case fair = "Удовлетворительно"
    case poor = "Плохо"
    case damaged = "Повреждено"

    var color: Color {
        switch self {
        case .excellent: return Color(hex: "1ABC9C")
        case .good: return Color(hex: "27AE60")
        case .fair: return Color(hex: "F5A623")
        case .poor: return Color(hex: "E67E22")
        case .damaged: return .red
        }
    }
    var score: Int {
        switch self {
        case .excellent: return 5
        case .good: return 4
        case .fair: return 3
        case .poor: return 2
        case .damaged: return 1
        }
    }
}

// MARK: - Review
struct Review: Identifiable, Codable {
    var id: String = UUID().uuidString
    var fromUserId: String
    var fromUserName: String
    var toUserId: String
    var contractId: String
    var rating: Int
    var comment: String
    var createdAt: Date
    var tags: [String]
}

// MARK: - District
struct District: Identifiable {
    var id = UUID()
    var name: String
    var safetyLevel: SafetyLevel
    var comfortScore: Int
    var avgPrice: Int
    var description: String
    var crimeIndex: Int
    var transportScore: Int
    var ecoScore: Int
}

enum SafetyLevel: Hashable {
    case high, medium, low
    var color: Color {
        switch self {
        case .high: return Color(hex: "1ABC9C")
        case .medium: return Color(hex: "F5A623")
        case .low: return Color(hex: "E74C3C")
        }
    }
    var label: String {
        switch self {
        case .high: return "Высокий"
        case .medium: return "Средний"
        case .low: return "Низкий"
        }
    }
}

// MARK: - Notification
struct AppNotification: Identifiable {
    var id = UUID()
    var title: String
    var body: String
    var type: NotificationType
    var isRead: Bool
    var createdAt: Date

    enum NotificationType {
        case contract, payment, message, request, system, inspection
        var icon: String {
            switch self {
            case .contract: return "doc.text.fill"
            case .payment: return "creditcard.fill"
            case .message: return "bubble.left.fill"
            case .request: return "person.badge.plus.fill"
            case .system: return "bell.fill"
            case .inspection: return "checklist"
            }
        }
        var color: Color {
            switch self {
            case .contract: return Color(hex: "1A5276")
            case .payment: return Color(hex: "1ABC9C")
            case .message: return Color(hex: "9B59B6")
            case .request: return Color(hex: "F5A623")
            case .system: return .gray
            case .inspection: return Color(hex: "3498DB")
            }
        }
    }
}

// MARK: - Color & View Helpers
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a,r,g,b) = (255,(int>>8)*17,(int>>4 & 0xF)*17,(int & 0xF)*17)
        case 6: (a,r,g,b) = (255,int>>16,int>>8 & 0xFF,int & 0xFF)
        case 8: (a,r,g,b) = (int>>24,int>>16 & 0xFF,int>>8 & 0xFF,int & 0xFF)
        default: (a,r,g,b) = (255,255,255,255)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity; var corners: UIRectCorner = .allCorners
    func path(in rect: CGRect) -> Path {
        Path(UIBezierPath(roundedRect: rect, byRoundingCorners: corners,
                          cornerRadii: CGSize(width: radius, height: radius)).cgPath)
    }
}

func formatPrice(_ price: Int) -> String {
    let f = NumberFormatter(); f.numberStyle = .decimal; f.groupingSeparator = " "
    return f.string(from: NSNumber(value: price)) ?? "\(price)"
}

func formatDate(_ date: Date, format: String = "dd.MM.yyyy") -> String {
    let f = DateFormatter(); f.dateFormat = format; return f.string(from: date)
}

// MARK: - Sample Data
extension Apartment {
    static let sampleData: [Apartment] = [
        Apartment(
            title: "2-комнатная квартира в ЖК \"Highvill\"",
            address: "ул. Достык 20, ЖК Highvill", district: "Алмалинский район", city: "Алматы",
            price: 350_000, rooms: 2, area: 65, floor: 8, totalFloors: 16,
            isVerified: true, safetyScore: 95, hasEscrow: true, hasAI: true,
            description: "Уютная 2-комнатная квартира в престижном ЖК Highvill. Панорамные окна, современный ремонт, встроенная мебель и полная комплектация техники. Охраняемая территория, подземный паркинг, консьерж 24/7. Развитая инфраструктура — рядом школы, поликлиника, торговые центры.",
            landlordId: "landlord1", landlordName: "Айгуль Нурсултанова",
            landlordPhone: "+7 777 555 1234", landlordRating: 4.9,
            status: .available,
            amenities: ["Wi-Fi", "Кондиционер", "Посудомойка", "Стиральная машина", "Балкон", "Паркинг", "Лифт", "Охрана", "Видеонаблюдение", "Детская площадка"],
            rules: ["Без животных", "Без курения", "Тихий час с 23:00", "Не более 2 жильцов"],
            depositAmount: 350_000, minRentalMonths: 6, maxRentalMonths: 24,
            availableFrom: Date(),
            images: [
                ApartmentImage(systemIcon: "sofa.fill", colorHex: "E8D5B7", label: "Гостиная"),
                ApartmentImage(systemIcon: "bed.double.fill", colorHex: "B7D3E8", label: "Спальня"),
                ApartmentImage(systemIcon: "fork.knife", colorHex: "D5E8B7", label: "Кухня"),
                ApartmentImage(systemIcon: "shower.fill", colorHex: "E8B7D5", label: "Санузел"),
            ],
            yearBuilt: 2019, ceilingHeight: 2.8,
            hasParking: true, hasFurniture: true, hasAppliances: true,
            internetIncluded: true, utilitiesIncluded: false,
            views: 284, favorites: 18
        ),
        Apartment(
            title: "1-комнатная студия в центре",
            address: "пр. Абая 44, этаж 8/16", district: "Медеуский район", city: "Алматы",
            price: 200_000, rooms: 1, area: 42, floor: 8, totalFloors: 16,
            isVerified: true, safetyScore: 88, hasEscrow: true, hasAI: false,
            description: "Современная студия в самом центре города. Полностью меблирована. Рядом метро Алатау, ЦПКО, рестораны. Идеально для молодых специалистов.",
            landlordId: "landlord2", landlordName: "Ержан Каримов",
            landlordPhone: "+7 701 222 3344", landlordRating: 4.6,
            status: .available,
            amenities: ["Wi-Fi", "Кондиционер", "Стиральная машина", "Лифт", "Домофон"],
            rules: ["Без животных", "Без курения"],
            depositAmount: 200_000, minRentalMonths: 3, maxRentalMonths: 12,
            availableFrom: Date(),
            images: [
                ApartmentImage(systemIcon: "sofa.fill", colorHex: "D5E8B7", label: "Зал"),
                ApartmentImage(systemIcon: "fork.knife", colorHex: "E8D5B7", label: "Кухня"),
            ],
            yearBuilt: 2017, ceilingHeight: 2.6,
            hasParking: false, hasFurniture: true, hasAppliances: true,
            internetIncluded: true, utilitiesIncluded: false,
            views: 156, favorites: 9
        ),
        Apartment(
            title: "3-комнатная с видом на горы",
            address: "ул. Аль-Фараби 77, этаж 18/22", district: "Бостандыкский район", city: "Алматы",
            price: 500_000, rooms: 3, area: 95, floor: 18, totalFloors: 22,
            isVerified: true, safetyScore: 92, hasEscrow: false, hasAI: false,
            description: "Просторная 3-комнатная квартира с великолепным видом на горы Заилийского Алатау. Дизайнерский ремонт, высокие потолки 3.1 м.",
            landlordId: "landlord3", landlordName: "Дина Сейткали",
            landlordPhone: "+7 778 333 9988", landlordRating: 4.7,
            status: .available,
            amenities: ["Wi-Fi", "Кондиционер", "Посудомойка", "Балкон", "Паркинг", "Охрана", "Тренажёрный зал", "Бассейн"],
            rules: ["Можно с животными", "Без курения"],
            depositAmount: 500_000, minRentalMonths: 12, maxRentalMonths: 36,
            availableFrom: Date(),
            images: [
                ApartmentImage(systemIcon: "sofa.fill", colorHex: "E8D5B7", label: "Гостиная"),
                ApartmentImage(systemIcon: "bed.double.fill", colorHex: "B7D3E8", label: "Спальня 1"),
                ApartmentImage(systemIcon: "bed.double.fill", colorHex: "D5B7E8", label: "Спальня 2"),
                ApartmentImage(systemIcon: "fork.knife", colorHex: "B7E8D5", label: "Кухня"),
            ],
            yearBuilt: 2021, ceilingHeight: 3.1,
            hasParking: true, hasFurniture: true, hasAppliances: true,
            internetIncluded: false, utilitiesIncluded: false,
            views: 412, favorites: 31
        ),
        Apartment(
            title: "2-комнатная у парка",
            address: "ул. Саина 4, этаж 5/9", district: "Алатауский район", city: "Алматы",
            price: 280_000, rooms: 2, area: 58, floor: 5, totalFloors: 9,
            isVerified: false, safetyScore: 78, hasEscrow: true, hasAI: false,
            description: "Светлая квартира рядом с Центральным парком. Свежий ремонт. Тихий двор, хорошие соседи.",
            landlordId: "landlord4", landlordName: "Максим Воронов",
            landlordPhone: "+7 747 444 5566", landlordRating: 4.3,
            status: .available,
            amenities: ["Wi-Fi", "Стиральная машина", "Балкон", "Домофон"],
            rules: ["Можно с животными (кошки)", "Без курения"],
            depositAmount: 280_000, minRentalMonths: 6, maxRentalMonths: 12,
            availableFrom: Date(),
            images: [
                ApartmentImage(systemIcon: "sofa.fill", colorHex: "E8E8B7", label: "Гостиная"),
                ApartmentImage(systemIcon: "bed.double.fill", colorHex: "B7E8E8", label: "Спальня"),
            ],
            yearBuilt: 2012, ceilingHeight: 2.7,
            hasParking: false, hasFurniture: true, hasAppliances: false,
            internetIncluded: false, utilitiesIncluded: false,
            views: 98, favorites: 5
        ),
    ]
}

extension District {
    static let sampleData: [District] = [
        District(name: "Алмалинский", safetyLevel: .high, comfortScore: 95, avgPrice: 350_000, description: "Деловой и культурный центр", crimeIndex: 12, transportScore: 98, ecoScore: 72),
        District(name: "Медеуский", safetyLevel: .high, comfortScore: 93, avgPrice: 380_000, description: "Предгорный район, экология", crimeIndex: 10, transportScore: 88, ecoScore: 95),
        District(name: "Бостандыкский", safetyLevel: .high, comfortScore: 90, avgPrice: 320_000, description: "Тихий жилой район", crimeIndex: 14, transportScore: 85, ecoScore: 88),
        District(name: "Ауэзовский", safetyLevel: .medium, comfortScore: 75, avgPrice: 180_000, description: "Развитая инфраструктура", crimeIndex: 28, transportScore: 92, ecoScore: 65),
        District(name: "Алатауский", safetyLevel: .medium, comfortScore: 70, avgPrice: 160_000, description: "Активно застраивается", crimeIndex: 32, transportScore: 75, ecoScore: 70),
        District(name: "Жетысуский", safetyLevel: .low, comfortScore: 60, avgPrice: 140_000, description: "Доступные цены на жильё", crimeIndex: 45, transportScore: 70, ecoScore: 58),
    ]
}

extension UtilityPayment {
    static func sampleData(contractId: String, monthlyPayment: Int) -> [UtilityPayment] {
        let months = ["Март 2026", "Март 2026", "Март 2026", "Март 2026", "Март 2026", "Март 2026"]
        let items: [(String, Int, Bool, Date?, String, PaymentCategory)] = [
            ("Аренда", monthlyPayment, false, nil, "house.fill", .rent),
            ("Электроэнергия", 8_500, true, Date().addingTimeInterval(-86400*2), "bolt.fill", .electricity),
            ("Газ", 3_200, true, Date().addingTimeInterval(-86400*3), "flame.fill", .gas),
            ("Вода", 2_800, false, nil, "drop.fill", .water),
            ("Интернет", 5_000, true, Date().addingTimeInterval(-86400), "wifi", .internet),
            ("Обслуживание дома", 12_000, false, nil, "wrench.fill", .maintenance),
        ]
        return items.enumerated().map { i, item in
            UtilityPayment(contractId: contractId, title: item.0, amount: item.1,
                           dueDate: Date().addingTimeInterval(86400 * Double(5 + i*2)),
                           isPaid: item.2, paidAt: item.3, icon: item.4, category: item.5,
                           periodLabel: months[i])
        }
    }
}
