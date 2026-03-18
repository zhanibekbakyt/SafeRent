import SwiftUI

struct AuthView: View {
    @EnvironmentObject var appState: AppState
    @State private var phone = ""
    @State private var otpCode = ""
    @State private var showOTP = false
    @State private var isLoading = false
    @State private var otpDigits = ["", "", "", ""]

    var isRenter: Bool { appState.selectedRole == .renter }

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 0) {
                    // Top gradient header
                    ZStack(alignment: .bottom) {
                        LinearGradient(
                            colors: isRenter ? [Color(hex: "1A4A7A"), Color(hex: "2E86C1")]
                                             : [Color(hex: "0B5940"), Color(hex: "1ABC9C")],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                        .frame(height: 200)
                        .ignoresSafeArea(edges: .top)

                        VStack(spacing: 10) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 20).fill(.white.opacity(0.2)).frame(width: 72, height: 72)
                                Image(systemName: isRenter ? "person.fill" : "building.2.fill")
                                    .font(.system(size: 34)).foregroundColor(.white)
                            }
                            Text(isRenter ? "Вход для арендаторов" : "Вход для арендодателей")
                                .font(.system(size: 20, weight: .semibold)).foregroundColor(.white)
                        }.padding(.bottom, 24)
                    }

                    VStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Добро пожаловать в SafeRent")
                                .font(.system(size: 22, weight: .bold))
                            Text(showOTP ? "Введите код из SMS" : "Войдите по номеру телефона")
                                .font(.system(size: 15)).foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        if !showOTP {
                            phoneSection
                        } else {
                            otpSection
                        }

                        divider

                        eGovButton

                        Button { withAnimation { appState.appPhase = .roleSelect } } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.left")
                                Text("Изменить роль")
                            }
                            .font(.system(size: 15)).foregroundColor(.secondary)
                        }

                        termsText
                    }
                    .padding(24)
                }
            }
        }
    }

    var phoneSection: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Номер телефона").font(.system(size: 14, weight: .medium)).foregroundColor(.secondary)
                HStack(spacing: 12) {
                    Text("🇰🇿").font(.system(size: 22))
                    Text("+7").font(.system(size: 16, weight: .medium)).foregroundColor(.secondary)
                    Rectangle().fill(Color(.systemGray4)).frame(width: 1, height: 22)
                    TextField("(___) ___-__-__", text: $phone)
                        .keyboardType(.phonePad).font(.system(size: 16))
                }
                .padding(14)
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }

            Button(action: sendCode) {
                HStack {
                    if isLoading {
                        ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "paperplane.fill")
                        Text("Получить код")
                    }
                }
                .font(.system(size: 17, weight: .semibold)).foregroundColor(.white)
                .frame(maxWidth: .infinity).frame(height: 54)
                .background(isRenter ? Color(hex: "1A5276") : Color(hex: "0E6655"))
                .cornerRadius(14)
            }
        }
    }

    var otpSection: some View {
        VStack(spacing: 20) {
            Text("Код отправлен на +7 \(phone)")
                .font(.system(size: 14)).foregroundColor(.secondary).multilineTextAlignment(.center)

            HStack(spacing: 12) {
                ForEach(0..<4, id: \.self) { i in
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                            .frame(width: 64, height: 64)
                            .overlay(RoundedRectangle(cornerRadius: 12)
                                .stroke(otpDigits[i].isEmpty ? Color.clear : Color(hex: "1A5276"), lineWidth: 2))
                        Text(otpDigits[i]).font(.system(size: 26, weight: .bold))
                    }
                }
            }

            // Hidden text field for input
            TextField("", text: $otpCode)
                .keyboardType(.numberPad)
                .onChange(of: otpCode) { val in
                    let digits = String(val.filter { $0.isNumber }.prefix(4))
                    otpCode = digits
                    for i in 0..<4 {
                        otpDigits[i] = i < digits.count ? String(digits[digits.index(digits.startIndex, offsetBy: i)]) : ""
                    }
                    if digits.count == 4 { verifyCode() }
                }
                .opacity(0.01).frame(height: 1)

            Button(action: verifyCode) {
                Text("Войти").font(.system(size: 17, weight: .semibold)).foregroundColor(.white)
                    .frame(maxWidth: .infinity).frame(height: 54)
                    .background(otpCode.count == 4
                                ? (isRenter ? Color(hex: "1A5276") : Color(hex: "0E6655"))
                                : Color.gray)
                    .cornerRadius(14)
            }
            .disabled(otpCode.count < 4)

            Button("Отправить код повторно") { otpCode = ""; otpDigits = Array(repeating: "", count: 4) }
                .font(.system(size: 14)).foregroundColor(.secondary)
        }
    }

    var divider: some View {
        HStack {
            Rectangle().fill(Color(.systemGray4)).frame(height: 1)
            Text("или").font(.system(size: 14)).foregroundColor(.secondary).fixedSize()
            Rectangle().fill(Color(.systemGray4)).frame(height: 1)
        }
    }

    var eGovButton: some View {
        Button(action: { appState.login(phone: "+7 777 000 0000", role: appState.selectedRole) }) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8).fill(Color(hex: "1A5276")).frame(width: 32, height: 32)
                    Text("eGov").font(.system(size: 10, weight: .bold)).foregroundColor(.white)
                }
                Text("Войти через eGov Mobile")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(isRenter ? Color(hex: "1A5276") : Color(hex: "0E6655"))
            }
            .frame(maxWidth: .infinity).frame(height: 52)
            .background(Color(.systemBackground))
            .overlay(RoundedRectangle(cornerRadius: 14)
                .stroke(isRenter ? Color(hex: "1A5276") : Color(hex: "0E6655"), lineWidth: 1.5))
        }
    }

    var termsText: some View {
        VStack(spacing: 4) {
            Text("Продолжая, вы соглашаетесь с")
                .font(.system(size: 12)).foregroundColor(.secondary)
            HStack(spacing: 4) {
                Text("условиями использования").font(.system(size: 12))
                    .foregroundColor(Color(hex: "1A5276")).underline()
                Text("и").font(.system(size: 12)).foregroundColor(.secondary)
                Text("политикой конфиденциальности").font(.system(size: 12))
                    .foregroundColor(Color(hex: "1A5276")).underline()
            }
        }
    }

    private func sendCode() {
        guard !phone.isEmpty else { return }
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            isLoading = false
            withAnimation { showOTP = true }
        }
    }

    private func verifyCode() {
        guard otpCode.count == 4 else { return }
        appState.login(phone: "+7 \(phone)", role: appState.selectedRole)
    }
}
