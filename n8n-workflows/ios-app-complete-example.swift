// ==========================================
// Application iOS Complète - Agent Secrétaire Déménagement
// SwiftUI + Combine + Async/Await
// ==========================================

import SwiftUI
import Combine
import Firebase
import FirebaseMessaging
import UserNotifications

// MARK: - App Entry Point
@main
struct DemenagementApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .onAppear {
                    // Demander les permissions de notification au démarrage
                    PushNotificationService.shared.requestAuthorization { granted in
                        print("Notifications: \(granted ? "Activées" : "Désactivées")")
                    }
                }
        }
    }
}

// MARK: - App Delegate
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Configuration Firebase
        FirebaseApp.configure()

        // Configuration des notifications
        UNUserNotificationCenter.current().delegate = PushNotificationService.shared
        Messaging.messaging().delegate = PushNotificationService.shared

        return true
    }

    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
    }
}

// MARK: - App State
class AppState: ObservableObject {
    @Published var currentTab: Tab = .home
    @Published var userProfile: UserProfile?
    @Published var isOnboarded: Bool = UserDefaults.standard.bool(forKey: "isOnboarded")

    enum Tab {
        case home
        case estimation
        case reservations
        case chat
        case profile
    }

    func completeOnboarding() {
        isOnboarded = true
        UserDefaults.standard.set(true, forKey: "isOnboarded")
    }
}

// MARK: - User Profile Model
struct UserProfile: Codable {
    let name: String
    let email: String
    let phone: String
    var deviceToken: String?
}

// MARK: - Main Content View
struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        if !appState.isOnboarded {
            OnboardingView()
        } else {
            MainTabView()
        }
    }
}

// MARK: - Onboarding View
struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentPage = 0

    let pages = [
        OnboardingPage(
            image: "truck.box.fill",
            title: "Bienvenue",
            description: "Simplifiez vos déménagements avec notre assistant IA intelligent"
        ),
        OnboardingPage(
            image: "dollarsign.circle.fill",
            title: "Estimations Instantanées",
            description: "Obtenez des estimations de prix en quelques secondes"
        ),
        OnboardingPage(
            image: "calendar.badge.clock",
            title: "Réservation Facile",
            description: "Réservez votre déménagement directement depuis l'app"
        ),
        OnboardingPage(
            image: "bell.fill",
            title: "Notifications",
            description: "Restez informé de l'état de votre déménagement"
        )
    ]

    var body: some View {
        VStack {
            TabView(selection: $currentPage) {
                ForEach(pages.indices, id: \.self) { index in
                    OnboardingPageView(page: pages[index])
                        .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle())
            .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))

            Button(action: {
                if currentPage < pages.count - 1 {
                    withAnimation {
                        currentPage += 1
                    }
                } else {
                    appState.completeOnboarding()
                }
            }) {
                Text(currentPage < pages.count - 1 ? "Suivant" : "Commencer")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .padding(.horizontal, 40)
            }
            .padding(.bottom, 40)
        }
    }
}

struct OnboardingPage {
    let image: String
    let title: String
    let description: String
}

struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 30) {
            Spacer()

            Image(systemName: page.image)
                .font(.system(size: 100))
                .foregroundColor(.blue)

            Text(page.title)
                .font(.largeTitle)
                .fontWeight(.bold)

            Text(page.description)
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView(selection: $appState.currentTab) {
            HomeView()
                .tabItem {
                    Label("Accueil", systemImage: "house.fill")
                }
                .tag(AppState.Tab.home)

            EstimationView()
                .tabItem {
                    Label("Estimation", systemImage: "dollarsign.circle.fill")
                }
                .tag(AppState.Tab.estimation)

            ReservationsView()
                .tabItem {
                    Label("Réservations", systemImage: "calendar")
                }
                .tag(AppState.Tab.reservations)

            ChatView()
                .tabItem {
                    Label("Chat", systemImage: "message.fill")
                }
                .tag(AppState.Tab.chat)

            ProfileView()
                .tabItem {
                    Label("Profil", systemImage: "person.fill")
                }
                .tag(AppState.Tab.profile)
        }
        .accentColor(.blue)
    }
}

// MARK: - Home View
struct HomeView: View {
    @State private var showEstimationSheet = false
    @State private var showReservationSheet = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Bonjour! 👋")
                            .font(.title)
                            .fontWeight(.bold)

                        Text("Comment pouvons-nous vous aider aujourd'hui?")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 20)

                    // Quick Actions
                    VStack(spacing: 16) {
                        QuickActionCard(
                            icon: "dollarsign.circle.fill",
                            title: "Estimation Gratuite",
                            description: "Obtenez un prix en quelques secondes",
                            color: .blue
                        ) {
                            showEstimationSheet = true
                        }

                        QuickActionCard(
                            icon: "calendar.badge.plus",
                            title: "Réserver un Déménagement",
                            description: "Choisissez votre date et heure",
                            color: .green
                        ) {
                            showReservationSheet = true
                        }

                        QuickActionCard(
                            icon: "message.fill",
                            title: "Poser une Question",
                            description: "Discutez avec notre assistant IA",
                            color: .orange
                        ) {
                            // Navigate to chat
                        }
                    }
                    .padding(.horizontal)

                    // Services
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Nos Services")
                            .font(.headline)
                            .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ServiceCard(icon: "house.fill", title: "Résidentiel", description: "Appartements et maisons")
                                ServiceCard(icon: "building.2.fill", title: "Commercial", description: "Bureaux et commerces")
                                ServiceCard(icon: "shippingbox.fill", title: "Livraison", description: "Colis et meubles")
                                ServiceCard(icon: "archivebox.fill", title: "Entreposage", description: "Solutions de stockage")
                            }
                            .padding(.horizontal)
                        }
                    }

                    // Testimonials
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Témoignages")
                            .font(.headline)
                            .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                TestimonialCard(
                                    name: "Marie L.",
                                    rating: 5,
                                    text: "Service excellent! L'équipe était professionnelle et rapide."
                                )
                                TestimonialCard(
                                    name: "Jean T.",
                                    rating: 5,
                                    text: "Prix très compétitif et l'app est super facile à utiliser!"
                                )
                                TestimonialCard(
                                    name: "Sophie M.",
                                    rating: 5,
                                    text: "J'ai adoré pouvoir tout faire depuis mon téléphone."
                                )
                            }
                            .padding(.horizontal)
                        }
                    }

                    // Contact
                    VStack(spacing: 12) {
                        Text("Besoin d'aide?")
                            .font(.headline)

                        HStack(spacing: 20) {
                            Button(action: {
                                if let url = URL(string: "tel:\(AppConstants.companyPhone)") {
                                    UIApplication.shared.open(url)
                                }
                            }) {
                                HStack {
                                    Image(systemName: "phone.fill")
                                    Text("Appeler")
                                }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                            }

                            Button(action: {
                                if let url = URL(string: "mailto:\(AppConstants.companyEmail)") {
                                    UIApplication.shared.open(url)
                                }
                            }) {
                                HStack {
                                    Image(systemName: "envelope.fill")
                                    Text("Email")
                                }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("🚚 Déménagement Express")
            .sheet(isPresented: $showEstimationSheet) {
                EstimationView()
            }
            .sheet(isPresented: $showReservationSheet) {
                ReservationFormView()
            }
        }
    }
}

// MARK: - Quick Action Card
struct QuickActionCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 40))
                    .foregroundColor(color)
                    .frame(width: 60)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text(description)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
        }
    }
}

// MARK: - Service Card
struct ServiceCard: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(.blue)

            Text(title)
                .font(.headline)

            Text(description)
                .font(.caption)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(width: 150, height: 150)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Testimonial Card
struct TestimonialCard: View {
    let name: String
    let rating: Int
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ForEach(0..<rating, id: \.self) { _ in
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.caption)
                }
            }

            Text(text)
                .font(.subheadline)
                .foregroundColor(.primary)
                .lineLimit(3)

            Text("- \(name)")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding()
        .frame(width: 250)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Reservations View
struct ReservationsView: View {
    @StateObject private var viewModel = ReservationsViewModel()

    var body: some View {
        NavigationView {
            Group {
                if viewModel.reservations.isEmpty {
                    EmptyReservationsView()
                } else {
                    List {
                        ForEach(viewModel.reservations) { reservation in
                            ReservationRow(reservation: reservation)
                        }
                    }
                }
            }
            .navigationTitle("Mes Réservations")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        viewModel.showNewReservation = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showNewReservation) {
                ReservationFormView()
            }
            .onAppear {
                viewModel.loadReservations()
            }
        }
    }
}

struct EmptyReservationsView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 80))
                .foregroundColor(.gray)

            Text("Aucune réservation")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Créez votre première réservation pour commencer!")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

struct Reservation: Identifiable, Codable {
    let id: String
    let date: Date
    let heureDebut: String
    let heureFin: String
    let adresseOrigine: String
    let adresseDestination: String
    let statut: String
    let estimationMin: Double
    let estimationMax: Double
}

struct ReservationRow: View {
    let reservation: Reservation

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(reservation.date, style: .date)
                    .font(.headline)

                Spacer()

                StatusBadge(status: reservation.statut)
            }

            Text("\(reservation.heureDebut) - \(reservation.heureFin)")
                .font(.subheadline)
                .foregroundColor(.gray)

            HStack(spacing: 4) {
                Image(systemName: "arrow.right")
                    .font(.caption)
                    .foregroundColor(.blue)

                VStack(alignment: .leading, spacing: 4) {
                    Text(reservation.adresseOrigine)
                        .font(.caption)

                    Text(reservation.adresseDestination)
                        .font(.caption)
                }
            }

            Text("\(Int(reservation.estimationMin))$ - \(Int(reservation.estimationMax))$")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.green)
        }
        .padding(.vertical, 8)
    }
}

struct StatusBadge: View {
    let status: String

    var color: Color {
        switch status {
        case "confirmée":
            return .green
        case "en_attente":
            return .orange
        case "annulée":
            return .red
        default:
            return .gray
        }
    }

    var body: some View {
        Text(status.capitalized)
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.2))
            .foregroundColor(color)
            .cornerRadius(4)
    }
}

// MARK: - Reservations ViewModel
class ReservationsViewModel: ObservableObject {
    @Published var reservations: [Reservation] = []
    @Published var showNewReservation = false
    @Published var isLoading = false

    func loadReservations() {
        // TODO: Charger depuis l'API ou le cache local
        // Pour l'exemple, on utilise des données fictives
        reservations = []
    }
}

// MARK: - Reservation Form View
struct ReservationFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedDate = Date()
    @State private var selectedTime = "09:00"
    @State private var adresseOrigine = ""
    @State private var adresseDestination = ""
    @State private var notes = ""

    let timeSlots = ["08:00", "09:00", "10:00", "11:00", "13:00", "14:00", "15:00", "16:00"]

    var body: some View {
        NavigationView {
            Form {
                Section("Date et Heure") {
                    DatePicker("Date", selection: $selectedDate, displayedComponents: .date)

                    Picker("Heure de début", selection: $selectedTime) {
                        ForEach(timeSlots, id: \.self) { time in
                            Text(time).tag(time)
                        }
                    }
                }

                Section("Adresses") {
                    TextField("Adresse d'origine", text: $adresseOrigine)
                    TextField("Adresse de destination", text: $adresseDestination)
                }

                Section("Notes additionnelles") {
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("Nouvelle Réservation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Annuler") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Réserver") {
                        // TODO: Envoyer la réservation
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
        }
    }
}

// MARK: - Chat View
struct ChatView: View {
    @StateObject private var viewModel = ChatViewModel()

    var body: some View {
        NavigationView {
            VStack {
                ScrollView {
                    ScrollViewReader { proxy in
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.messages) { message in
                                ChatBubble(message: message)
                                    .id(message.id)
                            }
                        }
                        .padding()
                        .onChange(of: viewModel.messages.count) { _ in
                            if let lastMessage = viewModel.messages.last {
                                withAnimation {
                                    proxy.scrollTo(lastMessage.id, anchor: .bottom)
                                }
                            }
                        }
                    }
                }

                // Input area
                HStack(spacing: 12) {
                    TextField("Votre message...", text: $viewModel.inputText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())

                    Button(action: {
                        viewModel.sendMessage()
                    }) {
                        Image(systemName: "paperplane.fill")
                            .foregroundColor(.white)
                            .padding(10)
                            .background(viewModel.inputText.isEmpty ? Color.gray : Color.blue)
                            .clipShape(Circle())
                    }
                    .disabled(viewModel.inputText.isEmpty)
                }
                .padding()
                .background(Color(.systemGray6))
            }
            .navigationTitle("Chat IA")
        }
    }
}

struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
    let timestamp: Date
}

class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = [
        ChatMessage(text: "Bonjour! Comment puis-je vous aider aujourd'hui?", isUser: false, timestamp: Date())
    ]
    @Published var inputText = ""
    @Published var isLoading = false

    func sendMessage() {
        guard !inputText.isEmpty else { return }

        let userMessage = ChatMessage(text: inputText, isUser: true, timestamp: Date())
        messages.append(userMessage)

        let messageToSend = inputText
        inputText = ""
        isLoading = true

        // TODO: Envoyer à l'API
        // Pour l'instant, simuler une réponse
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            let botResponse = ChatMessage(
                text: "Merci pour votre message. Je traite votre demande...",
                isUser: false,
                timestamp: Date()
            )
            self.messages.append(botResponse)
            self.isLoading = false
        }
    }
}

struct ChatBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.isUser {
                Spacer()
            }

            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                Text(message.text)
                    .padding(12)
                    .background(message.isUser ? Color.blue : Color(.systemGray5))
                    .foregroundColor(message.isUser ? .white : .primary)
                    .cornerRadius(16)

                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }

            if !message.isUser {
                Spacer()
            }
        }
    }
}

// MARK: - Profile View
struct ProfileView: View {
    @State private var name = UserDefaults.standard.string(forKey: "userName") ?? ""
    @State private var email = UserDefaults.standard.string(forKey: "userEmail") ?? ""
    @State private var phone = UserDefaults.standard.string(forKey: "userPhone") ?? ""
    @State private var notificationsEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")

    var body: some View {
        NavigationView {
            Form {
                Section("Informations Personnelles") {
                    TextField("Nom", text: $name)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                    TextField("Téléphone", text: $phone)
                        .keyboardType(.phonePad)
                }

                Section("Préférences") {
                    Toggle("Notifications Push", isOn: $notificationsEnabled)
                        .onChange(of: notificationsEnabled) { value in
                            UserDefaults.standard.set(value, forKey: "notificationsEnabled")
                            if value {
                                PushNotificationService.shared.requestAuthorization { _ in }
                            }
                        }
                }

                Section("À Propos") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                            .foregroundColor(.gray)
                    }

                    Link("Conditions d'utilisation", destination: URL(string: "https://example.com/terms")!)
                    Link("Politique de confidentialité", destination: URL(string: "https://example.com/privacy")!)
                }

                Section {
                    Button("Sauvegarder") {
                        saveProfile()
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundColor(.blue)
                }
            }
            .navigationTitle("Profil")
        }
    }

    private func saveProfile() {
        UserDefaults.standard.set(name, forKey: "userName")
        UserDefaults.standard.set(email, forKey: "userEmail")
        UserDefaults.standard.set(phone, forKey: "userPhone")
    }
}
