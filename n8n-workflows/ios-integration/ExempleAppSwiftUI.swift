//
//  ExempleAppSwiftUI.swift
//  Application complète d'exemple pour l'intégration de l'Agent Secrétaire IA
//
//  Compatible: iOS 15.0+
//  Framework: SwiftUI
//

import SwiftUI
import CoreLocation

// MARK: - App Entry Point

@main
struct DemenagementExpressApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
        }
    }
}

// MARK: - App State

class AppState: ObservableObject {
    @Published var currentUser: User?
    @Published var isAuthenticated: Bool = false

    // Configuration API
    let apiConfig = DemenagementAPIConfig(
        baseURL: "https://your-n8n.com/webhook/demenagement-webhook",
        apiKey: nil, // Ajoutez votre clé ici si nécessaire
        enableLogging: true
    )

    lazy var api: DemenagementAPI = {
        DemenagementAPI(config: apiConfig)
    }()
}

// MARK: - Models

struct User: Codable {
    var nom: String
    var prenom: String
    var email: String
    var telephone: String

    var nomComplet: String {
        "\(prenom) \(nom)"
    }
}

// MARK: - Main Content View

struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView {
            AccueilView()
                .tabItem {
                    Label("Accueil", systemImage: "house.fill")
                }

            NouvelleDemandeView()
                .tabItem {
                    Label("Nouvelle Demande", systemImage: "plus.circle.fill")
                }

            MesDemandesView()
                .tabItem {
                    Label("Mes Demandes", systemImage: "list.bullet")
                }

            ProfilView()
                .tabItem {
                    Label("Profil", systemImage: "person.fill")
                }
        }
        .accentColor(.blue)
    }
}

// MARK: - Accueil View

struct AccueilView: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header avec logo
                    HeaderView()

                    // Services rapides
                    ServicesRapidesView()

                    // Témoignages
                    TemoignagesView()

                    // Contact rapide
                    ContactRapideView()
                }
                .padding()
            }
            .navigationTitle("Déménagement Express")
        }
    }
}

struct HeaderView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "shippingbox.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)

            Text("Déménagement Express Québec")
                .font(.title2)
                .fontWeight(.bold)

            Text("Votre partenaire de confiance")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            LinearGradient(
                colors: [.blue.opacity(0.1), .blue.opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(12)
    }
}

struct ServicesRapidesView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Nos Services")
                .font(.title3)
                .fontWeight(.bold)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ServiceCard(
                    icon: "dollarsign.circle.fill",
                    title: "Estimation",
                    description: "Prix instantané"
                )

                ServiceCard(
                    icon: "calendar.badge.plus",
                    title: "Réservation",
                    description: "Réservez en ligne"
                )

                ServiceCard(
                    icon: "box.truck.fill",
                    title: "Déménagement",
                    description: "Résidentiel"
                )

                ServiceCard(
                    icon: "building.2.fill",
                    title: "Commercial",
                    description: "Bureaux"
                )
            }
        }
    }
}

struct ServiceCard: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(.blue)

            Text(title)
                .font(.headline)

            Text(description)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(10)
        .shadow(color: .gray.opacity(0.2), radius: 5, x: 0, y: 2)
    }
}

struct TemoignagesView: View {
    let temoignages = [
        ("Jean Tremblay", "Service impeccable! L'équipe était professionnelle et rapide.", 5),
        ("Marie Gagnon", "Excellent rapport qualité-prix. Je recommande!", 5),
        ("Pierre Dubois", "Déménagement sans stress grâce à leur expertise.", 4)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Témoignages")
                .font(.title3)
                .fontWeight(.bold)

            ForEach(temoignages, id: \.0) { temoignage in
                TemoignageCard(
                    nom: temoignage.0,
                    commentaire: temoignage.1,
                    note: temoignage.2
                )
            }
        }
    }
}

struct TemoignageCard: View {
    let nom: String
    let commentaire: String
    let note: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(nom)
                    .fontWeight(.semibold)

                Spacer()

                HStack(spacing: 2) {
                    ForEach(0..<note, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .font(.caption)
                    }
                }
            }

            Text(commentaire)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

struct ContactRapideView: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("Besoin d'aide?")
                .font(.headline)

            HStack(spacing: 16) {
                Button(action: {
                    if let url = URL(string: "tel:+15141234567") {
                        UIApplication.shared.open(url)
                    }
                }) {
                    Label("Appelez-nous", systemImage: "phone.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                Button(action: {
                    if let url = URL(string: "mailto:info@demenagement-express.qc.ca") {
                        UIApplication.shared.open(url)
                    }
                }) {
                    Label("Email", systemImage: "envelope.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Nouvelle Demande View

struct NouvelleDemandeView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = NouvelleDemandeViewModel()

    var body: some View {
        NavigationView {
            Form {
                Section("Vos informations") {
                    TextField("Nom complet", text: $viewModel.nom)
                        .textContentType(.name)

                    TextField("Email", text: $viewModel.email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)

                    TextField("Téléphone", text: $viewModel.telephone)
                        .textContentType(.telephoneNumber)
                        .keyboardType(.phonePad)
                }

                Section("Type de demande") {
                    Picker("Type", selection: $viewModel.typeDemande) {
                        Text("Estimation").tag(TypeDemande.estimation)
                        Text("Réservation").tag(TypeDemande.reservation)
                        Text("Question").tag(TypeDemande.question)
                    }
                    .pickerStyle(.segmented)
                }

                if viewModel.typeDemande != .question {
                    Section("Détails du déménagement") {
                        DatePicker(
                            "Date souhaitée",
                            selection: $viewModel.dateDemenagement,
                            in: Date()...,
                            displayedComponents: .date
                        )

                        HStack {
                            TextField("Adresse d'origine", text: $viewModel.adresseOrigine)
                            Button(action: {
                                viewModel.obtenirLocalisationActuelle()
                            }) {
                                Image(systemName: "location.fill")
                            }
                        }

                        TextField("Adresse de destination", text: $viewModel.adresseDestination)

                        if viewModel.typeDemande == .reservation {
                            DatePicker(
                                "Heure préférée",
                                selection: $viewModel.heurePreferee,
                                displayedComponents: .hourAndMinute
                            )
                        }
                    }
                }

                Section("Votre message") {
                    TextEditor(text: $viewModel.message)
                        .frame(minHeight: 100)
                }

                Section {
                    Button(action: {
                        Task {
                            await viewModel.envoyerDemande(api: appState.api)
                        }
                    }) {
                        if viewModel.isLoading {
                            HStack {
                                ProgressView()
                                Text("Envoi en cours...")
                            }
                        } else {
                            Text("Envoyer ma demande")
                                .frame(maxWidth: .infinity)
                                .fontWeight(.semibold)
                        }
                    }
                    .disabled(viewModel.isLoading || !viewModel.isFormValid)
                }
            }
            .navigationTitle("Nouvelle Demande")
            .alert("Réponse", isPresented: $viewModel.showAlert) {
                Button("OK", role: .cancel) {
                    viewModel.resetForm()
                }
            } message: {
                if let response = viewModel.reponse {
                    VStack(alignment: .leading) {
                        Text(response.message)

                        if let estimation = response.estimation {
                            Text("\nEstimation: \(Int(estimation.min))$ - \(Int(estimation.max))$")
                        }

                        Text("\nRéférence: \(response.reference)")
                    }
                } else if let error = viewModel.errorMessage {
                    Text(error)
                }
            }
        }
    }
}

enum TypeDemande {
    case estimation
    case reservation
    case question
}

class NouvelleDemandeViewModel: ObservableObject {
    @Published var nom = ""
    @Published var email = ""
    @Published var telephone = ""
    @Published var typeDemande: TypeDemande = .estimation
    @Published var dateDemenagement = Date()
    @Published var heurePreferee = Date()
    @Published var adresseOrigine = ""
    @Published var adresseDestination = ""
    @Published var message = ""

    @Published var isLoading = false
    @Published var showAlert = false
    @Published var reponse: DemenagementResponse?
    @Published var errorMessage: String?

    private let locationManager = CLLocationManager()

    var isFormValid: Bool {
        !nom.isEmpty && !email.isEmpty && !telephone.isEmpty && !message.isEmpty
    }

    func obtenirLocalisationActuelle() {
        locationManager.requestWhenInUseAuthorization()
        // Implémenter la logique de géolocalisation
    }

    func envoyerDemande(api: DemenagementAPI) async {
        isLoading = true
        errorMessage = nil
        reponse = nil

        // Construire le message selon le type
        let messageComplet: String
        switch typeDemande {
        case .estimation:
            messageComplet = construireMessageEstimation()
        case .reservation:
            messageComplet = construireMessageReservation()
        case .question:
            messageComplet = message
        }

        let request = DemenagementRequest(
            name: nom,
            email: email,
            phone: telephone,
            message: messageComplet
        )

        do {
            let response = try await api.envoyerDemande(request)

            await MainActor.run {
                self.reponse = response
                self.showAlert = true
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.showAlert = true
                self.isLoading = false
            }
        }
    }

    private func construireMessageEstimation() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .long
        dateFormatter.locale = Locale(identifier: "fr_CA")

        var msg = "Je voudrais une estimation pour un déménagement.\n\n"
        msg += "Date souhaitée: \(dateFormatter.string(from: dateDemenagement))\n"

        if !adresseOrigine.isEmpty {
            msg += "De: \(adresseOrigine)\n"
        }

        if !adresseDestination.isEmpty {
            msg += "Vers: \(adresseDestination)\n"
        }

        if !message.isEmpty {
            msg += "\nDétails supplémentaires:\n\(message)"
        }

        return msg
    }

    private func construireMessageReservation() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .long
        dateFormatter.locale = Locale(identifier: "fr_CA")

        let timeFormatter = DateFormatter()
        timeFormatter.timeStyle = .short
        timeFormatter.locale = Locale(identifier: "fr_CA")

        var msg = "Je veux réserver un déménagement.\n\n"
        msg += "Date: \(dateFormatter.string(from: dateDemenagement))\n"
        msg += "Heure préférée: \(timeFormatter.string(from: heurePreferee))\n"

        if !adresseOrigine.isEmpty {
            msg += "De: \(adresseOrigine)\n"
        }

        if !adresseDestination.isEmpty {
            msg += "Vers: \(adresseDestination)\n"
        }

        if !message.isEmpty {
            msg += "\nDétails supplémentaires:\n\(message)"
        }

        return msg
    }

    func resetForm() {
        nom = ""
        email = ""
        telephone = ""
        message = ""
        adresseOrigine = ""
        adresseDestination = ""
        dateDemenagement = Date()
        heurePreferee = Date()
    }
}

// MARK: - Mes Demandes View

struct MesDemandesView: View {
    @StateObject private var viewModel = MesDemandesViewModel()

    var body: some View {
        NavigationView {
            List {
                if viewModel.demandes.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "tray")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)

                        Text("Aucune demande")
                            .font(.headline)
                            .foregroundColor(.secondary)

                        Text("Vos demandes apparaîtront ici")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    ForEach(viewModel.demandes) { demande in
                        DemandeRowView(demande: demande)
                    }
                    .onDelete(perform: viewModel.supprimerDemande)
                }
            }
            .navigationTitle("Mes Demandes")
            .toolbar {
                EditButton()
            }
        }
    }
}

struct DemandeItem: Identifiable {
    let id = UUID()
    let reference: String
    let date: Date
    let type: String
    let statut: String
    let estimation: String?
}

class MesDemandesViewModel: ObservableObject {
    @Published var demandes: [DemandeItem] = []

    // Charger depuis le cache local ou API
    func chargerDemandes() {
        // TODO: Implémenter le chargement depuis le cache ou l'API
    }

    func supprimerDemande(at offsets: IndexSet) {
        demandes.remove(atOffsets: offsets)
    }
}

struct DemandeRowView: View {
    let demande: DemandeItem

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(demande.type)
                    .font(.headline)

                Spacer()

                Text(demande.statut)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statutColor.opacity(0.2))
                    .foregroundColor(statutColor)
                    .cornerRadius(4)
            }

            Text("Référence: \(demande.reference)")
                .font(.caption)
                .foregroundColor(.secondary)

            if let estimation = demande.estimation {
                Text(estimation)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.blue)
            }

            Text(demande.date, style: .date)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }

    private var statutColor: Color {
        switch demande.statut {
        case "Confirmée": return .green
        case "En attente": return .orange
        case "Annulée": return .red
        default: return .gray
        }
    }
}

// MARK: - Profil View

struct ProfilView: View {
    @EnvironmentObject var appState: AppState
    @State private var nom = ""
    @State private var prenom = ""
    @State private var email = ""
    @State private var telephone = ""

    var body: some View {
        NavigationView {
            Form {
                Section("Informations personnelles") {
                    TextField("Prénom", text: $prenom)
                    TextField("Nom", text: $nom)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    TextField("Téléphone", text: $telephone)
                        .keyboardType(.phonePad)
                }

                Section("Préférences") {
                    Toggle("Recevoir les notifications", isOn: .constant(true))
                    Toggle("Newsletter", isOn: .constant(false))

                    Picker("Langue", selection: .constant("fr")) {
                        Text("Français").tag("fr")
                        Text("English").tag("en")
                    }
                }

                Section("À propos") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }

                    Link("Politique de confidentialité", destination: URL(string: "https://demenagement-express.qc.ca/privacy")!)

                    Link("Conditions d'utilisation", destination: URL(string: "https://demenagement-express.qc.ca/terms")!)
                }

                Section {
                    Button("Sauvegarder") {
                        // Sauvegarder le profil
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Profil")
        }
    }
}

// MARK: - Preview

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(AppState())
    }
}
