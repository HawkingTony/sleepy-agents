# Installation Rapide - iOS SDK

## 🚀 Démarrage en 5 minutes

Ce guide vous permet d'intégrer rapidement l'Agent Secrétaire IA dans votre app iOS.

---

## Étape 1: Ajouter le SDK à votre projet

### Option A: Copier les fichiers (Simple)

1. Télécharger `DemenagementAPI.swift`
2. Glisser-déposer dans votre projet Xcode
3. Cocher "Copy items if needed"

### Option B: Swift Package Manager (Recommandé pour production)

```swift
// Dans Package.swift
dependencies: [
    .package(url: "https://github.com/votre-repo/demenagement-ios-sdk", from: "1.0.0")
]
```

---

## Étape 2: Configuration

### 1. Créer un fichier de configuration

**Config.swift**
```swift
import Foundation

struct AppConfig {
    static let webhookURL = "https://your-n8n.com/webhook/demenagement-webhook"
}
```

### 2. Initialiser l'API

**Dans votre App ou AppDelegate:**
```swift
import SwiftUI

@main
struct MonApp: App {
    let api = DemenagementAPI(config: DemenagementAPIConfig(
        baseURL: AppConfig.webhookURL,
        enableLogging: true // Debug seulement
    ))

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

---

## Étape 3: Premier appel API

### SwiftUI

```swift
import SwiftUI

struct DemandeView: View {
    @State private var nom = ""
    @State private var email = ""
    @State private var telephone = ""
    @State private var message = ""
    @State private var reponse = ""
    @State private var showAlert = false

    let api = DemenagementAPI.shared

    var body: some View {
        Form {
            TextField("Nom", text: $nom)
            TextField("Email", text: $email)
            TextField("Téléphone", text: $telephone)
            TextField("Message", text: $message)

            Button("Envoyer") {
                envoyerDemande()
            }
        }
        .alert("Réponse", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(reponse)
        }
    }

    func envoyerDemande() {
        let request = DemenagementRequest(
            name: nom,
            email: email,
            phone: telephone,
            message: message
        )

        Task {
            do {
                let response = try await api.envoyerDemande(request)
                reponse = response.message
                showAlert = true
            } catch {
                reponse = error.localizedDescription
                showAlert = true
            }
        }
    }
}
```

### UIKit

```swift
import UIKit

class DemandeViewController: UIViewController {

    let api = DemenagementAPI.shared

    @IBAction func envoyerTapped(_ sender: UIButton) {
        let request = DemenagementRequest(
            name: nomTextField.text ?? "",
            email: emailTextField.text ?? "",
            phone: telephoneTextField.text ?? "",
            message: messageTextView.text ?? ""
        )

        Task {
            do {
                let response = try await api.envoyerDemande(request)
                showAlert(message: response.message)
            } catch {
                showAlert(message: error.localizedDescription)
            }
        }
    }

    func showAlert(message: String) {
        let alert = UIAlertController(
            title: "Réponse",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
```

---

## Étape 4: Test

1. **Build & Run** (⌘R)
2. Remplir le formulaire
3. Cliquer "Envoyer"
4. Vérifier la réponse

---

## 🎯 Prochaines Étapes

### Fonctionnalités Recommandées

1. **Géolocalisation** - Remplir automatiquement les adresses
   ```swift
   import CoreLocation
   // Voir README-iOS.md pour le code complet
   ```

2. **Photos** - Ajouter des photos d'inventaire
   ```swift
   import PhotosUI
   // Voir README-iOS.md pour le code complet
   ```

3. **Notifications Push** - Recevoir des confirmations
   - Voir: `Config-NotificationsPush.md`

4. **Calendrier** - Ajouter la réservation au calendrier iOS
   ```swift
   import EventKit
   // Voir README-iOS.md pour le code complet
   ```

---

## 📚 Documentation Complète

- **README-iOS.md** - Documentation complète avec tous les exemples
- **DemenagementAPI.swift** - Code source du SDK
- **ExempleAppSwiftUI.swift** - Application SwiftUI complète
- **Config-NotificationsPush.md** - Configuration des notifications push
- **Package.swift** - Configuration Swift Package Manager

---

## 🛠️ Méthodes de Convenance

Le SDK inclut des méthodes pour créer rapidement des demandes:

### Estimation
```swift
let request = DemenagementAPI.creerEstimation(
    nom: "Jean Tremblay",
    email: "jean@example.com",
    telephone: "+15141234567",
    dateDeménagement: "15 juin 2025",
    adresseOrigine: "123 rue Principale, Montréal",
    adresseDestination: "456 boulevard Central, Québec"
)

let response = try await api.envoyerDemande(request)
```

### Réservation
```swift
let request = DemenagementAPI.creerReservation(
    nom: "Marie Gagnon",
    email: "marie@example.com",
    telephone: "+15149876543",
    dateDeménagement: "20 juin 2025",
    heurePreferee: "9h00",
    adresseOrigine: "789 rue Example, Laval",
    adresseDestination: "321 avenue Test, Laval"
)

let response = try await api.envoyerDemande(request)
```

### Question
```swift
let request = DemenagementAPI.creerQuestion(
    nom: "Pierre Dubois",
    email: "pierre@example.com",
    telephone: "+15147778888",
    question: "Est-ce que vous déménagez des pianos?"
)

let response = try await api.envoyerDemande(request)
```

---

## ✅ Validation des Données

Valider avant d'envoyer:

```swift
let (isValid, erreurs) = api.validerDemande(request)

if !isValid {
    print("Erreurs: \(erreurs.joined(separator: ", "))")
    return
}

// Envoyer si valide
let response = try await api.envoyerDemande(request)
```

---

## 🔧 Configuration Avancée

### Timeout Personnalisé
```swift
let config = DemenagementAPIConfig(
    baseURL: "https://your-n8n.com/webhook/demenagement-webhook",
    requestTimeout: 60.0 // 60 secondes
)
let api = DemenagementAPI(config: config)
```

### Clé API (sécurité)
```swift
let config = DemenagementAPIConfig(
    baseURL: "https://your-n8n.com/webhook/demenagement-webhook",
    apiKey: "votre-cle-secrete-ici"
)
```

### Logging Activé
```swift
let config = DemenagementAPIConfig(
    baseURL: "https://your-n8n.com/webhook/demenagement-webhook",
    enableLogging: true // Voir les requêtes/réponses dans la console
)
```

---

## ❌ Gestion des Erreurs

```swift
do {
    let response = try await api.envoyerDemande(request)
    print("Succès: \(response.message)")

} catch DemenagementAPIError.invalidURL {
    print("URL invalide")

} catch DemenagementAPIError.networkError(let error) {
    print("Erreur réseau: \(error.localizedDescription)")

} catch DemenagementAPIError.serverError(let code, let message) {
    print("Erreur serveur \(code): \(message ?? "Inconnue")")

} catch DemenagementAPIError.timeout {
    print("Délai d'attente dépassé")

} catch {
    print("Erreur: \(error.localizedDescription)")
}
```

---

## 🎨 Interface Utilisateur

Pour une interface complète, utilisez `ExempleAppSwiftUI.swift` comme point de départ:

```swift
// Copier les vues depuis ExempleAppSwiftUI.swift
- AccueilView
- NouvelleDemandeView
- MesDemandesView
- ProfilView
```

---

## 📞 Support

**Questions?** Consultez:
- README-iOS.md (documentation complète)
- ExempleAppSwiftUI.swift (code d'exemple)
- Config-NotificationsPush.md (notifications)

**Problèmes?**
- Email: dev@demenagement-express.qc.ca
- GitHub Issues: https://github.com/votre-repo/ios-sdk/issues

---

## 🔄 Prochaines Versions

Features prévues:
- [ ] Cache local des demandes
- [ ] Mode offline
- [ ] Widget iOS
- [ ] App Clips
- [ ] Siri Shortcuts
- [ ] Apple Pay intégration

---

**Bon développement! 🚀**

© 2025 Déménagement Express Québec
