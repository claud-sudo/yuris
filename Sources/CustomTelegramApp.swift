
import SwiftUI

// MARK: - Main Application

@main
struct CustomTelegramApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

// MARK: - Settings Screen

struct ContentView: View {

    @AppStorage("premium") var premium = true
    @AppStorage("business") var business = false
    @AppStorage("autoProxy") var autoProxy = true
    @AppStorage("replacePhone") var replacePhone = true
    @AppStorage("ghostRead") var ghostRead = false
    @AppStorage("ghostOnline") var ghostOnline = false
    @AppStorage("saveLocalHistory") var saveLocalHistory = false
    @AppStorage("paidStickers") var paidStickers = true

    @AppStorage("phone") var phone = "+888 8 888"
    @AppStorage("customID") var customID = "88888888"
    @AppStorage("registrationDate") var registrationDate = "2024-01-01"
    @AppStorage("stars") var stars = "999999"

    @State private var selectedGift = 0
    @State private var showGiftEditor = false
    @State private var showServerMenu = false

    private let gifts = [
        ("🧸", "Rare Bear"),
        ("🏆", "Golden Trophy"),
        ("💎", "Crystal Heart"),
        ("🚀", "Space Rocket"),
        ("🎁", "Mystery Box")
    ]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {

                VStack(spacing: 22) {

                    connectionSection

                    profileSection

                    premiumSection

                    giftsSection

                    ghostSection

                    footer
                }
                .padding(.horizontal, 17)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Настройки мода")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .preferredColorScheme(.dark)
            .sheet(isPresented: $showGiftEditor) {
                giftEditor
                    .presentationDetents([.medium])
            }
            .confirmationDialog(
                "Выбор сервера",
                isPresented: $showServerMenu
            ) {
                Button("Автоматический") {}
                Button("Europe") {}
                Button("Asia") {}
                Button("Отмена", role: .cancel) {}
            }
        }
    }

    // MARK: Connection

    private var connectionSection: some View {
        VStack(alignment: .leading, spacing: 14) {

            HStack(spacing: 8) {
                Circle()
                    .fill(.green)
                    .frame(width: 9, height: 9)

                Text("СЕТЕВОЕ СОЕДИНЕНИЕ")
                    .font(.caption.bold())
                    .foregroundStyle(.green)

                Spacer()

                Text("DEMO")
                    .font(.system(size: 9, weight: .bold))
                    .padding(5)
                    .background(.green.opacity(0.15))
                    .clipShape(Capsule())
            }

            Text("Прямое соединение без VPN")
                .font(.headline)

            Text("MTProto / SOCKS5 configuration")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text("Демонстрационный статус • Ping 12 ms")
                .font(.caption2)
                .foregroundStyle(.secondary)

            Button {
                showServerMenu = true
            } label: {
                Label("Выбрать сервер", systemImage: "server.rack")
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(11)
                    .background(.blue.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            Divider()

            Toggle("Авто-обход блокировок", isOn: $autoProxy)
        }
        .glassCard()
    }

    // MARK: Profile

    private var profileSection: some View {
        VStack(alignment: .leading, spacing: 16) {

            sectionTitle("Подмена данных профиля",
                         icon: "person.crop.circle",
                         color: .purple)

            VStack(alignment: .leading, spacing: 8) {

                Text("Визуальная смена номера телефона")
                    .font(.subheadline.bold())

                HStack {
                    Image(systemName: "diamond.fill")
                        .foregroundStyle(.purple)

                    TextField("Номер телефона", text: $phone)
                        .keyboardType(.phonePad)
                }
                .padding(12)
                .background(.white.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 10))

                Toggle("Подменять номер в профиле",
                       isOn: $replacePhone)
            }

            Divider()

            VStack(alignment: .leading, spacing: 9) {

                Text("Кастомный ID и дата регистрации")
                    .font(.subheadline.bold())

                TextField("Custom ID", text: $customID)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)

                TextField("Registration Date",
                          text: $registrationDate)
                    .textFieldStyle(.roundedBorder)
            }
        }
        .glassCard()
    }

    // MARK: Premium

    private var premiumSection: some View {
        VStack(alignment: .leading, spacing: 16) {

            sectionTitle("Premium & Stars",
                         icon: "crown.fill",
                         color: .yellow)

            VStack(alignment: .leading, spacing: 12) {

                Toggle(isOn: $premium) {
                    Label {
                        Text("Визуальный Telegram Premium")
                            .font(.subheadline.bold())
                    } icon: {
                        Image(systemName: "star.circle.fill")
                            .foregroundStyle(.yellow)
                    }
                }
                .tint(.yellow)

                Text(premium ? "ВКЛЮЧЕНО • LOCAL PREVIEW" : "ВЫКЛЮЧЕНО")
                    .font(.caption2.bold())
                    .foregroundStyle(.yellow)

                featureGrid
                    .opacity(premium ? 1 : 0.4)
            }

            Divider()

            VStack(alignment: .leading, spacing: 10) {

                Label("Бесконечные Telegram Stars",
                      systemImage: "star.fill")
                    .foregroundStyle(.yellow)
                    .font(.subheadline.bold())

                HStack {
                    Text("★")
                        .font(.largeTitle)
                        .foregroundStyle(.yellow)

                    Text(stars)
                        .font(.system(size: 27, weight: .bold))
                        .monospacedDigit()

                    Spacer()
                }

                TextField("Визуальный баланс", text: $stars)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
            }

            Divider()

            Toggle(isOn: $business) {
                Label("Telegram Business Preview",
                      systemImage: "briefcase.fill")
            }
            .tint(.purple)

            if business {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Business Hours", systemImage: "clock")
                    Label("Business Address", systemImage: "location")
                    Label("Quick Replies", systemImage: "bolt")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.leading, 8)
            }
        }
        .glassCard()
    }

    private var featureGrid: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ],
            spacing: 12
        ) {
            feature("Анимированная звезда", "star.fill")
            feature("Custom Emoji", "face.smiling")
            feature("Цвета профиля", "paintpalette.fill")
            feature("Обои чатов", "photo.fill")
            feature("Файлы до 4 ГБ", "doc.fill")
            feature("Голосовая расшифровка", "waveform")
        }
    }

    private func feature(_ name: String,
                         _ icon: String) -> some View {
        Label(name, systemImage: icon)
            .font(.caption)
            .foregroundStyle(.secondary)
    }

    // MARK: Gifts

    private var giftsSection: some View {
        VStack(alignment: .leading, spacing: 16) {

            sectionTitle("Gifts Unlocker",
                         icon: "gift.fill",
                         color: .pink)

            Text("Коллекционные предметы • Preview")
                .font(.caption)
                .foregroundStyle(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {

                    ForEach(gifts.indices, id: \.self) { index in

                        Button {
                            selectedGift = index
                        } label: {

                            VStack(spacing: 10) {
                                Text(gifts[index].0)
                                    .font(.system(size: 48))

                                Text(gifts[index].1)
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                            }
                            .frame(width: 112, height: 120)
                            .background(
                                selectedGift == index
                                ? Color.purple.opacity(0.3)
                                : Color.white.opacity(0.06)
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: 16)
                            )
                            .overlay {
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(
                                        selectedGift == index
                                        ? .purple
                                        : .white.opacity(0.1),
                                        lineWidth: 1
                                    )
                            }
                        }
                    }
                }
            }

            Button {
                showGiftEditor = true
            } label: {
                Label("Добавить подарок в профиль",
                      systemImage: "plus.circle.fill")
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(13)
                    .background(.purple.gradient)
                    .clipShape(RoundedRectangle(cornerRadius: 13))
            }

            Toggle("Примерить платные стикеры и реакции",
                   isOn: $paidStickers)
        }
        .glassCard()
    }

    private var giftEditor: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text(gifts[selectedGift].0)
                    .font(.system(size: 75))

                Text(gifts[selectedGift].1)
                    .font(.title2.bold())

                Text("Локальный предпросмотр коллекционного подарка")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Button("Готово") {
                    showGiftEditor = false
                }
                .buttonStyle(.borderedProminent)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black)
            .navigationTitle("Gift Preview")
            .navigationBarTitleDisplayMode(.inline)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: Ghost Mode

    private var ghostSection: some View {
        VStack(alignment: .leading, spacing: 15) {

            sectionTitle("Ghost Mode",
                         icon: "eye.slash.fill",
                         color: .cyan)

            Toggle("Не читать сообщения",
                   isOn: $ghostRead)

            Toggle("Не показывать статус онлайн",
                   isOn: $ghostOnline)

            Toggle("Сохранять локальные заметки",
                   isOn: $saveLocalHistory)

            Text("Настройки являются локальными предпочтениями интерфейса.")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .glassCard()
    }

    // MARK: Components

    private func sectionTitle(
        _ title: String,
        icon: String,
        color: Color
    ) -> some View {
        Label(title, systemImage: icon)
            .font(.headline)
            .foregroundStyle(color)
    }

    private var footer: some View {
        VStack(spacing: 6) {
            Text("CUSTOM TELEGRAM UI")
                .font(.caption.bold())
                .tracking(2)

            Text("Independent visual concept • v1.0")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
}

// MARK: - Glass Card Modifier

extension View {

    func glassCard() -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial)
            .background(Color.white.opacity(0.035))
            .clipShape(RoundedRectangle(cornerRadius: 21))
            .overlay {
                RoundedRectangle(cornerRadius: 21)
                    .stroke(
                        Color.white.opacity(0.09),
                        lineWidth: 1
                    )
            }
    }
}
