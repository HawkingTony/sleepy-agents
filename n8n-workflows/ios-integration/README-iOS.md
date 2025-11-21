# Agent Secrétaire IA - Intégration iOS

## 📱 Vue d'ensemble

Ce guide vous explique comment intégrer l'Agent Secrétaire IA de Déménagement Express Québec dans votre application iOS native. L'intégration permet à vos clients de communiquer avec votre agent IA directement depuis leurs iPhones et iPads.

## 🎯 Fonctionnalités iOS

### Fonctionnalités de Base
- ✅ Communication en temps réel avec l'agent IA
- ✅ Demandes d'estimation instantanées
- ✅ Réservation de déménagements
- ✅ Questions et support client 24/7
- ✅ Support bilingue (Français/Anglais)
- ✅ Interface native iOS (SwiftUI/UIKit)

### Fonctionnalités Avancées
- 📍 Géolocalisation automatique des adresses
- 📸 Prise de photos de l'inventaire
- 📅 Intégration avec le calendrier iOS
- 🔔 Notifications push pour confirmations
- 📞 Appel direct depuis l'app
- 💳 Paiement in-app (Apple Pay)
- 🎙️ Dictée vocale pour messages

## 🏗️ Architecture iOS

```
┌─────────────────────────────────────┐
│      Application iOS                │
│   (SwiftUI / UIKit)                 │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│    DemenagementAPI (SDK Swift)      │
│  - Networking (URLSession)          │
│  - Models (Codable)                 │
│  - Error Handling                   │
└──────────────┬──────────────────────┘
               │
               ▼  HTTPS
┌─────────────────────────────────────┐
│    N8N Webhook Endpoint             │
│  https://your-n8n.com/webhook/...   │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│    Agent IA Claude                  │
│  + Base de données PostgreSQL       │
│  + Services (Email, SMS, Calendar)  │
└─────────────────────────────────────┘
```

## 📦 Installation du SDK

### Option 1: Swift Package Manager (Recommandé)

1. Dans Xcode, aller à **File → Add Package Dependencies**
2. Entrer l'URL du package: `https://github.com/votre-entreprise/demenagement-ios-sdk`
3. Sélectionner la version et ajouter

### Option 2: Intégration Manuelle

1. Copier les fichiers suivants dans votre projet:
   - `DemenagementAPI.swift`
   - `DemenagementModels.swift`
   - `DemenagementError.swift`

2. Ajouter à votre target dans Xcode

## ⚙️ Configuration

### 1. Configuration de l'API dans votre app

**AppConfig.swift**
```swift
struct AppConfig {
    // URL de votre webhook N8N
    static let apiBaseURL = "https://your-n8n.com/webhook/demenagement-webhook"

    // Clé API (optionnelle, pour sécurité)
    static let apiKey = "votre-cle-api-secrete"

    // Configuration
    static let requestTimeout: TimeInterval = 30.0
    static let enableLogging = true

    // Informations de contact
    static let companyPhone = "+15141234567"
    static let companyEmail = "info@demenagement-express.qc.ca"
    static let companySupportURL = "https://demenagement-express.qc.ca/support"
}
```

### 2. Info.plist Requirements

Ajouter les permissions nécessaires dans votre `Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Nous utilisons votre localisation pour calculer automatiquement l'adresse de départ de votre déménagement.</string>

<key>NSCameraUsageDescription</key>
<string>Prenez des photos de vos items pour une estimation plus précise.</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>Sélectionnez des photos de vos items pour l'inventaire.</string>

<key>NSMicrophoneUsageDescription</key>
<string>Utilisez la dictée vocale pour décrire votre demande de déménagement.</string>

<key>NSCalendarsUsageDescription</key>
<string>Ajoutez votre réservation de déménagement à votre calendrier.</string>

<key>NSContactsUsageDescription</key>
<string>Remplissez automatiquement vos informations de contact.</string>
```

## 🚀 Utilisation Rapide

### Exemple Basique (SwiftUI)

```swift
import SwiftUI

struct DemandeDemenagementView: View {
    @StateObject private var viewModel = DemenagementViewModel()

    @State private var nomClient = ""
    @State private var email = ""
    @State private var telephone = ""
    @State private var message = ""

    var body: some View {
        NavigationView {
            Form {
                Section("Vos informations") {
                    TextField("Nom complet", text: $nomClient)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                    TextField("Téléphone", text: $telephone)
                        .keyboardType(.phonePad)
                }

                Section("Votre demande") {
                    TextEditor(text: $message)
                        .frame(minHeight: 100)
                }

                Section {
                    Button(action: envoyerDemande) {
                        if viewModel.isLoading {
                            ProgressView()
                        } else {
                            Text("Envoyer ma demande")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(viewModel.isLoading || !isFormValid)
                }
            }
            .navigationTitle("Demande de Déménagement")
            .alert("Réponse", isPresented: $viewModel.showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.alertMessage)
            }
        }
    }

    private var isFormValid: Bool {
        !nomClient.isEmpty && !email.isEmpty && !telephone.isEmpty && !message.isEmpty
    }

    private func envoyerDemande() {
        let demande = DemenagementRequest(
            name: nomClient,
            email: email,
            phone: telephone,
            message: message
        )

        viewModel.envoyerDemande(demande)
    }
}

// ViewModel
class DemenagementViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var showAlert = false
    @Published var alertMessage = ""
    @Published var reponse: DemenagementResponse?

    private let api = DemenagementAPI.shared

    func envoyerDemande(_ request: DemenagementRequest) {
        isLoading = true

        Task {
            do {
                let response = try await api.envoyerDemande(request)

                await MainActor.run {
                    self.reponse = response
                    self.alertMessage = response.message
                    self.showAlert = true
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.alertMessage = "Erreur: \(error.localizedDescription)"
                    self.showAlert = true
                    self.isLoading = false
                }
            }
        }
    }
}
```

### Exemple avec UIKit

```swift
import UIKit

class DemandeDemenagementViewController: UIViewController {

    private let api = DemenagementAPI.shared

    // MARK: - UI Components
    private let nomTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Nom complet"
        tf.borderStyle = .roundedRect
        return tf
    }()

    private let emailTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Email"
        tf.keyboardType = .emailAddress
        tf.autocapitalizationType = .none
        tf.borderStyle = .roundedRect
        return tf
    }()

    private let telephoneTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Téléphone"
        tf.keyboardType = .phonePad
        tf.borderStyle = .roundedRect
        return tf
    }()

    private let messageTextView: UITextView = {
        let tv = UITextView()
        tv.font = .systemFont(ofSize: 16)
        tv.layer.borderColor = UIColor.systemGray4.cgColor
        tv.layer.borderWidth = 1
        tv.layer.cornerRadius = 8
        return tv
    }()

    private let envoyerButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Envoyer ma demande", for: .normal)
        btn.backgroundColor = .systemBlue
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 8
        btn.addTarget(self, action: #selector(envoyerDemande), for: .touchUpInside)
        return btn
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        return indicator
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    private func setupUI() {
        title = "Demande de Déménagement"
        view.backgroundColor = .systemBackground

        // Layout (utilisez Auto Layout ou StackView)
        let stackView = UIStackView(arrangedSubviews: [
            nomTextField,
            emailTextField,
            telephoneTextField,
            messageTextView,
            envoyerButton
        ])
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stackView)
        view.addSubview(activityIndicator)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            messageTextView.heightAnchor.constraint(equalToConstant: 120),
            envoyerButton.heightAnchor.constraint(equalToConstant: 50),

            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    @objc private func envoyerDemande() {
        guard let nom = nomTextField.text, !nom.isEmpty,
              let email = emailTextField.text, !email.isEmpty,
              let telephone = telephoneTextField.text, !telephone.isEmpty,
              let message = messageTextView.text, !message.isEmpty else {
            showAlert(title: "Erreur", message: "Veuillez remplir tous les champs")
            return
        }

        let request = DemenagementRequest(
            name: nom,
            email: email,
            phone: telephone,
            message: message
        )

        activityIndicator.startAnimating()
        envoyerButton.isEnabled = false

        Task {
            do {
                let response = try await api.envoyerDemande(request)

                await MainActor.run {
                    self.activityIndicator.stopAnimating()
                    self.envoyerButton.isEnabled = true
                    self.afficherReponse(response)
                }
            } catch {
                await MainActor.run {
                    self.activityIndicator.stopAnimating()
                    self.envoyerButton.isEnabled = true
                    self.showAlert(title: "Erreur", message: error.localizedDescription)
                }
            }
        }
    }

    private func afficherReponse(_ response: DemenagementResponse) {
        var message = response.message

        if let estimation = response.estimation {
            message += "\n\nEstimation: \(estimation.min)$ - \(estimation.max)$"
        }

        message += "\n\nRéférence: \(response.reference)"

        showAlert(title: "Demande reçue", message: message)
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
```

## 🌟 Fonctionnalités Avancées iOS

### 1. Géolocalisation Automatique

```swift
import CoreLocation

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var currentLocation: CLLocation?
    @Published var currentAddress: String?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }

    func requestLocation() {
        manager.requestWhenInUseAuthorization()
        manager.requestLocation()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        currentLocation = location

        // Reverse geocoding
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location) { placemarks, error in
            if let placemark = placemarks?.first {
                let address = """
                \(placemark.subThoroughfare ?? "") \(placemark.thoroughfare ?? "")
                \(placemark.locality ?? ""), \(placemark.administrativeArea ?? "")
                \(placemark.postalCode ?? "")
                """
                self.currentAddress = address.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Erreur de localisation: \(error)")
    }
}

// Utilisation dans SwiftUI
struct AdressePickerView: View {
    @StateObject private var locationManager = LocationManager()
    @State private var adresse = ""

    var body: some View {
        HStack {
            TextField("Adresse", text: $adresse)

            Button(action: {
                locationManager.requestLocation()
            }) {
                Image(systemName: "location.fill")
            }
        }
        .onChange(of: locationManager.currentAddress) { newAddress in
            if let address = newAddress {
                adresse = address
            }
        }
    }
}
```

### 2. Prise de Photos pour Inventaire

```swift
import PhotosUI
import SwiftUI

struct PhotoPickerView: View {
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var selectedImages: [UIImage] = []

    var body: some View {
        VStack {
            PhotosPicker(
                selection: $selectedItems,
                maxSelectionCount: 10,
                matching: .images
            ) {
                Label("Ajouter des photos", systemImage: "photo.on.rectangle.angled")
            }

            ScrollView(.horizontal) {
                HStack {
                    ForEach(selectedImages.indices, id: \.self) { index in
                        Image(uiImage: selectedImages[index])
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipped()
                            .cornerRadius(8)
                    }
                }
            }
        }
        .onChange(of: selectedItems) { newItems in
            Task {
                selectedImages.removeAll()

                for item in newItems {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        selectedImages.append(image)
                    }
                }
            }
        }
    }
}
```

### 3. Notifications Push

**Configuration dans AppDelegate:**
```swift
import UIKit
import UserNotifications

@main
class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate {

    func application(_ application: UIApplication,
                    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        // Configuration des notifications
        UNUserNotificationCenter.current().delegate = self
        requestNotificationPermission()

        return true
    }

    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
        }
    }

    func application(_ application: UIApplication,
                    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let token = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        print("Device Token: \(token)")

        // Envoyer le token à votre serveur
        envoyerTokenAuServeur(token)
    }

    func envoyerTokenAuServeur(_ token: String) {
        // TODO: Implémenter l'envoi du token à votre backend
        // Ce token sera utilisé pour envoyer des notifications push
    }

    // Gestion des notifications reçues quand l'app est au premier plan
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                               willPresent notification: UNNotification,
                               withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }

    // Gestion du tap sur une notification
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                               didReceive response: UNNotificationResponse,
                               withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo

        // Traiter la notification (ex: ouvrir une réservation spécifique)
        if let reservationId = userInfo["reservation_id"] as? String {
            print("Ouvrir réservation: \(reservationId)")
        }

        completionHandler()
    }
}
```

### 4. Intégration Calendrier iOS

```swift
import EventKit

class CalendarManager {
    private let eventStore = EKEventStore()

    func requestCalendarAccess() async throws -> Bool {
        if #available(iOS 17.0, *) {
            return try await eventStore.requestFullAccessToEvents()
        } else {
            return try await withCheckedThrowingContinuation { continuation in
                eventStore.requestAccess(to: .event) { granted, error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: granted)
                    }
                }
            }
        }
    }

    func ajouterDemenagementAuCalendrier(
        titre: String,
        date: Date,
        heureDebut: Date,
        heureFin: Date,
        adresseOrigine: String,
        adresseDestination: String,
        notes: String
    ) async throws {
        guard try await requestCalendarAccess() else {
            throw CalendarError.accessDenied
        }

        let event = EKEvent(eventStore: eventStore)
        event.title = titre
        event.startDate = heureDebut
        event.endDate = heureFin
        event.notes = """
        Déménagement:
        De: \(adresseOrigine)
        Vers: \(adresseDestination)

        \(notes)
        """
        event.calendar = eventStore.defaultCalendarForNewEvents

        // Ajouter un rappel 24h avant
        let alarm1 = EKAlarm(relativeOffset: -86400) // 24h avant
        let alarm2 = EKAlarm(relativeOffset: -7200)  // 2h avant
        event.alarms = [alarm1, alarm2]

        try eventStore.save(event, span: .thisEvent)
    }
}

enum CalendarError: Error {
    case accessDenied
}
```

### 5. Apple Pay Integration

```swift
import PassKit

class PaymentManager: NSObject, PKPaymentAuthorizationViewControllerDelegate {

    func effectuerPaiement(montant: Decimal, completion: @escaping (Bool) -> Void) {
        guard PKPaymentAuthorizationViewController.canMakePayments() else {
            completion(false)
            return
        }

        let request = PKPaymentRequest()
        request.merchantIdentifier = "merchant.com.votreentreprise.demenagement"
        request.supportedNetworks = [.visa, .masterCard, .amex, .interac]
        request.merchantCapabilities = .capability3DS
        request.countryCode = "CA"
        request.currencyCode = "CAD"

        let item = PKPaymentSummaryItem(
            label: "Déménagement Express Québec",
            amount: NSDecimalNumber(decimal: montant)
        )
        request.paymentSummaryItems = [item]

        if let controller = PKPaymentAuthorizationViewController(paymentRequest: request) {
            controller.delegate = self
            // Présenter le controller
        }
    }

    func paymentAuthorizationViewController(
        _ controller: PKPaymentAuthorizationViewController,
        didAuthorizePayment payment: PKPayment,
        handler completion: @escaping (PKPaymentAuthorizationResult) -> Void
    ) {
        // Traiter le paiement avec votre backend
        // ...

        completion(PKPaymentAuthorizationResult(status: .success, errors: nil))
    }

    func paymentAuthorizationViewControllerDidFinish(_ controller: PKPaymentAuthorizationViewController) {
        controller.dismiss(animated: true)
    }
}
```

## 📊 Analytics et Suivi

### Firebase Analytics

```swift
import FirebaseAnalytics

extension DemenagementAPI {
    func logDemandeSent(intention: String) {
        Analytics.logEvent("demande_envoyee", parameters: [
            "intention": intention,
            "plateforme": "ios"
        ])
    }

    func logEstimationReceived(min: Double, max: Double) {
        Analytics.logEvent("estimation_recue", parameters: [
            "montant_min": min,
            "montant_max": max
        ])
    }

    func logReservationCreated(reservationId: String) {
        Analytics.logEvent("reservation_creee", parameters: [
            "reservation_id": reservationId
        ])
    }
}
```

## 🧪 Tests

### Tests Unitaires

```swift
import XCTest
@testable import DemenagementApp

class DemenagementAPITests: XCTestCase {

    var api: DemenagementAPI!

    override func setUp() {
        super.setUp()
        api = DemenagementAPI.shared
    }

    func testEnvoyerDemande() async throws {
        let request = DemenagementRequest(
            name: "Test User",
            email: "test@example.com",
            phone: "+15141234567",
            message: "Test de demande"
        )

        let response = try await api.envoyerDemande(request)

        XCTAssertTrue(response.success)
        XCTAssertFalse(response.message.isEmpty)
        XCTAssertFalse(response.reference.isEmpty)
    }

    func testValidationEmail() {
        let validEmail = "test@example.com"
        let invalidEmail = "invalid-email"

        XCTAssertTrue(validEmail.isValidEmail())
        XCTAssertFalse(invalidEmail.isValidEmail())
    }
}
```

## 📱 Déploiement App Store

### 1. Configuration App Store Connect

- Créer l'app dans App Store Connect
- Configurer les métadonnées (nom, description, captures d'écran)
- Définir les catégories: Productivity, Business
- Langues: Français (Canada), Anglais (Canada)

### 2. Screenshots Requis

- iPhone 6.7" (Pro Max): 1290 x 2796 px
- iPhone 6.5" (Plus): 1242 x 2688 px
- iPhone 5.5": 1242 x 2208 px
- iPad Pro (6th gen): 2048 x 2732 px

### 3. Metadata

**Titre de l'app:**
```
Déménagement Express - Québec
```

**Sous-titre:**
```
Estimation et Réservation Instantanées
```

**Description:**
```
Simplifiez votre déménagement au Québec avec notre assistant IA intelligent!

✅ ESTIMATION INSTANTANÉE
Obtenez un prix estimé en quelques secondes grâce à notre agent IA

📅 RÉSERVATION RAPIDE
Réservez votre déménagement directement depuis l'app

💬 SUPPORT 24/7
Posez vos questions à tout moment, notre IA répond instantanément

🚚 SERVICES COMPLETS
- Déménagement résidentiel et commercial
- Livraison locale et longue distance
- Emballage et déballage professionnel
- Entreposage sécurisé

🎯 SPÉCIALISTES QUÉBÉCOIS
Nous connaissons les particularités du Québec:
- Déménagements hivernaux
- Réglementations municipales
- Zones desservies: Montréal, Québec, Gatineau, Sherbrooke, Trois-Rivières

📱 FONCTIONNALITÉS
- Estimation de prix en temps réel
- Géolocalisation automatique
- Photos d'inventaire
- Intégration calendrier iOS
- Notifications de confirmation
- Support bilingue (FR/EN)

💯 SATISFACTION GARANTIE
- 15 déménageurs professionnels
- 8 camions équipés
- Assurance 2M$ responsabilité
- Licence RBQ: 1234-5678-90

Téléchargez maintenant et simplifiez votre prochain déménagement!
```

**Mots-clés:**
```
déménagement,moving,québec,montreal,estimation,réservation,demenageur,livraison,transport
```

## 🔒 Sécurité iOS

### 1. Stockage Sécurisé (Keychain)

```swift
import Security

class KeychainManager {
    static func save(key: String, data: Data) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]

        SecItemDelete(query as CFDictionary)
        return SecItemAdd(query as CFDictionary, nil) == errSecSuccess
    }

    static func load(key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true
        ]

        var result: AnyObject?
        SecItemCopyMatching(query as CFDictionary, &result)
        return result as? Data
    }
}
```

### 2. Certificate Pinning

```swift
class CertificatePinningDelegate: NSObject, URLSessionDelegate {
    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        guard let serverTrust = challenge.protectionSpace.serverTrust else {
            completionHandler(.cancelAuthenticationChallenge, nil)
            return
        }

        // Vérifier le certificat
        // TODO: Implémenter la vérification du certificat

        let credential = URLCredential(trust: serverTrust)
        completionHandler(.useCredential, credential)
    }
}
```

## 🐛 Debugging et Logging

```swift
import OSLog

extension DemenagementAPI {
    private static let logger = Logger(subsystem: "com.demenagement.app", category: "API")

    func logRequest(_ request: URLRequest) {
        Self.logger.info("📤 Request: \(request.url?.absoluteString ?? "unknown")")
        if let body = request.httpBody,
           let bodyString = String(data: body, encoding: .utf8) {
            Self.logger.debug("Body: \(bodyString)")
        }
    }

    func logResponse(_ response: URLResponse?, data: Data?) {
        if let httpResponse = response as? HTTPURLResponse {
            Self.logger.info("📥 Response: \(httpResponse.statusCode)")
        }
        if let data = data,
           let responseString = String(data: data, encoding: .utf8) {
            Self.logger.debug("Data: \(responseString)")
        }
    }

    func logError(_ error: Error) {
        Self.logger.error("❌ Error: \(error.localizedDescription)")
    }
}
```

## 📚 Ressources Additionnelles

### Documentation Officielle
- [Apple Developer Documentation](https://developer.apple.com/documentation/)
- [SwiftUI Tutorials](https://developer.apple.com/tutorials/swiftui)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)

### Outils Recommandés
- **Xcode 15+**: IDE principal
- **TestFlight**: Bêta testing
- **Firebase**: Analytics et Crashlytics
- **Postman**: Test d'API
- **Charles Proxy**: Debugging réseau

### Bibliothèques Utiles
- **Alamofire**: Networking avancé
- **Kingfisher**: Chargement d'images
- **Lottie**: Animations
- **SwiftLint**: Quality code

## 💡 Bonnes Pratiques

1. **Async/Await**: Utilisez async/await pour les appels réseau
2. **Error Handling**: Gérez toujours les erreurs de manière appropriée
3. **Offline Support**: Implémentez un cache local
4. **Accessibility**: Supportez VoiceOver et Dynamic Type
5. **Localization**: Supportez français et anglais
6. **Testing**: Écrivez des tests unitaires et UI
7. **Performance**: Optimisez les images et le réseau
8. **Battery**: Minimisez l'usage de la batterie

## 🆘 Support

Pour toute question ou problème d'intégration:
- **Email**: dev@demenagement-express.qc.ca
- **Documentation**: https://docs.demenagement-express.qc.ca
- **GitHub Issues**: https://github.com/votre-entreprise/ios-sdk/issues

---

**© 2025 Déménagement Express Québec** - Tous droits réservés
