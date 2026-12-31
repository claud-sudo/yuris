import SwiftUI
import Combine

// MARK: - MODELS

struct ChatMessage: Identifiable {
    let id = UUID()
    var text: String
    var outgoing: Bool
    var reaction: String?
    var deleted: Bool = false
    var voice: Bool = false
}

struct ChatItem: Identifiable {
    let id: Int
    var name: String
    var username: String
    var avatar: String
    var color: Color
    var online: Bool
    var verified: Bool
    var unread: Int
    var pinned: Bool
    var category: String
    var messages: [ChatMessage]
}

struct GiftItem: Identifiable {
    let id = UUID()
    var emoji: String
    var name: String
    var collectible: Bool = false
    var number: Int = 0
    var backdrop: String = "Midnight"
}

// MARK: - GLOBAL APP STATE

final class AppState: ObservableObject {

    @Published var chats: [ChatItem] = [
        ChatItem(
            id: 1, name: "Alex Morgan",
            username: "@alexmorgan",
            avatar: "A", color: .blue,
            online: true, verified: false,
            unread: 2, pinned: true,
            category: "Личные",
            messages: [
                ChatMessage(text: "Привет! Как дела?", outgoing: false),
                ChatMessage(text: "Всё отлично!", outgoing: true, reaction: "🔥"),
                ChatMessage(text: "Посмотри новый дизайн профиля", outgoing: false),
                ChatMessage(text: "Секретное сообщение", outgoing: false, deleted: true),
                ChatMessage(text: "", outgoing: false, voice: true)
            ]
        ),
        ChatItem(
            id: 2, name: "Telegram News",
            username: "@telegramnews",
            avatar: "T", color: .cyan,
            online: false, verified: true,
            unread: 12, pinned: true,
            category: "Каналы",
            messages: [
                ChatMessage(text: "Новые коллекционные подарки и улучшения уже доступны!", outgoing: false)
            ]
        ),
        ChatItem(
            id: 3, name: "Design Community",
            username: "@design",
            avatar: "D", color: .purple,
            online: true, verified: false,
            unread: 0, pinned: false,
            category: "Каналы",
            messages: [
                ChatMessage(text: "Новая подборка интерфейсов iOS 18", outgoing: false)
            ]
        ),
        ChatItem(
            id: 4, name: "AI Assistant",
            username: "@assistant",
            avatar: "AI", color: .green,
            online: true, verified: true,
            unread: 0, pinned: false,
            category: "Боты",
            messages: [
                ChatMessage(text: "Чем могу помочь?", outgoing: false)
            ]
        )
    ]

    @Published var gifts: [GiftItem] = [
        GiftItem(emoji: "🧸", name: "Rare Bear"),
        GiftItem(emoji: "💎", name: "Crystal Heart"),
        GiftItem(emoji: "🏆", name: "Golden Cup"),
        GiftItem(emoji: "🚀", name: "Space Rocket"),
        GiftItem(emoji: "🐸", name: "Pepe Frog"),
        GiftItem(emoji: "💍", name: "Golden Ring")
    ]

    @Published var transactions: [String] = [
        "Начальный баланс · 999 999 ★",
        "Подарок · Crystal Heart",
        "Улучшение · Rare Bear"
    ]

    @Published var profileName = "Alex"
    @Published var username = "alex_design"
    @Published var phone = "+888 8 888"
    @Published var bio = "Digital creator • Design • Technology"

    @Published var selectedColor = "Blue"
    @Published var selectedStatus = "👑"

    @Published var calls: [String] = [
        "Alex Morgan · Входящий",
        "Design Community · Исходящий",
        "Sam · Пропущенный"
    ]

    @Published var balance = 999999

    func send(_ text: String, to id: Int) {
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty,
              let index = chats.firstIndex(where: { $0.id == id })
        else { return }

        chats[index].messages.append(
            ChatMessage(text: text, outgoing: true)
        )
        objectWillChange.send()
    }

    func react(_ messageID: UUID, chatID: Int) {
        guard let index = chats.firstIndex(where: { $0.id == chatID }),
              let messageIndex = chats[index].messages.firstIndex(where: { $0.id == messageID })
        else { return }

        chats[index].messages[messageIndex].reaction = "❤️"
        objectWillChange.send()
    }

    func upgrade(_ index: Int) {
        guard gifts.indices.contains(index),
              !gifts[index].collectible,
              balance >= 25 else { return }

        balance -= 25
        gifts[index].collectible = true
        gifts[index].number = Int.random(in: 1...5000)

        let backgrounds = [
            "Cyberpunk Neon",
            "Gold Rush",
            "Midnight Emerald",
            "Royal Purple",
            "Crystal Blue"
        ]

        gifts[index].backdrop = backgrounds.randomElement() ?? "Midnight"

        transactions.insert(
            "Upgrade · \(gifts[index].name) · -25 ★",
            at: 0
        )

        objectWillChange.send()
    }

    func addGift(emoji: String, name: String) {
        gifts.insert(GiftItem(emoji: emoji, name: name), at: 0)
        transactions.insert("Получен подарок · \(name)", at: 0)
    }

    func refill() {
        balance += 1000
        transactions.insert("Пополнение баланса · +1000 ★", at: 0)
    }

    var themeColor: Color {
        switch selectedColor {
        case "Purple": return .purple
        case "Gold": return .orange
        case "Emerald": return .green
        case "Rose": return .pink
        default: return .blue
        }
    }
}

// MARK: - APPLICATION

@main
struct CustomTelegramApp: App {

    @StateObject private var app = AppState()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(app)
                .preferredColorScheme(.dark)
        }
    }
}

// MARK: - TAB NAVIGATION

struct MainTabView: View {

    @EnvironmentObject var app: AppState
    @State private var tab = 2

    var body: some View {
        TabView(selection: $tab) {

            NavigationStack {
                ContactsView()
            }
            .tabItem {
                Label("Контакты", systemImage: "person.crop.circle")
            }
            .tag(0)

            NavigationStack {
                CallsView()
            }
            .tabItem {
                Label("Звонки", systemImage: "phone")
            }
            .tag(1)

            NavigationStack {
                ChatsView()
            }
            .tabItem {
                Label("Чаты", systemImage: "bubble.left.and.bubble.right")
            }
            .tag(2)

            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label("Настройки", systemImage: "gearshape")
            }
            .tag(3)
        }
        .tint(app.themeColor)
    }
}

// MARK: - REUSABLE UI

struct AvatarView: View {

    var title: String
    var color: Color
    var size: CGFloat = 52

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [color, color.opacity(0.45)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text(title)
                .font(.system(size: size * 0.35, weight: .bold))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
    }
}

struct GlassCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(15)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 19))
            .overlay {
                RoundedRectangle(cornerRadius: 19)
                    .stroke(.white.opacity(0.08), lineWidth: 1)
            }
    }
}

extension View {
    func glass() -> some View {
        modifier(GlassCard())
    }
}
// MARK: - CHATS

struct ChatsView: View {

    @EnvironmentObject var app: AppState
    @AppStorage("proxyPreview") private var proxy = true
    @AppStorage("proxyLocation") private var location = "Нидерланды"
    @State private var search = ""
    @State private var folder = "Все чаты"

    private let folders = [
        "Все чаты", "Личные", "Каналы", "Боты", "Избранное"
    ]

    var filtered: [ChatItem] {
        app.chats.filter { chat in
            let matchesSearch =
                search.isEmpty ||
                chat.name.localizedCaseInsensitiveContains(search)

            let matchesFolder =
                folder == "Все чаты" ||
                (folder == "Избранное" && chat.pinned) ||
                chat.category == folder

            return matchesSearch && matchesFolder
        }
    }

    var body: some View {
        VStack(spacing: 0) {

            HStack {
                Text("Telegram")
                    .font(.largeTitle.bold())

                Spacer()

                NavigationLink {
                    ProfileView(isOwn: true)
                } label: {
                    Image(systemName: "person.crop.circle")
                        .font(.title2)
                }
            }
            .padding(.horizontal)

            HStack(spacing: 7) {
                Image(systemName: "shield.fill")
                    .foregroundStyle(proxy ? .green : .orange)

                Text(proxy ? "Без VPN • MTProto (\(location))" : "Обычное соединение")
                    .font(.caption.bold())

                Spacer()

                Circle()
                    .fill(proxy ? .green : .orange)
                    .frame(width: 7, height: 7)
            }
            .glass()
            .padding(.horizontal)
            .padding(.top, 8)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 9) {
                    ForEach(folders, id: \.self) { item in
                        Button {
                            folder = item
                        } label: {
                            Text(item)
                                .font(.caption.bold())
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(
                                    folder == item
                                    ? app.themeColor
                                    : Color.white.opacity(0.07)
                                )
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding()
            }

            List {
                ForEach(filtered) { chat in
                    NavigationLink {
                        ChatDetailView(chatID: chat.id)
                    } label: {
                        ChatRow(chat: chat)
                    }
                    .listRowBackground(Color.black)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
        .background(Color.black)
        .searchable(text: $search, prompt: "Поиск")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    WalletView()
                } label: {
                    HStack(spacing: 4) {
                        Text("\(app.balance)")
                            .font(.caption.bold())
                            .foregroundStyle(.yellow)
                        Image(systemName: "star.circle.fill")
                            .foregroundStyle(.yellow)
                    }
                }
            }
        }
    }
}

struct ChatRow: View {

    @EnvironmentObject var app: AppState
    var chat: ChatItem

    var body: some View {
        HStack(spacing: 12) {

            AvatarView(title: chat.avatar, color: chat.color)

            VStack(alignment: .leading, spacing: 5) {

                HStack(spacing: 5) {
                    Text(chat.name)
                        .font(.subheadline.bold())
                        .lineLimit(1)

                    if chat.verified {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(.blue)
                    }

                    Spacer()

                    if chat.pinned {
                        Image(systemName: "pin.fill")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }

                HStack {
                    Text(lastMessagePreview)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    Spacer()

                    if chat.unread > 0 {
                        Text("\(chat.unread)")
                            .font(.caption2.bold())
                            .padding(6)
                            .background(app.themeColor)
                            .clipShape(Circle())
                    }
                }
            }
        }
        .padding(.vertical, 7)
        .foregroundStyle(.white)
    }

    private var lastMessagePreview: String {
        guard let last = chat.messages.last else { return "" }
        if last.deleted { return "Удалённое сообщение" }
        if last.voice { return "🎤 Голосовое сообщение" }
        return last.text
    }
}
// MARK: - CHAT DETAIL

struct ChatDetailView: View {

    @EnvironmentObject var app: AppState
    @AppStorage("ghostDeleted") private var ghostDeleted = true
    @AppStorage("visualPremium") private var premium = true
    let chatID: Int

    @State private var message = ""
    @State private var transcribed = false

    var chat: ChatItem? {
        app.chats.first { $0.id == chatID }
    }

    var body: some View {
        VStack(spacing: 0) {

            if let chat = chat {

                ScrollView {
                    LazyVStack(spacing: 12) {

                        ForEach(chat.messages) { item in

                            if !item.deleted || ghostDeleted {
                                HStack {
                                    if item.outgoing {
                                        Spacer(minLength: 45)
                                    }

                                    VStack(alignment: .leading, spacing: 6) {

                                        if item.deleted {
                                            Label("Удалено: \(item.text)", systemImage: "trash")
                                                .foregroundStyle(.red)
                                                .font(.caption.bold())
                                        } else if item.voice {
                                            VStack(alignment: .leading, spacing: 6) {
                                                HStack {
                                                    Image(systemName: "play.circle.fill")
                                                        .font(.title2)
                                                    Text("0:14 · Голосовое")
                                                        .font(.subheadline)
                                                    if premium {
                                                        Button("→А") {
                                                            transcribed.toggle()
                                                        }
                                                        .font(.caption.bold())
                                                        .padding(.horizontal, 6)
                                                        .padding(.vertical, 2)
                                                        .background(.white.opacity(0.2))
                                                        .clipShape(Capsule())
                                                    }
                                                }
                                                if transcribed {
                                                    Text("«Привет, зацени как круто выглядит новый профиль!»")
                                                        .font(.caption)
                                                        .foregroundStyle(.white.opacity(0.85))
                                                }
                                            }
                                        } else {
                                            Text(item.text)
                                        }

                                        if let reaction = item.reaction {
                                            Text(reaction)
                                                .font(.caption)
                                        }
                                    }
                                    .padding(12)
                                    .background(
                                        item.deleted
                                        ? Color.red.opacity(0.18)
                                        : (item.outgoing ? app.themeColor.opacity(0.85) : Color(.darkGray))
                                    )
                                    .overlay {
                                        if item.deleted {
                                            RoundedRectangle(cornerRadius: 17)
                                                .stroke(.red.opacity(0.5), lineWidth: 1)
                                        }
                                    }
                                    .clipShape(RoundedRectangle(cornerRadius: 17))
                                    .onTapGesture {
                                        withAnimation(.spring()) {
                                            app.react(item.id, chatID: chatID)
                                        }
                                    }

                                    if !item.outgoing {
                                        Spacer(minLength: 45)
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }

                HStack(spacing: 10) {

                    Image(systemName: "paperclip")
                        .foregroundStyle(.secondary)

                    TextField("Сообщение", text: $message)

                    Button {
                        app.send(message, to: chatID)
                        message = ""
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title)
                            .foregroundStyle(app.themeColor)
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
            }
        }
        .background(Color.black)
        .navigationTitle(chat?.name ?? "Чат")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    ProfileView(isOwn: false)
                } label: {
                    Image(systemName: "person.crop.circle")
                }
            }
        }
    }
}

// MARK: - CONTACTS & CALLS

struct ContactsView: View {

    @EnvironmentObject var app: AppState
    @State private var search = ""

    var body: some View {
        List {
            ForEach(app.chats.filter {
                $0.category == "Личные" &&
                (search.isEmpty ||
                 $0.name.localizedCaseInsensitiveContains(search))
            }) { contact in

                NavigationLink {
                    ProfileView(isOwn: false)
                } label: {
                    HStack(spacing: 12) {
                        AvatarView(title: contact.avatar, color: contact.color)

                        VStack(alignment: .leading) {
                            Text(contact.name)
                                .font(.headline)

                            Text(contact.online ? "В сети" : "Был(а) недавно")
                                .font(.caption)
                                .foregroundStyle(contact.online ? .green : .secondary)
                        }
                    }
                }
                .listRowBackground(Color.black)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.black)
        .navigationTitle("Контакты")
        .searchable(text: $search)
    }
}

struct CallsView: View {

    @EnvironmentObject var app: AppState
    @State private var missedOnly = false

    var body: some View {
        List {

            Toggle("Только пропущенные", isOn: $missedOnly)
                .listRowBackground(Color.black)

            ForEach(
                app.calls.filter { !missedOnly || $0.contains("Пропущенный") },
                id: \.self
            ) { call in

                HStack {
                    Image(systemName: "phone.fill")
                        .foregroundStyle(call.contains("Пропущенный") ? .red : .green)

                    Text(call)

                    Spacer()

                    Image(systemName: "video")
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 7)
                .listRowBackground(Color.black)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.black)
        .navigationTitle("Звонки")
    }
}
// MARK: - PROFILE

struct ProfileView: View {

    @EnvironmentObject var app: AppState
    @AppStorage("visualPremium") private var premium = true
    @AppStorage("businessEnabled") private var business = true
    @AppStorage("verifiedPreview") private var verified = true
    @AppStorage("customID") private var customID = "88888888"
    @AppStorage("registrationDate") private var registrationDate = "01.01.2024"
    var isOwn: Bool

    @State private var profileTab = "Подарки"

    private let tabs = [
        "Подарки", "Медиа", "Файлы", "Голосовые", "Ссылки"
    ]

    var body: some View {
        ScrollView {

            VStack(spacing: 20) {

                ZStack {
                    RoundedRectangle(cornerRadius: 25)
                        .fill(
                            LinearGradient(
                                colors: [
                                    app.themeColor.opacity(0.85),
                                    .purple.opacity(0.5),
                                    .black
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 190)

                    VStack {
                        Spacer()

                        AvatarView(
                            title: isOwn ? String(app.profileName.prefix(1)) : "M",
                            color: app.themeColor,
                            size: 105
                        )
                        .overlay {
                            Circle().stroke(.white.opacity(0.4), lineWidth: 3)
                        }

                        Spacer()
                    }
                }

                VStack(spacing: 7) {

                    HStack(spacing: 6) {
                        Text(isOwn ? app.profileName : "Alex Morgan")
                            .font(.title.bold())

                        if verified {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(.blue)
                        }

                        if premium {
                            Text(app.selectedStatus)
                            Text("★")
                                .foregroundStyle(.yellow)
                        }
                    }

                    Text(isOwn ? "@\(app.username)" : "@alexmorgan")
                        .foregroundStyle(app.themeColor)

                    Text(app.bio)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                VStack(alignment: .leading, spacing: 13) {

                    infoRow("Телефон", isOwn ? app.phone : "+888 0 123")
                    infoRow("Username", isOwn ? "@\(app.username)" : "@alexmorgan")
                    infoRow("ID аккаунта", customID)
                    infoRow("Дата регистрации", registrationDate)

                    if business {
                        Divider()
                        infoRow("Telegram Business", "Открыто до 22:00")
                        infoRow("Адрес", "Москва, Пресненская наб., 12")
                    }
                }
                .glass()

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(tabs, id: \.self) { item in
                            Button {
                                profileTab = item
                            } label: {
                                Text(item)
                                    .font(.caption.bold())
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 9)
                                    .background(
                                        profileTab == item
                                        ? app.themeColor
                                        : Color.gray.opacity(0.2)
                                    )
                                    .foregroundStyle(.white)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }

                if profileTab == "Подарки" {
                    giftsGrid
                } else {
                    ContentUnavailableView(
                        profileTab,
                        systemImage: "square.grid.2x2",
                        description: Text("Локальная коллекция")
                    )
                }
            }
            .padding()
        }
        .background(Color.black)
        .navigationTitle("Профиль")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
        }
        .font(.subheadline)
    }

    private var giftsGrid: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ],
            spacing: 12
        ) {
            ForEach(Array(app.gifts.enumerated()), id: \.element.id) { index, gift in

                NavigationLink {
                    GiftDetailView(index: index)
                } label: {
                    VStack(spacing: 8) {
                        Text(gift.emoji)
                            .font(.system(size: 43))

                        Text(gift.name)
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .lineLimit(1)

                        if gift.collectible {
                            Text("#\(gift.number)")
                                .font(.caption2.bold())
                                .foregroundStyle(.yellow)
                        } else {
                            Text("Улучшить")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(
                        gift.collectible
                        ? Color.purple.opacity(0.25)
                        : Color.white.opacity(0.06)
                    )
                    .overlay {
                        if gift.collectible {
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(.yellow.opacity(0.5), lineWidth: 1)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                }
            }
        }
    }
}

// MARK: - GIFT DETAIL

struct GiftDetailView: View {

    @EnvironmentObject var app: AppState
    let index: Int

    @State private var selectedBackdrop = "Cyberpunk Neon"
    @State private var showUpgradeAlert = false
    @State private var showSuccess = false

    private let backdrops = [
        "Cyberpunk Neon",
        "Gold Rush",
        "Midnight Emerald",
        "Royal Purple",
        "Crystal Blue"
    ]

    var body: some View {
        Group {
            if app.gifts.indices.contains(index) {
                giftContent
            } else {
                ContentUnavailableView("Подарок не найден", systemImage: "gift")
            }
        }
        .background(Color.black)
        .navigationTitle("Коллекция")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Недостаточно Stars", isPresented: $showUpgradeAlert) {
            Button("Закрыть", role: .cancel) {}
        } message: {
            Text("Для улучшения необходимо 25 Stars.")
        }
        .alert("Подарок улучшен до NFT!", isPresented: $showSuccess) {
            Button("Отлично", role: .cancel) {}
        } message: {
            Text("Коллекционный предмет добавлен в вашу витрину профиля.")
        }
    }

    private var giftContent: some View {
        let gift = app.gifts[index]

        return ScrollView {
            VStack(spacing: 22) {

                ZStack {
                    RoundedRectangle(cornerRadius: 28)
                        .fill(
                            LinearGradient(
                                colors: backdropColors(gift.collectible ? gift.backdrop : selectedBackdrop),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 290)

                    Circle()
                        .fill(.white.opacity(0.08))
                        .frame(width: 190, height: 190)
                        .blur(radius: 15)

                    Text(gift.emoji)
                        .font(.system(size: 115))
                        .shadow(color: .white.opacity(0.3), radius: 20)
                }
                .padding(.horizontal)

                VStack(spacing: 8) {
                    Text(gift.name)
                        .font(.largeTitle.bold())

                    Text(gift.collectible ? "COLLECTIBLE #\(gift.number)" : "STANDARD GIFT")
                        .font(.caption.bold())
                        .tracking(2)
                        .foregroundStyle(.yellow)

                    Text(gift.collectible ? "Коллекционный NFT-предмет" : "Доступно улучшение до NFT")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 15) {
                    Text("Выбор фона (Backdrop)")
                        .font(.headline)

                    ForEach(backdrops, id: \.self) { backdrop in
                        Button {
                            selectedBackdrop = backdrop
                            if gift.collectible {
                                app.gifts[index].backdrop = backdrop
                            }
                        } label: {
                            HStack {
                                Circle()
                                    .fill(backdropColors(backdrop)[0])
                                    .frame(width: 22, height: 22)

                                Text(backdrop)

                                Spacer()

                                if (gift.collectible ? gift.backdrop : selectedBackdrop) == backdrop {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.green)
                                }
                            }
                            .padding(12)
                            .background(.white.opacity(0.06))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .padding(.horizontal)

                if gift.collectible {
                    VStack(spacing: 12) {
                        Label("COLLECTIBLE NFT", systemImage: "sparkles")
                            .foregroundStyle(.yellow)
                            .font(.headline)

                        Text("#\(gift.number) / 5000")
                            .font(.title2.bold())

                        Text("Фон: \(gift.backdrop)")
                            .foregroundStyle(.secondary)

                        Text("Редкость: 0.5% (Уникальный экземпляр)")
                            .font(.caption)
                            .foregroundStyle(.green)
                    }
                    .glass()
                    .padding(.horizontal)
                } else {
                    Button {
                        guard app.balance >= 25 else {
                            showUpgradeAlert = true
                            return
                        }

                        app.upgrade(index)
                        app.gifts[index].backdrop = selectedBackdrop

                        if app.gifts[index].collectible {
                            showSuccess = true
                        }
                    } label: {
                        Label("Улучшить за 25 ★", systemImage: "sparkles")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [.orange, .yellow],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundStyle(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                    }
                    .padding(.horizontal)
                }

                Text("Баланс: \(app.balance) ★")
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical)
        }
    }

    private func backdropColors(_ name: String) -> [Color] {
        switch name {
        case "Gold Rush": return [.orange, .yellow, .brown]
        case "Midnight Emerald": return [.green, .black, .mint]
        case "Royal Purple": return [.purple, .indigo, .black]
        case "Crystal Blue": return [.cyan, .blue, .indigo]
        default: return [.purple, .blue, .black]
        }
    }
}
// MARK: - WALLET & SETTINGS

struct WalletView: View {

    @EnvironmentObject var app: AppState
    @State private var showRefillConfirmation = false
    @State private var showTransactionHistory = true

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {

                VStack(spacing: 12) {
                    Text("★")
                        .font(.system(size: 110))
                        .foregroundStyle(
                            LinearGradient(colors: [.yellow, .orange], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .shadow(color: .yellow.opacity(0.6), radius: 25)

                    Text("Telegram Stars")
                        .font(.largeTitle.bold())
                }

                VStack(spacing: 10) {
                    Text("Текущий баланс")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 8) {
                        Text("\(app.balance)")
                            .font(.system(size: 36, weight: .bold))
                            .monospacedDigit()

                        Text("★")
                            .font(.largeTitle)
                            .foregroundStyle(.yellow)
                    }
                }
                .frame(maxWidth: .infinity)
                .glass()

                Button {
                    showRefillConfirmation = true
                } label: {
                    Label("Пополнить баланс · +1000 ★", systemImage: "plus.circle.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing))
                        .foregroundStyle(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                }

                VStack(alignment: .leading, spacing: 15) {
                    Button {
                        withAnimation { showTransactionHistory.toggle() }
                    } label: {
                        HStack {
                            Text("История операций")
                                .font(.headline)
                            Spacer()
                            Image(systemName: showTransactionHistory ? "chevron.up" : "chevron.down")
                        }
                    }
                    .foregroundStyle(.white)

                    if showTransactionHistory {
                        ForEach(Array(app.transactions.enumerated()), id: \.offset) { index, transaction in
                            HStack(spacing: 12) {
                                Image(systemName: "star.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(.yellow)
                                Text(transaction)
                                    .font(.subheadline)
                                Spacer()
                            }
                            if index != app.transactions.count - 1 { Divider() }
                        }
                    }
                }
                .glass()
            }
            .padding()
        }
        .background(Color.black)
        .navigationTitle("Stars Wallet")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Пополнить баланс?", isPresented: $showRefillConfirmation) {
            Button("Отмена", role: .cancel) {}
            Button("Добавить") { withAnimation(.spring()) { app.refill() } }
        } message: {
            Text("На ваш баланс будет добавлено 1000 ★.")
        }
    }
}

struct SettingsView: View {

    @EnvironmentObject var app: AppState

    var body: some View {
        List {
            Section("Мой аккаунт") {
                NavigationLink {
                    ProfileView(isOwn: true)
                } label: {
                    HStack(spacing: 15) {
                        AvatarView(title: String(app.profileName.prefix(1)), color: app.themeColor, size: 68)
                        VStack(alignment: .leading, spacing: 5) {
                            HStack {
                                Text(app.profileName).font(.headline)
                                Text(app.selectedStatus)
                            }
                            Text("@\(app.username)").font(.caption).foregroundStyle(.secondary)
                            Text(app.phone).font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 7)
                }
            }

            Section("Custom Mod") {
                NavigationLink {
                    ModSettingsView()
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.title2)
                            .foregroundStyle(.purple)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Настройки мода").font(.headline)
                            Text("Подмена номера, Premium, подарки, без VPN").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 5)
                }
            }

            Section("Premium & Stars") {
                NavigationLink {
                    WalletView()
                } label: {
                    Label {
                        VStack(alignment: .leading) {
                            Text("Stars Wallet")
                            Text("\(app.balance) ★").font(.caption).foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "star.fill").foregroundStyle(.yellow)
                    }
                }

                NavigationLink {
                    ProfileView(isOwn: true)
                } label: {
                    Label("Коллекция подарков", systemImage: "gift.fill")
                }
            }

            Section("Основные") {
                settingsLink("Избранное", "Сохранённые сообщения и медиа", "bookmark.fill")
                NavigationLink { CallsView() } label: { Label("Недавние звонки", systemImage: "phone.fill") }
                settingsLink("Устройства", "Активные сессии iPhone и Mac", "laptopcomputer")
                settingsLink("Папки с чатами", "Управление вкладками чатов", "folder.fill")
                settingsLink("Уведомления и звуки", "Настройка оповещений", "bell.badge.fill")
                settingsLink("Конфиденциальность", "Код-пароль и 2FA", "lock.fill")
                settingsLink("Данные и память", "Использование сети и кэш", "externaldrive.fill")
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.black)
        .navigationTitle("Настройки")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func settingsLink(_ title: String, _ subtitle: String, _ icon: String) -> some View {
        NavigationLink {
            SettingsInfoView(title: title, subtitle: subtitle, icon: icon)
        } label: {
            Label(title, systemImage: icon)
        }
    }
}

struct ModSettingsView: View {

    @EnvironmentObject var app: AppState

    @AppStorage("visualPremium") private var premium = true
    @AppStorage("businessEnabled") private var business = true
    @AppStorage("proxyPreview") private var proxy = true
    @AppStorage("proxyLocation") private var location = "Нидерланды"
    @AppStorage("ghostRead") private var ghostRead = true
    @AppStorage("ghostOnline") private var ghostOnline = true
    @AppStorage("ghostDeleted") private var ghostDeleted = true
    @AppStorage("verifiedPreview") private var verified = true
    @AppStorage("customID") private var customID = "88888888"
    @AppStorage("registrationDate") private var registrationDate = "01.01.2024"

    @State private var newGiftEmoji = "👑"
    @State private var newGiftName = "Royal Crown"

    private let locations = ["Нидерланды", "Германия", "Финляндия", "Япония"]
    private let emojis = ["👑", "🔥", "💎", "🚀", "🌙", "⭐", "🦋", "🐱"]
    private let colors = ["Blue", "Purple", "Gold", "Emerald", "Rose"]

    var body: some View {
        Form {
            Section("Соединение без VPN") {
                Toggle("Встроенный MTProto Proxy", isOn: $proxy)
                Picker("Локация сервера", selection: $location) {
                    ForEach(locations, id: \.self) { Text($0) }
                }
            }

            Section("Подмена данных профиля") {
                TextField("Имя", text: $app.profileName)
                TextField("@username", text: $app.username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                TextField("Номер телефона", text: $app.phone)
                    .keyboardType(.phonePad)
                TextField("ID аккаунта", text: $customID)
                    .keyboardType(.numberPad)
                TextField("Дата регистрации", text: $registrationDate)
                TextField("О себе", text: $app.bio, axis: .vertical)
                    .lineLimit(2...4)
            }

            Section("Premium, Статусы и Business") {
                Toggle("Telegram Premium", isOn: $premium)
                Toggle("Галочка верификации", isOn: $verified)
                Toggle("Telegram Business", isOn: $business)
                Picker("Эмодзи-статус", selection: $app.selectedStatus) {
                    ForEach(emojis, id: \.self) { Text($0) }
                }
                Picker("Цвет профиля", selection: $app.selectedColor) {
                    ForEach(colors, id: \.self) { Text($0) }
                }
            }

            Section("Добавить подарок в профиль") {
                TextField("Эмодзи подарка", text: $newGiftEmoji)
                TextField("Название подарка", text: $newGiftName)
                Button("Добавить на витрину") {
                    app.addGift(emoji: newGiftEmoji, name: newGiftName)
                }
                .foregroundStyle(.yellow)
            }

            Section("Ghost Mode (Режим призрака)") {
                Toggle("Не читать сообщения", isOn: $ghostRead)
                Toggle("Скрывать статус онлайн", isOn: $ghostOnline)
                Toggle("Показывать удалённые сообщения", isOn: $ghostDeleted)
            }
        }
        .navigationTitle("Настройки мода")
        .navigationBarTitleDisplayMode(.inline)
        .scrollContentBackground(.hidden)
        .background(Color.black)
    }
}

struct SettingsInfoView: View {
    let title: String
    let subtitle: String
    let icon: String

    var body: some View {
        List {
            Section {
                VStack(spacing: 14) {
                    Image(systemName: icon)
                        .font(.system(size: 42))
                        .foregroundStyle(.blue)
                    Text(title).font(.title2.bold())
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
            }

            Section("Информация") {
                LabeledContent("Статус", value: "Активно")
                LabeledContent("Версия", value: "1.0.0")
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.black)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
struct ContentUnavailableView: View {
    let title: String
    let systemImage: String
    var description: Text? = nil

    init(_ title: String, systemImage: String, description: Text? = nil) {
        self.title = title
        self.systemImage = systemImage
        self.description = description
    }

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 36))
                .foregroundStyle(.secondary)
            Text(title)
                .font(.headline)
            if let description {
                description
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }
}

