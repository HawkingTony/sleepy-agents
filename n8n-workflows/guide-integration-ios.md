# Guide d'Intégration iOS - Agent Secrétaire Déménagement

## 📱 Vue d'ensemble

Ce guide vous aidera à intégrer l'Agent Secrétaire IA dans votre application iOS pour la compagnie de déménagement. L'application permettra aux clients de:

- Demander des estimations de déménagement
- Réserver un déménagement
- Poser des questions
- Recevoir des notifications push
- Suivre leurs demandes

## 🎯 Prérequis

- Xcode 14.0+
- iOS 15.0+
- Swift 5.7+
- Compte développeur Apple (pour les notifications push)
- Firebase Cloud Messaging (FCM) ou Apple Push Notification service (APNs)
- URL du webhook N8N

## 📦 Architecture de l'Application

```
MonAppDemenagement/
├── Models/
│   ├── MovingRequest.swift          # Modèle de demande
│   ├── MovingResponse.swift         # Modèle de réponse
│   └── User.swift                   # Profil utilisateur
├── Services/
│   ├── APIService.swift             # Communication avec N8N
│   ├── PushNotificationService.swift # Gestion des notifications
│   └── LocationService.swift        # Géolocalisation
├── ViewModels/
│   ├── MovingRequestViewModel.swift
│   ├── ReservationViewModel.swift
│   └── ChatViewModel.swift
├── Views/
│   ├── HomeView.swift               # Écran principal
│   ├── EstimationView.swift         # Formulaire d'estimation
│   ├── ReservationView.swift        # Réservation
│   ├── ChatView.swift               # Chat avec l'agent IA
│   └── HistoryView.swift            # Historique des demandes
└── Utilities/
    ├── Constants.swift
    └── Extensions.swift
```

## 🔧 Configuration Initiale

### 1. Configuration de l'Info.plist

Ajoutez les permissions nécessaires:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Nous avons besoin de votre localisation pour calculer la distance de votre déménagement</string>

<key>NSLocationAlwaysUsageDescription</key>
<string>Pour vous envoyer des rappels de déménagement basés sur votre localisation</string>

<key>UIBackgroundModes</key>
<array>
    <string>remote-notification</string>
</array>
```

### 2. Installation des Dépendances (Swift Package Manager)

```swift
dependencies: [
    .package(url: "https://github.com/firebase/firebase-ios-sdk.git", from: "10.0.0"),
    .package(url: "https://github.com/Alamofire/Alamofire.git", from: "5.8.0")
]
```

Ou avec CocoaPods:

```ruby
pod 'Firebase/Messaging'
pod 'Firebase/Analytics'
pod 'Alamofire', '~> 5.8'
```

## 💻 Code d'Intégration

### Constants.swift

```swift
import Foundation

struct AppConstants {
    // URL du webhook N8N
    static let webhookURL = "https://votre-instance-n8n.com/webhook/demenagement-webhook"

    // Firebase
    static let firebaseProjectID = "votre-projet-firebase"

    // Informations de contact
    static let companyPhone = "+15141234567"
    static let companyEmail = "info@demenagement-express.qc.ca"
    static let companyName = "Déménagement Express Québec"
}
```

### Models/MovingRequest.swift

```swift
import Foundation

struct MovingRequest: Codable {
    let name: String
    let email: String
    let phone: String
    let message: String
    let deviceToken: String?  // Token pour notifications push
    let platform: String = "iOS"
    let appVersion: String?

    init(name: String, email: String, phone: String, message: String, deviceToken: String? = nil) {
        self.name = name
        self.email = email
        self.phone = phone
        self.message = message
        self.deviceToken = deviceToken

        // Version de l'app
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            self.appVersion = version
        } else {
            self.appVersion = nil
        }
    }
}

struct MovingResponse: Codable {
    let success: Bool
    let message: String
    let intention: String?
    let estimation: Estimation?
    let informationsManquantes: String?
    let prochaines Etapes: String?
    let reference: String?
    let contact: Contact?

    enum CodingKeys: String, CodingKey {
        case success
        case message
        case intention
        case estimation
        case informationsManquantes = "informations_manquantes"
        case prochainesEtapes = "prochaines_etapes"
        case reference
        case contact
    }
}

struct Estimation: Codable {
    let min: Double
    let max: Double
}

struct Contact: Codable {
    let telephone: String
    let email: String
}
```

### Services/APIService.swift

```swift
import Foundation
import Alamofire

class APIService {
    static let shared = APIService()

    private init() {}

    // Envoyer une demande à l'agent IA
    func sendMovingRequest(_ request: MovingRequest, completion: @escaping (Result<MovingResponse, Error>) -> Void) {
        let url = AppConstants.webhookURL

        AF.request(url,
                   method: .post,
                   parameters: request,
                   encoder: JSONParameterEncoder.default,
                   headers: ["Content-Type": "application/json"])
            .validate()
            .responseDecodable(of: MovingResponse.self) { response in
                switch response.result {
                case .success(let movingResponse):
                    completion(.success(movingResponse))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }

    // Version avec async/await (iOS 15+)
    @available(iOS 15.0, *)
    func sendMovingRequest(_ request: MovingRequest) async throws -> MovingResponse {
        let url = AppConstants.webhookURL

        let dataTask = AF.request(url,
                                   method: .post,
                                   parameters: request,
                                   encoder: JSONParameterEncoder.default,
                                   headers: ["Content-Type": "application/json"])
            .validate()
            .serializingDecodable(MovingResponse.self)

        let response = try await dataTask.value
        return response
    }
}
```

### Services/PushNotificationService.swift

```swift
import Foundation
import FirebaseMessaging
import UserNotifications

class PushNotificationService: NSObject {
    static let shared = PushNotificationService()

    private override init() {
        super.init()
    }

    // Demander l'autorisation pour les notifications
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error = error {
                print("❌ Erreur d'autorisation de notification: \(error.localizedDescription)")
                completion(false)
                return
            }

            if granted {
                print("✅ Autorisation de notification accordée")
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }

            completion(granted)
        }
    }

    // Récupérer le token FCM
    func getFirebaseToken(completion: @escaping (String?) -> Void) {
        Messaging.messaging().token { token, error in
            if let error = error {
                print("❌ Erreur de récupération du token FCM: \(error.localizedDescription)")
                completion(nil)
                return
            }

            if let token = token {
                print("✅ Token FCM: \(token)")
                // Sauvegarder le token localement
                UserDefaults.standard.set(token, forKey: "fcmToken")
                completion(token)
            }
        }
    }

    // Sauvegarder le token sur le serveur N8N
    func registerDeviceToken(_ token: String) {
        // Vous pouvez créer un endpoint spécifique dans N8N pour enregistrer les tokens
        let url = "\(AppConstants.webhookURL)/register-device"

        let parameters: [String: Any] = [
            "deviceToken": token,
            "platform": "iOS",
            "deviceInfo": [
                "model": UIDevice.current.model,
                "systemVersion": UIDevice.current.systemVersion
            ]
        ]

        AF.request(url,
                   method: .post,
                   parameters: parameters,
                   encoding: JSONEncoding.default)
            .validate()
            .response { response in
                switch response.result {
                case .success:
                    print("✅ Token enregistré sur le serveur")
                case .failure(let error):
                    print("❌ Erreur d'enregistrement du token: \(error.localizedDescription)")
                }
            }
    }
}

// Extension pour gérer les délégués
extension PushNotificationService: UNUserNotificationCenterDelegate {
    // Notification reçue en premier plan
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Afficher la notification même quand l'app est au premier plan
        completionHandler([.banner, .sound, .badge])
    }

    // Utilisateur a tapé sur la notification
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo

        // Traiter la notification selon le type
        if let type = userInfo["type"] as? String {
            switch type {
            case "estimation":
                // Naviguer vers l'écran d'estimation
                NotificationCenter.default.post(name: .navigateToEstimation, object: nil)
            case "reservation":
                // Naviguer vers l'écran de réservation
                NotificationCenter.default.post(name: .navigateToReservation, object: nil)
            case "confirmation":
                // Afficher les détails de la confirmation
                NotificationCenter.default.post(name: .showConfirmation, object: userInfo)
            default:
                break
            }
        }

        completionHandler()
    }
}

extension Notification.Name {
    static let navigateToEstimation = Notification.Name("navigateToEstimation")
    static let navigateToReservation = Notification.Name("navigateToReservation")
    static let showConfirmation = Notification.Name("showConfirmation")
}
```

### ViewModels/MovingRequestViewModel.swift

```swift
import Foundation
import Combine

@MainActor
class MovingRequestViewModel: ObservableObject {
    @Published var name: String = ""
    @Published var email: String = ""
    @Published var phone: String = ""
    @Published var message: String = ""

    @Published var isLoading: Bool = false
    @Published var response: MovingResponse?
    @Published var errorMessage: String?
    @Published var showAlert: Bool = false

    private var cancellables = Set<AnyCancellable>()

    // Validation des champs
    var isFormValid: Bool {
        !name.isEmpty && !email.isEmpty && isValidEmail(email) && !phone.isEmpty && !message.isEmpty
    }

    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }

    // Envoyer la demande
    func submitRequest() {
        guard isFormValid else {
            errorMessage = "Veuillez remplir tous les champs correctement"
            showAlert = true
            return
        }

        isLoading = true
        errorMessage = nil

        // Récupérer le token FCM si disponible
        let deviceToken = UserDefaults.standard.string(forKey: "fcmToken")

        let request = MovingRequest(
            name: name,
            email: email,
            phone: phone,
            message: message,
            deviceToken: deviceToken
        )

        Task {
            do {
                let response = try await APIService.shared.sendMovingRequest(request)
                self.response = response
                self.isLoading = false
                self.showAlert = true

                // Réinitialiser le formulaire si succès
                if response.success {
                    clearForm()
                }
            } catch {
                self.errorMessage = "Erreur: \(error.localizedDescription). Veuillez réessayer ou nous contacter au \(AppConstants.companyPhone)"
                self.isLoading = false
                self.showAlert = true
            }
        }
    }

    func clearForm() {
        name = ""
        email = ""
        phone = ""
        message = ""
    }
}
```

### Views/EstimationView.swift

```swift
import SwiftUI

struct EstimationView: View {
    @StateObject private var viewModel = MovingRequestViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 10) {
                        Image(systemName: "truck.box.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)

                        Text("Demande d'Estimation")
                            .font(.title)
                            .fontWeight(.bold)

                        Text("Remplissez le formulaire et notre agent IA vous répondra instantanément!")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding(.top, 20)

                    // Formulaire
                    VStack(spacing: 16) {
                        CustomTextField(
                            icon: "person.fill",
                            placeholder: "Nom complet",
                            text: $viewModel.name
                        )

                        CustomTextField(
                            icon: "envelope.fill",
                            placeholder: "Email",
                            text: $viewModel.email,
                            keyboardType: .emailAddress
                        )

                        CustomTextField(
                            icon: "phone.fill",
                            placeholder: "Téléphone",
                            text: $viewModel.phone,
                            keyboardType: .phonePad
                        )

                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "text.bubble.fill")
                                    .foregroundColor(.blue)
                                Text("Détails de votre demande")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }

                            TextEditor(text: $viewModel.message)
                                .frame(height: 150)
                                .padding(8)
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color(.systemGray4), lineWidth: 1)
                                )
                        }

                        // Exemples de messages
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Exemples de demandes:")
                                .font(.caption)
                                .foregroundColor(.gray)

                            QuickMessageButton(
                                message: "Je voudrais une estimation pour un déménagement de Montréal à Laval le 15 juin. C'est un 4 1/2 au 2e étage avec ascenseur.",
                                viewModel: viewModel
                            )

                            QuickMessageButton(
                                message: "Combien coûte un déménagement d'un 3 1/2 à Montréal?",
                                viewModel: viewModel
                            )
                        }
                    }
                    .padding(.horizontal)

                    // Bouton Soumettre
                    Button(action: {
                        viewModel.submitRequest()
                    }) {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Image(systemName: "paperplane.fill")
                                Text("Envoyer ma demande")
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(viewModel.isFormValid ? Color.blue : Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(!viewModel.isFormValid || viewModel.isLoading)
                    .padding(.horizontal)

                    // Informations de contact
                    VStack(spacing: 8) {
                        Text("Ou contactez-nous directement:")
                            .font(.caption)
                            .foregroundColor(.gray)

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
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(8)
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
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                            }
                        }
                    }
                    .padding(.top, 10)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("Estimation")
            .navigationBarTitleDisplayMode(.inline)
            .alert(isPresented: $viewModel.showAlert) {
                if let response = viewModel.response {
                    return Alert(
                        title: Text(response.success ? "✅ Succès" : "❌ Erreur"),
                        message: Text(makeAlertMessage(response)),
                        dismissButton: .default(Text("OK")) {
                            if response.success {
                                dismiss()
                            }
                        }
                    )
                } else if let error = viewModel.errorMessage {
                    return Alert(
                        title: Text("❌ Erreur"),
                        message: Text(error),
                        dismissButton: .default(Text("OK"))
                    )
                } else {
                    return Alert(title: Text("Erreur inconnue"))
                }
            }
        }
    }

    private func makeAlertMessage(_ response: MovingResponse) -> String {
        var message = response.message

        if let estimation = response.estimation {
            message += "\n\nEstimation: \(Int(estimation.min))$ - \(Int(estimation.max))$"
        }

        if let etapes = response.prochainesEtapes {
            message += "\n\n\(etapes)"
        }

        if let reference = response.reference {
            message += "\n\nRéférence: \(reference)"
        }

        return message
    }
}

// Composant de champ de texte personnalisé
struct CustomTextField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 30)

            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color(.systemGray4), lineWidth: 1)
        )
    }
}

// Bouton pour messages rapides
struct QuickMessageButton: View {
    let message: String
    let viewModel: MovingRequestViewModel

    var body: some View {
        Button(action: {
            viewModel.message = message
        }) {
            Text("• \(message)")
                .font(.caption)
                .foregroundColor(.blue)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 4)
        }
    }
}

struct EstimationView_Previews: PreviewProvider {
    static var previews: some View {
        EstimationView()
    }
}
```

## 🔔 Configuration des Notifications Push

### AppDelegate.swift

```swift
import UIKit
import Firebase
import FirebaseMessaging
import UserNotifications

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        // Configuration Firebase
        FirebaseApp.configure()

        // Configuration des notifications
        UNUserNotificationCenter.current().delegate = PushNotificationService.shared
        Messaging.messaging().delegate = self

        // Demander l'autorisation
        PushNotificationService.shared.requestAuthorization { granted in
            print("Notifications autorisées: \(granted)")
        }

        return true
    }

    // Token APNs reçu
    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken

        // Envoyer le token au serveur
        PushNotificationService.shared.getFirebaseToken { token in
            if let token = token {
                PushNotificationService.shared.registerDeviceToken(token)
            }
        }
    }

    func application(_ application: UIApplication,
                     didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("❌ Échec d'enregistrement pour les notifications: \(error.localizedDescription)")
    }
}

extension AppDelegate: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        if let fcmToken = fcmToken {
            print("✅ Token FCM reçu: \(fcmToken)")
            UserDefaults.standard.set(fcmToken, forKey: "fcmToken")

            // Enregistrer sur le serveur
            PushNotificationService.shared.registerDeviceToken(fcmToken)
        }
    }
}
```

## 📲 Exemples de Notifications

L'agent IA peut envoyer différents types de notifications:

### 1. Confirmation d'Estimation
```json
{
  "notification": {
    "title": "✅ Estimation reçue",
    "body": "Votre estimation de déménagement: 450$ - 650$"
  },
  "data": {
    "type": "estimation",
    "reference": "EST-123456",
    "min": "450",
    "max": "650"
  }
}
```

### 2. Confirmation de Réservation
```json
{
  "notification": {
    "title": "📅 Réservation confirmée",
    "body": "Votre déménagement est prévu le 15 juin à 9h"
  },
  "data": {
    "type": "reservation",
    "date": "2025-06-15",
    "heure": "09:00"
  }
}
```

### 3. Rappel de Déménagement
```json
{
  "notification": {
    "title": "⏰ Rappel: Déménagement demain",
    "body": "Votre déménagement est prévu demain à 9h. Préparez vos boîtes!"
  },
  "data": {
    "type": "reminder",
    "reference": "RES-123456"
  }
}
```

## 🧪 Tests

### Test de l'API

```swift
// Test unitaire
import XCTest
@testable import AppDemenagement

class APIServiceTests: XCTestCase {
    func testSendMovingRequest() async throws {
        let request = MovingRequest(
            name: "Test User",
            email: "test@example.com",
            phone: "+15141234567",
            message: "Test d'estimation"
        )

        let response = try await APIService.shared.sendMovingRequest(request)

        XCTAssertTrue(response.success)
        XCTAssertNotNil(response.message)
    }
}
```

## 🚀 Déploiement

### 1. Configuration Firebase

1. Créer un projet sur [Firebase Console](https://console.firebase.google.com/)
2. Télécharger `GoogleService-Info.plist`
3. Ajouter le fichier à votre projet Xcode

### 2. Configuration APNs

1. Générer un certificat APNs dans [Apple Developer](https://developer.apple.com/)
2. Uploader le certificat dans Firebase Console
3. Activer les notifications push dans les Capabilities Xcode

### 3. Build et Test

```bash
# Build pour simulateur
xcodebuild -scheme AppDemenagement -sdk iphonesimulator

# Build pour appareil
xcodebuild -scheme AppDemenagement -sdk iphoneos

# Run tests
xcodebuild test -scheme AppDemenagement -destination 'platform=iOS Simulator,name=iPhone 15'
```

## 📚 Ressources

- [Documentation Firebase iOS](https://firebase.google.com/docs/ios/setup)
- [Apple Push Notifications](https://developer.apple.com/documentation/usernotifications)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui/)
- [Alamofire](https://github.com/Alamofire/Alamofire)

## 🆘 Support

Pour toute question ou problème:
- Documentation N8N: https://docs.n8n.io/
- Documentation Firebase: https://firebase.google.com/docs

---

**Bonne intégration! 🚀**
